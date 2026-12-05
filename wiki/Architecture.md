# Architecture

Jive Visualiser is a two-pass streaming audio visualiser written in Go. It decodes podcast audio through statically linked FFmpeg 8.1.3 libraries, runs Fast Fourier Transform (FFT) analysis in Go, draws 64 discrete frequency bars onto RGBA frames, and encodes a 1280x720, 30 fps H.264/AAC MP4 alongside a PNG thumbnail.

## Why Jive Visualiser exists

FFmpeg's built-in audio visualisation filters (`showfreqs` and `showspectrum`) draw continuous frequency spectra rather than discrete bars. No filter chain reproduces the discrete 64-bar layout required for Linux Matters branding. Jive Visualiser performs the FFT analysis and bar rendering in Go, then passes finished frames directly into FFmpeg encoders through CGO.

The project replaced `djfun/audio-visualizer-python`, an unmaintained Qt5 desktop tool with heavy runtime dependencies. Podcast production automation needed a single, multi-architecture command-line binary that runs cleanly in unattended pipelines without Python or a system FFmpeg installation.

## Core design principles

### Single binary distribution

Jive Visualiser embeds static FFmpeg 8.1.3 libraries (around 100 MB per platform) through [ffmpeg-statigo](https://github.com/linuxmatters/ffmpeg-statigo) at `third_party/ffmpeg-statigo` (`v8.1.3.0`). Release binaries ship for Linux (`amd64`, `arm64`), macOS (`amd64`, `arm64`), and Windows (`amd64`).

Static GPL-licensed FFmpeg builds bundle H.264 (`libx264`), H.265 (`x265`), AV1 (`rav1e`/`dav1d`), and AAC codecs out of the box. Hardware H.264 encoding uses NVENC, Quick Sync, VA-API, and Vulkan Video on Linux, VideoToolbox on macOS, and Vulkan Video on Windows, with `libx264` as the software fallback.

### Two-pass streaming pipeline

The pipeline analyses audio in Pass 1 and renders video in Pass 2 so memory usage stays low while global bar scaling remains accurate.

- **Pass 1 (analysis)**: streams decoded audio chunks through a 2048-sample FFT window, measures peak and RMS magnitudes across every frame, and computes optimal scaling parameters. Peak memory stays near 50 MB for a 30-minute episode.
- **Pass 2 (rendering)**: re-streams the audio using Pass 1's scaling profile, draws each `*image.RGBA` frame on demand, and encodes video and AAC audio together without buffering frames in memory.

Loading 30 minutes of decoded audio into RAM for a single-pass design takes roughly 600 MB. Streaming in two passes cuts memory usage by about 92% while still calculating global peak scaling before frame 0 renders.

### Unified FFmpeg audio pipeline

`StreamingReader` (`internal/audio/reader.go`) decodes audio through `libavformat` and `libavcodec`, supporting MP3, FLAC, WAV, OGG, AAC, and any other FFmpeg container or codec.

Pass 1 and Pass 2 share the same decode implementation. Samples are read in chunks on demand, downmixed to mono for FFT visualisation, and passed directly into Pass 2's AAC encoder via `WriteAudioSamples` (duplicated into interleaved L,R pairs when `--channels=2` is set). Decoding once per pass removes the audio re-decode delay and keeps audio and video duration aligned across arbitrary input sample rates.

## Processing pipeline

```text
Input Audio (MP3 / FLAC / WAV / OGG / AAC / ...)
    |
    v
FFmpeg Decoder (StreamingReader via ffmpeg-statigo)
    |- libavformat demuxing and libavcodec decoding
    |- On-demand chunk reads (no full-file buffering)
    `- Automatic stereo-to-mono downmix for visualisation
    |
    v
FFT Analysis (FFmpeg av_tx RDFT in internal/audio/fft.go)
    |- 2048-point Hanning window
    |- Linear frequency binning -> 64 bars (logarithmic scaling on amplitude only)
    `- Harmonica spring peak-hold dynamics (freq 6.0, damping 1.0, dt 1/FPS, gain 2.0)
    |
    v
Frame Renderer (internal/renderer/frame.go)
    |- 1280x720 *image.RGBA pixel buffer
    |- Pre-computed intensityTable, opaque pre-dimmed barColorTable, and barScanlineData
    `- Upper-left quadrant rendered once, mirrored 3x across both axes
    |
    v
Video Encoder Dispatch (internal/encoder/video_encoder.go)
    |
    |- [NVENC (Linux)] Direct RGBA -> h264_nvenc
    |   `- Copies *image.RGBA scanlines into AVPixFmtRgba; GPU converts colourspace
    |
    |- [QSV / VA-API / Vulkan / VideoToolbox] RGBA -> NV12 -> GPU Upload
    |   |- Parallelised convertRGBAToNV12 on CPU via internal/yuv.RowPool
    |   `- AVHWFrameTransferData uploads semi-planar NV12 to GPU frames context
    |
    `- [Software Fallback] RGBA -> YUV420P -> libx264
        `- Parallelised convertRGBAToYUV on CPU via internal/yuv.RowPool
    |
    v
AAC Audio Encoder (internal/encoder/audio_encoder.go)
    |- Receives pre-decoded float32 samples via WriteAudioSamples()
    |- AVAudioFifo decouples FFT chunk size (2048) from AAC frame size (1024)
    `- Converts to planar float32 for mono or stereo output
    |
    v
MP4 Muxer (libavformat in internal/encoder/encoder.go)
    `- Writes interleaved H.264 and AAC packets with full-range BT.601 colour tags
```

## Key technical choices

### Audio frame size mismatch

FFT analysis uses a 2048-sample window and reads `sampleRate / FPS` new samples per video frame, whereas the AAC encoder requires fixed 1024-sample frames. `AVAudioFifo` in `internal/encoder/audio_encoder.go` buffers incoming samples and drains them in 1024-sample AAC frames. At the start of Pass 2, the full 2048-sample FFT prefill is written into the FIFO so no leading audio is dropped, and `FlushAudioEncoder` drains any remaining samples after the last video frame.

### Frame rendering onto `*image.RGBA`

`Frame` (`internal/renderer/frame.go`) renders directly into a `1280x720` `*image.RGBA` buffer (`image.NewRGBA`). To keep per-frame rendering fast, `NewFrame` pre-computes three tables:

- `intensityTable`: maps distance from the centre gap to an intensity from 0.5 at bar tips to 1.0 at the centre.
- `barColorTable`: stores pre-dimmed `[3]uint8` RGB colours for all 256 intensity levels so the render loop performs no per-pixel multiplication.
- `barScanlineData`: packs complete opaque RGBA bar scanlines (`[256][BarWidth * 4]byte`, alpha fixed at 255) so `renderBar` writes an entire bar row with a single `copy` call and no alpha blending.

Bars 0 to 31 are symmetric with bars 32 to 63, and each bar mirrors vertically across the centre gap. `drawBars` computes only the upper-left quadrant (one quarter of the bar pixels), then mirrors each bar three times with raw scanline copies: vertical flip for the left downward bar, horizontal flip for the right upward bar, and vertical flip on the right side for the right downward bar. When no custom background PNG is supplied, `Draw` clears the RGBA buffer 32 bytes (8 pixels) per iteration, enforced at compile time by a constant modulo guard on `Width * Height * 4`.

### Hardware-accelerated encoding and encoder dispatch

`internal/encoder/hwaccel.go` stores every encoder's CLI name, FFmpeg codec name, OS priority, device type, pixel format, and option policy in a single `hwEncoderRegistry` slice. `DetectHWEncoders` validates each candidate for the host OS by opening a real `AVCodecContext` (and hardware frames context for upload encoders) in `testEncoderAvailable`, catching GPUs that expose a device without H.264 encode support.

Encoder dispatch in `internal/encoder/video_encoder.go` follows three pixel-format paths:

1. **Direct RGBA (`h264_nvenc` on Linux)**: `writeFrameRGBADirect` copies `*image.RGBA` rows straight into a reusable `AVPixFmtRgba` frame. The NVIDIA GPU handles colourspace conversion alongside H.264 encoding.
2. **CPU RGBA-to-NV12 plus GPU upload (`h264_qsv`, `h264_vaapi`, `h264_vulkan`, `h264_videotoolbox`)**: `writeFrameHWUpload` converts RGBA to semi-planar NV12 on the CPU via `convertRGBAToNV12`, checks out a GPU surface from `hwFramesCtx`, uploads the NV12 frame with `AVHWFrameTransferData`, and encodes on the GPU.
3. **CPU RGBA-to-YUV420P software fallback (`libx264`)**: `writeFrameRGBASoftware` converts RGBA directly to planar YUV420P via `convertRGBAToYUV` and encodes with `crf=24`, `preset=veryfast`, `tune=animation`, and `profile=main`.

The `--encoder` CLI flag accepts `auto`, `nvenc`, `qsv`, `vaapi`, `vulkan`, and `software`. `h264_videotoolbox` is registered for macOS auto-selection and `--probe` output rather than as an explicit `--encoder` flag value.

### Parallelised colourspace conversion

`internal/encoder/frame.go` provides two hot-path converters: `convertRGBAToYUV` (for `libx264`) and `convertRGBAToNV12` (for GPU-upload hardware encoders). Both stay separate on purpose so the inner per-pixel loops avoid callback or interface overhead.

Both converters share fixed-point primitives from `internal/yuv/yuv.go`:

- Full-range JFIF ITU-R BT.601 coefficients (`RGBToY`, `RGBToCb`, `RGBToCr`) scaled by 65536, avoiding floating-point arithmetic on the hot path and using a branchless chroma clamp.
- `RowPool`, which partitions frame rows once across `runtime.NumCPU()` long-lived worker goroutines and reuses them for every frame without per-frame goroutine creation.
- Separate even-row (luma plus 4:2:0 subsampled chroma) and odd-row (luma only) loops to remove per-row conditionals.

Parallelising rows across CPU cores outperforms single-threaded FFmpeg `swscale` (13.2x faster in `just bench-yuv`) and single-pixel `image/color.RGBToYCbCr`. Because `internal/yuv` outputs full-range BT.601, `video_encoder.go` tags the H.264 stream and MP4 `codecpar` as full-range `SMPTE170M` (`AVColRangeJpeg` and `AVColSpcSmpte170M`) so players do not misinterpret the stream as limited-range BT.709 and crush dark tones.

### Bubbletea v2 terminal interface

The terminal UI (`internal/ui/`) runs on Bubbletea v2 with an alternate screen buffer (`View().AltScreen = true`) so height changes between passes do not leave artefacts:

- **Pass 1**: displays an analysis progress bar, frame count, and live spectrum activity.
- **Pass 2**: displays render progress, elapsed time, ETA, persisted Pass 1 audio profile, live spectrum bars, and a downsampled Unicode video preview.
- **Completion**: exits the alternate screen and prints non-fatal asset warnings and the consolidated completion summary from `cmd/jive-visualiser/pipeline.go`.

Pass 2 throttles progress updates to every 30 ms and renders a new Unicode preview string at most every 100 ms, reusing the latest preview between updates so terminal output never stalls video encoding.

## File structure

```text
cmd/
  jive-visualiser/
    main.go                 CLI entry point, Kong flag parsing, --version, --probe
    run_config.go           Input validation, encoder flag validation, runtime config
    pipeline.go             Thumbnail generation, Pass 1 analysis, Bubbletea lifecycle
    pass2.go                Pass 2 frame renderer, spring dynamics, preview throttling
    pass2_orchestration.go  Pass 2 runner orchestration, audio buffering, encoder flush
  bench-yuv/
    main.go                 Standalone RGBA-to-YUV420P benchmark harness (Go vs swscale)
internal/
  audio/                    StreamingReader (FFmpeg decode), FFT analysis, windowing, metadata
  cli/                      Kong styled help printer, version, probe, and error output
  config/                   Video and audio constants, default colours, RuntimeConfig
  encoder/                  FFmpeg muxer facade, H.264/AAC encoders, hwaccel registry, RGBA converters
    encoder.go              Public Encoder API and MP4 muxer ownership
    audio_encoder.go        AAC setup, AVAudioFifo writes, flush, and audio packets
    video_encoder.go        H.264 setup, hardware context, frame dispatch, and video packets
    hwaccel.go              Hardware encoder registry, capability probe, OS priority selection
    frame.go                Parallelised convertRGBAToYUV and convertRGBAToNV12 hot paths
  renderer/                 *image.RGBA frame rendering, pre-dimmed bar tables, text overlay, thumbnail, assets
  theme/                    Terminal colour theme and table styling
  ui/                       Bubbletea v2 TUI model, spectrum, live preview, summary, widgets
  yuv/                      Full-range BT.601 fixed-point helpers, ParallelRows, and RowPool
third_party/
  ffmpeg-statigo/           Git submodule: FFmpeg 8.1.3 static bindings (v8.1.3.0)
```

## Reusable internal components

`internal/yuv` is pure Go with zero CGO dependencies. It isolates the fixed-point BT.601 helpers, `ParallelRows`, and `RowPool` from FFmpeg types, making it straightforward to extract as a standalone module for Go video or image pipelines that need parallelised RGB-to-YUV conversion without FFmpeg.

See [Development and testing](Development-and-Testing) for build commands, test suites, and benchmark recipes.

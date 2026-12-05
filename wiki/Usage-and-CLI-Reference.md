# Usage and CLI reference

This page covers the `jive-visualiser` command syntax, every command-line flag, episode number rules, and generated output files.

## Synopsis

```bash
jive-visualiser [<input> [<output>]] [flags]
```

Running `jive-visualiser` with no arguments prints usage and exits with status `0`. Supplying `<input>` without `<output>` fails because both paths are required to render a video.

## Positional arguments

| Argument | Required | Description |
| --- | --- | --- |
| `<input>` | Yes (for rendering) | Path to the input audio file. The CLI help labels this as a WAV file, and FFmpeg decodes WAV, MP3, FLAC, OGG, AAC, and other audio formats it supports. |
| `<output>` | Yes (for rendering) | Path to the output MP4 file. |

## Flags

| Flag | Default | Valid values | Description |
| --- | --- | --- | --- |
| `--episode=INT` | Unset | Integer | Episode number shown in the top-right corner of video frames. Omitted when unset. |
| `--title=STRING` | `Podcast Title` | String | Podcast title shown in the centre of video frames and on the generated thumbnail. |
| `--channels=INT` | `1` | `1`, `2` | Output audio channels in the MP4: `1` for mono, `2` for stereo. |
| `--bar-color=STRING` | `#A40000` | `#RRGGBB` or `RRGGBB` | Frequency bar colour in 6-digit hex format. |
| `--text-color=STRING` | `#F8B31D` | `#RRGGBB` or `RRGGBB` | Colour for the title, episode number, framing lines, and thumbnail text in 6-digit hex format. |
| `--background-image=STRING` | Embedded default | Path to a PNG file | Custom background image for video frames, scaled to 1280x720. |
| `--thumbnail-image=STRING` | Embedded default | Path to a PNG file | Custom background image for the sidecar thumbnail, scaled to 1280x720. |
| `--no-preview` | `false` | Boolean | Disables the live terminal video preview during Pass 2 encoding. |
| `--encoder=STRING` | `auto` | `auto`, `nvenc`, `qsv`, `vaapi`, `vulkan`, `software` | Selects the H.264 video encoder backend. |
| `--probe` | `false` | Boolean | Probes available hardware encoders on the current system and exits. |
| `--version` | `false` | Boolean | Prints the Jive Visualiser version and exits. |
| `-h`, `--help` | None | Boolean | Prints context-sensitive help and exits. |

## Episode number formatting

The `--episode` flag is optional and formats numbers as follows:

- Omitting `--episode` suppresses the episode badge on video frames. This suits bonus recordings, trailers, or archive audio without an episode number.
- Values below `100` are zero-padded to two digits. Passing `--episode=0` renders `00`, `--episode=5` renders `05`, and `--episode=42` renders `42`.
- Values of `100` or higher render without padding, so `--episode=100` renders `100`.

The episode number appears only on video frames. The generated PNG thumbnail shows `--title` only.

## Output files

Each run writes two files:

- The MP4 video at `<output>` is 1280x720 at 30 fps, encoded as H.264 Main profile video with keyframes every 2 seconds and 192 kbps AAC audio at the input file's sample rate in mono (`--channels=1`) or stereo (`--channels=2`).
- The YouTube thumbnail is a 1280x720 PNG image generated automatically before Pass 1 analysis starts. Its path replaces the extension of `<output>` with `.png`, or appends `.png` when `<output>` has no extension. For example, `episode-42.mp4` writes `episode-42.png`.

## Examples

Render a numbered podcast episode from a WAV file:

```bash
jive-visualiser --episode=42 --title="Linux Matters" episode-42.wav episode-42.mp4
```

Render an unnumbered bonus episode from a FLAC file with no episode badge:

```bash
jive-visualiser --title="Linux Matters Live" bonus.flac bonus.mp4
```

Render an MP3 episode with stereo audio in the output MP4:

```bash
jive-visualiser --episode=5 --title="Linux Matters" --channels=2 episode-05.mp3 episode-05.mp4
```

Disable the terminal preview pane in CI, SSH, or headless sessions:

```bash
jive-visualiser --no-preview --episode=42 --title="Linux Matters" episode-42.wav episode-42.mp4
```

Check which hardware encoders work on the current machine:

```bash
jive-visualiser --probe
```

See [Visual customisation](Visual-Customisation) for colour and image overrides, and [Hardware acceleration and NixOS](Hardware-Acceleration-and-NixOS) for GPU encoder selection.

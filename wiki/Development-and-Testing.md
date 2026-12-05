# Development and testing

Use the Nix development shell or a local Go 1.26 toolchain with CGO enabled to build, test, and benchmark Jive Visualiser.

## Prerequisites

### Nix development shell (recommended)

The repository ships a `flake.nix` devShell for `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin`. Enter it manually or through `direnv`:

```bash
nix develop
```

The devShell provides Go 1.26, `gcc`, `just`, `ffmpeg-full`, `golangci-lint`, `gocyclo`, `ineffassign`, `actionlint`, `cosign`, `curl`, `gh`, `ntrecord`, `oxipng`, and `tailor-og`. On Linux it also provides `vulkan-loader`, plus `intel-media-driver` and `vpl-gpu-rt` on `x86_64-linux`.

### Local toolchain without Nix

Install these tools when working outside Nix:

- Go 1.26 or later with CGO enabled (`CGO_ENABLED=1`)
- A C compiler toolchain (`gcc` or `clang`)
- `just` for repository recipes
- `ffmpeg` and `ffprobe` for `integrationtest`, `test-encoder`, and `record`
- `hyperfine` for `bench-yuv-hyperfine` and `bench-encoders`

## Setting up `ffmpeg-statigo`

Jive Visualiser links against static FFmpeg 8.1.3 libraries through the `third_party/ffmpeg-statigo` Git submodule. Initialise the submodule and download the static library once after cloning:

```bash
just setup
```

`just setup` is an explicit network and Git operation. Quality commands such as `just test` and `just lint` never run it automatically.

Running `just setup` does four things:

1. Configures `pull.ff only` and `submodule.recurse true` in the local Git repository.
2. Initialises `third_party/ffmpeg-statigo` when missing, then fetches and checks out the latest stable `v*` release tag from `linuxmatters/ffmpeg-statigo`.
3. Removes any outdated `third_party/ffmpeg-statigo/lib/*/libffmpeg.a` archive and stages the submodule pointer when it changed.
4. Runs `go run ./cmd/download-lib` inside the submodule to fetch the static `libffmpeg.a` for the host OS and architecture.

`just/project/build.sh` checks for both `third_party/ffmpeg-statigo/go.mod` and `libffmpeg.a` before compiling and fails with instructions if either is missing.

## Command reference

Run `just` with no arguments to list every recipe.

| Command | Purpose |
| --- | --- |
| `just setup` | Initialise or update `third_party/ffmpeg-statigo` and download `libffmpeg.a`. |
| `just build` | Build Go executables into `bin/` and build the versioned root `./jive-visualiser` binary via `just/project/build.sh`. |
| `just test` | Run `go vet ./...` and `go test -cover -covermode=atomic ./...` using the tracked `testdata/LMP0.mp3` fixture. |
| `just lint` | Check GitHub Actions workflows (`actionlint`), `go mod tidy -diff`, `nix/package.nix` `vendorHash`, `golangci-lint fmt --diff`, `golangci-lint run`, `govulncheck`, and `gocyclo` without editing files. |
| `just lint correct` | Run `go mod tidy` and `golangci-lint fmt --config .golangci.yml`, then run the full `just lint` check suite. |
| `just fetch-testdata` | Download missing audio fixtures from Cloudflare R2 and verify them against `just/project/testdata.sha256`. |
| `just integrationtest` | Run `build` and `fetch-testdata`, probe hardware encoders, encode all seven `LMP0` fixtures (`auto`) plus `LMP0.wav` (`software`), and verify each MP4 with `ffprobe`. |
| `just test-encoder` | Run `build` and `fetch-testdata`, encode mono and stereo MP3, FLAC, and WAV inputs, and fail if any output audio stream drifts more than 0.5 seconds from its source. |
| `just record` | Run `build` and `fetch-testdata`, record `just/project/demo.tape` with `ntrecord`, encode `pages/demo.webp`, and optimise `pages/demo-still.png`. |
| `just bench-yuv` | Run `go test -v ./internal/encoder/ -run=TestBenchmarkSummary` for a quick RGB-to-YUV summary. |
| `just bench-yuv-full` | Run `go test -bench=. -benchmem ./internal/encoder/ -run='^$'` for full Go benchmarks with allocation metrics. |
| `just bench-yuv-hyperfine` | Build `./cmd/bench-yuv` and compare parallel Go conversion against FFmpeg `swscale` over 1000 frames of 1280x720 RGBA, writing `testdata/bench-yuv.md`. |
| `just bench-encoders` | Benchmark `libx264` alongside every available hardware encoder on `testdata/LMP0.mp3` with `hyperfine`, writing `testdata/bench-encoders.md`. |
| `just og` | Generate `pages/og.png` from `pages/demo-still.png` using `tailor-og` (pass `--force` to overwrite). |
| `just release x.y.z` | Validate a clean working tree and create an annotated bare semver tag `x.y.z` without a `v` prefix. |
| `just install` | Build `./jive-visualiser` and move it to `~/.local/bin/jive-visualiser`. |
| `just clean` | Remove `./jive-visualiser` and temporary test outputs in `testdata/`. |
| `just version` | Print the current version from `git describe --tags --always --dirty` (or `dev`). |
| `just releases` | List the 10 most recent Git tags. |
| `just changelog` | List commit subjects since the most recent Git tag. |

### Test fixtures and integration tests

`testdata/LMP0.mp3` is committed to Git so `just test` works offline. The remaining fixtures (`LMP0-stereo.mp3`, `LMP0.flac`, `LMP0-stereo.flac`, `LMP0.wav`, `LMP0-stereo.wav`, `LMP0-96k.wav`, and `LMP69s.flac`) are hosted on Cloudflare R2 (`https://jive-testdata.wimpys.world/jive-visualiser`) and pinned by SHA-256 in `just/project/testdata.sha256`.

`just integrationtest` validates every generated MP4 with `ffprobe` for H.264 video at `1280x720` and `30/1` fps, AAC audio, and a container duration between 26 and 29 seconds. `just test-encoder` focuses on audio duration drift across mono and stereo (`--channels 2`) runs to catch stereo desynchronisation regressions.

### Recording the terminal demo and Open Graph image

`just record` validates and executes `just/project/demo.tape` using `ntrecord -mode realtime`. It captures a still frame at `pages/demo-still.png` (optimised with `oxipng`) and encodes `pages/demo.webp` at 8 fps with `libwebp_anim`. The recipe fails if `pages/demo.webp` exceeds 512 KiB (524,288 bytes).

`just og` invokes `tailor-og` with `pages/demo-still.png` to generate `pages/og.png`. It refuses to overwrite an existing file unless you pass `just og --force`.

### Release tags

`justfile` overrides Tailor's default `release` recipe so Jive Visualiser keeps its bare semver tag history (`x.y.z`, without a leading `v`). Run `just release x.y.z` on a clean checkout, then push the tag with `git push origin x.y.z` to trigger the GitHub Actions release workflow.

## Tailor and Nix devShell notes

Go build, test, and lint recipes live in `just/tailor.just` with `CGO_ENABLED=1` exported globally, while project-specific checks and overrides live in `justfile` and `just/project/`:

- **Lint policy**: `.golangci.yml` defines the active linter set and `gofumpt` formatting rules and excludes `third_party/`. `nix/package.nix` uses `proxyVendor = true`, so `just lint` skips the automatic `vendorHash` check and relies on updating `vendorHash` when Go module dependencies change.
- **Root binary build**: `just/project/build.sh` runs after Tailor's Go build step to keep version injection (`-X main.version=<version>`) and produce the root `./jive-visualiser` binary expected by `integrationtest`, `test-encoder`, `bench-encoders`, and `record`.
- **Staging Nix files**: Git-backed Nix flakes ignore untracked files. Review generated files under `nix/` and add them with `git add` before running `nix develop` or `nix build`.
- **Manual `direnv` reloads**: `.envrc` enables `nix_direnv_manual_reload` and watches `nix/*.nix` and `nix/hooks/*.nix`. Run `nix-direnv-reload` or `direnv reload` after editing flake or Nix files.
- **NixOS driver hooks**: On NixOS, `flake.nix` and `nix/hooks/` prepend application libraries (`vpl-gpu-rt`, `intel-media-driver`, and `vulkan-loader`) ahead of host libraries in `LD_LIBRARY_PATH` without duplicate paths. The hooks preserve explicit `ONEVPL_SEARCH_PATH`, `LIBVA_DRIVERS_PATH`, and `VK_DRIVER_FILES` values, including empty values.
- **Disabling NixOS driver hooks**: Set `TAILOR_NIXOS_DRIVERS=0` to disable the NixOS driver hooks in both the devShell and the wrapped Nix package built by `nix/package.nix`.
- **Manual VA-API driver selection**: GPU detection does not run inside the devShell hook. Set `LIBVA_DRIVER_NAME` explicitly when needed. For Intel GPUs, set `LIBVA_DRIVER_NAME=iHD` and include the Intel driver package's `lib/dri` directory in `LIBVA_DRIVERS_PATH` if host drivers do not supply it.

See [Hardware acceleration and NixOS](Hardware-Acceleration-and-NixOS) for runtime GPU priority and the NixOS package wrapper.

## Contributing and security

Read the [Contributing guide](https://github.com/linuxmatters/jive-visualiser/blob/main/CONTRIBUTING.md) before opening an issue or pull request, and check the [Architecture](Architecture) page for how the codebase fits together. Report security vulnerabilities privately following [SECURITY.md](https://github.com/linuxmatters/jive-visualiser/blob/main/SECURITY.md).

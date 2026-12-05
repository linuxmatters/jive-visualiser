# Hardware acceleration and NixOS

Jive Visualiser probes available GPU H.264 encoders at runtime and falls back to `libx264` software encoding when no hardware encoder is available.

## Encoder priority by platform

With the default `--encoder=auto` setting, Jive Visualiser tests encoders in the priority order for the current operating system and uses the first one that opens cleanly.

| Operating system | Priority order |
| --- | --- |
| Linux | `h264_nvenc` -> `h264_qsv` -> `h264_vaapi` -> `h264_vulkan` -> `libx264` |
| macOS | `h264_videotoolbox` -> `libx264` |
| Windows | `h264_vulkan` -> `libx264` |

### Accepted `--encoder` flag values

The `--encoder` flag accepts six values: `auto`, `nvenc`, `qsv`, `vaapi`, `vulkan`, and `software`.

`videotoolbox` is not an accepted value for `--encoder`. On macOS, leave `--encoder=auto` (the default) to select Apple VideoToolbox automatically, or pass `--encoder=software` to force `libx264`.

On Linux, when `h264_qsv` is selected, Jive Visualiser tries `/dev/dri/renderD128`, `/dev/dri/renderD129`, and the default FFmpeg device in order.

## Probing encoders and forcing software encoding

Run `--probe` to see which hardware encoders work on the current host:

```bash
jive-visualiser --probe
```

The probe does not stop at checking whether a device node exists. For each encoder in the platform registry, it creates a hardware device context and opens the codec with FFmpeg at 1280x720 and 30 fps. This filters out devices that expose an API such as Vulkan without H.264 encode support.

When you request a specific hardware encoder (`--encoder=nvenc`, `--encoder=qsv`, `--encoder=vaapi`, or `--encoder=vulkan`) and it is unavailable, Jive Visualiser exits with an error listing the available encoders instead of falling back silently.

To bypass GPU encoding and use `libx264` on the CPU, pass `--encoder=software`:

```bash
jive-visualiser --encoder=software input.wav output.mp4
```

## Linux glibc requirement

Pre-built Linux packages and release binaries require glibc 2.39 or later. Distributions that meet this requirement include Ubuntu 24.04, Debian 13, and Fedora 40.

## Nix and NixOS GPU driver wrapper

The Nix package in `nix/package.nix` builds Jive Visualiser for `x86_64-linux` and `aarch64-linux` and wraps the installed binary with a runtime GPU driver hook.

The wrapper activates only when `/etc/os-release` declares `ID=nixos` and `TAILOR_NIXOS_DRIVERS` is not set to `0`. Non-NixOS Linux hosts are left untouched.

When active on NixOS, the wrapper configures the following environment variables before executing the binary:

| Variable | Architecture | Wrapper behaviour on NixOS |
| --- | --- | --- |
| `LD_LIBRARY_PATH` | `x86_64-linux` | Appends `vpl-gpu-rt`, `intel-media-driver`, `vulkan-loader`, and `/run/opengl-driver/lib` (when present) after any existing entries. |
| `LD_LIBRARY_PATH` | `aarch64-linux` | Appends `vulkan-loader` and `/run/opengl-driver/lib` (when present) after any existing entries. |
| `ONEVPL_SEARCH_PATH` | `x86_64-linux` only | Sets the path to the packaged `vpl-gpu-rt` `lib` directory when unset. |
| `LIBVA_DRIVERS_PATH` | `x86_64-linux` | Sets `/run/opengl-driver/lib/dri` followed by the packaged `intel-media-driver` `lib/dri` directory when unset (or only the Intel directory if `/run/opengl-driver/lib/dri` is absent). |
| `LIBVA_DRIVERS_PATH` | `aarch64-linux` | Sets `/run/opengl-driver/lib/dri` when unset and that directory exists. |
| `VK_DRIVER_FILES` | Both | Collects readable `*.json` Installable Client Driver (ICD) files from `/run/opengl-driver/share/vulkan/icd.d` when unset and that directory exists. |

### Overriding or disabling the wrapper

Setting `ONEVPL_SEARCH_PATH`, `LIBVA_DRIVERS_PATH`, or `VK_DRIVER_FILES` in your environment (including to an empty value) stops the wrapper from overwriting that variable. Existing `LD_LIBRARY_PATH` entries always stay ahead of the wrapper's appended paths.

To select a specific VA-API driver when multiple drivers are present, set `LIBVA_DRIVER_NAME`, for example `iHD` for Intel Media Driver:

```bash
LIBVA_DRIVER_NAME=iHD jive-visualiser --probe
```

To disable the NixOS driver wrapper completely, set `TAILOR_NIXOS_DRIVERS=0`:

```bash
TAILOR_NIXOS_DRIVERS=0 jive-visualiser --probe
```

See [Usage and CLI reference](Usage-and-CLI-Reference) for all CLI flags and [Development and testing](Development-and-Testing) for building from source.

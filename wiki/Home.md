# Jive Visualiser

Jive Visualiser turns podcast audio into 1280x720, 30 fps H.264/AAC MP4 videos with 64 spring-driven frequency bars and an automatic YouTube PNG thumbnail. It ships as a single binary with FFmpeg statically linked.

## Users

- [Usage and CLI reference](Usage-and-CLI-Reference) - Command synopsis, flags, episode number formatting, output files, and examples.
- [Visual customisation](Visual-Customisation) - Default colours, hex overrides, custom PNG backgrounds, and video and thumbnail layouts.
- [Hardware acceleration and NixOS](Hardware-Acceleration-and-NixOS) - GPU encoder priority per platform, hardware probing, Linux glibc requirements, and the NixOS driver wrapper.

## Contributors

- [Development and testing](Development-and-Testing) - Local setup, build commands, test fixtures, and benchmarks.
- [Architecture](Architecture) - Two-pass streaming pipeline, Fast Fourier Transform (FFT) analysis, rendering, and FFmpeg encoding.

## Project links

- Repository: [linuxmatters/jive-visualiser](https://github.com/linuxmatters/jive-visualiser)
- Website: [linuxmatters.sh/jive/visualiser](https://linuxmatters.sh/jive/visualiser/)

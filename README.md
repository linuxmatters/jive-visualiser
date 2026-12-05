<!-- tailor:social-header:start -->
<p align="center">
  <a href="https://linuxmatters.sh/jive/visualiser/"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/hero-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/hero-light.svg" alt="Jive Visualiser"></picture></a>
</p>
<!-- tailor:social-header:end -->

<!-- tailor:social-links:start -->
<p align="center">
  <a href="https://bsky.app/profile/linuxmatters.sh"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/link-bluesky-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/link-bluesky-light.svg" alt="Bluesky"></picture></a>
  <a href="https://ubuntu.social/@linuxmatters"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/link-mastodon-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/link-mastodon-light.svg" alt="Mastodon"></picture></a>
  <a href="https://linkedin.com/in/martinwimpress"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/link-linkedin-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/link-linkedin-light.svg" alt="LinkedIn"></picture></a>
</p>
<!-- tailor:social-links:end -->

<!-- tailor:social-community:start -->
<p align="center">
  <a href="https://t.me/joinchat/Plfd07auVLayNLBD"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/community-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/community-light.svg" alt="Telegram community"></picture></a>
</p>
<!-- tailor:social-community:end -->

Jive Visualiser turns WAV, MP3, or FLAC podcast audio into 1280x720, 30 fps H.264/AAC MP4 videos with spring-driven frequency bars and a matching YouTube thumbnail. Formerly known as Jivefire.

## Features

- **YouTube-ready 720p MP4**: exports 1280x720, 30 fps H.264/AAC video with 64 mirrored, spring-driven frequency bars.
- **Automatic PNG thumbnail**: generates a matching 1280x720 thumbnail alongside the video with your title and optional episode number.
- **Custom branding**: override bar and text colours with hex values, or supply custom 1280x720 PNG background and thumbnail artwork.
- **Automatic GPU acceleration**: probes and selects NVENC, Quick Sync, VA-API, Vulkan Video, or VideoToolbox, falling back to `libx264` when no hardware encoder is available.
- **Single binary**: ships with FFmpeg statically linked for Linux (`amd64`, `arm64`), macOS (`x86_64`, Apple Silicon), and Windows (`amd64`), with no Python or separate FFmpeg install required.

<!-- tailor:social-stats:start -->
<p align="center">
  <a href="https://github.com/linuxmatters/jive-visualiser/pulse"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/stats-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/stats-light.svg" alt="Jive Visualiser statistics"></picture></a>
</p>
<!-- tailor:social-stats:end -->

## Install

First-party signed package repositories are published for Linux, macOS, and Windows through [wimpys.world](https://wimpys.world/). Choose your platform below for setup instructions and automatic updates.

<!-- tailor:social-packages:start -->
<p align="center">
  <a href="https://apt.wimpys.world/#jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-apt-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-apt-light.svg" alt="Debian and Ubuntu"></picture></a>
  <a href="https://rpm.wimpys.world/#jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-rpm-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-rpm-light.svg" alt="Fedora and openSUSE"></picture></a>
  <a href="https://pkg.wimpys.world/#jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-pkg-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-pkg-light.svg" alt="Arch Linux"></picture></a>
  <br>
  <a href="https://brew.wimpys.world/#jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-brew-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-brew-light.svg" alt="macOS (Homebrew)"></picture></a>
  <a href="https://scoop.wimpys.world/#jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-scoop-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-scoop-light.svg" alt="Windows (Scoop)"></picture></a>
  <a href="https://nix.wimpys.world/#jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-nix-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/pkg-nix-light.svg" alt="Nix and NixOS"></picture></a>
</p>
<!-- tailor:social-packages:end -->

The Linux packages and binaries need glibc 2.39 or later, for example Ubuntu 24.04, Debian 13, or Fedora 40.

<details>
<summary><strong>Any platform (<code>bin</code>)</strong> - install and update the release binary directly</summary>

[bin](https://github.com/marcosnils/bin) installs and updates the release binary:

```shell
bin install github.com/linuxmatters/jive-visualiser
```

</details>

<!-- tailor:social-sponsors:start -->
<p align="center">
  <a href="https://github.com/sponsors/flexiondotorg"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/sponsors-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/sponsors-light.svg" alt="Jive Visualiser sponsors"></picture></a>
</p>
<!-- tailor:social-sponsors:end -->

## Quick start

### Generate video

```bash
jive-visualiser input.wav output.mp4
```

### With episode number and title

```bash
jive-visualiser --episode=42 --title="Linux Matters" input.wav output.mp4
```

### Without episode number (unnumbered audio)

```bash
jive-visualiser --title="Linux Matters" input.wav output.mp4
```

<!-- tailor:social-demo:start -->
<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/demo-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/demo-light.svg" alt="Jive Visualiser demo"></picture>
</p>
<!-- tailor:social-demo:end -->

See the [Usage and CLI reference](https://github.com/linuxmatters/jive-visualiser/wiki/Usage-and-CLI-Reference) for all flags, episode number formatting, and hardware encoder options.

### Example

<div align="center">
  <a href="https://video.linuxmatters.net/w/4whYe7wNzcSr3dWL98zMTp" target="_blank">
    <img alt="Linux Matters: Episode 65 (macOS Made Me Snap)" src=".github/thumbnail.png" width="640">
  </a>
</div>

## Documentation

### Users

- [Usage and CLI reference](https://github.com/linuxmatters/jive-visualiser/wiki/Usage-and-CLI-Reference) - Command synopsis, flags, episode number formatting, output files, and examples.
- [Visual customisation](https://github.com/linuxmatters/jive-visualiser/wiki/Visual-Customisation) - Default colours, hex overrides, custom PNG backgrounds, and video and thumbnail layouts.
- [Hardware acceleration and NixOS](https://github.com/linuxmatters/jive-visualiser/wiki/Hardware-Acceleration-and-NixOS) - GPU encoder priority per platform, hardware probing, Linux glibc requirements, and the NixOS driver wrapper.

### Contributors

- [Development and testing](https://github.com/linuxmatters/jive-visualiser/wiki/Development-and-Testing) - Local setup, build and lint commands, test fixtures, benchmarks, and Nix devShell notes.
- [Architecture](https://github.com/linuxmatters/jive-visualiser/wiki/Architecture) - Two-pass streaming pipeline, Fast Fourier Transform (FFT) analysis, RGBA rendering, and FFmpeg encoding.

## Built for Linux Matters

Jive Visualiser is part of the [Linux Matters](https://linuxmatters.sh/) Jive podcast production toolchain:

- [jive-encoder](https://github.com/linuxmatters/jive-encoder) - Podcast audio encoding in the Linux Matters Jive toolchain.
- [jive-vocals](https://github.com/linuxmatters/jive-vocals) - Vocal audio processing in the Linux Matters Jive toolchain.
- [ffmpeg-statigo](https://github.com/linuxmatters/ffmpeg-statigo) - Static FFmpeg bindings for Go that power audio decoding and H.264/AAC encoding in Jive Visualiser.

<!-- tailor:social-stars:start -->
<p align="center">
  <a href="https://github.com/linuxmatters/jive-visualiser"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/stars-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/stars-light.svg" alt="Jive Visualiser star history"></picture></a>
</p>
<!-- tailor:social-stars:end -->

<!-- tailor:social-contributors:start -->
<p align="center">
  <a href="https://github.com/linuxmatters/jive-visualiser/graphs/contributors"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/contributors-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/contributors-light.svg" alt="Jive Visualiser contributors"></picture></a>
</p>
<!-- tailor:social-contributors:end -->

<!-- tailor:social-footer:start -->
<p align="center">
  <a href="https://tailor.wimpys.world"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/footer-dark.svg"><img src="https://raw.githubusercontent.com/linuxmatters/jive-visualiser/social-assets/footer-light.svg" alt="Fitted by Tailor"></picture></a>
</p>
<!-- tailor:social-footer:end -->

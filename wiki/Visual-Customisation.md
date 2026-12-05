# Visual customisation

Jive Visualiser ships with the Linux Matters visual theme embedded in the binary. You can override the bar colour, text colour, video background, and thumbnail background with command-line flags.

## Default visual theme

| Element | Default | Details |
| --- | --- | --- |
| Resolution and frame rate | 1280x720 at 30 fps | Fixed output dimensions for both video frames and thumbnails. |
| Frequency bars | 64 bars | Each bar is 12 pixels wide with an 8-pixel gap (1272 pixels total width, centred horizontally). |
| Bar symmetry and gradient | 4-way mirror | Bars 0 to 31 mirror horizontally onto bars 32 to 63, and each bar mirrors vertically across a 100-pixel centre gap. Bars fade from full colour at the centre gap to half intensity at the tips. |
| Framing lines | 4 pixels tall | Two horizontal lines span the 1272-pixel bar block above and below the centre gap in the text colour. |
| Bar colour | `#A40000` | RGB `164, 0, 0`. |
| Text and framing line colour | `#F8B31D` | RGB `248, 179, 29`. |
| Fonts | Embedded Poppins | `Poppins-Regular.ttf` (48 pt) for video frames and `Poppins-Bold.ttf` (auto-sized) for thumbnails. Fonts are embedded and have no CLI override. |
| Default artwork | Embedded Linux Matters PNGs | `assets/bg.png` for video frames and `assets/thumb.png` for thumbnails. |

## Customising bar and text colours

Pass `--bar-color` and `--text-color` as 6-digit hexadecimal values, with or without a leading `#` (`#RRGGBB` or `RRGGBB`, case-insensitive). Three-digit shorthand such as `#FFF` and 8-digit RGBA values such as `#A40000FF` fail validation.

- `--bar-color` sets the colour of the 64 frequency bars and their darkened tip gradient.
- `--text-color` sets the colour of the centred video title, the top-right episode number, the two horizontal framing lines, and the thumbnail title text.

```bash
jive-visualiser \
  --episode=12 \
  --title="Custom Theme" \
  --bar-color="#2A9D8F" \
  --text-color="F4A261" \
  input.wav output.mp4
```

## Customising background and thumbnail images

Pass `--background-image` to replace the video frame background and `--thumbnail-image` to replace the YouTube thumbnail background. Both files must exist on disk before processing starts.

### Image format

Both loaders decode PNG files only. Supplying JPEG, WebP, or another format causes a decode error.

### Scaling to 1280x720

Neither image loader crops or letterboxes. Both stretch the source image to fill the 1280x720 canvas, so provide 1280x720 artwork (or another 16:9 image) to avoid distortion.

- `--background-image` scales the PNG into a 1280x720 RGBA buffer with approximate bilinear resampling. If loading or decoding the background fails during Pass 2, Jive Visualiser prints a warning at completion and renders on a solid black background.
- `--thumbnail-image` copies PNGs that are already 1280x720 without resampling, and scales other dimensions to 1280x720 with bilinear resampling. If loading or decoding the thumbnail image fails, Jive Visualiser exits with an error before Pass 1 starts.

```bash
jive-visualiser \
  --episode=12 \
  --title="My Podcast" \
  --background-image=./background-1280x720.png \
  --thumbnail-image=./thumbnail-1280x720.png \
  input.wav output.mp4
```

## Video overlay and thumbnail layout

### Video frames

- The title renders in `Poppins-Regular` at 48 pt, centred horizontally and vertically inside the 100-pixel gap between the two framing lines.
- The episode number renders in `Poppins-Regular` at 48 pt in the top-right corner, inset 30 pixels from the top and right edges. Omitting `--episode` removes it completely.

### Sidecar thumbnail

The sidecar `.png` thumbnail is saved at 1280x720 alongside the output MP4 and draws `--title` only. The `--episode` number is not rendered on the thumbnail.

1. Jive Visualiser splits multi-word titles on whitespace into two balanced lines (a single-word title stays on one line).
2. It picks the largest `Poppins-Bold` font size from 150 pt down to 10 pt (in 2 pt steps) that fits inside 30-pixel left and right margins (1220 pixels max width) while keeping the bottom of the second line above the vertical midpoint (360 pixels from the top).
3. It centres both lines horizontally, rotates the text block 3 degrees clockwise, and aligns the highest rotated corner to the 30-pixel top margin. This keeps the title inside the top half of the thumbnail so lower-half artwork remains visible.

See [Usage and CLI reference](Usage-and-CLI-Reference) for the full flag table and episode number formatting rules.

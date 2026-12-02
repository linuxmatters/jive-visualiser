# Terminal demo for Jive Visualiser (recorded with ntrecord)
Output /tmp/jive-visualiser-demo.mp4

Require ./jive-visualiser

# Suppress Intel iHD media-driver stderr noise when probing VA-API on non-Intel GPUs
Env LIBVA_DRIVERS_PATH "/nonexistent"

Set Shell /bin/sh
Set FontFamily "Fira Code"
Set FontSize 14
Set Columns 82
Set Rows 42
Set Padding 14
Set Framerate 16
Set TypingSpeed 27ms
Set Theme "Catppuccin Mocha"

Sleep 400ms
Type "./jive-visualiser --episode=69 --title='Linux Matters' testdata/LMP69s.flac testdata/LMP69.mp4"
Sleep 300ms
Enter

Wait+Screen@30s /Frame:/
Sleep 2s
Screenshot pages/demo-still.png

Wait+Screen@60s /Encoding Complete/
Sleep 3s

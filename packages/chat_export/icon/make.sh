#!/usr/bin/env bash
# Draws icon.svg into the icon files of each system. Needs rsvg-convert and ImageMagick.
set -euo pipefail
cd "$(dirname "$0")"
scratch=$(mktemp -d)
trap 'rm -r "$scratch"' EXIT

for size in 16 24 32 48 64 128 256; do rsvg-convert -w "$size" -h "$size" icon.svg -o "$scratch/$size.png"; done
convert "$scratch"/{16,24,32,48,64,128,256}.png ../windows/runner/resources/app_icon.ico
cp "$scratch/256.png" ../linux/runner/icon.png

# A Mac's icons leave room around the shape.
for size in 16 32 64 128 256 512 1024; do
  inner=$((size * 824 / 1024))
  rsvg-convert -w "$inner" -h "$inner" icon.svg -o "$scratch/inner.png"
  convert "$scratch/inner.png" -background none -gravity center -extent "${size}x${size}" \
    "../macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_$size.png"
done

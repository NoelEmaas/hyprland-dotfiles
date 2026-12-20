#!/bin/bash
# Usage: make-assets.sh OUT_DIR WALLPAPER FACE ACCENT RED
set -euo pipefail

out=$1 wallpaper=$2 face=$3 accent=$4 red=$5
mkdir -p "$out"

background() {
  local shade=$out/.shade.png
  magick -size 1280x832 gradient: -rotate 180 \
    -fx 'u<0.38 ? 0.62-(0.44*u/0.38) : (u<0.55 ? 0.18 : 0.18+0.57*(u-0.55)/0.45)' \
    -alpha copy -fill black -colorize 100 "$shade"
  magick "${wallpaper}[0]" -auto-orient -resize 1280x832^ -gravity center -extent 1280x832 "$shade" -composite \
    -colorspace sRGB -type TrueColor -depth 8 "$out/background.png"
  rm -f "$shade"
}

avatar() {
  rm -f "$out/avatar.png"
  [[ -f $face ]] || return 0
  magick "${face}[0]" -auto-orient -alpha set -resize 232x232^ -gravity center -extent 232x232 \
    \( -size 232x232 xc:none -fill white -draw 'circle 115.5,115.5 115.5,0' \) -compose DstIn -composite \
    -resize 58x58 "$out/avatar.png"
}

field() {
  local name=$1 border=$2 glow=$3
  magick -size 800x148 xc:none \
    \( -size 800x148 xc:none -fill "$glow" -draw 'roundrectangle 0,0 799,147 74,74' \) -composite \
    -fill 'rgba(0,0,0,0.62)' -stroke "$border" -strokewidth 4 -draw 'roundrectangle 14,14 785,133 60,60' \
    -resize 25% "$out/field-$name.png"
}

go_button() {
  local name=$1 fill=$2 stroke=$3
  magick -size 88x88 xc:none -fill "$fill" -draw 'circle 43.5,43.5 43.5,0' \
    -stroke "$stroke" -strokewidth 6 -fill none -draw "path 'M 30,44 L 58,44 M 46,32 L 58,44 L 46,56'" \
    -resize 25% "$out/go-$name.png"
}

spinner() {
  magick -size 112x112 xc:none -fill none -stroke 'rgba(255,255,255,0.18)' -strokewidth 10 -draw 'circle 55.5,55.5 55.5,9' \
    -stroke "$accent" -draw 'arc 9,9 102,102 -90,30' -resize 12.5% "$out/spinner.png"
}

progress() {
  magick -size 800x16 xc:none -fill 'rgba(255,255,255,0.14)' -draw 'roundrectangle 0,0 799,15 8,8' -resize 25% "$out/progress-track.png"
  magick -size 800x16 "xc:$accent" -resize 25% "$out/progress-fill.png"
}

background
avatar
field plain 'rgba(255,255,255,0.16)' none
field lit "$accent" "${accent}33"
field wrong "$red" "${red}2E"
go_button plain 'rgba(255,255,255,0.10)' 'rgba(237,237,239,0.55)'
go_button lit "$accent" white
spinner
progress

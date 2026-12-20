#!/bin/bash
# usage: run.sh [scene...]  renders .github/preview/scenes/<scene>.qml in every theme, inside a headless sway, and saves them cropped to screenshots/
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
out="${OUT_DIR:-$repo/screenshots}"
read -ra themes <<<"${THEMES:-dark light}"
work="$(mktemp -d)"
raw="$work/raw"
trap 'rm -rf "$work"' EXIT

requested=("$@")
if ((${#requested[@]} == 0)); then
  mapfile -t requested < <(find "$here/scenes" -name '*.qml' -printf '%f\n' | sed 's/\.qml$//' | sort)
fi
scenes=(bar)
for scene in "${requested[@]}"; do
  [[ $scene == bar ]] || scenes+=("$scene")
done

build_config() {
  local config="$work/config-$1"
  mkdir -p "$config"
  cp -R "$repo/.config/quickshell/." "$config/"
  cp -R "$here/kit" "$config/preview"
  cp -R "$here/scenes" "$config/preview/scenes"
  cp -R "$here/overrides/." "$config/"
  cp "$repo/machines/$1/quickshell/settings.json" "$config/settings.machine.json"
  {
    find "$config" -name '*.qml' -printf '%h\n' | sort -u | sed "s|^$config||; s|^/||" | grep . | grep -v '^preview/scenes$' | tr / . | sed 's|^|import qs.|'
    echo 'ShellRoot { Loader { source: Quickshell.env("SCENE") } }'
  } >"$config/shell.qml"
  sed -i '1i import QtQuick\nimport Quickshell' "$config/shell.qml"
}

machines_of() {
  if [[ -n ${MACHINE:-} ]]; then
    echo "$MACHINE"
  elif [[ $1 == bar ]]; then
    echo pc mac
  elif [[ $1 == @(power|monitor) ]]; then
    echo mac
  else
    echo pc
  fi
}

name_of() {
  [[ $1 == bar ]] && echo "bar-$2" || echo "$1"
}

screen_of() {
  case $1:$2 in
    pc:bar) echo "2000x1440 1" ;;
    pc:*) echo "2560x1440 1" ;;
    mac:*) echo "2560x1664 1.28" ;;
  esac
}

build_icon_theme() {
  local icons="$work/share-$1/icons/hicolor"
  mkdir -p "$icons/scalable/apps"
  printf '[Icon Theme]\nName=Hicolor\nDirectories=scalable/apps\n\n[scalable/apps]\nSize=64\nMinSize=8\nMaxSize=512\nType=Scalable\n' >"$icons/index.theme"
  ln -s "$work/state-$1/theme/icons/"*.svg "$icons/scalable/apps/"
}

build_home() {
  local home="$work/home"
  mkdir -p "$home/.config"
  cp -R "$here/fixtures/scripts" "$home/scripts"
  ln -s "$repo/.config/themes" "$home/.config/themes"
}

render() {
  local scene="$1" theme="$2" machine="$3" state="$work/state-$2" shot mask runtime size
  shot="$raw/$(name_of "$scene" "$machine")-$theme.png"
  mask="${shot%.png}-mask.png"
  runtime="$(mktemp -d)"
  env -i PATH="$here/fixtures/bin:$PATH" LANG=C.UTF-8 TZ=Europe/Lisbon USER=alex LOGNAME=alex HOME="$work/home" \
    XDG_DATA_DIRS="$work/share-$theme:$here/fixtures/share" XDG_CONFIG_HOME="$work/home/.config" XDG_STATE_HOME="$state" \
    XDG_CACHE_HOME="$work/cache" XDG_RUNTIME_DIR="$runtime" DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent \
    SCENE="file://$work/config-$machine/preview/scenes/$scene.qml" BATTERY="$([[ $machine == mac || $scene == lock ]] && echo 1 || echo 0)" \
    SCREEN="$(screen_of "$machine" "$scene")" SCENE_NAME="$scene" PREVIEW="$here" CONFIG_DIR="$work/config-$machine" OUT="$shot" MASK="$mask" \
    dbus-run-session -- "$here/session.sh" 2>&1 |
    grep -E 'ERROR|WARN.*qml|is not|Cannot|undefined|TypeError|ReferenceError' | grep -v 'portal' || true
  rm -rf "$runtime"
  [[ -f $shot ]] || { echo "$scene ($theme): no image" >&2; return 1; }
  read -r size _ <<<"$(screen_of "$machine" "$scene")"
  magick "$shot" -resize "$size!" "$shot"
  if [[ -f $mask ]]; then
    magick "$mask" -resize "$size!" "$mask"
  fi
}

publish() {
  local scene="$1" theme="$2" machine="$3" name scale shot mask below
  name="$(name_of "$scene" "$machine")"
  read -r _ scale <<<"$(screen_of "$machine" "$scene")"
  shot="$raw/$name-$theme.png"
  mask="$raw/$name-$theme-mask.png"
  px() { awk -v n="$1" -v s="$scale" 'BEGIN { printf "%d", n * s }'; }
  if [[ -f $mask ]]; then
    crop "$shot" 0 "$(px 160)" "$(px 140)" "$(px 140)" "$mask"
  elif [[ $(magick "$shot" -format '%[opaque]' info:) == True ]]; then
    cp "$shot" "$work/crop.png"
  elif [[ $scene == bar ]]; then
    crop "$shot" 0 0 0 0
  elif hangs_from_bar "$shot"; then
    below="$(($(bar_height "$raw/bar-$machine-$theme.png") + $(px 8)))"
    crop "$shot" "$below" "$(px 140)" "$below" "$(px 24)"
  else
    crop "$shot" 0 "$(px 24)" "$(px 24)" "$(px 24)"
  fi
  magick "$work/crop.png" -define webp:lossless=true "$out/$name-$theme.webp"
  echo "$name-$theme.webp"
}

opaque_box() {
  local shot="$1" from="$2" width height
  read -r width height < <(magick identify -format '%w %h\n' "$shot")
  magick "$shot" -crop "${width}x$((height - from))+0+$from" +repage -alpha extract -threshold 40% \
    -bordercolor black -border 1 -format '%@' info: | awk -F'[x+]' -v from="$from" '{ print $1, $2, $3 - 1, $4 - 1 + from }'
}

crop() {
  local shot="$1" from="$2" side="$3" top="$4" bottom="$5" mask="${6:-$1}" width height w h x y left upper right lower
  read -r width height < <(magick identify -format '%w %h\n' "$shot")
  read -r w h x y < <(opaque_box "$mask" "$from")
  left=$((x > side ? x - side : 0))
  upper=$((y > top ? y - top : 0))
  right=$((x + w + side < width ? x + w + side : width))
  lower=$((y + h + bottom < height ? y + h + bottom : height))
  magick "$shot" -crop "$((right - left))x$((lower - upper))+$left+$upper" +repage "$work/crop.png"
}

hangs_from_bar() {
  [[ $(magick "$1" -format '%[fx:p{8,8}.a > 0.5]' info:) == 1 ]]
}

bar_height() {
  local w h x y
  read -r w h x y < <(opaque_box "$1" 0)
  echo $((y + h))
}

[[ ${MACHINE:-pc} == @(pc|mac) ]] || { echo "unknown machine: $MACHINE (use pc or mac)" >&2; exit 2; }
mkdir -p "$out" "$raw"
build_config pc
build_config mac
build_home
for theme in "${themes[@]}"; do
  HOME="$work/home" XDG_CONFIG_HOME="$work/home/.config" XDG_STATE_HOME="$work/state-$theme" \
    "$repo/scripts/theme-set.sh" --render-only "$theme" >/dev/null
  cp -R "$here/fixtures/state/." "$work/state-$theme/"
  build_icon_theme "$theme"
  for scene in "${scenes[@]}"; do
    for machine in $(machines_of "$scene"); do
      render "$scene" "$theme" "$machine"
      publish "$scene" "$theme" "$machine"
    done
  done
done

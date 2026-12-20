#!/bin/bash
set -euo pipefail

src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
theme=desktop
themes=/usr/share/plymouth/themes
dest=$themes/$theme
saved=/var/lib/desktop/boot/plymouth-theme
config=/etc/plymouth/plymouthd.conf
work=""

source "$src/../lib/common.sh"
source "$src/initramfs.sh"

usage() {
  echo "usage: sudo bash install.sh [--remove]" >&2
  exit 2
}

user=$(invoking_user)
home=$(home_of "$user")

color_or() {
  if [[ $1 =~ ^#[0-9A-Fa-f]{6}$ ]]; then echo "$1"; else echo "$2"; fi
}

font_or() {
  if [[ $1 =~ ^[A-Za-z0-9\ ]+$ ]]; then echo "$1"; else echo "$2"; fi
}

script_rgb() {
  local hex=${1#\#}
  awk -v red=$((16#${hex:0:2})) -v green=$((16#${hex:2:2})) -v blue=$((16#${hex:4:2})) \
    'BEGIN { printf "%.3f, %.3f, %.3f", red / 255, green / 255, blue / 255 }'
}

set_theme() {
  if [[ -f $config ]]; then
    cp -p "$config" "$config.bak"
  fi
  plymouth-set-default-theme "$@"
}

save_previous() {
  local current
  current=$(plymouth-set-default-theme)
  if [[ $current == "$theme" ]]; then
    return 0
  fi
  install -d -m 0755 "${saved%/*}"
  echo "$current" >"$saved"
  echo "Saved the current Plymouth theme ($current) in $saved"
}

render_assets() {
  local accent=$1 red=$2 state
  state=$(theme_state "$home")
  if ! as_user "$user" test -f "$state/background"; then
    echo "No wallpaper at $state/background: set a theme first." >&2
    exit 1
  fi
  chown "$user" "$work"
  as_user "$user" bash "$src/make-assets.sh" "$work" "$state/background" "$home/.face" "$accent" "$red"
  chown root:root "$work"
  chmod 0700 "$work"
}

stage_theme() {
  local staged=$1 font=$2 red=$3 red_rgb
  red_rgb=$(script_rgb "$red")
  install -d -m 0755 "$staged"
  find "$work" -maxdepth 1 -type f -name '*.png' -exec install -m 0644 {} "$staged/" \;
  sed "s/@FONT@/$font/" "$src/$theme.plymouth" >"$staged/$theme.plymouth"
  sed -e "s/@NAME@/$user/" -e "s/@FONT@/$font/" -e "s/@RED_RGB@/$red_rgb/" "$src/$theme.script" >"$staged/$theme.script"
  chmod 0644 "$staged/$theme.plymouth" "$staged/$theme.script"
}

install_theme() {
  local staged=$themes/.$theme.new generator accent red font
  require_commands plymouth-set-default-theme magick jq runuser awk
  generator=$(initramfs_generator)
  accent=$(color_or "$(theme_value "$user" "$home" accent "")" "#5B8DEF")
  red=$(color_or "$(theme_value "$user" "$home" red "")" "#E5737A")
  font=$(font_or "$(theme_value "$user" "$home" font "")" "Inter")
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  render_assets "$accent" "$red"
  rm -rf "$staged"
  stage_theme "$staged" "$font" "$red"
  rm -rf "$dest"
  mv "$staged" "$dest"
  save_previous
  set_theme "$theme"
  if plymouth_ready "$generator"; then
    rebuild_initramfs "$generator"
    echo "Done: the $theme unlock screen shows from the next boot. If it ever shows nothing, press Esc for the plain prompt."
  else
    echo "The $theme theme is installed and selected, but won't show at boot until the above is fixed."
  fi
}

previous_theme() {
  local previous
  previous=$(cat "$saved" 2>/dev/null || true)
  if [[ $previous =~ ^[A-Za-z0-9_-]+$ && -f $themes/$previous/$previous.plymouth ]]; then
    echo "$previous"
  fi
}

remove_theme() {
  local previous generator
  if [[ $(plymouth-set-default-theme) != "$theme" ]]; then
    echo "Plymouth doesn't use the $theme theme; nothing to do."
    exit 0
  fi
  previous=$(previous_theme)
  if [[ -n $previous ]]; then
    set_theme "$previous"
    echo "Plymouth uses $previous again."
  else
    set_theme --reset
    echo "No saved theme to go back to; Plymouth uses its default theme."
  fi
  generator=$(initramfs_generator)
  if plymouth_ready "$generator" 2>/dev/null; then
    rebuild_initramfs "$generator"
  fi
  rm -rf "$dest"
  rm -f "$saved"
}

case ${1:-} in
  "") install_theme ;;
  --remove) remove_theme ;;
  *) usage ;;
esac

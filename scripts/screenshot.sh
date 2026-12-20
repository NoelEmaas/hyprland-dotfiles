#!/bin/bash
set -euo pipefail

mode="${1:-region}"
pictures="$(xdg-user-dir PICTURES 2>/dev/null || true)"
dir="${pictures:-$HOME/Pictures}/Screenshots"
file="$dir/Screenshot $(date '+%Y-%m-%d %H-%M-%S').png"

case "$mode" in
  region)
    geometry="$(slurp -d)" || exit 0
    ;;
  window)
    geometry="$(hyprctl activewindow -j | jq -r 'if .at and .size then "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])" else "" end')"
    if [[ -z $geometry ]]; then
      notify-send -a Screenshot "No window to capture"
      exit 1
    fi
    ;;
  screen)
    output="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"
    ;;
  *)
    echo "usage: screenshot.sh region|window|screen" >&2
    exit 2
    ;;
esac

mkdir -p "$dir"
if [[ $mode == screen ]]; then
  grim -o "$output" "$file"
else
  grim -g "$geometry" "$file"
fi

wl-copy --type image/png <"$file"
notify-send -a Screenshot -i "$file" "Screenshot copied" "Saved to $(basename "$file")"

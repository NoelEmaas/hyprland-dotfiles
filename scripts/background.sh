#!/bin/bash
set -euo pipefail

here="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
source "$here/lib/paths.sh"
source "$here/lib/ipc.sh"

state="$(theme_state)"
folder="$(readlink -f "$state/current")/backgrounds"
mapfile -t backgrounds < <(find -L "$folder" -maxdepth 1 -type f 2>/dev/null | sort)

if ((${#backgrounds[@]} == 0)); then
  echo "no backgrounds in $folder" >&2
  exit 1
fi

current="$(readlink -f "$state/background" 2>/dev/null || true)"
index=0
for i in "${!backgrounds[@]}"; do
  [[ $(readlink -f "${backgrounds[$i]}") == "$current" ]] && index=$i
done

case "${1:-next}" in
  next) index=$(((index + 1) % ${#backgrounds[@]})) ;;
  previous) index=$(((index - 1 + ${#backgrounds[@]}) % ${#backgrounds[@]})) ;;
  *) echo "usage: background.sh [next|previous]" >&2; exit 2 ;;
esac

ln -sfn "${backgrounds[$index]}" "$state/background"
shell_call wallpaper reload

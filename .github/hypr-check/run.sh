#!/bin/bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

mapfile -t themes < <(find "$repo/.config/themes" -mindepth 2 -maxdepth 2 -name theme.json -printf '%h\n' | xargs -n1 basename | sort)
mapfile -t machines < <(find "$repo/machines" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
((${#themes[@]})) || { echo "no themes found" >&2; exit 1; }

verify() {
  local theme="$1" machine="$2" home="$work/$1-$2" result lines
  mkdir -p "$home/.config" "$home/.local/state" "$home/run"
  chmod 700 "$home/run"
  cp -Rs "$repo/.config/hypr" "$home/.config/hypr"
  ln -s "$repo/.config/themes" "$home/.config/themes"
  if [[ -d $repo/machines/$machine/hypr ]]; then
    ln -s "$repo/machines/$machine/hypr" "$home/.config/hypr/machine"
  fi
  export HOME="$home" XDG_CONFIG_HOME="$home/.config" XDG_STATE_HOME="$home/.local/state" XDG_RUNTIME_DIR="$home/run"
  unset WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE
  if ! "$repo/scripts/theme-set.sh" --render-only "$theme" >/dev/null; then
    echo "FAIL  theme=$theme machine=$machine: the theme does not render"
    return 1
  fi
  result="$(Hyprland --verify-config -c "$home/.config/hypr/hyprland.lua" 2>&1 | sed -n '/Config parsing result/,$p')"
  if grep -q '^config ok' <<<"$result"; then
    echo "ok    theme=$theme machine=$machine"
  else
    echo "FAIL  theme=$theme machine=$machine"
    mapfile -t lines <<<"$result"
    printf '      %s\n' "${lines[@]}"
    return 1
  fi
}

status=0
for theme in "${themes[@]}"; do
  for machine in none "${machines[@]}"; do
    (verify "$theme" "$machine") || status=1
  done
done
exit "$status"

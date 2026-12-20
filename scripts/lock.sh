#!/bin/bash
set -euo pipefail

source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/paths.sh"

config="$(theme_state)/hyprlock.conf"

pgrep -x hyprlock >/dev/null && exit 0
[[ $(timeout 3 qs ipc call lock lock 2>/dev/null) == ok ]] && exit 0
if [[ -f $config ]]; then
  exec hyprlock --config "$config"
fi
exec hyprlock

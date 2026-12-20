#!/bin/bash
set -euo pipefail

upower_call() {
  busctl --json=short "$@"
}

battery_path() {
  local want="${1:-}" path type supply native
  while read -r path; do
    type=$(upower_call get-property org.freedesktop.UPower "$path" org.freedesktop.UPower.Device Type | jq -r '.data')
    supply=$(upower_call get-property org.freedesktop.UPower "$path" org.freedesktop.UPower.Device PowerSupply | jq -r '.data')
    native=$(upower_call get-property org.freedesktop.UPower "$path" org.freedesktop.UPower.Device NativePath | jq -r '.data')
    if [[ $type == 2 && $supply == true && ( -z $want || $native == "$want" || ${native##*/} == "$want" ) ]]; then
      echo "$path"
      return 0
    fi
  done < <(upower_call call org.freedesktop.UPower /org/freedesktop/UPower org.freedesktop.UPower EnumerateDevices | jq -r '.data[0][]')
  return 1
}

history() {
  local path
  if ! path=$(battery_path "${1:-}"); then
    echo "[]"
    return 0
  fi
  upower_call call org.freedesktop.UPower "$path" org.freedesktop.UPower.Device GetHistory suu charge 86400 2000 2>/dev/null \
    | jq -c '.data[0] | sort_by(.[0])' || echo "[]"
}

case "${1:-}" in
  history) history "${2:-}" ;;
  *) echo "usage: power.sh history [native-path]" >&2; exit 2 ;;
esac

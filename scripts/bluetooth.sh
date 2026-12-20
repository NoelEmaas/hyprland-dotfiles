#!/bin/bash
set -euo pipefail

bt() {
  LC_ALL=C bluetoothctl "$@"
}

powered() {
  local controller
  for controller in $(timeout 2s bluetoothctl list 2>/dev/null | awk '{ print $2 }'); do
    if [[ $(timeout 2s bluetoothctl show "$controller" 2>/dev/null) == *"Powered: yes"* ]]; then
      return 0
    fi
  done
  return 1
}

wait_powered() {
  local deadline=$((SECONDS + 2))
  until powered; do
    ((SECONDS < deadline)) || return 1
    sleep 0.2
  done
}

power_on() {
  rfkill unblock bluetooth
  if wait_powered; then return 0; fi
  timeout 5s bluetoothctl power on >/dev/null 2>&1 || true
  wait_powered
}

power_off() {
  local ids=()
  mapfile -t ids < <(LC_ALL=C rfkill --raw --noheadings --output ID,DEVICE list bluetooth 2>/dev/null | awk '$2 ~ /^hci/ { print $1 }')
  if ((${#ids[@]} > 0)); then
    rfkill block "${ids[@]}"
  else
    rfkill block bluetooth
  fi
}

ensure_powered() {
  if ! powered; then power_on; fi
}

has() {
  grep -q "^[[:space:]]*$2: yes" <<<"$(bt info "$1" 2>/dev/null)"
}

connect() {
  ensure_powered
  if has "$1" Paired && ! has "$1" Trusted; then bt trust "$1" >/dev/null || true; fi
  bt --timeout 20 connect "$1" >/dev/null
  has "$1" Connected
}

pair() {
  ensure_powered
  if ! has "$1" Paired; then bt --timeout 20 pair "$1" >/dev/null; fi
  has "$1" Paired
  bt trust "$1" >/dev/null
  bt --timeout 20 connect "$1" >/dev/null
  has "$1" Connected
}

disconnect() {
  bt --timeout 10 disconnect "$1" >/dev/null
  ! has "$1" Connected
}

forget() {
  if has "$1" Connected; then bt --timeout 10 disconnect "$1" >/dev/null || true; fi
  bt --timeout 10 remove "$1" >/dev/null
}

case "${1:-}" in
  power)
    case "${2:-}" in
      on) power_on ;;
      off) power_off ;;
      *) echo "usage: bluetooth.sh power on|off" >&2; exit 2 ;;
    esac
    ;;
  pair | connect | disconnect | forget)
    if [[ ! ${2:-} =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]]; then
      echo "Not a Bluetooth address: ${2:-}" >&2
      exit 2
    fi
    "$1" "$2"
    ;;
  *)
    echo "usage: bluetooth.sh power on|off | pair|connect|disconnect|forget <address>" >&2
    exit 2
    ;;
esac

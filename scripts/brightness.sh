#!/bin/bash
set -euo pipefail

source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/ipc.sh"

display_device() {
  local pattern candidate
  for pattern in gmux_backlight 'amdgpu_bl*' intel_backlight 'acpi_video*' '*'; do
    for candidate in /sys/class/backlight/$pattern; do
      [[ -e $candidate ]] && { basename "$candidate"; return 0; }
    done
  done
  return 1
}

keyboard_device() {
  local candidate
  for candidate in /sys/class/leds/*kbd_backlight*; do
    [[ -e $candidate ]] && { basename "$candidate"; return 0; }
  done
  return 1
}

percent_of() { brightnessctl -d "$1" -m | cut -d, -f4 | tr -d '%'; }

fraction() { awk -v part="$1" -v whole="$2" 'BEGIN { printf "%.2f", part / whole }'; }

display() {
  local device current target
  device="$(display_device)" || { echo "No display backlight found" >&2; exit 1; }
  current="$(percent_of "$device")"
  case "$1" in
    up) target=$(( current < 5 ? current + 1 : current + 5 )) ;;
    down) target=$(( current <= 5 ? current - 1 : current - 5 )) ;;
    up-fine) target=$(( current + 1 )) ;;
    down-fine) target=$(( current - 1 )) ;;
    max) target=100 ;;
    min) target=1 ;;
  esac
  (( target > 100 )) && target=100
  (( target < 1 )) && target=1
  brightnessctl -q -d "$device" set "$target%"
  osd show brightness "$(fraction "$(percent_of "$device")" 100)"
}

keyboard() {
  local device max current step target
  device="$(keyboard_device)" || { echo "No keyboard backlight found" >&2; exit 1; }
  max="$(brightnessctl -d "$device" max)"
  current="$(brightnessctl -d "$device" get)"
  step=$(( max / 10 > 0 ? max / 10 : 1 ))
  case "$1" in
    up) target=$(( current + step > max ? max : current + step )) ;;
    down) target=$(( current - step < 0 ? 0 : current - step )) ;;
    cycle) target=$(( current + step > max ? 0 : current + step )) ;;
  esac
  brightnessctl -q -d "$device" set "$target"
  osd show keyboard "$(fraction "$target" "$max")"
}

case "${1:-}" in
  up|down|up-fine|down-fine|max|min) display "$1" ;;
  keyboard-up) keyboard up ;;
  keyboard-down) keyboard down ;;
  keyboard-cycle) keyboard cycle ;;
  *) echo "usage: brightness.sh up|down|up-fine|down-fine|max|min|keyboard-up|keyboard-down|keyboard-cycle" >&2; exit 2 ;;
esac

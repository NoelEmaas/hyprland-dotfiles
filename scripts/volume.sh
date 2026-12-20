#!/bin/bash
set -euo pipefail

source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/ipc.sh"

sink="@DEFAULT_AUDIO_SINK@"
source="@DEFAULT_AUDIO_SOURCE@"

level_of() { wpctl get-volume "$1" 2>/dev/null | awk '{ print $2 }'; }

muted() { [[ $(wpctl get-volume "$1" 2>/dev/null) == *MUTED* ]]; }

change() {
  wpctl set-mute "$sink" 0
  wpctl set-volume -l 1.0 "$sink" "$1"
}

report_output() {
  local level
  level="$(level_of "$sink")"
  [[ -n $level ]] || return 0
  if muted "$sink"; then
    osd show volume-muted "$level"
  else
    osd show volume "$level"
  fi
}

toggle_microphone() {
  if ! wpctl get-volume "$source" >/dev/null 2>&1; then
    osd message microphone-off "No microphone"
    return 0
  fi
  wpctl set-mute "$source" toggle
  local led=0
  muted "$source" && led=1
  brightnessctl -q -d platform::micmute set "$led" 2>/dev/null || true
  if (( led )); then
    osd message microphone-muted "Microphone muted"
  else
    osd message microphone "Microphone on"
  fi
}

case "${1:-}" in
  up) change 5%+ ;;
  down) change 5%- ;;
  up-fine) change 1%+ ;;
  down-fine) change 1%- ;;
  mute) wpctl set-mute "$sink" toggle ;;
  mic-mute) toggle_microphone; exit 0 ;;
  *) echo "usage: volume.sh up|down|up-fine|down-fine|mute|mic-mute" >&2; exit 2 ;;
esac

report_output

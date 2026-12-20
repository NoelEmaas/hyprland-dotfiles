#!/bin/bash
set -euo pipefail

availability() {
  local kind="$1" header="Sink #"
  [[ $kind == sources ]] && header="Source #"
  LC_ALL=C pactl list "$kind" 2>/dev/null | awk -v header="$header" '
    function emit() {
      if (name != "") print name "\t" ((ports == 0 || available) ? 1 : 0)
    }
    index($0, header) == 1 { emit(); name = ""; listing = 0; ports = 0; available = 0; next }
    /^[[:space:]]*Name:/ { name = $2; next }
    /^[[:space:]]*Ports:$/ { listing = 1; next }
    listing && /^\tActive Port:/ { listing = 0; next }
    listing && /^\t\t/ { ports++; if ($0 !~ /not available/) available = 1; next }
    END { emit() }
  '
}

app_streams() {
  LC_ALL=C pactl list sink-inputs 2>/dev/null | awk '
    /^Sink Input #/ { id = substr($3, 2) }
    /application\.name = / {
      app = $0
      sub(/.*application\.name = "/, "", app)
      sub(/"$/, "", app)
      if (app != "EasyEffects") print id
    }'
}

app_captures() {
  LC_ALL=C pactl list source-outputs 2>/dev/null | awk '
    /^Source Output #/ { if (id != "" && !filter) print id; id = substr($3, 2); filter = 0 }
    /^[[:space:]]*node\.link-group = / { filter = 1 }
    END { if (id != "" && !filter) print id }'
}

use_output() {
  timeout 2 wpctl set-default "$1" 2>/dev/null || true
  timeout 2 pactl set-default-sink "$2" 2>/dev/null || true
  app_streams | while read -r stream; do
    [[ -n $stream ]] && timeout 2 pactl move-sink-input "$stream" "$2" 2>/dev/null || true
  done
}

use_input() {
  timeout 2 wpctl set-default "$1" 2>/dev/null || true
  timeout 2 pactl set-default-source "$2" 2>/dev/null || true
  app_captures | while read -r capture; do
    [[ -n $capture ]] && timeout 2 pactl move-source-output "$capture" "$2" 2>/dev/null || true
  done
}

case "${1:-}" in
  availability) availability "${2:-sinks}" ;;
  output) use_output "${2:?node id}" "${3:?sink name}" ;;
  input) use_input "${2:?node id}" "${3:?source name}" ;;
  *) echo "usage: audio.sh availability sinks|sources | output <node-id> <sink-name> | input <node-id> <source-name>" >&2; exit 2 ;;
esac

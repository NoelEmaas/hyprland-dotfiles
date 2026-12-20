#!/bin/bash
set -euo pipefail

history() {
  awk -v now="$(date +%s)" 'BEGIN {
    printf "["
    for (step = 96; step >= 0; step--) {
      ago = step / 4
      if (ago > 20) { level = 38 + (24 - ago) / 4 * 62; state = 1 }
      else if (ago > 15) { level = 100; state = 4 }
      else if (ago > 9) { level = 100 - (15 - ago) / 6 * 42; state = 2 }
      else if (ago > 7) { level = 58 + (9 - ago) / 2 * 34; state = 1 }
      else { level = 92 - (7 - ago) / 7 * 21; state = 2 }
      printf "%s[%d,%.1f,%d]", (step < 96 ? "," : ""), now - ago * 3600, level, state
    }
    print "]"
  }'
}

case "${1:-}" in
  history) history ;;
  *) echo "[]" ;;
esac

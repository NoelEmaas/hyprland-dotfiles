#!/bin/bash
set -euo pipefail

status() {
  local now
  now=$(date +%s)
  printf 'iface\twlan0\nip\t192.168.1.42\ngateway\t192.168.1.1\n'
  printf 'rx_bytes\t%s\ntx_bytes\t%s\n' $((4812345678 + now % 100000 * 2350000)) $((612345678 + now % 100000 * 184000))
  printf 'type\twifi\nssid\tHarbor Loft\nfreq\t5180\nbitrate\t866.7\n'
  printf 'internet_ping_ms\t%s\n' "1$((now % 4)).$((now % 7))"
}

case "${1:-}" in
  status) status ;;
  band) [[ -n ${2:-} ]] || printf 'band\t5\navailable\t2.4 5\nselected\tauto\n' ;;
  *) ;;
esac

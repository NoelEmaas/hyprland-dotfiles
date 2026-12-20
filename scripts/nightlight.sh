#!/bin/bash
set -euo pipefail

temperature="${NIGHTLIGHT_TEMPERATURE:-4000}"

running() { pgrep -x hyprsunset >/dev/null; }

start() {
  running && return 0
  setsid -f hyprsunset --temperature "$temperature" >/dev/null 2>&1
}

stop() {
  pkill -x hyprsunset || true
}

case "${1:-toggle}" in
  on) start ;;
  off) stop ;;
  toggle) if running; then stop; else start; fi ;;
  status) if running; then echo on; else echo off; fi ;;
  *) echo "usage: nightlight.sh [on|off|toggle|status]" >&2; exit 2 ;;
esac

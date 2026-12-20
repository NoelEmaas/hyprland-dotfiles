#!/bin/bash
set -euo pipefail

unit=stay-awake.service

awake() { systemctl --user -q is-active "$unit"; }

case "${1:-toggle}" in
  on) systemctl --user stop "$unit" ;;
  off) systemctl --user start "$unit" ;;
  toggle) if awake; then systemctl --user stop "$unit"; else systemctl --user start "$unit"; fi ;;
  status) if awake; then echo off; else echo on; fi ;;
  *) echo "usage: idle.sh [on|off|toggle|status]" >&2; exit 2 ;;
esac

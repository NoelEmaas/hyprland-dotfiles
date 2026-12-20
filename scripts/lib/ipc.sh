# shellcheck shell=bash
shell_call() { qs ipc call -- "$@" >/dev/null 2>&1 || true; }
osd() { shell_call osd "$@"; }

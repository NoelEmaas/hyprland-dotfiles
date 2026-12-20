#!/bin/bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
check="$(mktemp -d)"
trap 'rm -rf "$check"' EXIT

cp -R "$repo/${1:-.config/quickshell}/." "$check/"
{
  find "$check" -name '*.qml' -printf '%h\n' | sort -u | sed "s|^$check||; s|^/||" | grep . | tr / . | sed 's|^|import qs.|'
  cat "$here/shell.qml"
} >"$check/shell.qml"
mkdir -p "$check/state/theme"
ln -s "$repo/.config/themes/dark" "$check/state/theme/current"

CONFIG="$check" XDG_STATE_HOME="$check/state" QT_QPA_PLATFORM=offscreen timeout 60 qs -p "$check" 2>&1 |
  grep -v -E 'INFO|WARN|Saving logs'
exit "${PIPESTATUS[0]}"

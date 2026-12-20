#!/bin/bash
set -euo pipefail

read -r resolution scale <<<"$SCREEN"
printf 'output HEADLESS-1 resolution %s scale %s\nfor_window [app_id=".*"] floating enable, move position 0 0\ndefault_border none\n' \
  "$resolution" "$scale" >"$XDG_RUNTIME_DIR/sway.conf"
if compgen -G '/dev/dri/renderD*' >/dev/null; then
  export WLR_RENDERER=gles2
else
  export WLR_RENDERER=pixman LIBGL_ALWAYS_SOFTWARE=1
fi
WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 sway -c "$XDG_RUNTIME_DIR/sway.conf" >"$XDG_RUNTIME_DIR/sway.log" 2>&1 &
trap 'kill $(jobs -p) 2>/dev/null' EXIT
for _ in $(seq 50); do
  socket="$(find "$XDG_RUNTIME_DIR" -maxdepth 1 -name 'wayland-*' ! -name '*.lock' -printf '%f\n' | head -1)"
  [[ -n $socket ]] && break
  sleep 0.1
done
export WAYLAND_DISPLAY="$socket" QT_QPA_PLATFORM=wayland
for helper in "$PREVIEW"/fixtures/session.d/*; do
  [[ -x $helper ]] && "$helper" &
done
setup="$PREVIEW/scenes/$SCENE_NAME.sh"
[[ -x $setup ]] && "$setup" &
timeout 60 qs -p "$CONFIG_DIR"

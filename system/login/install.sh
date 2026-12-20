#!/bin/bash
set -euo pipefail

src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

source "$src/../lib/common.sh"
source "$src/../lib/login.sh"
: "${login_data:?the login data directory is not set}"
source "$src/greetd.sh"
source "$src/assets.sh"

usage() {
  echo "usage: sudo bash install.sh [--assets | --remove | --autologin | --no-autologin]" >&2
  exit 2
}

user=$(invoking_user)
home=$(home_of "$user")

require_installed() {
  if [[ ! -x $login_data/greeter ]] || ! greetd_runs_ours; then
    echo "The login screen isn't installed yet: run sudo bash $0" >&2
    exit 1
  fi
}

install_ui() {
  local staged=$login_data/ui.new
  rm -rf "$staged" "$login_data/ui.old"
  install -d -m 0755 "$staged"
  (cd "$src/ui" && find . -type d -exec install -d -m 0755 "$staged/{}" \;)
  (cd "$src/ui" && find . -type f \( -name '*.qml' -o -name '*.js' \) -exec install -m 0644 "{}" "$staged/{}" \;)
  if [[ -d $login_data/ui ]]; then
    mv "$login_data/ui" "$login_data/ui.old"
  fi
  mv "$staged" "$login_data/ui"
  rm -rf "$login_data/ui.old"
}

install_files() {
  require_commands greetd Hyprland hyprctl qs magick jq runuser systemd-cat
  if ! getent passwd greeter >/dev/null; then
    echo "There is no greeter user (the greetd package creates it)." >&2
    exit 1
  fi
  bash -n "$src/greeter"
  bash -n "$src/session"
  install -d -m 0755 "$login_data"
  install -m 0755 "$src/greeter" "$login_data/greeter"
  install -m 0755 "$src/session" "$login_data/session"
  install -m 0644 "$src/greeter.lua" "$login_data/greeter.lua"
  install_ui
}

enable_hint() {
  if [[ $(systemctl is-enabled greetd 2>/dev/null || true) != enabled ]]; then
    echo "greetd isn't enabled: disable your current display manager, then run sudo systemctl enable greetd"
  fi
}

install_login() {
  local autologin=off
  if greetd_has_autologin; then
    autologin=on
  fi
  install_files
  login_assets "$user" "$home"
  greetd_save
  greetd_write "$user" "$autologin"
  echo "greetd runs this login screen for $user from its next start (a reboot); autologin is $autologin."
  enable_hint
}

case ${1:-} in
  "")
    install_login
    ;;
  --assets)
    require_installed
    login_assets "$user" "$home"
    ;;
  --remove)
    greetd_restore
    echo "The files in $login_data stay, as greetd runs them until it restarts; delete them after the next reboot."
    ;;
  --autologin)
    require_installed
    greetd_write "$user" on
    echo "Autologin is on from the next boot."
    ;;
  --no-autologin)
    require_installed
    greetd_write "$user" off
    echo "Autologin is off: the login screen shows at boot, from the next boot."
    ;;
  *) usage ;;
esac

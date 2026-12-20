# shellcheck shell=bash
: "${repo:?the repository path is not set}"

source "$repo/lib/messages.sh"
source "$repo/scripts/lib/paths.sh"
source "$repo/system/lib/login.sh"

unit_dir="$repo/.config/systemd/user"

installer_state() { echo "$(state_home)/dotfiles"; }
package_units() { printf '%s\n' hypridle.service hyprpolkitagent.service; }
started_units() { printf '%s\n' localsend-panel.service; }

enabled() {
  [[ $(systemctl is-enabled "$1" 2>/dev/null) == enabled ]]
}

user_enabled() {
  [[ $(systemctl --user is-enabled "$1" 2>/dev/null) == enabled ]]
}

installable() {
  grep -q '^\[Install\]' "$unit_dir/$1"
}

started() {
  grep -qxF "$1" < <(started_units)
}

own_units() {
  local file
  for file in "$unit_dir"/*.service; do
    echo "${file##*/}"
  done
}

session_units() {
  local unit
  while IFS= read -r unit; do
    if installable "$unit" && ! started "$unit"; then echo "$unit"; fi
  done < <(own_units)
}

on_demand_units() {
  local unit
  while IFS= read -r unit; do
    if ! installable "$unit"; then echo "$unit"; fi
  done < <(own_units)
}

stowed_paths() {
  local skip
  skip="$(sed -n 's|^\^/||p' "$repo/.stow-local-ignore" | paste -sd '|')"
  (cd "$repo" && find . -mindepth 1 "$@" -printf '%P\n') | grep -Ev "^($skip)(/|$)|(^|/)__pycache__(/|$)"
}

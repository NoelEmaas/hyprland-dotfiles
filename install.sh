#!/bin/bash
set -euo pipefail

usage() {
  cat <<'TEXT'
usage: ./install.sh [options]

  --theme NAME      dark or light (default: the current theme, or dark)
  --machine NAME    pc or mac (default: the last one used, or detected)
  --no-packages     skip installing packages
  --no-login        leave the login screen as it is
  --double-rim      build the double-rim window border plugin
  --dry-run         show what would happen, change nothing
TEXT
}

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
source "$repo/lib/installer.sh"
state_dir="$(installer_state)"

theme=""
machine=""
packages=1
login=1
login_set_up=0
double_rim=0
dry=0
min_hyprland=0.57
notched='^apple,(j314s|j314c|j316s|j316c|j413|j414s|j414c|j415|j416s|j416c)$'

require_value() {
  if [[ -z ${2:-} || $2 == -* ]]; then
    usage >&2
    exit 2
  fi
}

while (($#)); do
  case $1 in
    --theme) require_value "$@"; theme="$2"; shift ;;
    --machine) require_value "$@"; machine="$2"; shift ;;
    --no-packages) packages=0 ;;
    --no-login) login=0 ;;
    --double-rim) double_rim=1 ;;
    --dry-run) dry=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

run() { if ((dry)); then echo "    would run: $*"; else "$@"; fi; }

record() {
  ((dry)) && return 0
  mkdir -p "$state_dir"
  printf '%s\n' "${@:2}" >"$state_dir/$1"
}

in_use() {
  enabled "$1" || systemctl is-active --quiet "$1" 2>/dev/null
}

first_in_use() {
  local unit
  for unit in "$@"; do
    if in_use "$unit"; then
      echo "$unit"
      return 0
    fi
  done
  return 1
}

detect_machine() {
  local compatible=/proc/device-tree/compatible
  if [[ -r $compatible ]] && grep -qE "$notched" < <(tr '\0' '\n' <"$compatible"); then echo mac; else echo pc; fi
}

current_theme() {
  local current
  current="$(basename "$(readlink "$(theme_state)/current" 2>/dev/null)" 2>/dev/null || true)"
  if [[ -n $current && -f $repo/.config/themes/$current/theme.json ]]; then echo "$current"; else echo dark; fi
}

preflight() {
  ((EUID != 0)) || die "run this as yourself, not with sudo"
  command -v pacman >/dev/null || die "this installer is for Arch Linux and its derivatives"
}

resolve_options() {
  theme="${theme:-$(current_theme)}"
  [[ -f $repo/.config/themes/$theme/theme.json ]] || die "unknown theme: $theme"
  machine="${machine:-$(cat "$state_dir/machine" 2>/dev/null || true)}"
  machine="${machine:-$(detect_machine)}"
  [[ $machine =~ ^[a-z0-9-]+$ && -f $repo/machines/$machine/quickshell/settings.json ]] || die "unknown machine: $machine (use pc or mac)"
}

read_list() {
  grep -Ev '^\s*(#|$)' "$1" 2>/dev/null || true
}

install_packages() {
  ((packages)) || return 0
  say "Installing packages"
  local wanted=() missing=() needed=() unavailable=() name
  mapfile -t wanted < <(read_list "$repo/packages.txt")
  ((double_rim)) && wanted+=(git make gcc pkgconf)
  mapfile -t missing < <(pacman -T "${wanted[@]}" || true)
  for name in "${missing[@]}"; do
    if ! compgen -G '/var/lib/pacman/sync/*.db' >/dev/null || pacman -Si "$name" >/dev/null 2>&1; then
      needed+=("$name")
    else
      unavailable+=("$name")
    fi
  done
  ((${#unavailable[@]} == 0)) || warn "not available for $(uname -m), skipped: ${unavailable[*]}"
  if ((${#needed[@]} == 0)); then
    say "Every package is already installed"
    return 0
  fi
  run sudo pacman -S --needed "${needed[@]}" || die "pacman could not install ${needed[*]} (update the system first, then run this again)"
}

check_hyprland() {
  local version
  version="$(pacman -Q hyprland 2>/dev/null | awk '{ print $2 }' || true)"
  if [[ -z $version ]]; then
    ((dry)) && return 0
    die "Hyprland is not installed (run without --no-packages)"
  fi
  if (($(vercmp "$version" "$min_hyprland") < 0)); then
    ((dry)) && { warn "Hyprland $version is older than $min_hyprland, which this configuration needs"; return 0; }
    die "Hyprland $version is too old: this configuration needs $min_hyprland or newer (update the system, then run this again)"
  fi
}

conflict_path() {
  local line="${1#  \* }"
  case $line in
    *" over existing "*)
      line="${line#* over existing }"
      line="${line#non-directory }"
      line="${line#directory }"
      line="${line#target }"
      echo "${line% since neither a link nor a directory*}"
      ;;
    "existing target "*": "*)
      line="${line#*: }"
      echo "${line% => *}"
      ;;
    *) return 1 ;;
  esac
}

back_up_conflicts() {
  local backup line path conflicts moved=0
  backup="$state_dir/backups/$(date +%Y%m%d-%H%M%S)"
  mapfile -t conflicts < <(stow --dir "$repo" --target "$HOME" --no-folding --restow --simulate . 2>&1 | grep '^  \* ' || true)
  for line in "${conflicts[@]}"; do
    path="$(conflict_path "$line")" || die "stow reports a conflict the installer can't move aside:${line#  \*}"
    [[ -e $HOME/$path || -L $HOME/$path ]] || continue
    run mkdir -p "$backup/$(dirname "$path")"
    run mv "$HOME/$path" "$backup/$path"
    moved=1
  done
  if ((moved && dry)); then
    say "Would move replaced files to $backup"
  elif ((moved)); then
    say "Moved replaced files to $backup"
  fi
}

link_files() {
  say "Linking the configuration into $HOME"
  if ! command -v stow >/dev/null; then
    ((dry)) || die "stow is missing (run without --no-packages, or install it)"
    warn "stow isn't installed yet, so the files it would replace can't be listed"
  else
    back_up_conflicts
  fi
  run stow --dir "$repo" --target "$HOME" --no-folding --restow .
  prune_stale_links
}

prune_stale_links() {
  local top link
  while IFS= read -r top; do
    [[ -d $HOME/$top ]] || continue
    while IFS= read -r link; do
      if [[ $(readlink -m "$link") == "$repo/"* ]]; then
        run rm -f "$link"
        run rmdir --ignore-fail-on-non-empty --parents "$(dirname "$link")" 2>/dev/null || true
      fi
    done < <(find "$HOME/$top" -xtype l 2>/dev/null)
  done < <(stowed_paths -maxdepth 1)
}

place_link() {
  local source="$1" target="$2"
  if [[ -e $target && ! -L $target ]]; then
    warn "left $target alone: it isn't a link, so the $machine settings don't apply"
    return 0
  fi
  run mkdir -p "$(dirname "$target")"
  run ln -sfn "$source" "$target"
}

drop_link() {
  if [[ -L $1 && $(readlink "$1") == "$repo/machines/"* ]]; then
    run rm -f "$1"
  fi
}

identical() {
  [[ $(sha256sum <"$1") == "$(sha256sum <"$2")" ]]
}

drop_identical() {
  local copy="$1" original
  [[ -f $copy && ! -L $copy ]] || return 0
  for original in "${@:2}"; do
    if [[ -f $original ]] && identical "$copy" "$original"; then
      say "Removing $copy: an unchanged copy of the machine settings, which are now linked"
      run rm -f "$copy"
      return 0
    fi
  done
}

migrate_machine_copies() {
  local file
  drop_identical "$HOME/.config/quickshell/settings.local.json" "$repo"/machines/*/quickshell/settings.json
  for file in "$repo/machines/$machine/hypr"/*.lua; do
    [[ -f $file ]] && drop_identical "$HOME/.config/hypr/user/$(basename "$file")" "$file"
  done
  return 0
}

link_machine() {
  say "Linking the $machine settings"
  local source="$repo/machines/$machine"
  migrate_machine_copies
  place_link "$source/quickshell/settings.json" "$HOME/.config/quickshell/settings.machine.json"
  if [[ -d $source/hypr ]]; then
    place_link "$source/hypr" "$HOME/.config/hypr/machine"
  else
    drop_link "$HOME/.config/hypr/machine"
  fi
  record machine "$machine"
}

enable_user_units() {
  say "Starting the desktop programs with your session"
  local unit units enabled_now=()
  mapfile -t units < <(session_units; package_units)
  run systemctl --user daemon-reload || warn "could not reload systemd user units"
  for unit in "${units[@]}"; do
    user_enabled "$unit" && continue
    if run systemctl --user enable "$unit"; then
      enabled_now+=("$unit")
    else
      warn "could not enable $unit"
    fi
  done
  if ((${#enabled_now[@]})); then
    mapfile -t enabled_now < <(printf '%s\n' "${enabled_now[@]}" | cat - "$state_dir/user-units" 2>/dev/null | sort -u)
    record user-units "${enabled_now[@]}"
  fi
  while IFS= read -r unit; do
    run systemctl --user enable --now "$unit" || warn "could not start ${unit%.service}"
  done < <(started_units)
  run xdg-user-dirs-update || true
}

enable_network() {
  local other
  in_use NetworkManager.service && return 0
  if other=$(first_in_use systemd-networkd.service iwd.service dhcpcd.service connman.service); then
    warn "$other runs your network, so the Wi-Fi panel stays empty until NetworkManager takes over (see docs/install.md)"
    return 0
  fi
  run sudo systemctl enable --now NetworkManager.service || warn "could not start NetworkManager"
}

enable_power_profiles() {
  local other
  in_use power-profiles-daemon.service && return 0
  if other=$(first_in_use tlp.service tuned.service auto-cpufreq.service); then
    warn "$other manages power, so the power profiles in the bar stay off"
    return 0
  fi
  run sudo systemctl enable --now power-profiles-daemon.service || warn "could not start power-profiles-daemon"
}

enable_system_services() {
  say "Turning on the network, Bluetooth and power services"
  enable_network
  in_use bluetooth.service || run sudo systemctl enable --now bluetooth.service || warn "could not start Bluetooth"
  enable_power_profiles
}

display_manager() {
  local unit
  unit=$(readlink /etc/systemd/system/display-manager.service 2>/dev/null) || return 1
  basename "$unit"
}

console_autologin() {
  grep -qs -- '--autologin' /etc/systemd/system/getty@tty1.service.d/*.conf
}

boot_to_login() {
  local current
  current="$(systemctl get-default 2>/dev/null || true)"
  [[ $current == graphical.target ]] && return 0
  run sudo systemctl set-default graphical.target || { warn "could not make the system boot to the login screen"; return 0; }
  [[ -n $current ]] && record default-target "$current"
  return 0
}

set_up_login() {
  ((login)) || return 0
  local current
  if console_autologin; then
    say "Leaving the login as it is: tty1 logs you in automatically (getty@tty1 autologin)"
    return 0
  fi
  if current=$(display_manager) && ! greetd_runs_ours; then
    say "Keeping your login screen ($current)"
    return 0
  fi
  say "Setting up the login screen"
  local turned_on=0
  if ! enabled greetd.service; then
    run sudo systemctl enable greetd.service || { warn "could not enable greetd; start the desktop with: uwsm start hyprland"; return 0; }
    turned_on=1
  fi
  if ! run sudo bash "$repo/system/login/install.sh"; then
    ((turned_on)) && run sudo systemctl disable greetd.service
    warn "the login screen could not be set up; start the desktop with: uwsm start hyprland"
    return 0
  fi
  ((turned_on)) && record greetd enabled
  boot_to_login
  login_set_up=1
}

next_steps() {
  if ((dry)); then
    say "Dry run finished: nothing was changed."
  elif ((login_set_up)); then
    say "Done. Reboot to start the new desktop."
  elif display_manager >/dev/null; then
    say "Done. Log out and pick Hyprland (uwsm-managed) at your login screen."
    echo "    Optional: sudo bash $repo/system/login/install.sh   (this desktop's login screen)"
  else
    say "Done. Log in on the console and run: uwsm start hyprland"
  fi
  ((dry)) || echo "    Optional: sudo bash $repo/system/boot/install.sh    (boot and disk unlock screen)"
}

build_double_rim() {
  ((double_rim)) || return 0
  say "Building the double-rim window border plugin"
  run bash "$repo/plugins/double-rim/build.sh" || warn "the double-rim build failed; windows keep the plain border"
}

apply_theme() {
  say "Switching to $theme"
  run "$HOME/scripts/theme-set.sh" "$theme"
}

preflight
resolve_options
install_packages
check_hyprland
link_files
link_machine
enable_user_units
enable_system_services
build_double_rim
apply_theme
set_up_login
next_steps

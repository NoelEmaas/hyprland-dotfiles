#!/bin/bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
source "$repo/lib/installer.sh"

state="$(state_home)"
cache="$(cache_home)"
state_dir="$(installer_state)"
backups="$state_dir/backups"
theme_dir="$(theme_state)"
qt6ct="$(qt6ct_config)"

usage() { echo "usage: ./uninstall.sh [--restore] [--purge]"; }

((EUID != 0)) || die "run this as yourself, not with sudo"

restore=0
purge=0
while (($#)); do
  case $1 in
    --restore) restore=1 ;;
    --purge) purge=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

disable_units() {
  say "Turning off the desktop programs the installer turned on"
  local units recorded unit
  mapfile -t units < <(session_units)
  mapfile -t recorded < <(cat "$state_dir/user-units" 2>/dev/null || true)
  for unit in "${units[@]}" "${recorded[@]}"; do
    user_enabled "$unit" || continue
    systemctl --user disable "$unit" || warn "could not disable $unit"
  done
  while IFS= read -r unit; do
    systemctl --user stop "$unit" 2>/dev/null || true
  done < <(on_demand_units)
  while IFS= read -r unit; do
    systemctl --user disable --now "$unit" 2>/dev/null || true
  done < <(started_units)
  rm -f "$state_dir/user-units"
}

undo_login() {
  local target
  if greetd_runs_ours; then
    say "Removing the login screen"
    sudo bash "$repo/system/login/install.sh" --remove || warn "could not restore the previous greetd configuration"
  fi
  if [[ -f $state_dir/greetd ]]; then
    say "Turning off greetd, which the installer turned on"
    if sudo systemctl disable greetd.service; then
      echo "    Turn your previous display manager back on, or log in on the console and run: uwsm start hyprland"
      rm -f "$state_dir/greetd"
    else
      warn "could not disable greetd"
    fi
  fi
  if [[ -f $state_dir/default-target ]]; then
    target="$(cat "$state_dir/default-target")"
    if [[ $target =~ ^[a-z0-9.-]+\.target$ ]] && sudo systemctl set-default "$target"; then
      rm -f "$state_dir/default-target"
    else
      warn "could not set the default boot target back to $target"
    fi
  fi
}

links_into_repo() {
  find "$HOME" -xdev \( -path "$repo" -o -path "$HOME/.cache" -o -path "$HOME/.local/share/Trash" \) -prune -o -type l -print 2>/dev/null |
    while IFS= read -r link; do
      [[ $(readlink -f "$link") == "$repo/"* ]] && printf '%s\n' "$link"
    done
}

remove_links() {
  say "Removing the links into $repo"
  if command -v stow >/dev/null; then
    stow --dir "$repo" --target "$HOME" --delete . || warn "stow could not remove every link"
  fi
  while IFS= read -r link; do
    rm -f "$link"
  done < <(links_into_repo)
}

remove_empty_dirs() {
  local dir
  while IFS= read -r dir; do
    if [[ -d $HOME/$dir && ! -L $HOME/$dir ]]; then
      rmdir "$HOME/$dir" 2>/dev/null || true
    fi
  done < <(stowed_paths -type d | sort -r)
}

remove_theme_state() {
  say "Removing the rendered theme files in $theme_dir"
  if [[ -L $qt6ct && $(readlink "$qt6ct") == "$theme_dir/"* ]]; then
    rm -f "$qt6ct"
    rmdir "$(dirname "$qt6ct")" 2>/dev/null || true
  fi
  rm -rf "$theme_dir"
}

restore_backups() {
  local folders folder path target
  local -A restored=()
  mapfile -t folders < <(find "$backups" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)
  ((${#folders[@]})) || die "no backups in $backups"
  for folder in "${folders[@]}"; do
    say "Restoring from $folder"
    while IFS= read -r path; do
      [[ -n ${restored[$path]:-} ]] && continue
      restored[$path]=1
      target="$HOME/$path"
      if [[ -L $target ]]; then
        warn "left $target alone: it is a link"
        continue
      fi
      mkdir -p "$(dirname "$target")"
      cp -a "$folder/$path" "$target"
    done < <(cd "$folder" && find . \( -type f -o -type l \) | sed 's|^\./||')
  done
}

purge_data() {
  local candidates=(
    "$state/linear-panel" "$cache/linear-panel"
    "$state/spotify-panel" "$cache/spotify-panel"
    "$cache/github-panel" "$state/github-panel"
    "$state/clipboard"
    "$state_dir"
  )
  local found=() dir
  for dir in "${candidates[@]}"; do
    [[ -e $dir ]] && found+=("$dir")
  done
  ((${#found[@]})) || return 0
  say "Removing panel data, saved keys, and the installer's records and backups:"
  printf '    %s\n' "${found[@]}"
  rm -rf "${found[@]}"
}

disable_units
undo_login
remove_links
remove_empty_dirs
remove_theme_state
((restore)) && restore_backups
((purge)) && purge_data

if ((purge)); then
  say "Done."
else
  say "Done. Your own settings (~/.config/hypr/user, ~/.config/quickshell/settings.local.json) and panel data were left in place; ./uninstall.sh --purge removes the panel data."
fi

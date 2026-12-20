#!/bin/bash
set -euo pipefail

source_repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
clone="$HOME/hyprland-dotfiles"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
tolerated='^warning: could not (reload systemd user units|enable [a-z-]+\.service|start (localsend-panel|NetworkManager|Bluetooth|power-profiles-daemon))$'
failures=0

fail() { echo "FAIL  $*"; failures=$((failures + 1)); }
pass() { echo "ok    $*"; }

[[ -f /.dockerenv || -f /run/.containerenv ]] || { echo "refusing to run outside a throwaway container" >&2; exit 2; }
((EUID != 0)) || { echo "run as a regular user with passwordless sudo" >&2; exit 2; }
sudo -n true || { echo "passwordless sudo is needed" >&2; exit 2; }
[[ ! -e $clone ]] || { echo "$clone already exists" >&2; exit 2; }

snapshot() (
  cd "$HOME"
  while IFS= read -r -d '' path; do
    if [[ -L $path ]]; then
      printf 'link %s -> %s\n' "$path" "$(readlink "$path")"
    elif [[ -d $path ]]; then
      printf 'dir  %s %s\n' "$(stat -c %a "$path")" "$path"
    else
      printf 'file %s %s %s\n' "$(stat -c %a "$path")" "$path" "$(sha256sum <"$path" | cut -d' ' -f1)"
    fi
  done < <(find . -mindepth 1 -path "./${clone##*/}" -prune -o -print0 | sort -z)
)

expect_backups() {
  local count
  count="$(find "$HOME/.local/state/dotfiles/backups" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)"
  if ((count == 1)); then pass "$1 leaves one backup folder"; else fail "$1 leaves $count backup folders"; fi
}

compare() {
  local label="$1" before="$2" after="$3"
  if [[ $(<"$before") == "$(<"$after")" ]]; then
    pass "$label"
  else
    fail "$label (- before, + after):"
    comm -3 <(sort "$before") <(sort "$after") | sed 's/^\t/      + /; t; s/^/      - /'
  fi
}

kept() {
  grep -Ev ' \./\.local(/state(/dotfiles(/.*)?)?)?( |$)' || true
}

run_step() {
  local name="$1" log="$work/$1.log"
  shift
  if "$@" >"$log" 2>&1; then pass "$name exits 0"; else fail "$name exits $?"; fi
  sed 's/^/      /' "$log"
  local unexpected
  unexpected="$(sed 's/\x1b\[[0-9;]*m//g' "$log" | grep '^warning:' | grep -Ev "$tolerated" || true)"
  if [[ -n $unexpected ]]; then fail "$name warns about more than missing systemd: $unexpected"; else pass "$name warns only about systemd"; fi
}

points_into() {
  local link="$1" expected="$2"
  if [[ -L $link && $(readlink -f "$link") == "$expected" ]]; then pass "${link#"$HOME"/} -> ${expected#"$HOME"/}"; else fail "${link#"$HOME"/} does not point to ${expected#"$HOME"/}"; fi
}

same_content() {
  local file="$1" expected="$2"
  if [[ -f $file ]] && [[ $(cat "$file") == "$expected" ]]; then pass "${file#"$HOME"/} holds the original"; else fail "${file#"$HOME"/} lost the original content"; fi
}

mkdir -p "$HOME/.config/foot" "$HOME/.config/hypr" "$HOME/.config/quickshell"
echo "user foot config" >"$HOME/.config/foot/foot.ini"
echo "user hyprland config" >"$HOME/.config/hypr/hyprland.lua"
echo "user hypr extra" >"$HOME/.config/hypr/extra.conf"
echo '{"bar":{"position":"bottom"}}' >"$HOME/.config/quickshell/settings.local.json"
chmod 600 "$HOME/.config/hypr/extra.conf"
cp -a "$source_repo/." "$clone"
snapshot >"$work/before"

run_step "first install" "$clone/install.sh" --no-packages --no-login
snapshot >"$work/installed"
expect_backups "first install"

points_into "$HOME/.config/hypr/hyprland.lua" "$clone/.config/hypr/hyprland.lua"
points_into "$HOME/.config/foot/foot.ini" "$clone/.config/foot/foot.ini"
points_into "$HOME/scripts/theme-set.sh" "$clone/scripts/theme-set.sh"
machine="$(cat "$HOME/.local/state/dotfiles/machine" 2>/dev/null || true)"
points_into "$HOME/.config/quickshell/settings.machine.json" "$clone/machines/${machine:-unknown}/quickshell/settings.json"
points_into "$HOME/.local/state/theme/current" "$HOME/.config/themes/dark"
points_into "$HOME/.config/themes/dark/theme.json" "$clone/.config/themes/dark/theme.json"
points_into "$HOME/.config/qt6ct/qt6ct.conf" "$HOME/.local/state/theme/qt6ct.conf"
for rendered in hyprland.lua foot.ini hyprlock.conf qt6ct.conf; do
  file="$HOME/.local/state/theme/$rendered"
  if [[ -s $file ]] && ! grep -qF '{{' "$file"; then pass "theme renders $rendered"; else fail "theme did not render $rendered"; fi
done
if [[ -f $HOME/.config/quickshell/settings.local.json && ! -L $HOME/.config/quickshell/settings.local.json ]]; then pass "settings.local.json left alone"; else fail "settings.local.json was touched"; fi
same_content "$HOME/.config/hypr/extra.conf" "user hypr extra"

run_step "second install" "$clone/install.sh" --no-packages --no-login
expect_backups "second install"
snapshot >"$work/reinstalled"
compare "second install changes nothing in \$HOME" "$work/installed" "$work/reinstalled"

run_step "uninstall --restore" "$clone/uninstall.sh" --restore
same_content "$HOME/.config/foot/foot.ini" "user foot config"
same_content "$HOME/.config/hypr/hyprland.lua" "user hyprland config"
kept <"$work/before" >"$work/before.kept"
snapshot | kept >"$work/after.all"
compare "\$HOME matches the snapshot from before the install" "$work/before.kept" "$work/after.all"

((failures == 0)) || { echo "$failures check(s) failed"; exit 1; }
echo "all install checks passed"

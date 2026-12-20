#!/bin/bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_dir="${SRC_DIR:-$HOME/.local/src/hyprland-plugins}"
install_dir="${DEST_DIR:-$HOME/.local/lib/hyprland-plugins}"

source "$here/../../lib/messages.sh"

((EUID != 0)) || die "run this as yourself, not with sudo"
missing=()
for need in git:git make:make g++:gcc pkg-config:pkgconf hyprctl:hyprland jq:jq; do
  command -v "${need%%:*}" >/dev/null || missing+=("${need#*:}")
done
((${#missing[@]} == 0)) || die "the build needs: ${missing[*]} (install with: sudo pacman -S --needed ${missing[*]})"
[[ -d /usr/include/hyprland ]] || die "Hyprland's headers are missing (/usr/include/hyprland)"

version="$(hyprctl version -j 2>/dev/null)" || die "could not ask Hyprland for its version (is it running?)"
commit="$(jq -r .commit <<<"$version" 2>/dev/null || true)"
tag="$(jq -r .tag <<<"$version" 2>/dev/null || true)"
[[ -n $commit && $commit != null ]] || die "could not ask Hyprland for its version (is it running?)"

if [[ -d $source_dir/.git ]]; then
  say "Updating hyprland-plugins"
  git -C "$source_dir" fetch --quiet origin
else
  say "Fetching hyprland-plugins into $source_dir"
  git clone --quiet https://github.com/hyprwm/hyprland-plugins.git "$source_dir"
fi

pin="$(git -C "$source_dir" show origin/main:hyprpm.toml | grep -F "\"$commit\"" | grep -o '"[0-9a-f]\{40\}"' | sed -n 2p | tr -d '"' || true)"
[[ -n $pin ]] || die "hyprland-plugins has no commit pinned for Hyprland $tag yet; try again in a few days"

say "Building borders-plus-plus $pin for Hyprland $tag"
git -C "$source_dir" checkout --quiet -- .
git -C "$source_dir" checkout --quiet --detach "$pin"
git -C "$source_dir" apply "$here/fade.patch"
make -C "$source_dir/borders-plus-plus" >/dev/null

mkdir -p "$install_dir"
cp "$source_dir/borders-plus-plus/borders-plus-plus.so" "$install_dir/.borders-plus-plus.so.tmp"
sync
mv "$install_dir/.borders-plus-plus.so.tmp" "$install_dir/borders-plus-plus.so"
sync

say "Installed $install_dir/borders-plus-plus.so; load it with: hyprctl reload"

#!/bin/bash
set -euo pipefail

here="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
source "$here/lib/paths.sh"
source "$here/lib/ipc.sh"

themes="$(config_home)/themes"
state="$(theme_state)"
qt6ct="$(qt6ct_config)"
render_only=false
if [[ ${1:-} == --render-only ]]; then
  render_only=true
  shift
fi
name="${1:-}"

if [[ -z $name || ! -f $themes/$name/theme.json ]]; then
  echo "usage: theme-set.sh [--render-only] <$(find -L "$themes" -mindepth 2 -maxdepth 2 -name theme.json -printf '%h\n' | xargs -n1 basename | sort | paste -sd '|')>" >&2
  exit 2
fi

theme="$themes/$name/theme.json"
mkdir -p "$state"
staging="$(mktemp -d "$state/.render.XXXXXX")"
trap 'rm -rf "$staging"' EXIT

escape() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//|/\\|}"
  value="${value//&/\\&}"
  printf '%s' "$value"
}

substitutions() {
  printf 's|{{state}}|%s|g\n' "$(escape "$state")"
  jq -r 'paths(scalars) as $path | [($path | map(tostring) | join(".")), (getpath($path) | tostring)] | @tsv' "$theme" |
    while IFS=$'\t' read -r key value; do
      value="$(escape "$value")"
      printf 's|{{%s}}|%s|g\n' "$key" "$value"
      printf 's|{{%s:bare}}|%s|g\n' "$key" "${value#\#}"
    done
}

render() {
  local script template
  script="$(substitutions)"
  mkdir -p "$staging/icons"
  for template in "$themes"/templates/*.tpl; do
    [[ -e $template ]] || continue
    sed "$script" "$template" >"$staging/$(basename "$template" .tpl)"
  done
  for template in "$themes"/templates/icons/*.svg.tpl; do
    [[ -e $template ]] || continue
    sed "$script" "$template" >"$staging/icons/$(basename "$template" .tpl)"
  done
}

validate() {
  local unrendered file
  mapfile -t unrendered < <(grep -rlF '{{' "$staging" || true)
  ((${#unrendered[@]})) || return 0
  echo "theme-set.sh: $name leaves placeholders unfilled in:" >&2
  for file in "${unrendered[@]}"; do
    echo "  ${file#"$staging"/}" >&2
  done
  exit 1
}

link() {
  ln -sfn "$1" "$2.new"
  mv -Tf "$2.new" "$2"
}

swap() {
  local file
  for file in "$staging"/*; do
    if [[ -f $file ]]; then
      mv -f "$file" "$state/"
    fi
  done
  rm -rf "$state/icons.old"
  if [[ -d $state/icons ]]; then
    mv "$state/icons" "$state/icons.old"
  fi
  mv "$staging/icons" "$state/icons"
  rm -rf "$state/icons.old"
}

pick_background() {
  local current first
  current="$(readlink -f "$state/background" 2>/dev/null || true)"
  if [[ -n $current && $current == "$(readlink -f "$themes/$name/backgrounds")/"* ]]; then
    return 0
  fi
  first="$(find -L "$themes/$name/backgrounds" -maxdepth 1 -type f 2>/dev/null | sort | head -1)"
  if [[ -n $first ]]; then
    link "$first" "$state/background"
  fi
}

link_qt6ct() {
  if [[ -e $qt6ct && ! -L $qt6ct ]]; then
    return 0
  fi
  mkdir -p "$(dirname "$qt6ct")"
  link "$state/qt6ct.conf" "$qt6ct"
}

apply_gtk() {
  local mode="$1" gtk=Adwaita
  command -v gsettings >/dev/null || return 0
  [[ $mode == dark ]] && gtk=Adwaita-dark
  gsettings set org.gnome.desktop.interface color-scheme "prefer-$mode" 2>/dev/null || true
  gsettings set org.gnome.desktop.interface gtk-theme "$gtk" 2>/dev/null || true
  gsettings set org.gnome.desktop.interface icon-theme Adwaita 2>/dev/null || true
  gsettings set org.gnome.desktop.interface cursor-theme "${XCURSOR_THEME:-Adwaita}" 2>/dev/null || true
  gsettings set org.gnome.desktop.interface cursor-size "${XCURSOR_SIZE:-24}" 2>/dev/null || true
}

apply_desktop() {
  apply_gtk "$(jq -r '.mode // "dark"' "$theme")"
  link_qt6ct
  if pgrep -x Hyprland >/dev/null; then
    hyprctl reload >/dev/null || true
  fi
  if pgrep -x qs >/dev/null || pgrep -x quickshell >/dev/null; then
    shell_call theme reload
    shell_call wallpaper reload
  fi
}

render
validate
swap
pick_background
link "$themes/$name" "$state/current"
$render_only || apply_desktop

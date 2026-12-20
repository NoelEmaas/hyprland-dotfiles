# shellcheck shell=bash
: "${login_data:?the login data directory is not set}"

colors_filter='{mode, font, text, muted, hover, accent, red, green, yellow, ink} | with_entries(select(.value | type == "string"))'

write_from_user() {
  local user=$1 target=$2
  shift 2
  if as_user "$user" "$@" >"$target.new" && [[ -s $target.new ]]; then
    chmod 0644 "$target.new"
    mv -f "$target.new" "$target"
    return 0
  fi
  rm -f "$target.new"
  return 1
}

copy_wallpaper() {
  local user=$1 state=$2 target=$3
  if ! as_user "$user" test -f "$state/background"; then
    echo "No wallpaper at $state/background; kept the previous one." >&2
  elif write_from_user "$user" "$target" magick "$state/background[0]" -auto-orient -resize '2560x2560>' -quality 90 jpg:-; then
    echo "Copied the wallpaper."
  else
    echo "Couldn't read the wallpaper at $state/background; kept the previous one." >&2
  fi
}

copy_face() {
  local user=$1 face=$2 target=$3
  if ! as_user "$user" test -f "$face"; then
    rm -f "$target"
    echo "No avatar at $face; the login screen shows your initial."
  elif write_from_user "$user" "$target" magick "${face}[0]" -auto-orient -resize '256x256>' png:-; then
    echo "Copied the avatar."
  else
    echo "Couldn't read the avatar at $face; kept the previous one." >&2
  fi
}

copy_colors() {
  local user=$1 state=$2 target=$3
  if ! as_user "$user" test -f "$state/current/theme.json"; then
    echo "No theme at $state/current/theme.json; kept the previous colours." >&2
  elif write_from_user "$user" "$target" jq -c "$colors_filter" "$state/current/theme.json"; then
    echo "Copied the theme colours."
  else
    echo "Couldn't read $state/current/theme.json; kept the previous colours." >&2
  fi
}

login_assets() {
  local user=$1 home=$2 state
  state=$(theme_state "$home")
  install -d -m 0755 "$login_data" "$login_data/assets"
  copy_wallpaper "$user" "$state" "$login_data/assets/wallpaper.jpg"
  copy_face "$user" "$home/.face" "$login_data/assets/face.png"
  copy_colors "$user" "$state" "$login_data/colors.json"
}

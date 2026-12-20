# shellcheck shell=bash
invoking_user() {
  if ((EUID != 0)); then
    echo "Run it with sudo from your own account." >&2
    return 1
  fi
  local user=${SUDO_USER:-}
  if [[ -z $user || $user == root ]]; then
    echo "Run it with sudo from your own account, not as root." >&2
    return 1
  fi
  if [[ ! $user =~ ^[a-z_][a-z0-9_-]*$ ]] || ! getent passwd "$user" >/dev/null; then
    echo "Unexpected user name: $user" >&2
    return 1
  fi
  echo "$user"
}

home_of() {
  getent passwd "$1" | cut -d: -f6
}

as_user() {
  runuser -u "$1" -- "${@:2}"
}

require_commands() {
  local missing=() command
  for command in "$@"; do
    command -v "$command" >/dev/null || missing+=("$command")
  done
  if ((${#missing[@]})); then
    echo "Missing commands: ${missing[*]}" >&2
    return 1
  fi
}

theme_state() {
  echo "$1/.local/state/theme"
}

theme_value() {
  local user=$1 home=$2 key=$3 fallback=$4 value
  value=$(as_user "$user" jq -r --arg key "$key" ".[\$key] // empty" "$(theme_state "$home")/current/theme.json" 2>/dev/null || true)
  echo "${value:-$fallback}"
}

replace_file() {
  local source=$1 target=$2 mode=$3
  if [[ -e $target ]]; then
    cp -p "$target" "$target.bak"
  fi
  install -m "$mode" "$source" "$target.new"
  mv -f "$target.new" "$target"
}

# shellcheck shell=bash
: "${login_data:?the login data directory is not set}"
: "${greetd_config:?the greetd configuration path is not set}"

greetd_saved=/var/lib/desktop/login/greetd.toml

greetd_has_autologin() {
  grep -q '^[[:space:]]*\[initial_session\]' "$greetd_config" 2>/dev/null
}

greetd_save() {
  if [[ ! -f $greetd_config ]] || greetd_runs_ours; then
    return 0
  fi
  install -d -m 0755 "${greetd_saved%/*}"
  cp -p "$greetd_config" "$greetd_saved"
  echo "Saved the current greetd configuration as $greetd_saved"
}

greetd_kept_sections() {
  [[ -f $greetd_config ]] || return 0
  awk '/^[[:space:]]*\[/ { keep = ($1 == "[terminal]" || $1 == "[general]") } keep' "$greetd_config"
}

greetd_render() {
  local user=$1 autologin=$2 kept
  kept=$(greetd_kept_sections)
  if [[ $kept != *"[terminal]"* ]]; then
    kept=$'[terminal]\nvt = 1'${kept:+$'\n\n'$kept}
  fi
  printf '%s\n\n' "$kept"
  printf '[default_session]\ncommand = "%s/greeter %s"\nuser = "greeter"\n' "$login_data" "$user"
  if [[ $autologin == on ]]; then
    printf '\n[initial_session]\ncommand = "%s/session"\nuser = "%s"\n' "$login_data" "$user"
  fi
}

greetd_write() {
  local user=$1 autologin=$2 rendered
  rendered=$(mktemp)
  greetd_render "$user" "$autologin" >"$rendered"
  install -d -m 0755 "${greetd_config%/*}"
  replace_file "$rendered" "$greetd_config" 0644
  rm -f "$rendered"
}

greetd_restore() {
  if ! greetd_runs_ours; then
    echo "greetd doesn't run this login screen; left $greetd_config unchanged."
    return 0
  fi
  if [[ ! -f $greetd_saved ]]; then
    echo "No saved greetd configuration in $greetd_saved; left $greetd_config unchanged." >&2
    return 1
  fi
  replace_file "$greetd_saved" "$greetd_config" 0644
  rm -f "$greetd_saved"
  echo "Restored the greetd configuration from before the install (the replaced one is $greetd_config.bak)."
}

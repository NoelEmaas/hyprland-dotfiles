# shellcheck shell=bash
login_data=/usr/local/share/desktop/login
greetd_config=/etc/greetd/config.toml

greetd_runs_ours() {
  grep -qF "command = \"$login_data/greeter " "$greetd_config" 2>/dev/null
}

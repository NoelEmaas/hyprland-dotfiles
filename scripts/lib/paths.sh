# shellcheck shell=bash
config_home() { echo "${XDG_CONFIG_HOME:-$HOME/.config}"; }
state_home() { echo "${XDG_STATE_HOME:-$HOME/.local/state}"; }
cache_home() { echo "${XDG_CACHE_HOME:-$HOME/.cache}"; }
theme_state() { echo "$(state_home)/theme"; }
qt6ct_config() { echo "$(config_home)/qt6ct/qt6ct.conf"; }

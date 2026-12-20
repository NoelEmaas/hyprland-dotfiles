#!/bin/bash
set -euo pipefail

runtime="${XDG_RUNTIME_DIR:-/tmp}/monitor-ddc"
monitors_file="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/user/monitors.lua"
scratch=""
specs=()
names=()

usage() {
  echo "usage: monitor.sh state | brightness <name> <percent> | apply <name> <mode> <position> <scale> <transform> <mirror|none> [...]" >&2
  exit 2
}

internal() {
  [[ $1 =~ ^(eDP|LVDS|DSI)- ]]
}

backlight_level() {
  local line percent
  line=$(brightnessctl --class=backlight -m 2>/dev/null | head -n 1)
  IFS=, read -r _ _ _ percent _ <<<"$line"
  percent=${percent%\%}
  [[ $percent =~ ^[0-9]+$ ]] || return 1
  echo "$percent"
}

ddc_bus() {
  local cache="$runtime/$1.bus" bus=""
  if [[ -r $cache ]]; then
    read -r bus <"$cache" || true
    if [[ $bus == none ]] && (( $(date +%s) - $(stat -c %Y "$cache") >= 60 )); then
      bus=""
    fi
  fi
  if [[ -z $bus ]]; then
    bus=$(ddcutil --skip-ddc-checks detect --brief 2>/dev/null | awk -v want="$1" '
      /I2C bus:/ { bus = $NF; sub(/^.*\/i2c-/, "", bus) }
      /DRM connector:/ {
        connector = $NF
        sub(/^card[0-9]+-/, "", connector)
        if (connector == want && bus != "") { print bus; exit }
        bus = ""
      }')
    mkdir -p "$runtime"
    echo "${bus:-none}" >"$cache"
  fi
  [[ $bus =~ ^[0-9]+$ ]] || return 1
  echo "$bus"
}

ddc_values() {
  ddcutil --bus "$1" --skip-ddc-checks getvcp 10 --brief 2>/dev/null | awk '
    $1 == "VCP" && toupper($2) == "10" && $3 == "C" && $5 > 0 { print $4, $5; found = 1; exit }
    END { exit !found }'
}

ddc_level() {
  local bus current maximum
  bus=$(ddc_bus "$1") || return 1
  read -r current maximum < <(ddc_values "$bus") || return 1
  echo $(( (current * 100 + maximum / 2) / maximum ))
}

level_of() {
  if internal "$1"; then
    backlight_level
  else
    ddc_level "$1"
  fi
}

state() {
  local monitors levels name file
  monitors=$(hyprctl monitors all -j | jq '
    (map({key: (.id | tostring), value: .name}) | from_entries) as $names
    | map(.mirrorOf = (if (.mirrorOf // "none") == "none" then "none" else ($names[.mirrorOf | tostring] // .mirrorOf) end))')
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  while read -r name; do
    if [[ $name =~ ^[A-Za-z0-9._-]+$ ]]; then
      { level_of "$name" || true; } >"$scratch/$name" &
    fi
  done < <(jq -r '.[] | select(.disabled != true) | .name' <<<"$monitors")
  wait
  levels=$(for file in "$scratch"/*; do
    if [[ -f $file ]]; then
      printf '%s\t%s\n' "${file##*/}" "$(<"$file")"
    fi
  done | jq -R -n '[inputs | split("\t") | select(.[1] | test("^[0-9]+$")) | {(.[0]): (.[1] | tonumber)}] | add // {}')
  jq -c --argjson levels "$levels" '[.[] | {
    name, make, model, enabled: (.disabled != true), focused: (.focused == true),
    width, height, physicalWidth, physicalHeight, refreshRate, scale, x, y,
    transform: (.transform // 0), mirrorOf, availableModes: (.availableModes // []),
    brightness: ($levels[.name] // null)
  }]' <<<"$monitors"
}

set_brightness() {
  local name="$1" percent="$2" bus current maximum
  if ! [[ $percent =~ ^[0-9]+$ ]] || ((percent < 1 || percent > 100)); then
    usage
  fi
  if internal "$name"; then
    brightnessctl --class=backlight -q set "$percent%"
  else
    bus=$(ddc_bus "$name")
    read -r current maximum < <(ddc_values "$bus")
    ddcutil --bus "$bus" --skip-ddc-checks --noverify setvcp 10 $(( (percent * maximum + 50) / 100 )) >/dev/null
  fi
}

add_spec() {
  local name="$1" mode="$2" position="$3" scale="$4" transform="$5" mirror="$6" spec
  [[ $name =~ ^[A-Za-z0-9._-]+$ ]] || usage
  [[ $mode == preferred || $mode =~ ^[0-9]+x[0-9]+(@[0-9]+([.][0-9]+)?)?$ ]] || usage
  [[ $position == auto || $position =~ ^-?[0-9]+x-?[0-9]+$ ]] || usage
  [[ $scale =~ ^[0-9]+([.][0-9]+)?$ ]] || usage
  [[ $transform =~ ^[0-7]$ ]] || usage
  [[ $mirror == none || $mirror =~ ^[A-Za-z0-9._-]+$ ]] || usage
  spec="hl.monitor({ output = \"$name\", mode = \"$mode\", position = \"$position\", scale = $scale, transform = $transform"
  if [[ $mirror != none ]]; then
    spec+=", mirror = \"$mirror\""
  fi
  specs+=("$spec })")
  names+=("$name")
}

persist() {
  local kept
  mkdir -p "${monitors_file%/*}"
  touch "$monitors_file"
  kept=$(mktemp "$monitors_file.XXXXXX")
  grep -v -F -f <(printf 'output = "%s"\n' "${names[@]}") "$monitors_file" >"$kept" || true
  printf '%s\n' "${specs[@]}" >>"$kept"
  mv "$kept" "$monitors_file"
}

apply() {
  (( $# > 0 && $# % 6 == 0 )) || usage
  while (( $# > 0 )); do
    add_spec "$@"
    shift 6
  done
  hyprctl eval "${specs[*]}" >/dev/null
  persist
}

case "${1:-}" in
  state) state ;;
  brightness) set_brightness "${2:-}" "${3:-}" ;;
  apply) shift; apply "$@" ;;
  *) usage ;;
esac

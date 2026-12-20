#!/bin/bash
set -euo pipefail

cache="${XDG_CACHE_HOME:-$HOME/.cache}/weather.json"
fresh_seconds=600
place_seconds=86400
number='^-?[0-9]{1,3}(\.[0-9]+)?$'
now=$(date +%s)

usage() {
  echo "usage: weather.sh [--force] <metric|imperial|auto> [latitude longitude]" >&2
  exit 2
}

fail() {
  echo "weather.sh: $*" >&2
  exit 1
}

cached() {
  [[ -s $cache ]] && jq -e "$1" "$cache" >/dev/null 2>&1
}

in_range() {
  [[ $1 =~ $number && $2 =~ $number ]] && jq -en --argjson lat "$1" --argjson lon "$2" '($lat | fabs) <= 90 and ($lon | fabs) <= 180' >/dev/null
}

locate_by_ip() {
  local geo
  if cached ".location.source == \"ip\" and ($now - .fetched) < $place_seconds"; then
    read -r latitude longitude country < <(jq -r '[.latitude, .longitude, .location.country] | @tsv' "$cache")
    place=$(jq -r '.location.place' "$cache")
    return 0
  fi
  geo=$(curl -fsS --proto '=https' --max-time 4 --max-filesize 20000 https://ipinfo.io/json) || exit 1
  read -r latitude longitude < <(jq -r '.loc // "" | split(",") | @tsv' <<<"$geo") || true
  place=$(jq -r '.city // "" | tostring | .[0:40]' <<<"$geo") || true
  country=$(jq -r '.country // "" | tostring | .[0:2]' <<<"$geo") || true
}

forecast_query() {
  local query="latitude=$latitude&longitude=$longitude&timezone=auto"
  query+="&current=temperature_2m,weather_code,is_day,apparent_temperature,relative_humidity_2m,wind_speed_10m,wind_direction_10m"
  query+="&hourly=temperature_2m,weather_code,is_day,precipitation_probability,uv_index&forecast_hours=8"
  query+="&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset&forecast_days=6"
  if [[ $units == imperial ]]; then query+="&temperature_unit=fahrenheit&wind_speed_unit=mph"; fi
  printf '%s' "$query"
}

fetch_report() {
  local forecast
  forecast=$(curl -fsS --proto '=https' --max-time 8 --max-filesize 200000 "https://api.open-meteo.com/v1/forecast?$(forecast_query)") || return 0
  jq -c \
    --argjson fetched "$now" --argjson latitude "$latitude" --argjson longitude "$longitude" \
    --arg units "$units" --arg source "$source" --arg place "$place" --arg country "$country" \
    'select(.current.temperature_2m | type == "number")
      | { fetched: $fetched, latitude: $latitude, longitude: $longitude, units: $units,
          location: { source: $source, place: $place, country: $country },
          current, hourly, daily }' <<<"$forecast" 2>/dev/null || true
}

save() {
  mkdir -p "$(dirname "$cache")" && printf '%s\n' "$1" >"$cache.tmp" && mv "$cache.tmp" "$cache"
}

force=0
if [[ ${1:-} == --force ]]; then
  force=1
  shift
fi
units=${1:-auto}
latitude=${2:-}
longitude=${3:-}
source=settings
place=""
country=""

[[ $units =~ ^(metric|imperial|auto)$ ]] || usage

if [[ -z $latitude || -z $longitude ]]; then
  source=ip
  locate_by_ip
fi

in_range "$latitude" "$longitude" || fail "invalid coordinates"
latitude=$(printf '%.4f' "$latitude")
longitude=$(printf '%.4f' "$longitude")

if [[ $units == auto ]]; then
  if [[ $country == US ]]; then units=imperial; else units=metric; fi
fi

same_place=".latitude == $latitude and .longitude == $longitude and .units == \"$units\""
if ((!force)) && cached "$same_place and ($now - .fetched) < $fresh_seconds"; then
  cat "$cache"
  exit 0
fi

report=$(fetch_report)
if [[ -n $report ]]; then
  save "$report" || true
  printf '%s\n' "$report"
  exit 0
fi

if cached "$same_place"; then cat "$cache"; fi
exit 1

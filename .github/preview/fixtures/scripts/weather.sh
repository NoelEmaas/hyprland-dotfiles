#!/bin/bash
set -euo pipefail

hour="$(date +%Y-%m-%dT%H)"
day() { date -d "+$1 day" +%Y-%m-%d; }
hours() { for offset in 0 1 2 3 4 5 6 7; do date -d "+$offset hour" +%Y-%m-%dT%H:00; done; }

jq -n --arg hour "$hour" --argjson now "$(date +%s)" \
  --argjson times "$(hours | jq -R . | jq -s .)" \
  --argjson days "$(for offset in 0 1 2 3 4 5; do day "$offset"; done | jq -R . | jq -s .)" \
  --arg sunrise "$(day 0)T07:12" --arg sunset "$(day 0)T17:48" '
  { fetched: $now, units: "metric", location: { place: "Lisbon", country: "Portugal" },
    current: { temperature_2m: 18.4, weather_code: 2, is_day: 1, apparent_temperature: 17.6,
      relative_humidity_2m: 64, wind_speed_10m: 14, wind_direction_10m: 300 },
    hourly: { time: $times, temperature_2m: [18, 19, 19, 18, 17, 16, 15, 14],
      weather_code: [2, 1, 1, 2, 3, 61, 61, 3], is_day: [1, 1, 1, 1, 1, 0, 0, 0],
      precipitation_probability: [5, 0, 0, 10, 30, 70, 60, 20], uv_index: [4, 4, 3, 2, 1, 0, 0, 0] },
    daily: { time: $days, weather_code: [2, 61, 3, 1, 0, 80],
      temperature_2m_max: [19, 17, 18, 21, 23, 20], temperature_2m_min: [12, 11, 12, 13, 14, 13],
      precipitation_probability_max: [10, 80, 30, 5, 0, 60], sunrise: [$sunrise], sunset: [$sunset] } }'

#!/bin/bash
set -euo pipefail

probe=1.1.1.1

nm() {
  LC_ALL=C nmcli "$@"
}

route_field() {
  ip route get "$probe" 2>/dev/null | awk -v want="$1" '{ for (i = 1; i < NF; i++) if ($i == want) { print $(i + 1); exit } }' || true
}

ping_ms() {
  LC_ALL=C ping -n -c 1 -W 1 "$1" 2>/dev/null | awk -F'time[=<]' '/time[=<]/ { split($2, parts, " "); print parts[1]; exit }' || true
}

link_field() {
  iw dev "$1" link 2>/dev/null | awk -v want="$2" '
    want == "ssid" && /SSID:/ { sub(/.*SSID: /, ""); print; exit }
    want == "freq" && /freq:/ { print $2; exit }
    want == "bitrate" && /tx bitrate:/ { print $3; exit }' || true
}

status() {
  local iface
  iface=$(route_field dev)
  [[ -n $iface ]] || return 0
  printf 'iface\t%s\nip\t%s\ngateway\t%s\n' "$iface" "$(route_field src)" "$(route_field via)"
  printf 'rx_bytes\t%s\n' "$(cat "/sys/class/net/$iface/statistics/rx_bytes" 2>/dev/null || true)"
  printf 'tx_bytes\t%s\n' "$(cat "/sys/class/net/$iface/statistics/tx_bytes" 2>/dev/null || true)"
  if [[ -d /sys/class/net/$iface/wireless ]]; then
    printf 'type\twifi\nssid\t%s\n' "$(link_field "$iface" ssid)"
    printf 'freq\t%s\nbitrate\t%s\n' "$(link_field "$iface" freq)" "$(link_field "$iface" bitrate)"
  else
    printf 'type\tethernet\nspeed\t%s\n' "$(cat "/sys/class/net/$iface/speed" 2>/dev/null || true)"
  fi
  printf 'internet_ping_ms\t%s\n' "$(ping_ms "$probe")"
}

band_of() {
  local mhz=${1%%[!0-9]*}
  [[ -n $mhz ]] || return 0
  if ((mhz >= 2400 && mhz < 2500)); then
    echo "2.4"
  elif ((mhz >= 4900 && mhz < 5925)); then
    echo "5"
  elif ((mhz >= 5925 && mhz < 7125)); then
    echo "6"
  fi
}

nm_band() {
  case "$1" in
    2.4) echo "bg" ;;
    5) echo "a" ;;
    6) echo "6GHz" ;;
    *) echo "" ;;
  esac
}

band_name() {
  case "$1" in
    bg) echo "2.4" ;;
    a) echo "5" ;;
    6GHz) echo "6" ;;
    *) echo "auto" ;;
  esac
}

wifi_device() {
  nm -e no -g DEVICE,TYPE,STATE device status 2>/dev/null | awk -F: '$2 == "wifi" && $3 == "connected" { print $1; exit }' || true
}

wifi_profile() {
  nm -e no -g GENERAL.CON-UUID device show "$1" 2>/dev/null || true
}

available_bands() {
  local device=$1 ssid=$2 current=$3
  {
    if [[ -n $current ]]; then echo "$current"; fi
    nm -e no -g FREQ,SSID device wifi list ifname "$device" --rescan no 2>/dev/null |
      want="$ssid" awk -F: '
        BEGIN { want = ENVIRON["want"] }
        { name = $2; for (i = 3; i <= NF; i++) name = name ":" $i; if (name == want) print $1 }' |
      while read -r freq; do band_of "$freq"; done
  } | sort -u -g | tr '\n' ' ' | sed 's/ $//'
}

band_status() {
  local device ssid band profile
  device=$(wifi_device)
  [[ -n $device ]] || return 0
  ssid=$(link_field "$device" ssid)
  [[ -n $ssid ]] || return 0
  band=$(band_of "$(link_field "$device" freq)")
  profile=$(wifi_profile "$device")
  printf 'band\t%s\navailable\t%s\n' "$band" "$(available_bands "$device" "$ssid" "$band")"
  if [[ -n $profile ]]; then
    printf 'selected\t%s\n' "$(band_name "$(nm -e no -g 802-11-wireless.band connection show uuid "$profile")")"
  fi
}

set_band() {
  local target=$1 device profile previous desired ssid
  device=$(wifi_device)
  profile=""
  if [[ -n $device ]]; then profile=$(wifi_profile "$device"); fi
  if [[ -z $profile ]]; then
    echo "No active Wi-Fi connection" >&2
    exit 1
  fi
  desired=$(nm_band "$target")
  if [[ $target != auto ]]; then
    ssid=$(link_field "$device" ssid)
    if [[ " $(available_bands "$device" "$ssid" "$(band_of "$(link_field "$device" freq)")") " != *" $target "* ]]; then
      echo "${target} GHz is not available on this network" >&2
      exit 1
    fi
  fi
  previous=$(nm -e no -g 802-11-wireless.band connection show uuid "$profile")
  [[ $previous != "$desired" ]] || return 0
  nm connection modify uuid "$profile" 802-11-wireless.band "$desired"
  if ! nm connection up uuid "$profile" >/dev/null 2>&1; then
    nm connection modify uuid "$profile" 802-11-wireless.band "$previous"
    nm connection up uuid "$profile" >/dev/null 2>&1 || true
    echo "Could not connect on ${target} GHz; reverted" >&2
    exit 1
  fi
}

profiles_for() {
  local uuid type
  while IFS=: read -r uuid type; do
    if [[ $type == 802-11-wireless && $(nm -e no -g 802-11-wireless.ssid connection show uuid "$uuid") == "$1" ]]; then
      printf '%s\n' "$uuid"
    fi
  done < <(nm -t -f UUID,TYPE connection show)
}

first_profile() {
  local profiles
  profiles=$(profiles_for "$1")
  printf '%s' "${profiles%%$'\n'*}"
}

nm_wait() {
  local iface=$1
  shift
  if [[ -n $iface ]]; then set -- "$@" ifname "$iface"; fi
  nm --wait 28 "$@"
}

activate() {
  nm_wait "$2" connection up uuid "$1"
}

add_profile() {
  local ssid=$1 uuid
  shift
  uuid=$(cat /proc/sys/kernel/random/uuid)
  nm connection add type wifi con-name "$ssid" ssid "$ssid" connection.uuid "$uuid" connection.autoconnect no "$@" >/dev/null || return
  printf '%s' "$uuid"
}

key_mgmt() {
  nm -t -e no -f SECURITY,SSID device wifi list --rescan no 2>/dev/null | want="$1" awk -F: '
    BEGIN { want = ENVIRON["want"] }
    { name = $2; for (i = 3; i <= NF; i++) name = name ":" $i }
    name == want && $1 ~ /WPA1|WPA2/ { psk = 1 }
    name == want && $1 ~ /WPA3|SAE/ { sae = 1 }
    END { print (sae && !psk) ? "sae" : "wpa-psk" }'
}

read_secret() {
  local secret=""
  IFS= read -r secret || true
  if [[ -z $secret || $secret =~ ^[[:space:]] || $secret =~ [[:space:]]$ ]]; then
    echo "Invalid secret" >&2
    exit 2
  fi
  printf '%s' "$secret"
}

set_secret() {
  local output
  output=$(printf 'set %s %s\nsave\nquit\n' "$2" "$3" | nm connection edit uuid "$1" 2>&1)
  if grep -q 'Error:' <<<"$output"; then
    printf '%s\n' "$output" >&2
    return 1
  fi
}

up_or_roll_back() {
  local uuid=$1 iface=$2 created=$3 property=$4 secret=$5
  if set_secret "$uuid" "$property" "$secret" && activate "$uuid" "$iface"; then
    if [[ -n $created ]]; then nm connection modify uuid "$uuid" connection.autoconnect yes; fi
    return 0
  fi
  nm connection down uuid "$uuid" >/dev/null 2>&1 || true
  if [[ -n $created ]]; then nm connection delete uuid "$uuid" >/dev/null 2>&1 || true; fi
  return 1
}

connect() {
  local iface=$1 ssid=$2 uuid
  uuid=$(first_profile "$ssid")
  if [[ -n $uuid ]]; then
    activate "$uuid" "$iface"
    return
  fi
  nm_wait "$iface" device wifi connect "$ssid"
}

join() {
  local iface=$1 ssid=$2 secret uuid created=""
  secret=$(read_secret)
  if ! [[ ${#secret} -ge 8 && ${#secret} -le 63 || $secret =~ ^[0-9A-Fa-f]{64}$ ]]; then
    echo "Wi-Fi passphrases are 8 to 63 characters" >&2
    exit 2
  fi
  uuid=$(first_profile "$ssid")
  if [[ -z $uuid ]]; then
    uuid=$(add_profile "$ssid" wifi-sec.key-mgmt "$(key_mgmt "$ssid")")
    created=1
  fi
  up_or_roll_back "$uuid" "$iface" "$created" wifi-sec.psk "$secret"
}

enterprise() {
  local iface=$1 ssid=$2 identity=$3 secret uuid
  secret=$(read_secret)
  uuid=$(add_profile "$ssid" wifi-sec.key-mgmt wpa-eap 802-1x.eap peap 802-1x.phase2-auth mschapv2 802-1x.identity "$identity")
  up_or_roll_back "$uuid" "$iface" 1 802-1x.password "$secret"
}

forget() {
  local uuid
  while read -r uuid; do
    nm connection delete uuid "$uuid" >/dev/null
  done < <(profiles_for "$1")
}

case "${1:-}" in
  status) status ;;
  band)
    case "${2:-}" in
      "") band_status ;;
      auto | 2.4 | 5 | 6) set_band "$2" ;;
      *) echo "Unknown band: $2" >&2; exit 2 ;;
    esac
    ;;
  connect) connect "$2" "$3" ;;
  join) join "$2" "$3" ;;
  enterprise) enterprise "$2" "$3" "$4" ;;
  forget) forget "$2" ;;
  *)
    echo "usage: network.sh status | band [auto|2.4|5|6] | connect|join <iface> <ssid> | enterprise <iface> <ssid> <identity> | forget <ssid>" >&2
    exit 2
    ;;
esac

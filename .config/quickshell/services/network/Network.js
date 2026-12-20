.pragma library

const portalUrl = "http://ping.archlinux.org/nm-check.txt"
const pingWindow = 24
const pingAverage = 5

const eye = "M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z"
const glyphs = {
  eye,
  eyeOff: `${eye}M3 3l18 18`,
  band: "M4 20V14M9 20V10M14 20V6M19 20V3"
}

const phrases = ["Wiring bits", "Handling packets", "Sorting frames", "Hauling bytes", "Routing crumbs", "Counting collisions", "Bending light"]

const securityLabels = {
  "open": "Open",
  "owe": "Enhanced Open",
  "wep": "WEP",
  "leap": "LEAP",
  "wpa-psk": "WPA",
  "wpa-eap": "WPA Enterprise",
  "wpa2-psk": "WPA2",
  "wpa2-eap": "WPA2 Enterprise",
  "sae": "WPA3",
  "wpa3-eap": "WPA3 Enterprise"
}

function decodeSsid(value) {
  const raw = String(value || "")
  try {
    let encoded = ""
    for (let index = 0; index < raw.length; index++) {
      const hex = raw.slice(index + 2, index + 4)
      if (raw[index] === "\\" && raw[index + 1] === "x" && /^[0-9a-f]{2}$/i.test(hex)) {
        const byte = parseInt(hex, 16)
        encoded += byte < 32 || byte === 127 ? encodeURIComponent(raw.slice(index, index + 4)) : `%${hex}`
        index += 3
      } else {
        encoded += encodeURIComponent(raw[index])
      }
    }
    return decodeURIComponent(encoded)
  } catch (error) {
    return raw
  }
}

function parseKeyValue(raw) {
  const result = {}
  for (const line of String(raw || "").split("\n")) {
    const tab = line.indexOf("\t")
    if (tab <= 0)
      continue
    const key = line.slice(0, tab)
    const value = line.slice(tab + 1)
    result[key] = key === "ssid" ? decodeSsid(value) : value.trim()
  }
  return result
}

function parseBand(raw) {
  const values = parseKeyValue(raw)
  return {
    current: values.band || "",
    selected: values.selected || "auto",
    available: String(values.available || "").split(" ").filter(Boolean)
  }
}

function parseActiveSignal(raw) {
  const match = /^\*:(\d+)$/m.exec(String(raw || ""))
  return match ? parseInt(match[1], 10) : -1
}

function connectedSignal(strength, activeSignal) {
  const percent = Math.round((strength || 0) * 100)
  return percent > 0 ? percent : activeSignal > 0 ? activeSignal : percent
}

function tileLevel(signal) {
  return signal >= 67 ? 3 : signal >= 34 ? 2 : signal > 0 ? 1 : 0
}

function signalBars(signal) {
  return signal >= 75 ? 4 : signal >= 50 ? 3 : signal >= 25 ? 2 : 1
}

function connectivityState(kind, connectivity, checksEnabled, limitedSettled) {
  if (kind === "disconnected")
    return "none"
  if (!checksEnabled)
    return "unknown"
  if (connectivity === "limited")
    return limitedSettled ? "limited" : "unknown"
  return connectivity
}

function throughput(previous, sample, now) {
  const rx = parseFloat(sample.rx_bytes || "0")
  const tx = parseFloat(sample.tx_bytes || "0")
  const elapsed = now - previous.time
  const fresh = (sample.iface || "") !== previous.iface || !previous.time
  return {
    iface: sample.iface || "",
    rx,
    tx,
    time: now,
    down: fresh ? 0 : elapsed > 0 ? Math.max(0, (rx - previous.rx) / elapsed) : previous.down,
    up: fresh ? 0 : elapsed > 0 ? Math.max(0, (tx - previous.tx) / elapsed) : previous.up
  }
}

function pingSample(raw) {
  const value = parseFloat(raw)
  return isFinite(value) && value >= 0 ? value : null
}

function withPing(samples, raw) {
  return [...samples, pingSample(raw)].slice(-pingWindow)
}

function averagePing(samples) {
  const recent = samples.slice(-pingAverage).filter(value => value !== null)
  return recent.length > 0 ? recent.reduce((sum, value) => sum + value, 0) / recent.length : -1
}

function packetLoss(samples) {
  return samples.length > 0 ? Math.round(samples.filter(value => value === null).length / samples.length * 100) : 0
}

function pingReadable(samples, connectivity) {
  return samples.length > 0 && !["portal", "limited", "none"].includes(connectivity)
}

function formatPing(ms, readable) {
  if (!readable)
    return "--"
  if (ms < 0)
    return "Timeout"
  return `${ms > 0 && ms < 10 ? ms.toFixed(1) : Math.round(ms)} ms`
}

function formatLoss(percent, readable) {
  return readable ? `${Math.max(0, percent)}%` : "--"
}

function bandName(band) {
  return band ? `${band} GHz` : ""
}

function bandValue(info) {
  if (info.type === "ethernet")
    return "Wired"
  const freq = parseFloat(info.freq)
  if (!freq)
    return "--"
  const band = freq < 2500 ? "2.4 GHz" : freq < 5925 ? "5 GHz" : freq < 7125 ? "6 GHz" : `${Math.round(freq / 100) / 10} GHz`
  const channel = freq >= 2412 && freq <= 2472 ? Math.round((freq - 2407) / 5)
    : freq >= 2484 && freq < 2500 ? 14
    : freq >= 5000 && freq < 5925 ? Math.round((freq - 5000) / 5)
    : freq >= 5950 && freq < 7125 ? Math.round((freq - 5950) / 5)
    : 0
  return channel > 0 ? `${band} · ch ${channel}` : band
}

function speedValue(info) {
  if (info.type === "ethernet") {
    const speed = parseInt(info.speed, 10)
    if (!speed || speed < 0)
      return "--"
    return speed >= 1000 ? `${speed % 1000 === 0 ? speed / 1000 : (speed / 1000).toFixed(1)} Gbps` : `${speed} Mbps`
  }
  const bitrate = parseFloat(info.bitrate)
  return bitrate > 0 ? `${Math.round(bitrate)} Mbps` : "--"
}

function securityLabel(security) {
  return securityLabels[security] || ""
}

function requiresCredentials(security) {
  return security !== "open" && security !== "owe"
}

function isEnterprise(security) {
  return security === "wpa2-eap" || security === "wpa-eap"
}

function canForget(row) {
  return !!row && row.known && !row.connected
}

function sortRows(rows, held) {
  const place = new Map((held || []).map((row, index) => [row.ssid, index]))
  const kept = rows.map(row => place.has(row.ssid) ? Object.assign({}, row, { signal: held[place.get(row.ssid)].signal }) : row)
  return kept.sort((a, b) => {
    if (a.connected !== b.connected)
      return a.connected ? -1 : 1
    if (a.known !== b.known)
      return a.known ? -1 : 1
    if (place.has(a.ssid) !== place.has(b.ssid))
      return place.has(a.ssid) ? -1 : 1
    if (place.has(a.ssid))
      return place.get(a.ssid) - place.get(b.ssid)
    return b.signal - a.signal
  })
}

function sectionTitle(rows, index) {
  const row = rows[index]
  if (!row)
    return ""
  if (row.known)
    return index === 0 ? "Known networks" : ""
  return index === 0 || rows[index - 1].known ? "Other networks" : ""
}

function failureText(reason, needsCredentials) {
  if (needsCredentials && reason === "no-secrets")
    return "Passphrase required"
  if (needsCredentials && reason === "auth-timeout")
    return "Wrong password"
  if (reason === "network-lost")
    return "Network lost"
  if (reason === "client-disconnected")
    return "Disconnected"
  if (reason === "client-failed")
    return "Connection failed"
  return "Failed to connect"
}

function shouldReprompt(reason, needsCredentials) {
  return needsCredentials && (reason === "no-secrets" || reason === "auth-timeout")
}

function timeoutText(kind) {
  return kind === "connect" ? "Timed out connecting" : kind === "disconnect" ? "Timed out disconnecting" : "Timed out forgetting"
}

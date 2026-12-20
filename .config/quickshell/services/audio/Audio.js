.pragma library
.import "../../ui/Icons.js" as Icons

const restLevels = [5, 7, 10, 12, 9, 14, 16, 12, 10, 13, 15, 11, 8, 12, 14, 16, 13, 9, 6, 8, 5, 4, 6, 4, 3, 4, 3, 2].map(height => height / 16)

const meterNodes = ["quickshell", "quickshell-peak-monitor"]

function clamp(value, low, high) {
  return Math.max(low, Math.min(high, value))
}

function isPlaybackStream(node) {
  if (!node || !node.isStream)
    return false
  if (node.isSink === true)
    return true
  const mediaClass = String(node.type || "")
  return ["Stream/Output/Audio", "AudioOutStream", "Output"].some(kind => mediaClass.includes(kind))
}

function isAudioSource(node) {
  if (!node)
    return false
  if (node.audio)
    return true
  const mediaClass = String(node.type || "")
  return ["Audio/Source", "AudioSource", "Source"].some(kind => mediaClass.includes(kind))
}

function isUntypedSource(node, availability) {
  if (!node || node.audio || node.isStream || node.isSink)
    return false
  const name = String(node.name || "")
  return name !== "" && Object.prototype.hasOwnProperty.call(availability || {}, name)
}

function isInputDevice(node, availability) {
  if (!node || node.isSink || node.isStream || meterNodes.includes(String(node.name || "")))
    return false
  return isAudioSource(node) || isUntypedSource(node, availability)
}

function rowSnapshot(list) {
  return Array.from(list || [])
    .filter(node => node && node.id !== undefined && node.id !== null)
    .map(node => ({ id: node.id, name: String(node.name || "") }))
}

function parseAvailability(raw) {
  const result = {}
  String(raw || "").split("\n").forEach(line => {
    const parts = line.trim().split("\t")
    if (parts.length >= 2)
      result[parts[0]] = parts[1] !== "0"
  })
  return result
}

function availableDevices(candidates, availability, current) {
  const list = Array.from(candidates || []).filter(node => !node.name || availability[String(node.name)] !== false)
  if (current && !list.includes(current))
    list.unshift(current)
  return list
}

function parseWpctlVolume(text) {
  const match = /^Volume:\s+([0-9]+(?:\.[0-9]+)?)(\s+\[MUTED\])?$/.exec(String(text || "").trim())
  return match ? { volume: parseFloat(match[1]), muted: !!match[2] } : null
}

function nodeProps(node) {
  return node && node.ready && node.properties ? node.properties : {}
}

function friendlyDeviceLabel(text) {
  return String(text || "").trim()
    .replace(/^sof-soundwire\s+/i, "")
    .replace(/^built-?in audio\s+/i, "")
    .replace(/\s+Output$/i, "")
    .replace(/\s+Input$/i, "")
    .replace(/\bMicrophones\b/g, "Microphone")
}

function nodeLabel(node) {
  if (!node)
    return "Unknown"
  const props = nodeProps(node)
  const nickname = friendlyDeviceLabel(node.nickname || props["node.nick"] || props["device.profile.description"] || "")
  return nickname || friendlyDeviceLabel(node.description || props["node.description"] || node.name || "Unknown")
}

function isHeadphones(node) {
  if (!node)
    return false
  const props = nodeProps(node)
  const blob = [node.name, node.description, node.nickname, props["device.icon-name"], props["device.product.name"],
    props["node.description"], props["node.nick"]].map(part => String(part || "")).join(" ").toLowerCase()
  return ["headphone", "headset", "earbud", "earphone", "airpod"].some(word => blob.includes(word))
}

function deviceInfo(node, isSource) {
  const props = nodeProps(node)
  const name = String((node && node.name) || props["node.name"] || "").toLowerCase()
  const description = String((node && node.description) || props["node.description"] || "").toLowerCase()
  const bus = String(props["device.bus"] || props["device.api"] || "").toLowerCase()
  const both = `${name} ${description}`
  const note = name.includes("bluez") || bus === "bluetooth" || bus === "bluez5" ? "Bluetooth"
    : /hdmi/.test(both) ? "HDMI"
    : /displayport/.test(both) ? "DisplayPort"
    : name.includes("usb") || bus === "usb" ? "USB"
    : "Built-in"
  const icon = isSource ? Icons.mic
    : isHeadphones(node) ? Icons.headphones
    : note === "HDMI" || note === "DisplayPort" ? Icons.monitor
    : note === "Built-in" ? Icons.laptop
    : Icons.speaker
  return { note, icon }
}

function subtitle(hasOutput, muted, label) {
  if (!hasOutput)
    return "No output device"
  return muted ? "Muted" : `Playing through ${label}`
}

const knownApps = { spotify: "Spotify" }

function friendlyStreamLabel(label) {
  const text = String(label || "").trim()
  return knownApps[text.toLowerCase()] || text
}

function labelKey(label) {
  return String(label || "").trim().toLowerCase()
}

function isGenericLabel(label) {
  return labelKey(label) === "audio-src"
}

function rawStreamLabel(node) {
  if (!node)
    return ""
  const props = nodeProps(node)
  return props["application.name"] || node.description || props["media.name"] || props["node.name"] || node.name
}

function playerLabel(player) {
  return player ? friendlyStreamLabel(player.identity || player.desktopEntry || "") : ""
}

function isProxyPlayer(player) {
  const bus = String((player && player.dbusName) || "").toLowerCase()
  const entry = String((player && player.desktopEntry) || "").toLowerCase()
  return bus.includes("playerctld") || entry === "playerctld"
}

function streamMatchesPlayer(streamLabel, label) {
  const stream = labelKey(friendlyStreamLabel(streamLabel))
  const player = labelKey(label)
  return stream !== "" && player !== "" && (stream.includes(player) || player.includes(stream))
}

function soleLabel(list) {
  return list.length === 1 ? list[0] : ""
}

function playerLabelWhere(players, accepts) {
  const usable = Array.from(players || []).filter(player => player && (player.isPlaying || player.canPlay))
    .map(player => ({ player, label: playerLabel(player) }))
    .filter(entry => entry.label !== "" && accepts(entry.label))
  const direct = usable.filter(entry => !isProxyPlayer(entry.player))
  const proxies = usable.filter(entry => isProxyPlayer(entry.player))
  const playing = list => list.filter(entry => entry.player.isPlaying).map(entry => entry.label)
  const labels = list => list.map(entry => entry.label)
  return soleLabel(playing(direct))
    || (playing(direct).length === 0 ? soleLabel(playing(proxies)) : "")
    || soleLabel(labels(direct))
    || (direct.length === 0 ? soleLabel(labels(proxies)) : "")
}

function streamLabel(node, players, streams) {
  if (!node)
    return "Stream"
  const label = rawStreamLabel(node)
  const matched = isGenericLabel(label)
    ? playerLabelWhere(players, candidate => !Array.from(streams || []).some(stream => {
        const other = rawStreamLabel(stream)
        return !isGenericLabel(other) && streamMatchesPlayer(other, candidate)
      }))
    : playerLabelWhere(players, candidate => streamMatchesPlayer(label, candidate))
  return friendlyStreamLabel(matched || label) || "Stream"
}

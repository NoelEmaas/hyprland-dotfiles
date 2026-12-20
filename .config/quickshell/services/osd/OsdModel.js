.pragma library
.import "../../ui/Icons.js" as Icons

const LABELS = {
  volume: "Volume", mic: "Microphone", brightness: "Brightness", keyboard: "Keyboard light",
  media: "Now playing", touch: "Touch", power: "Power", logout: "Session", message: ""
}

const HUES = { volume: "accent", brightness: "yellow", keyboard: "cyan", mic: "green", media: "magenta", power: "red" }

const SPEAKER = "M11 5 6 9H2v6h4l5 4z"

function kindOf(key, hasProgress) {
  if (key.startsWith("volume") || key === "headphones" || key === "mute" || key === "muted")
    return "volume"
  if (key.startsWith("microphone") || key.startsWith("mic"))
    return "mic"
  if (key === "brightness" || key === "display")
    return "brightness"
  if (key === "keyboard")
    return "keyboard"
  if (key.startsWith("media") || key.startsWith("player"))
    return "media"
  if (["touchpad", "touch", "touchscreen"].includes(key))
    return "touch"
  if (["reboot", "restart", "shutdown", "power", "poweroff"].includes(key))
    return "power"
  if (["logout", "sign-out", "leave"].includes(key))
    return "logout"
  return hasProgress ? "volume" : "message"
}

function isMuted(key, kind, hasProgress, value) {
  return key.includes("mute") || key.endsWith("-off") || (hasProgress && value <= 0 && kind === "volume")
}

function labelOf(kind) {
  return LABELS[kind] || ""
}

function hueOf(kind, muted) {
  return muted ? "red" : HUES[kind] || "text"
}

function mediaIcon(key) {
  if (key.includes("play"))
    return "M8 5.5v13l10.5-6.5z"
  if (key.includes("pause"))
    return "M8 5v14M16 5v14"
  if (key.includes("next"))
    return "M5 6v12l9-6zM16.5 6h2v12h-2z"
  if (key.includes("previous"))
    return "M19 6v12l-9-6zM5.5 6h2v12h-2z"
  return Icons.music
}

function volumeIcon(key, muted, level) {
  if (muted)
    return Icons.speakerMute
  if (key === "headphones")
    return Icons.headphones
  return SPEAKER + (level > 0 ? "M15.5 8.5a5 5 0 0 1 0 7" : "") + (level > 0.5 ? "M19 5a10 10 0 0 1 0 14" : "")
}

function iconOf(kind, key, muted, level) {
  switch (kind) {
  case "volume":
    return volumeIcon(key, muted, level)
  case "mic":
    return muted ? Icons.mic + "M3 3l18 18" : Icons.mic
  case "brightness":
    return Icons.sun
  case "keyboard":
    return Icons.keyboard
  case "touch":
    return Icons.laptop
  case "power":
    return Icons.power
  case "logout":
    return Icons.logout
  case "media":
    return mediaIcon(key)
  default:
    return Icons.bell
  }
}

function filled(kind, key) {
  return kind === "media" && ["play", "next", "previous"].some(word => key.includes(word)) && !key.includes("pause")
}

function clampLevel(value) {
  const number = Number(value)
  return isFinite(number) ? Math.max(0, Math.min(1, number)) : 0
}

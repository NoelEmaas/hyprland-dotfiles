.pragma library

const hourSeconds = 3600
const daySeconds = 86400

function pad2(value) {
  return String(Number(value)).padStart(2, "0")
}

function clock(ms) {
  const date = new Date(ms)
  return `${pad2(date.getHours())}:${pad2(date.getMinutes())}`
}

function dayStart(ms) {
  const date = new Date(ms)
  date.setHours(0, 0, 0, 0)
  return date.getTime()
}

function showsHours(ms, nowMs, seconds, hours) {
  if (hours === "day")
    return seconds < daySeconds
  if (hours === "today")
    return ms >= dayStart(nowMs)
  return hours !== "never"
}

function ago(ms, nowMs, options) {
  const style = Object.assign({ now: "now", fresh: 60, minute: " min", suffix: "", round: Math.floor, whole: false, hours: "always" }, options)
  const passed = Math.max(0, (nowMs - ms) / 1000)
  const seconds = style.whole ? Math.round(passed) : passed
  if (seconds < style.fresh)
    return style.now
  if (seconds < hourSeconds)
    return `${style.round(seconds / 60)}${style.minute}${style.suffix}`
  if (showsHours(ms, nowMs, seconds, style.hours))
    return `${style.round(seconds / hourSeconds)} h${style.suffix}`
  return ""
}

function duration(ms, options) {
  const hours = !options || options.hours !== false
  const seconds = isFinite(ms) && ms > 0 ? ms / 1000 : 0
  const total = Math.floor(hours ? Math.min(seconds, 359999) : seconds)
  const rest = pad2(total % 60)
  if (!hours || total < hourSeconds)
    return `${Math.floor(total / 60)}:${rest}`
  return `${Math.floor(total / hourSeconds)}:${pad2(Math.floor((total % hourSeconds) / 60))}:${rest}`
}

function bytes(count, options) {
  const compact = !!(options && options.compact)
  const units = ["B", "KB", "MB", "GB"]
  let size = isFinite(count) && count > 0 ? count : 0
  let unit = 0
  while (size >= 1024 && unit < units.length - 1) {
    size /= 1024
    unit++
  }
  if (unit === 0)
    return `${Math.round(size)} B`
  if (compact)
    return `${size >= 100 ? Math.round(size) : size.toFixed(1)} ${units[unit]}`
  return `${size.toFixed(unit === units.length - 1 ? 2 : 1)} ${units[unit]}`
}

function cleanText(value, limit) {
  return String(value === undefined || value === null ? "" : value).replace(/[\u0000-\u001f\u007f]/g, " ").trim().slice(0, limit || 200)
}

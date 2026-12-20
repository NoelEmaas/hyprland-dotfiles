.pragma library
.import "../../core/Format.js" as Format

const charging = 1
const discharging = 2
const fullyCharged = 4
const pendingCharge = 5

const leafIcon = "M11 20a7 7 0 0 1-7-7c0-6 6-9 16-9 0 10-3 16-9 16zM4 21c3-5 6-8 10-10"
const gaugeIcon = "M12 14l4-4M3.3 19a10 10 0 1 1 17.4 0"
const boltIcon = "M13 2 4 14h7l-1 8 9-12h-7z"

const profiles = [
  { name: "power-saver", label: "Saver", icon: leafIcon },
  { name: "balanced", label: "Balanced", icon: gaugeIcon },
  { name: "performance", label: "Boost", icon: boltIcon }
]

function fraction(percentage) {
  const value = Number(percentage)
  return isFinite(value) ? Math.max(0, Math.min(1, value > 1 ? value / 100 : value)) : 0
}

function held(state, level, onBattery, rate, timeToFull, rateFresh) {
  if (onBattery || state === discharging)
    return false
  if (state === pendingCharge)
    return true
  if (state === fullyCharged)
    return level < 0.99
  if (state !== charging || level >= 0.99 || !rateFresh)
    return false
  return Math.abs(Number(rate) || 0) <= 0.2 || Number(timeToFull || 0) >= 8 * 3600
}

function duration(seconds) {
  const minutes = Math.round(Number(seconds) / 60)
  if (!(minutes > 0))
    return ""
  const hours = Math.floor(minutes / 60)
  if (minutes < 60)
    return `${minutes} m`
  return minutes % 60 === 0 ? `${hours} h` : `${hours} h ${minutes % 60} m`
}

function watts(rate) {
  const value = Math.abs(Number(rate) || 0)
  return value >= 0.05 ? `${value.toFixed(1)} W` : ""
}

function subtitle(status) {
  if (status.held)
    return status.threshold > 0 ? `Plugged in · holding at ${status.threshold}%` : "Plugged in"
  if (status.full)
    return "Fully charged"
  const rate = watts(status.rate)
  if (status.discharging)
    return rate ? `On battery · drawing ${rate}` : "On battery"
  return rate && status.rateFresh ? `Charging · ${rate}` : "Charging"
}

function stats(status, used) {
  const list = []
  const time = status.discharging ? status.timeToEmpty : status.timeToFull
  list.push(status.held
    ? { label: "Charge limit", value: status.threshold > 0 ? `${status.threshold}%` : "—" }
    : { label: status.discharging ? "Time left" : "Time to full", value: duration(time) || "—" })
  if (status.health > 0)
    list.push({ label: "Battery health", value: `${Math.round(status.health)}%` })
  list.push({ label: "Capacity", value: status.capacity > 0 ? `${Math.round(status.capacity)} Wh` : "—" })
  list.push({ label: "Used (24 h)", value: `${Math.round(used)}%` })
  return list
}

function parseHistory(raw) {
  try {
    const parsed = JSON.parse(String(raw || "[]"))
    return Array.isArray(parsed) ? parsed.filter(entry => Array.isArray(entry) && entry.length >= 3 && entry[1] > 0)
      .map(entry => ({ time: Number(entry[0]), level: Number(entry[1]), state: Number(entry[2]) }))
      .sort((a, b) => a.time - b.time) : []
  } catch (error) {
    return []
  }
}

function pluggedState(state) {
  return state === charging || state === fullyCharged || state === pendingCharge
}

function usage(records, now) {
  const current = now - now % 3600
  const first = current - 23 * 3600
  const columns = Array.from({ length: 24 }, (unused, index) => ({
    start: first + index * 3600,
    level: -1,
    measured: false,
    plugged: 0,
    change: 0
  }))
  let used = 0
  records.forEach((record, index) => {
    const slot = Math.floor((record.time - first) / 3600)
    if (slot >= 0 && slot < 24) {
      columns[slot].level = record.level
      columns[slot].measured = true
    }
    const next = records[index + 1]
    const end = next ? next.time : now
    if (pluggedState(record.state)) {
      for (let time = Math.max(record.time, first); time < end;) {
        const hour = Math.floor((time - first) / 3600)
        const edge = Math.min(end, first + (hour + 1) * 3600)
        if (hour >= 0 && hour < 24)
          columns[hour].plugged += edge - time
        time = edge
      }
    }
    if (next && next.time >= first && next.level < record.level)
      used += record.level - next.level
  })
  let before = -1
  columns.forEach((column, index) => {
    if (!column.measured)
      return
    if (before >= 0) {
      for (let gap = before + 1; gap < index; gap++)
        columns[gap].level = columns[before].level + (column.level - columns[before].level) * (gap - before) / (index - before)
    }
    before = index
  })
  columns.forEach((column, index) => {
    if (index > 0 && columns[index - 1].level >= 0 && column.level >= 0)
      column.change = column.level - columns[index - 1].level
  })
  return { columns, used }
}

function axisLabels(columns) {
  const at = index => Format.clock(columns[index].start * 1000)
  return columns.length < 24 ? ["", "", "", "", "Now"] : [at(0), at(6), at(12), at(18), "Now"]
}

function hourText(column) {
  if (!column)
    return ""
  const from = Format.clock(column.start * 1000)
  const to = Format.clock((column.start + 3600) * 1000)
  const change = Math.abs(column.change) < 9.95 ? Math.round(column.change * 10) / 10 : Math.round(column.change)
  if (column.level < 0 || change === 0)
    return `${from} – ${to}`
  return `${from} – ${to} ${change > 0 ? "gained" : "used"} ${Math.abs(change)}%`
}

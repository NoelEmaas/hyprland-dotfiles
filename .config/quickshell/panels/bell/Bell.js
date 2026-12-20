.pragma library
.import "../../core/Format.js" as Format

const REDACTED_SUMMARY = "Verification notification"
const REDACTED_BODY = "Code hidden"
const MAX_SOURCES = 24
const MAX_CARDS = 12
const MAX_ROWS = 40

function appName(entry) {
  const name = String(entry.app || entry.source || "").trim()
  if (!name)
    return "Notification"
  if (name === "notify-send")
    return "System"
  return name.charAt(0).toUpperCase() + name.slice(1)
}

function summaryOf(entry) {
  return entry.redacted ? REDACTED_SUMMARY : entry.summary
}

function bodyOf(entry) {
  return entry.redacted ? REDACTED_BODY : entry.bodyLine
}

function startOfDay(nowTs) {
  return Format.dayStart(nowTs * 1000) / 1000
}

function sourcesOf(entries, keyOf) {
  const byKey = new Map()
  for (const entry of entries) {
    const key = keyOf(entry)
    if (!byKey.has(key))
      byKey.set(key, { key, name: appName(entry), entry, count: 0 })
    byKey.get(key).count += 1
  }
  return Array.from(byKey.values()).sort((first, second) => second.count - first.count).slice(0, MAX_SOURCES)
}

function needsYou(entry) {
  return entry.failure || entry.urgency === 2
}

function needCards(shown, seenTs, todayStart) {
  const cards = []
  for (const entry of shown) {
    if (entry.ts < todayStart || cards.length >= MAX_CARDS)
      break
    if (!needsYou(entry))
      continue
    const last = cards[cards.length - 1]
    const group = entry.groupKey || entry.app
    if (last && group !== "" && last.group === group) {
      last.count += 1
      last.keys.push(entry.key)
      continue
    }
    cards.push({ entry, group, count: 1, keys: [entry.key], unread: entry.ts > seenTs })
  }
  return cards
}

function countOf(cards) {
  return cards.reduce((total, card) => total + card.count, 0)
}

function todayRows(shown, todayStart) {
  return shown.filter(entry => entry.ts >= todayStart && !needsYou(entry)).slice(0, MAX_ROWS)
}

function earlierRows(shown, todayStart) {
  return shown.filter(entry => entry.ts < todayStart).slice(0, MAX_ROWS)
}

function ago(ts, nowTs) {
  return Format.ago(ts * 1000, nowTs * 1000, { whole: true })
}

function quietUntil(appQuiet, key, nowTs) {
  const until = Number(appQuiet[key] || 0)
  return until > nowTs ? until : 0
}

function subtitle(shownCount, needCount, silenced) {
  const parts = [`Notifications · ${shownCount}`]
  if (needCount > 0)
    parts.push(`${needCount} need you`)
  if (silenced)
    parts.push("Silenced")
  return parts.join(" · ")
}

.pragma library
.import "Security.js" as Security
.import "Markup.js" as Markup
.import "Detect.js" as Detect

const QSIMAGE = /^image:\/\/qsimage\/[0-9]+\/[0-9]+$/
const FAILURE_TITLE = /\b(?:fail(?:s|ed|ure|ing)?|errors?|unsuccessful|unable to|could(?:n['’]t| not)|can(?:no|['’])t|can not|denied|rejected|crash(?:ed|es)?|aborted|timed out)\b/i
const FAILURE_ICON = /(?:^|[-_.])(?:error|failed|failure)(?:[-_.]|$)/i

const ROLES = ["originalId", "senderPid", "transient", "app", "appIcon", "summary", "body", "rawBody", "bodyRich",
  "bodyLine", "source", "groupKey", "image", "urgency", "failure", "expireTimeout", "duration", "ts", "code", "codes", "link"]
const DUPLICATE_ROLES = ["app", "source", "summary", "body"]
const DUPLICATE_WINDOW = 2
const RESTORE_GRACE = 20000

const SHAPE = {
  key: "", originalId: 0, senderPid: 0, transient: false, app: "", appIcon: "", summary: "", body: "",
  bodyRich: "", bodyLine: "", rawBody: "", source: "", groupKey: "", image: "",
  code: "", codes: "", link: "", urgency: 1, expireTimeout: 0, duration: 0, ts: 0,
  restored: false, failure: false
}

const KEY = /^[A-Za-z0-9_-]{1,120}$/
const LIVE_LIMIT = 100
const HISTORY_LIMIT = 100
const RETENTION_HOURS = 24
const LIVE_ROW_CHARS = 16384
const HISTORY_ROW_CHARS = 4096
const STORED = ["key", "originalId", "senderPid", "app", "appIcon", "summary", "body", "rawBody", "source", "groupKey",
  "urgency", "expireTimeout", "duration", "ts"]

const REDACTED_SUMMARY = "Verification notification"
const REDACTED_BODY = "[redacted]"

function isFailure(category, icon, title) {
  const kind = String(category || "").toLowerCase()
  if (/\.error$/.test(kind) || kind === "email.bounced")
    return true
  return FAILURE_ICON.test(String(icon || "")) || FAILURE_TITLE.test(String(title || ""))
}

function imageOf(raw) {
  const image = Security.bounded(raw, 256)
  if (image.startsWith("image://icon/") && !/^image:\/\/icon\/(?:\/|file:)/i.test(image))
    return { image: "", named: image.substring("image://icon/".length) }
  return { image: QSIMAGE.test(image) ? image : Security.localImagePath(raw), named: "" }
}

function snapshot(notification, key, urgencyEnum) {
  const expire = Number(notification.expireTimeout || 0)
  const hints = notification.hints || {}
  const picture = imageOf(notification.image)
  const raw = {
    app: Security.bounded(notification.appName, Security.MAX_APP_NAME),
    summary: Security.bounded(notification.summary, Security.MAX_SUMMARY),
    body: Security.bounded(notification.body, Security.MAX_BODY)
  }
  const identity = Markup.identify(raw)
  const found = Detect.scan(identity.summary, identity.body)
  const iconName = notification.appIcon || picture.named
  return normalise({
    key,
    originalId: notification.id || 0,
    senderPid: Number(hints["sender-pid"] || 0) || 0,
    transient: hints.transient === true || hints.transient === 1,
    app: raw.app,
    appIcon: Security.bounded(iconName || notification.desktopEntry, 256),
    summary: identity.summary,
    body: identity.body,
    rawBody: raw.body,
    source: identity.source,
    code: found.code,
    codes: found.codes,
    link: found.link,
    image: picture.image,
    urgency: typeof notification.urgency === "number" ? notification.urgency : urgencyEnum.Normal,
    failure: isFailure(hints.category, iconName || hints["image-path"], identity.summary),
    expireTimeout: isFinite(expire) && expire > 0 ? expire : 0,
    ts: Date.now() / 1000
  })
}

function applyTo(model, index, row) {
  const current = model.get(index)
  for (const role of ROLES) {
    if (current[role] !== row[role])
      model.setProperty(index, role, row[role])
  }
}

function isDuplicate(row, shown) {
  if (!row || !shown || Math.abs(row.ts - shown.ts) > DUPLICATE_WINDOW)
    return false
  return DUPLICATE_ROLES.every(role => row[role] === shown[role])
}

function fieldOf(kind, value) {
  if (typeof kind === "string")
    return Security.bounded(value, Security.MAX_BODY)
  if (typeof kind === "number")
    return typeof value === "number" && isFinite(value) ? value : kind
  return value === true
}

function normalise(row) {
  const out = {}
  for (const name in SHAPE)
    out[name] = fieldOf(SHAPE[name], row ? row[name] : undefined)
  out.app = out.app.slice(0, Security.MAX_APP_NAME)
  out.summary = out.summary.slice(0, Security.MAX_SUMMARY)
  out.source = out.source.slice(0, Security.MAX_SOURCE)
  out.appIcon = /^[a-zA-Z0-9_.-]{1,256}$/.test(out.appIcon) ? out.appIcon : ""
  out.link = Security.safeHttpUrl(out.link)
  out.codes = out.codes.split(" ").slice(0, Security.MAX_CODES).join(" ")
  out.image = QSIMAGE.test(out.image) ? out.image : Security.localImagePath(out.image)
  out.bodyRich = Markup.render(out.body)
  out.bodyLine = Markup.oneLine(out.body)
  out.groupKey = Markup.regroup(out)
  return out
}

function restored(entry) {
  if (!entry || !entry.key)
    return null
  const row = normalise(entry)
  row.link = Detect.scan(row.summary, row.body).link
  const out = normalise(row)
  out.duration = out.urgency === 2 ? 0 : RESTORE_GRACE
  out.restored = true
  return out
}

function storedSize(row) {
  return JSON.stringify(row).length
}

function redacted(row) {
  return !!row && row.summary === REDACTED_SUMMARY && (row.body === REDACTED_BODY || row.bodyLine === REDACTED_BODY)
}

function hasSecret(row) {
  if (row.codes || row.code || redacted(row))
    return true
  const plain = Markup.decodeEntities(`${row.summary} ${row.rawBody} ${row.body}`).replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim()
  return Detect.codes(plain).length > 0
}

function sanitiseForPersistence(row) {
  const out = normalise(row)
  if (hasSecret(out)) {
    for (const name in SHAPE) {
      if (typeof SHAPE[name] === "string" && name !== "key")
        out[name] = ""
    }
    out.summary = REDACTED_SUMMARY
    out.body = REDACTED_BODY
    out.rawBody = REDACTED_BODY
    out.bodyLine = REDACTED_BODY
    out.bodyRich = REDACTED_BODY
  }
  out.image = ""
  return out
}

function persistable(row, limit) {
  const clean = sanitiseForPersistence(row)
  const out = {}
  for (const name of STORED)
    out[name] = clean[name]
  if (out.rawBody === out.body)
    out.rawBody = ""
  const most = limit || LIVE_ROW_CHARS
  while (storedSize(out) > most && (out.body || out.rawBody)) {
    out.body = out.body.slice(0, Math.floor(out.body.length * 3 / 4))
    out.rawBody = out.rawBody.slice(0, Math.floor(out.rawBody.length * 3 / 4))
  }
  while (storedSize(out) > most && out.summary)
    out.summary = out.summary.slice(0, Math.floor(out.summary.length * 3 / 4))
  return out
}

function closedEntry(row, reason, now) {
  const out = persistable(row, HISTORY_ROW_CHARS)
  out.closed_ts = now
  out.closed_reason = /^[a-z]{1,32}$/.test(String(reason)) ? String(reason) : ""
  return out
}

function retain(entries, now) {
  const cutoff = now - RETENTION_HOURS * 3600
  return entries.filter(entry => entry.closed_ts > cutoff).slice(0, HISTORY_LIMIT)
}

function addHistory(entries, entry, now) {
  if (!entry || !entry.key)
    return retain([entry, ...entries], now)
  const same = entries.filter(item => item.key === entry.key)
  const winner = same.reduce((best, item) => (Number(item.ts) || 0) > (Number(best.ts) || 0) ? item : best, entry)
  return retain([winner, ...entries.filter(item => item.key !== entry.key)], now)
}

function putLive(entries, row) {
  const replaced = entries.some(entry => entry.key === row.key)
  const out = replaced ? entries.map(entry => entry.key === row.key ? row : entry) : [...entries, row]
  return out.slice(-LIVE_LIMIT)
}

function liveEntry(entries, key) {
  return entries.find(entry => entry.key === key) || null
}

function dropLive(entries, key) {
  return entries.filter(entry => entry.key !== key)
}

function mergeLive(stored, current) {
  return current.reduce((out, row) => putLive(out, row), stored.slice())
}

function parseStored(text, limit, rowChars, history) {
  const raw = String(text || "")
  if (!raw.trim() || raw.length > limit * rowChars * 2)
    return []
  let value
  try {
    value = JSON.parse(raw)
  } catch (error) {
    return []
  }
  if (!Array.isArray(value))
    return []
  const out = []
  const seen = Object.create(null)
  for (const entry of value) {
    if (out.length >= limit)
      break
    if (!entry || typeof entry !== "object" || Array.isArray(entry))
      continue
    if (typeof entry.key !== "string" || !KEY.test(entry.key))
      continue
    if (history) {
      if (typeof entry.closed_ts === "number" && isFinite(entry.closed_ts))
        out.push(closedEntry(entry, entry.closed_reason, entry.closed_ts))
    } else if (!seen[entry.key]) {
      seen[entry.key] = true
      out.push(persistable(entry, rowChars))
    }
  }
  return out
}

function parseLive(text) {
  return parseStored(text, LIVE_LIMIT, LIVE_ROW_CHARS, false)
}

function parseHistory(text) {
  return parseStored(text, HISTORY_LIMIT, HISTORY_ROW_CHARS, true)
}

function serialise(entries) {
  return JSON.stringify(entries) + "\n"
}

function parseQuiet(text) {
  const raw = String(text || "")
  if (!raw.trim() || raw.length > 262144)
    return null
  try {
    const read = JSON.parse(raw)
    return read && typeof read === "object" && !Array.isArray(read) ? { dnd: read.dnd === true } : null
  } catch (error) {
    return null
  }
}

function serialiseQuiet(state) {
  return JSON.stringify({ dnd: !!state.dnd }) + "\n"
}

function parseAppQuiet(text) {
  const raw = String(text || "")
  const out = {}
  if (!raw || raw.length >= 20000)
    return out
  try {
    const read = JSON.parse(raw)
    if (!read || typeof read !== "object" || Array.isArray(read))
      return out
    for (const name of Object.keys(read).slice(0, 64)) {
      const until = Number(read[name])
      if (name.length <= 80 && isFinite(until) && until > 0)
        out[name.toLowerCase()] = until
    }
  } catch (error) {
    return {}
  }
  return out
}

function appKey(row) {
  return String((row && (row.app || row.source)) || "").trim().toLowerCase().slice(0, 80)
}

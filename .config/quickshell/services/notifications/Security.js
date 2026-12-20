.pragma library

const MAX_APP_NAME = 256
const MAX_SUMMARY = 2048
const MAX_BODY = 32768
const MAX_ACTIONS = 16
const MAX_ACTION_LABEL = 256
const MAX_ACTION_ID = 256
const MAX_SOURCE = 253
const MAX_URL = 4096
const MAX_CODES = 8
const MAX_IMAGE_PATH = 1024

const KERNEL_PATHS = /^\/(?:proc|sys|dev)(?:\/|$)/
const RUN_PATHS = /^\/(?:var\/)?run(?:\/|$)/

function bounded(value, max) {
  return typeof value === "string" ? value.slice(0, max) : ""
}

function containsControlChars(text) {
  return /[\x00-\x20\x7f-\x9f\\]/.test(text)
}

function canonicalHostname(raw) {
  if (typeof raw !== "string" || raw.length > MAX_SOURCE)
    return ""
  const host = raw.toLowerCase().replace(/\.$/, "")
  if (!/^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)+$/.test(host))
    return ""
  if (/^(?:0x[0-9a-f]*|[0-9]+)$/i.test(host.split(".").pop()))
    return ""
  return host
}

function urlHasUserInfo(text) {
  return /^[a-z]+:\/\/[^/?#]*@/i.test(text)
}

function safeHttpUrl(raw) {
  if (typeof raw !== "string" || raw.length > MAX_URL || containsControlChars(raw))
    return ""
  if (/%(?:0[0-9a-f]|1[0-9a-f]|7f|25|5c)/i.test(raw) || /[<>"']/.test(raw))
    return ""
  const parts = raw.match(/^(https?):\/\/([^/?#]+)([^]*)$/i)
  if (!parts || urlHasUserInfo(raw))
    return ""
  const authority = parts[2].match(/^([^:%@]+)(?::([0-9]{1,5}))?$/)
  if (!authority)
    return ""
  const host = canonicalHostname(authority[1])
  const port = authority[2]
  if (!host || (port && (+port < 1 || +port > 65535)))
    return ""
  if (/%(?![0-9a-f]{2})/i.test(parts[3]))
    return ""
  return `${parts[1].toLowerCase()}://${host}${port ? `:${+port}` : ""}${parts[3] || "/"}`
}

function safeMailtoUrl(raw) {
  if (typeof raw !== "string" || raw.length > MAX_URL || containsControlChars(raw))
    return ""
  const parts = raw.match(/^mailto:([a-z0-9.!#$&'*+\/=?^_`{|}~-]{1,64})@([^?\/#]+)$/i)
  if (!parts || /[?#]/.test(parts[1]))
    return ""
  const host = canonicalHostname(parts[2])
  return host ? `mailto:${parts[1]}@${host}` : ""
}

function safeExternalUrl(raw) {
  return /^mailto:/i.test(raw) ? safeMailtoUrl(raw) : safeHttpUrl(raw)
}

function hostOf(raw) {
  const match = safeHttpUrl(raw).match(/^https?:\/\/([^/:?#]+)/)
  return match ? match[1] : ""
}

function openExternalUrl(raw) {
  const safe = safeExternalUrl(raw)
  return safe ? Qt.openUrlExternally(safe) : false
}

function localImagePath(raw) {
  let text = typeof raw === "string" && raw.length <= MAX_IMAGE_PATH * 3 ? raw : ""
  if (text.startsWith("image://icon/"))
    text = text.slice("image://icon/".length)
  if (/^file:\/\//i.test(text)) {
    if (!/^file:\/\/\//i.test(text) || /[?#]/.test(text))
      return ""
    try {
      text = decodeURIComponent(text.slice("file://".length))
    } catch (error) {
      return ""
    }
  }
  if (!text || text.length > MAX_IMAGE_PATH || text.charAt(0) !== "/" || /[\x00-\x1f\x7f-\x9f]/.test(text))
    return ""
  if (text.slice(1).split("/").some(part => part === "" || part === "." || part === ".."))
    return ""
  if (KERNEL_PATHS.test(text))
    return ""
  if (RUN_PATHS.test(text) && !/^\/run\/user\/[0-9]+\/./.test(text))
    return ""
  return text
}

function localImageUrl(path) {
  const text = localImagePath(path)
  return text ? "file://" + text.split("/").map(encodeURIComponent).join("/") : ""
}

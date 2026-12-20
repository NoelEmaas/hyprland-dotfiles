.pragma library
.import "Security.js" as Security

const ALLOWED = ["b", "i", "u", "s", "em", "strong"]
const ENTITIES = { amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'", nbsp: " " }
const BROWSERS = /^(google chrome|chromium|brave|brave browser|brave origin|microsoft edge|vivaldi|opera|helium|firefox|zen|librewolf)$/i
const ANONYMOUS = "notify-send"

function codePoint(whole, digits, radix) {
  const code = parseInt(digits, radix)
  return code > 0 && code < 0x110000 ? String.fromCodePoint(code) : whole
}

function decodeOnce(text) {
  return String(text || "")
    .replace(/&#(\d{1,7});/g, (whole, digits) => codePoint(whole, digits, 10))
    .replace(/&#x([0-9a-f]{1,6});/gi, (whole, digits) => codePoint(whole, digits, 16))
    .replace(/&([a-z]+);/gi, (whole, name) => ENTITIES[name.toLowerCase()] ?? whole)
}

function decodeEntities(text) {
  let out = Security.bounded(text, Security.MAX_BODY)
  for (let pass = 0; pass < 3; pass++) {
    const once = decodeOnce(out)
    if (once === out)
      break
    out = once
  }
  return out
}

function escapeAll(text) {
  return String(text || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
}

function unescapeAllowed(text) {
  let out = text
  for (const tag of ALLOWED) {
    out = out.replace(new RegExp(`&lt;${tag}&gt;`, "gi"), `<${tag}>`)
    out = out.replace(new RegExp(`&lt;/${tag}&gt;`, "gi"), `</${tag}>`)
  }
  out = out.replace(/&lt;br\s*\/?&gt;/gi, "<br/>")
  return out.replace(/&lt;a\s+href=(?:&quot;|")([^"&]+)(?:&quot;|")[^&]*&gt;([\s\S]*?)&lt;\/a&gt;/gi, (whole, href, label) => {
    const safe = Security.safeExternalUrl(href)
    return safe ? `<a href="${safe}">${label}</a>` : label
  })
}

function hostname(value) {
  return Security.canonicalHostname(value)
}

function liftSource(body) {
  const text = Security.bounded(body, Security.MAX_BODY)
  const match = text.match(/^\s*<a\s+href="([^"]+)"[^>]*>([\s\S]*?)<\/a>\s*/i)
  if (!match)
    return { source: "", body: text }
  const host = Security.hostOf(match[1])
  if (!host)
    return { source: "", body: text }
  const label = String(match[2]).trim()
  const looksLikeSource = label === host || /^[\w.-]+\.[a-z]{2,}$/i.test(label)
  if (!looksLikeSource)
    return { source: "", body: text }
  return { source: host, body: text.slice(match[0].length) }
}

function linkify(escaped) {
  return escaped.replace(/(https?:\/\/[^\s<]+)/g, url => {
    const safe = Security.safeHttpUrl(decodeEntities(url))
    return safe ? `<a href="${safe.replace(/&/g, "&amp;")}">${url}</a>` : url
  })
}

function render(body) {
  const text = decodeEntities(body)
  let out = unescapeAllowed(escapeAll(text)).replace(/<(\/?)em>/gi, "<$1i>")
  if (!/<a\b/i.test(out))
    out = linkify(out)
  return out.replace(/\r?\n/g, "<br/>")
}

function oneLine(body) {
  const text = unescapeAllowed(escapeAll(decodeEntities(body)))
  return decodeOnce(text.replace(/<[^>]+>/g, " ")).replace(/\s+/g, " ").trim()
}

function isBrowser(app) {
  return BROWSERS.test(String(app || "").trim())
}

function isAnonymous(app) {
  return String(app || "") === ANONYMOUS
}

function identify(row) {
  const app = String(row.app || "")
  const lifted = isBrowser(app) ? liftSource(row.body) : { source: "", body: Security.bounded(row.body, Security.MAX_BODY) }
  return { source: lifted.source || app, body: lifted.body, summary: row.summary }
}

function slug(text) {
  return String(text || "").toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "")
}

function regroup(row) {
  const app = String(row.app || "")
  const source = String(row.source || "")
  if (isAnonymous(app))
    return `toast:${row.key || ""}`
  if (isBrowser(app) && source && source !== app && hostname(source))
    return `web:${hostname(source)}`
  return `app:${slug(app)}`
}

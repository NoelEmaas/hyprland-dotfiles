.pragma library
.import "Security.js" as Security

const CODE_WORDS = /\b(code|otp|one[\s-]?time|verification|verify|passcode|pin|2fa|two[\s-]factor|security key|confirm(?:ation)?)\b/i
const CODE_SHAPE = /(?:^|[^\w-])((?:[A-Za-z]-)?\d{2,4}[\s-]\d{2,5}|(?:[A-Za-z]-)?\d{4,8})(?![\w-])/g
const CODE_ALNUM = /(?:^|[^\w-])([A-Z0-9]{5,8})(?![\w-])/g
const NEAR_BEFORE = 24
const NEAR_AFTER = 72

function isProductName(text, at, word) {
  if (String(word).toLowerCase() !== "code" || word[0] !== word[0].toUpperCase())
    return false
  const before = text.slice(Math.max(0, at - 20), at).match(/([A-Za-z][\w.]*)\s+$/)
  if (!before || !/^([A-Z][a-z]+|[A-Z]{2,})$/.test(before[1]))
    return false
  return !CODE_WORDS.test(before[1])
}

function windows(text) {
  const out = []
  const pattern = new RegExp(CODE_WORDS.source, "gi")
  let match
  while ((match = pattern.exec(text)) !== null) {
    if (!isProductName(text, match.index, match[0]))
      out.push([Math.max(0, match.index - NEAR_BEFORE), match.index + match[0].length + NEAR_AFTER])
    if (pattern.lastIndex === match.index)
      pattern.lastIndex++
  }
  return out.slice(0, Security.MAX_CODES)
}

function harvest(text, spans, pattern, seen, out, keep) {
  let match
  pattern.lastIndex = 0
  while ((match = pattern.exec(text)) !== null) {
    const at = match.index + match[0].length - match[1].length
    if (!spans.some(span => at >= span[0] && at < span[1]))
      continue
    const value = keep(match[1])
    if (!value || seen[value])
      continue
    seen[value] = true
    out.push(value)
  }
}

function codes(raw) {
  const text = Security.bounded(raw, Security.MAX_BODY)
  const spans = windows(text)
  if (!spans.length)
    return []
  const out = []
  const seen = {}
  harvest(text, spans, CODE_SHAPE, seen, out, found => {
    const value = found.replace(/^[A-Za-z]-/, "").replace(/[\s-]/g, "")
    if (value.length < 4 || value.length > 8 || /^(19|20)\d\d$/.test(value))
      return ""
    return value
  })
  if (out.length)
    return out.slice(0, Security.MAX_CODES)
  harvest(text, spans, CODE_ALNUM, seen, out, found => /\d/.test(found) && /[A-Z]/.test(found) ? found : "")
  return out.slice(0, Security.MAX_CODES)
}

function links(raw) {
  const out = []
  const seen = {}
  const text = Security.bounded(raw, Security.MAX_BODY)
  const pattern = /(https?:\/\/[^\s<>"']+)/g
  let match
  while ((match = pattern.exec(text)) !== null) {
    const url = Security.safeHttpUrl(match[1].replace(/[.,;:!?)\]}'"]+$/, ""))
    if (!url || seen[url])
      continue
    seen[url] = true
    out.push(url)
  }
  return out.slice(0, Security.MAX_CODES)
}

function scan(summary, body) {
  const text = `${summary || ""}\n${body || ""}`
  const found = codes(text)
  const urls = links(text)
  return { code: found[0] || "", codes: found.join(" "), link: urls[0] || "" }
}

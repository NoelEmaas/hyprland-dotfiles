.pragma library
.import "Markup.js" as Markup

const CRITICAL = 2

function bypassesQuiet(row) {
  return Markup.isAnonymous(row && row.app) && Number(row.urgency) === CRITICAL
}

function deeds(row, senderActions) {
  const codes = String((row && (row.codes || row.code)) || "").split(" ").filter(Boolean)
  return [
    ...codes.map(value => ({ kind: "code", value, label: "" })),
    ...(senderActions || []).map(action => ({ kind: "action", value: String(action.id), label: String(action.text || "") }))
  ]
}

function isEphemeral(row) {
  return (row && row.transient === true) || Markup.isAnonymous(row && row.app)
}

function quietReason(row, doNotDisturb, fullscreen) {
  if (!doNotDisturb && !fullscreen)
    return ""
  if (bypassesQuiet(row) || String((row && row.code) || ""))
    return ""
  return doNotDisturb ? "silenced" : "fullscreen"
}

function summaryStartsWithGlyph(summary) {
  const text = String(summary || "").replace(/^\s+/, "")
  if (!text)
    return false
  const first = text.charCodeAt(0)
  let offset = first >= 0xd800 && first <= 0xdbff && text.length > 1 ? 2 : 1
  let spaces = 0
  while (offset < text.length && text.charAt(offset) === " ") {
    spaces++
    offset++
  }
  return spaces >= 2
}

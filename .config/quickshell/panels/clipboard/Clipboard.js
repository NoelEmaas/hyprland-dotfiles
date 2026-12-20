.pragma library
.import "../../core/Format.js" as Format

const icons = {
  text: "M4 6h16M4 12h16M4 18h10",
  code: "M4 17l6-5-6-5M12 19h8",
  link: "M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1",
  email: "M4 5h16a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zM3 7l9 6 9-6",
  file: "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6",
  image: "M5 3h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM8.5 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3zM21 15l-5-5L5 21",
  color: "M12 3a9 9 0 1 0 0 18c1 0 1.5-.7 1.5-1.5 0-.4-.2-.8-.4-1.1-.3-.3-.4-.7-.4-1.1 0-.8.7-1.5 1.5-1.5H16a5 5 0 0 0 5-5c0-4.4-4-7.8-9-7.8zM7.5 11.5h.01M10.5 7.5h.01M15.5 8.5h.01",
  pin: "M12 17v5M9 10.8V4h6v6.8l2.5 2.7V16h-11v-2.5z",
  layers: "M12 3l9 5-9 5-9-5zM3 13l9 5 9-5",
  clip: "M9 4h6a1 1 0 0 1 1 1v1H8V5a1 1 0 0 1 1-1zM8 5H6a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2",
  search: "M21 21l-4.3-4.3M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z"
}

const scopes = [
  { id: "", label: "All", icon: icons.layers },
  { id: "text", label: "Text", icon: icons.text },
  { id: "link", label: "Links", icon: icons.link },
  { id: "image", label: "Images", icon: icons.image },
  { id: "file", label: "Files", icon: icons.file }
]

const kindNames = { text: "Text", code: "Code", link: "Link", email: "Email", file: "File", image: "Image", color: "Color" }

const terminals = /^(foot|footclient|kitty|alacritty|ghostty|com\.mitchellh\.ghostty|org\.wezfurlong\.wezterm|wezterm|konsole|xterm|nvim|neovide|code|code-oss|cursor|zed|dev\.zed\.zed)$/i
const command = /^\s*(sudo|cd|git|ssh|scp|rsync|yay|pacman|npm|npx|pnpm|bun|cargo|python3?|systemctl|journalctl|hyprctl|curl|wget|docker|make|ls|cat|cp|mv|rm|mkdir|chmod|grep|rg|find|sed|awk|echo|export|\$)\b/
const binary = /^\[\[ binary data (.+?) (\w+) (\d+)x(\d+) \]\]$/
const colorText = /^(#[0-9a-f]{3}|#[0-9a-f]{4}|#[0-9a-f]{6}|#[0-9a-f]{8}|rgba?\([\d\s.,%\/]+\)|hsla?\([\d\s.,%deg\/]+\))$/i
const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

function parseList(raw) {
  return String(raw || "").split("\n").filter(line => /^\d+\t/.test(line)).map(line => {
    const tab = line.indexOf("\t")
    return { id: line.slice(0, tab), line, preview: line.slice(tab + 1) }
  })
}

function imageOf(preview) {
  const match = binary.exec(preview)
  return match ? { size: match[1], format: match[2].toLowerCase(), width: Number(match[3]), height: Number(match[4]) } : null
}

function filePaths(text) {
  const lines = String(text).split(/\r?\n/).map(line => line.trim()).filter(Boolean)
  if (lines.length === 0 || !lines.every(line => line.startsWith("file://")))
    return []
  return lines.map(line => {
    try {
      return decodeURIComponent(line.slice(7))
    } catch (error) {
      return line.slice(7)
    }
  })
}

function keyOf(preview) {
  return Qt.md5(preview)
}

function kindOf(preview, app) {
  if (imageOf(preview))
    return "image"
  if (filePaths(preview).length > 0)
    return "file"
  const text = preview.trim()
  if (colorText.test(text))
    return "color"
  if (/^https?:\/\/\S+$/i.test(text))
    return "link"
  if (/^[^\s@]+@[^\s@]+\.[a-z]{2,}$/i.test(text))
    return "email"
  if (terminals.test(app || "") || command.test(text))
    return "code"
  return "text"
}

function titleOf(preview, kind) {
  if (kind === "image")
    return "Image"
  if (kind === "file") {
    const paths = filePaths(preview)
    const name = paths[0].split("/").filter(Boolean).pop() || paths[0]
    return paths.length > 1 ? `${name} and ${paths.length - 1} more` : name
  }
  if (kind === "link")
    return preview.trim().replace(/^https?:\/\/(www\.)?/i, "").replace(/\/$/, "")
  return preview.replace(/\s+/g, " ").trim().slice(0, 240)
}

function dayStart(now) {
  return Format.dayStart(now * 1000) / 1000
}

function sectionOf(pinned, at, now) {
  if (pinned)
    return "Pinned"
  if (!at)
    return "Earlier"
  const today = dayStart(now)
  return at >= today ? "Today" : at >= today - 86400 ? "Yesterday" : "Earlier"
}

function ago(at, now) {
  if (!at)
    return ""
  const recent = Format.ago(at * 1000, now * 1000, { hours: "today" })
  if (recent)
    return recent
  const date = new Date(at * 1000)
  if (at >= dayStart(now) - 86400)
    return Format.clock(at * 1000)
  if (now - at < 6 * 86400)
    return days[date.getDay()]
  return `${months[date.getMonth()]} ${date.getDate()}`
}

function when(at, now) {
  if (!at)
    return ""
  const date = new Date(at * 1000)
  const today = dayStart(now)
  if (at >= today)
    return `Today ${Format.clock(at * 1000)}`
  if (at >= today - 86400)
    return `Yesterday ${Format.clock(at * 1000)}`
  return `${days[date.getDay()]} ${date.getDate()} ${months[date.getMonth()]} ${Format.clock(at * 1000)}`
}

function inScope(kind, scope) {
  if (!scope)
    return true
  if (scope === "text")
    return ["text", "code", "email", "color"].includes(kind)
  return kind === scope
}

function rowOf(entry, meta, now, cacheDir) {
  const info = meta[keyOf(entry.preview)] || {}
  const kind = kindOf(entry.preview, info.app)
  const image = imageOf(entry.preview)
  const extension = image ? (image.format === "jpeg" ? "jpg" : image.format) : ""
  return {
    id: entry.id,
    line: entry.line,
    preview: entry.preview,
    kind,
    title: titleOf(entry.preview, kind),
    app: String(info.app || ""),
    at: Number(info.at || 0),
    ago: ago(info.at, now),
    pinned: info.pinned === true,
    section: sectionOf(info.pinned === true, info.at, now),
    image,
    cache: image && cacheDir ? `${cacheDir}/${entry.id}.${extension}` : "",
    paths: kind === "file" ? filePaths(entry.preview) : []
  }
}

function build(entries, meta, query, scope, now, cacheDir) {
  const needle = query.trim().toLowerCase()
  const rows = entries
    .map(entry => rowOf(entry, meta, now, cacheDir))
    .filter(row => inScope(row.kind, scope))
    .filter(row => needle === "" || `${row.kind === "image" ? "image screenshot" : row.preview} ${row.app}`.toLowerCase().includes(needle))
  const rank = { Pinned: 0, Today: 1, Yesterday: 2, Earlier: 3 }
  return rows
    .map((row, order) => ({ row, order }))
    .sort((a, b) => rank[a.row.section] - rank[b.row.section] || a.order - b.order)
    .map(each => each.row)
}

function withHeaders(rows) {
  return rows.reduce((list, row, index) => {
    if (index === 0 || rows[index - 1].section !== row.section)
      list.push({ header: true, label: row.section, id: "header:" + row.section })
    list.push(row)
    return list
  }, [])
}

function openTarget(row) {
  if (!row)
    return ""
  if (row.kind === "link")
    return row.preview.trim()
  if (row.kind === "file" && row.paths.length === 1)
    return row.paths[0]
  if (row.kind === "image")
    return row.cache
  return ""
}

function stamped(meta, preview, now, app) {
  const key = keyOf(preview)
  const previous = meta[key] || {}
  return Object.assign({}, meta, { [key]: Object.assign({}, previous, { at: now, app: previous.app || app }) })
}

function pinToggled(meta, preview) {
  const key = keyOf(preview)
  const previous = meta[key] || {}
  return Object.assign({}, meta, { [key]: Object.assign({}, previous, { pinned: !previous.pinned }) })
}

function parseMeta(text) {
  try {
    const value = JSON.parse(text)
    return value && typeof value === "object" && !Array.isArray(value) ? value : {}
  } catch (error) {
    return {}
  }
}

function hashed(meta) {
  return Object.keys(meta).filter(key => /^[0-9a-f]{32}$/.test(key)).reduce((kept, key) => Object.assign(kept, { [key]: meta[key] }), {})
}

function pruned(meta, entries) {
  const alive = new Set(entries.map(entry => keyOf(entry.preview)))
  return Object.keys(meta).filter(key => alive.has(key)).reduce((kept, key) => Object.assign(kept, { [key]: meta[key] }), {})
}

function emptyText(total, query, scope) {
  if (total === 0)
    return { title: "Nothing copied yet", body: "Text and images you copy show up here, newest first." }
  if (query.trim() !== "")
    return { title: `No matches for “${query.trim()}”`, body: "Nothing in the history has that in it." }
  const label = (scopes.find(each => each.id === scope) || scopes[0]).label.toLowerCase()
  return { title: `No ${label} yet`, body: "Tab shows the other kinds." }
}

.pragma library
.import "Icons.js" as Icons
.import "../../core/Format.js" as Format

const day = 86400000
const shownFor = 12
const kinds = [
  { kind: "image", types: ["image/"], extensions: ["png", "jpg", "jpeg", "heic", "webp", "gif"] },
  { kind: "video", types: ["video/"], extensions: ["mov", "mp4", "mkv", "webm"] },
  { kind: "audio", types: ["audio/"], extensions: ["mp3", "m4a", "wav", "flac", "ogg"] },
  { kind: "pdf", types: ["application/pdf"], extensions: ["pdf"] },
  { kind: "archive", types: [], extensions: ["zip", "tar", "gz", "xz", "zst", "7z", "rar"] },
  { kind: "doc", types: ["text/"], extensions: ["txt", "md", "doc", "docx", "odt"] }
]
const icons = { image: Icons.image, video: Icons.video, audio: Icons.music, pdf: Icons.doc, archive: Icons.archive, doc: Icons.doc, text: Icons.message }
const tones = { image: "green", video: "magenta", audio: "cyan", pdf: "red", archive: "yellow", doc: "accent", text: "accent" }

function human(bytes) {
  return Format.bytes(bytes, { compact: true })
}

function daysBetween(then, now) {
  const start = new Date(then * 1000)
  const today = new Date(now * 1000)
  return Math.round((new Date(today.getFullYear(), today.getMonth(), today.getDate())
    - new Date(start.getFullYear(), start.getMonth(), start.getDate())) / day)
}

function ago(time, now) {
  const recent = Format.ago((Number(time) || 0) * 1000, now * 1000, { now: "just now", fresh: 45, suffix: " ago", round: Math.round, hours: "today" })
  if (recent)
    return recent
  const days = daysBetween(time, now)
  if (days === 1)
    return "yesterday"
  if (days < 7)
    return `${days} days ago`
  return Qt.formatDate(new Date(time * 1000), "d MMM")
}

function dayGroup(time, now) {
  const days = daysBetween(time, now)
  return days <= 0 ? "Today" : days === 1 ? "Yesterday" : "Earlier"
}

function extension(name) {
  const match = /\.([A-Za-z0-9]+)$/.exec(String(name || ""))
  return match ? match[1].toLowerCase() : ""
}

function kindOf(type, name) {
  const mime = String(type || "")
  const ext = extension(name)
  const found = kinds.find(entry => entry.types.some(prefix => mime.startsWith(prefix)) || entry.extensions.includes(ext))
  return found ? found.kind : "file"
}

function iconFor(kind) {
  return icons[kind] || Icons.file
}

function toneFor(kind) {
  return tones[kind] || ""
}

function fileUrl(path) {
  return "file://" + String(path).split("/").map(encodeURIComponent).join("/")
}

function dirOf(path) {
  const text = String(path)
  const index = text.lastIndexOf("/")
  return index > 0 ? text.slice(0, index) : "/"
}

function tilde(path, home) {
  const text = String(path || "")
  return home && text.startsWith(home) ? "~" + text.slice(home.length) : text
}

function isComputer(device) {
  return !!device && (device.deviceType === "desktop" || device.deviceType === "laptop")
}

function pickDevice(devices, target) {
  return devices.find(device => device.fingerprint === target && device.online)
    || devices.find(device => device.online)
    || null
}

function clipSummary(kind, text) {
  if (kind === "IMAGE")
    return "Image"
  if (kind === "FILES") {
    const count = parseInt(text) || 1
    return `${count} copied file${count === 1 ? "" : "s"}`
  }
  if (kind === "TEXT")
    return `“${text.slice(0, 60)}${text.length > 60 ? "…" : ""}”`
  if (kind === "EMPTY")
    return "Empty"
  return ""
}

function sendRows(state, clipboard, device, now) {
  const shot = state.screenshot
  const rows = [
    { kind: "clipboard", title: "Clipboard", sub: clipboard, icon: Icons.clipboard, tone: "accent", key: "↵", header: "Quick send" },
    {
      kind: "screenshot",
      title: "Latest screenshot",
      icon: Icons.camera,
      tone: "magenta",
      sub: shot ? `${shot.name} · ${ago(shot.time, now)}` : "No screenshots yet",
      path: shot ? shot.path : "",
      thumb: shot ? fileUrl(shot.path) : "",
      pickable: !!shot
    },
    { kind: "files", title: "Choose files…", sub: "Opens the file picker", icon: Icons.file, tone: "", key: "F" },
    {
      kind: "message",
      title: "Type a message…",
      sub: device ? `Shows on ${device.alias}, ready to copy` : "Shows on the device, ready to copy",
      icon: Icons.message,
      tone: "",
      key: "T"
    }
  ]
  const recent = (state.recent || []).map((file, index) => {
    const kind = kindOf(file.type, file.name)
    return {
      kind: "file",
      title: file.name,
      icon: iconFor(kind),
      tone: toneFor(kind),
      path: file.path,
      pickable: true,
      sub: `${human(file.size)} · Downloads · ${ago(file.time, now)}`,
      thumb: kind === "image" ? fileUrl(file.path) : "",
      header: index === 0 ? "Recent downloads" : "",
      headerRight: index === 0 ? "Space to pick several" : ""
    }
  })
  return rows.concat(recent)
}

function receivedRows(state, now) {
  let last = ""
  return (state.received || []).map(entry => {
    const group = dayGroup(entry.time, now)
    const isText = entry.kind === "text"
    const kind = isText ? "text" : kindOf(entry.type, entry.name)
    const row = {
      kind: isText ? "text" : "received",
      title: isText ? String(entry.text || "").replace(/\s+/g, " ") : entry.name,
      sub: `${isText ? "Message" : human(entry.size)} · ${entry.from} · ${ago(entry.time, now)}`,
      icon: iconFor(kind),
      tone: toneFor(kind),
      path: entry.path || "",
      text: entry.text || "",
      thumb: kind === "image" && entry.path ? fileUrl(entry.path) : "",
      header: group !== last ? group : ""
    }
    last = group
    return row
  })
}

function deviceRows(devices, now) {
  return devices.map((device, index) => ({
    kind: "device",
    title: device.alias,
    fingerprint: device.fingerprint,
    icon: isComputer(device) ? Icons.laptop : Icons.phone,
    tone: "",
    online: device.online === true,
    sub: (device.online ? "Online · " : `Last seen ${ago(device.seen, now)} · `) + device.ip + (device.trusted ? " · always accepted" : ""),
    header: index === 0 ? "Devices" : ""
  }))
}

function isLive(transfer) {
  return !!transfer && ["waiting", "sending", "receiving"].includes(transfer.state)
}

function isRecent(transfer, now) {
  return !!transfer && (isLive(transfer) || now - (transfer.ended || 0) < shownFor)
}

function isOutgoing(transfer) {
  return !!transfer && transfer.to !== undefined
}

function payloadName(transfer, outgoing, capitalized) {
  if (transfer.count !== 1)
    return `${transfer.count} files`
  if (!outgoing)
    return transfer.files[0].name
  if (transfer.text)
    return capitalized ? "Message" : "a message"
  return transfer.files[0]
}

function liveTitle(transfer) {
  if (!transfer)
    return ""
  const name = payloadName(transfer, isOutgoing(transfer), false)
  if (!isOutgoing(transfer))
    return `Receiving ${name} from ${transfer.from}`
  if (transfer.state === "waiting")
    return `Waiting for ${transfer.to} to accept ${name}`
  return `Sending ${name} to ${transfer.to}`
}

function liveDetail(transfer, destination) {
  if (!transfer)
    return ""
  if (!isOutgoing(transfer))
    return `To ${destination}`
  if (transfer.state === "waiting")
    return `Waiting for Accept in LocalSend on ${transfer.to}`
  return `Accepted on ${transfer.to}${transfer.current ? " · " + transfer.current : ""}`
}

function progressText(transfer, now) {
  if (!transfer || !transfer.total)
    return ""
  const elapsed = Math.max(0.5, now - (transfer.started || now))
  const rate = transfer.bytes / elapsed
  const left = rate > 0 ? Math.max(1, Math.round((transfer.total - transfer.bytes) / rate)) : 0
  const remaining = left && isLive(transfer) ? ` · ${left < 60 ? left + " s" : Math.round(left / 60) + " min"} left` : ""
  return `${human(transfer.bytes)} of ${human(transfer.total)}${remaining}`
}

function resultTitle(transfer) {
  if (!transfer)
    return ""
  const phase = transfer.state
  if (isOutgoing(transfer)) {
    if (phase === "done")
      return `Sent to ${transfer.to}`
    if (phase === "declined")
      return `${transfer.to} declined`
    if (phase === "cancelled")
      return "Send cancelled"
    return `Couldn’t send to ${transfer.to}`
  }
  if (phase === "done")
    return `Received from ${transfer.from}`
  if (phase === "declined")
    return `Declined from ${transfer.from}`
  return `Receiving from ${transfer.from} stopped`
}

function resultDetail(transfer, destination) {
  if (!transfer)
    return ""
  const good = transfer.state === "done"
  if (!good && transfer.error)
    return transfer.error
  if (isOutgoing(transfer))
    return transfer.text ? `“${transfer.text.slice(0, 80)}”` : transfer.files.slice(0, 3).join(", ")
  const names = (transfer.files || []).slice(0, 3).map(file => file.name).join(", ")
  return good ? `${names} · ${destination}` : names
}

function askTitle(incoming) {
  if (!incoming)
    return ""
  return `${incoming.from} wants to send ${incoming.count === 1 ? incoming.files[0].name : incoming.count + " files"}`
}

function askDetail(incoming, destination) {
  if (!incoming)
    return ""
  const names = incoming.count > 1
    ? " · " + incoming.files.slice(0, 3).map(file => file.name).join(", ") + (incoming.count > 3 ? "…" : "")
    : ""
  return `${human(incoming.total)} · to ${destination}${names}`
}

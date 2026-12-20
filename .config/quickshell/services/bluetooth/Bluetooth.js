.pragma library

const phrases = ["Untangling wires", "Streaming vikings", "Pairing mysteries", "Herding headsets", "Taming radios", "Summoning speakers", "Wrangling codecs", "Polishing packets"]

const glyphs = {
  mouse: "M12 3a6 6 0 0 0-6 6v6a6 6 0 0 0 12 0V9a6 6 0 0 0-6-6zM12 7v4",
  camera: "M4 7h3l2-3h6l2 3h3v13H4zM12 10a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7z",
  phone: "M7 2h10v20H7zM11 18h2",
  chevronDown: "M6 9l6 6 6-6"
}

const pendingLabels = {
  connecting: "Connecting…",
  disconnecting: "Disconnecting…",
  forgetting: "Forgetting…"
}

function deviceLabel(device) {
  return device ? String(device.deviceName || device.name || "").trim() : ""
}

function isUuidLike(text) {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(text)
    || /^[0-9a-f]{32}$/i.test(text)
    || /^0x[0-9a-f]{4,32}$/i.test(text)
}

function isAddressLike(text) {
  return /^([0-9a-f]{2}[:-]){5}[0-9a-f]{2}$/i.test(text)
}

function hasHumanName(device) {
  const label = deviceLabel(device)
  return label !== "" && !isUuidLike(label) && !isAddressLike(label)
}

function normalizedAddress(value) {
  return String(value || "").toLowerCase().replace(/[^0-9a-f]/g, "")
}

function rowKey(row) {
  return row ? row.groupKey || String(row.address || "").toLowerCase() : ""
}

function deviceRow(device) {
  return {
    address: device.address || "",
    name: deviceLabel(device),
    icon: device.icon ? String(device.icon) : "",
    connected: !!device.connected,
    paired: !!(device.paired || device.bonded || device.trusted),
    batteryAvailable: !!device.batteryAvailable,
    battery: device.battery || 0
  }
}

function byLabel(a, b) {
  return a.name.localeCompare(b.name)
}

function deviceLists(devices) {
  const unique = new Map()
  for (const device of devices) {
    if (!device || !hasHumanName(device))
      continue
    const row = deviceRow(device)
    const priority = row.connected ? 2 : row.paired ? 1 : 0
    const key = rowKey(row)
    const previous = unique.get(key)
    if (!previous || priority > previous.priority)
      unique.set(key, { row, priority })
  }
  const entries = [...unique.values()]
  const pick = priority => entries.filter(entry => entry.priority === priority).map(entry => entry.row).sort(byLabel)
  return { connected: pick(2), known: pick(1), discovered: pick(0) }
}

function discoveryRows(rows, expanded) {
  const groups = new Map()
  for (const row of rows)
    groups.set(row.name, [...(groups.get(row.name) || []), row])
  const result = []
  groups.forEach((members, label) => {
    const key = `group:${label}`
    const open = !!expanded[key]
    if (members.length === 1 && !open) {
      result.push(members[0])
      return
    }
    result.push({ name: label, groupKey: key, groupCount: members.length, expanded: open })
    if (open)
      members.slice().sort((a, b) => a.address.localeCompare(b.address))
        .forEach(row => result.push(Object.assign({}, row, { showAddress: true })))
  })
  return result
}

function withPending(pending, address, action) {
  const next = Object.assign({}, pending)
  if (action)
    next[address] = action
  else
    delete next[address]
  return next
}

function settledPending(pending, devices) {
  const next = Object.assign({}, pending)
  const connected = []
  for (const address of Object.keys(pending)) {
    const device = devices.find(each => each && each.address === address)
    const action = pending[address]
    const paired = device && (device.paired || device.bonded || device.trusted)
    const done = action === "connecting" ? device && device.connected
      : action === "disconnecting" ? device && !device.connected
      : !device || !paired
    if (!done)
      continue
    delete next[address]
    if (action === "connecting")
      connected.push(address)
  }
  return { pending: next, connected }
}

function pendingLabel(action) {
  return pendingLabels[action] || ""
}

function nodeText(node) {
  return [node.name, node.description, node.nickname].join(" ").toLowerCase()
}

function sinkMatches(node, address, label) {
  if (!node || !node.isSink || node.isStream)
    return false
  const text = nodeText(node)
  const wanted = normalizedAddress(address)
  if (wanted !== "" && normalizedAddress(text).includes(wanted))
    return true
  return label !== "" && text.includes(label.toLowerCase())
}

function deviceKind(iconName, icons) {
  const name = String(iconName || "").toLowerCase()
  const kinds = [
    [["headset"], icons.headphones, "Headset"],
    [["headphone"], icons.headphones, "Headphones"],
    [["audio", "speaker"], icons.speaker, "Speaker"],
    [["keyboard"], icons.keyboard, "Keyboard"],
    [["mouse"], glyphs.mouse, "Mouse"],
    [["gaming", "joystick"], icons.gamepad, "Controller"],
    [["phone"], glyphs.phone, "Phone"],
    [["computer", "laptop"], icons.laptop, "Computer"],
    [["display", "video"], icons.monitor, "Display"],
    [["tablet"], icons.pen, "Tablet"],
    [["camera"], glyphs.camera, "Camera"]
  ]
  const match = kinds.find(([words]) => words.some(word => name.includes(word)))
  return match ? { icon: match[1], label: match[2] } : { icon: icons.bluetooth, label: "" }
}

function summary(hasAdapter, enabled, connectedCount) {
  if (!hasAdapter)
    return "No adapter"
  if (!enabled)
    return "Turned off"
  return connectedCount === 1 ? "1 device connected" : `${connectedCount} devices connected`
}

function visibleAs(enabled, discoverable, name) {
  return enabled && discoverable && name ? `visible as “${name}”` : ""
}

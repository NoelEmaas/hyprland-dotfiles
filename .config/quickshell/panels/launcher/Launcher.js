.pragma library

const icons = {
  search: "M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM21 21l-4.3-4.3",
  grid: "M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z",
  palette: "M12 3a9 9 0 0 0 0 18c1 0 1.5-.7 1.5-1.5 0-.9-.8-1.3-.8-2.1 0-.8.7-1.4 1.5-1.4H16a5 5 0 0 0 5-5c0-4.4-4-8-9-8zM7.5 11h.01M10 7.5h.01M14.5 7.5h.01",
  camera: "M4 8h3l2-3h6l2 3h3a1 1 0 0 1 1 1v10a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1zM12 17a4 4 0 1 0 0-8 4 4 0 0 0 0 8z",
  sliders: "M4 6h9M17 6h3M4 12h3M11 12h9M4 18h11M19 18h1M15 4v4M9 10v4M17 16v4",
  keyboard: "M2 6h20v12H2zM6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10",
  power: "M12 3v9M6.3 6.3a8 8 0 1 0 11.4 0",
  layers: "M12 2L2 7l10 5 10-5zM2 17l10 5 10-5M2 12l10 5 10-5",
  check: "M5 12l5 5L20 7",
  updown: "M7 15l5 5 5-5M7 9l5-5 5 5",
  chevronUp: "M18 15l-6-6-6 6",
  region: "M4 8V5a1 1 0 0 1 1-1h3M16 4h3a1 1 0 0 1 1 1v3M20 16v3a1 1 0 0 1-1 1h-3M8 20H5a1 1 0 0 1-1-1v-3",
  window: "M3 5h18v14H3zM3 9h18",
  monitor: "M3 4h18v12H3zM8 20h8M12 16v4",
  dropper: "M14.5 4.5l5 5M17 2l5 5-3 3-5-5zM14 7l-9 9v3h3l9-9",
  moon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z",
  sun: "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4",
  coffee: "M17 8h1a4 4 0 1 1 0 8h-1M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4zM6 2v2M10 2v2M14 2v2",
  lock: "M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4",
  sleep: "M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z",
  logout: "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9",
  restart: "M20 12a8 8 0 1 1-2.34-5.66M20 4v5h-5",
  firmware: "M6 4h12v16H6zM9 8h6M9 12h6M9 16h3",
  kindTerminal: "M4 17l6-5-6-5M12 19h8",
  kindDesktop: "M3 5h18v14H3zM3 9h18M6.5 7h.01M9 7h.01",
  kindWeb: "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18M12 3c2.5 2.6 3.8 5.6 3.8 9s-1.3 6.4-3.8 9M12 3C9.5 5.6 8.2 8.6 8.2 12s1.3 6.4 3.8 9",
  kindAction: "M8 5.5v13l10-6.5z"
}

const sections = [
  { id: "apps", label: "Apps", icon: icons.grid },
  { id: "theme", label: "Theme", icon: icons.palette },
  { id: "capture", label: "Capture", icon: icons.camera },
  { id: "toggle", label: "Toggle", icon: icons.sliders },
  { id: "keybindings", label: "Keybindings", icon: icons.keyboard },
  { id: "system", label: "System", icon: icons.power }
]

const appKinds = [{ id: "desktop", label: "Desktop" }, { id: "web", label: "Web apps" }, { id: "terminal", label: "Terminal" }]

function sectionOf(id) {
  return sections.find(section => section.id === id) || null
}

function action(section, key, label, icon, command, extra) {
  return Object.assign({ id: `${section}.${key}`, section, kind: "action", label, icon, command, description: "", aliases: [] }, extra || {})
}

function actions(script) {
  return [
    action("capture", "region", "Screenshot region", icons.region, [script("screenshot.sh"), "region"], { aliases: ["screenshot", "capture", "area"] }),
    action("capture", "window", "Screenshot window", icons.window, [script("screenshot.sh"), "window"], { aliases: ["screenshot", "capture"] }),
    action("capture", "screen", "Screenshot screen", icons.monitor, [script("screenshot.sh"), "screen"], { aliases: ["screenshot", "capture", "display"] }),
    action("capture", "color", "Color", icons.dropper, ["sh", "-c", "pkill hyprpicker || hyprpicker -a"], { description: "Pick a color from the screen", aliases: ["picker", "hyprpicker"] }),
    action("toggle", "nightlight", "Night light", icons.moon, [script("nightlight.sh"), "toggle"], { description: "Warm the screen colors", aliases: ["hyprsunset", "nightlight"] }),
    action("toggle", "idle", "Stay awake", icons.coffee, [script("idle.sh"), "toggle"], { description: "Turn locking on idle on or off", aliases: ["idle", "inhibit", "caffeine"] }),
    action("system", "lock", "Lock", icons.lock, ["qs", "ipc", "call", "lock", "lock"]),
    action("system", "suspend", "Suspend", icons.sleep, ["systemctl", "suspend"], { aliases: ["sleep"] }),
    action("system", "logout", "Logout", icons.logout, ["hyprctl", "dispatch", "hl.dsp.exit()"], { aliases: ["exit"] }),
    action("system", "reboot", "Reboot", icons.restart, ["systemctl", "reboot"], {
      aliases: ["restart"],
      alt: { id: "system.firmware", label: "Reboot to firmware", icon: icons.firmware, command: ["systemctl", "reboot", "--firmware-setup"] }
    }),
    action("system", "shutdown", "Shutdown", icons.power, ["systemctl", "poweroff"], { aliases: ["poweroff"] })
  ]
}

function appKind(entry) {
  const exec = Array.from(entry.command || []).join(" ") || String(entry.execString || "")
  if (/--app=|webapp/.test(exec))
    return "web"
  return entry.runInTerminal ? "terminal" : "desktop"
}

function appRow(entry) {
  const kind = appKind(entry)
  return {
    id: "app:" + entry.id,
    section: "apps",
    kind: "app",
    label: String(entry.name || entry.id),
    description: String(entry.genericName || entry.comment || ""),
    icon: "",
    appIcon: String(entry.icon || ""),
    appKind: kind,
    aliases: [String(entry.genericName || ""), ...Array.from(entry.keywords || [])].filter(Boolean),
    entry
  }
}

function themeRows(raw, currentName, script) {
  const lines = String(raw || "").split("\n")
  const rows = []
  for (let at = 0; at + 1 < lines.length; at += 2) {
    const slug = lines[at].split("/").slice(-2, -1)[0] || ""
    if (!slug || slug === "templates")
      continue
    let values = {}
    try {
      values = JSON.parse(lines[at + 1]) || {}
    } catch (error) {
      continue
    }
    const label = String(values.name || slug)
    const light = values.mode === "light"
    rows.push({
      id: "theme." + slug,
      section: "theme",
      kind: "action",
      label,
      description: light ? "Light" : "Dark",
      icon: light ? icons.sun : icons.moon,
      checked: label === currentName,
      aliases: [slug],
      command: [script("theme-set.sh"), slug]
    })
  }
  return rows.sort((a, b) => a.label.localeCompare(b.label))
}

const modifierNames = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]]

function chordOf(bind) {
  const mods = modifierNames.filter(([mask]) => (bind.modmask & mask) !== 0).map(([, label]) => label)
  const key = String(bind.key || (bind.keycode ? "code:" + bind.keycode : "")).replace(/^XF86/, "")
  const named = key === key.toLowerCase() || key === key.toUpperCase() ? key.charAt(0).toUpperCase() + key.slice(1).toLowerCase() : key
  return [...mods, named].filter(Boolean)
}

function bindRows(raw) {
  let binds = []
  try {
    binds = JSON.parse(String(raw || "[]"))
  } catch (error) {
    return []
  }
  return (Array.isArray(binds) ? binds : [])
    .filter(bind => bind && bind.has_description && bind.description && !bind.mouse && !bind.submap)
    .map((bind, index) => ({
      id: "bind." + index,
      section: "keybindings",
      kind: "bind",
      label: String(bind.description),
      description: "",
      icon: "",
      chord: chordOf(bind),
      aliases: chordOf(bind)
    }))
}

function nameText(row) {
  return [row.label, ...(row.aliases || [])].join(" ").toLowerCase()
}

function matches(row, query) {
  const name = nameText(row)
  const words = String(row.description || "").toLowerCase().split(/\s+/)
  return query.split(/\s+/).filter(Boolean).every(term => name.includes(term) || words.includes(term))
}

function score(row, query) {
  const label = row.label.toLowerCase()
  const app = row.kind === "app"
  const words = label.split(/\s+/)
  let tier = 80
  if (label === query || (app && words.includes(query)))
    tier = 0
  else if (label.startsWith(query))
    tier = 10
  else if (app && words.some(word => word.startsWith(query)))
    tier = 12
  else if (label.includes(query))
    tier = 30
  else if (nameText(row).includes(query))
    tier = 40
  else
    tier = 60
  return tier - (app ? 5 : 0)
}

function header(key, label) {
  return { id: "header:" + key, kind: "header", label }
}

function searchRows(pool, query) {
  const found = pool
    .filter(row => matches(row, query))
    .map((row, order) => ({ row, rank: score(row, query), order }))
    .sort((a, b) => a.rank - b.rank || a.order - b.order)
    .map(each => each.row)
  if (found.length === 0)
    return []
  const [top, ...rest] = found
  const order = [...new Set(rest.map(row => row.section))]
  return [header("top", "Top result"), Object.assign({}, top, { top: true }),
    ...order.reduce((list, section) => list.concat([header(section, sectionOf(section).label)], rest.filter(row => row.section === section)), [])]
}

function byLabel(a, b) {
  return a.label.toLowerCase().localeCompare(b.label.toLowerCase()) || a.id.localeCompare(b.id)
}

function idleRows(apps, recent) {
  const recentRows = recent.length > 0 ? [header("recent", "Recent"), ...recent.slice(0, 4)] : []
  return [...recentRows, header("apps", "Apps"), ...[...apps].sort(byLabel)]
}

function buildRows(state) {
  const query = state.query.trim().toLowerCase()
  const scoped = state.scope !== ""
  const pool = scoped ? state.bySection[state.scope] || [] : ["apps", "theme", "capture", "toggle", "system"].reduce((list, id) => list.concat(state.bySection[id] || []), [])
  if (query !== "")
    return scoped ? pool.filter(row => matches(row, query)).sort((a, b) => score(a, query) - score(b, query)) : searchRows(pool, query)
  if (!scoped)
    return idleRows(state.bySection.apps || [], state.recent)
  if (state.scope === "apps")
    return pool.filter(row => state.appFilter === "all" || row.appKind === state.appFilter).sort(byLabel)
  return pool
}

function nextSelectable(rows, from, direction) {
  for (let at = from; at >= 0 && at < rows.length; at += direction) {
    if (rows[at].kind !== "header")
      return at
  }
  for (let at = from - direction; at >= 0 && at < rows.length; at -= direction) {
    if (rows[at].kind !== "header")
      return at
  }
  return -1
}

function kindIcon(row) {
  if (row.kind !== "app")
    return icons.kindAction
  return row.appKind === "web" ? icons.kindWeb : row.appKind === "terminal" ? icons.kindTerminal : icons.kindDesktop
}

function appChips(apps) {
  const present = appKinds.filter(kind => apps.some(row => row.appKind === kind.id))
  return present.length > 1 ? [{ id: "all", label: "All" }, ...present] : []
}

function rememberRecent(list, id) {
  return [id, ...list.filter(each => each !== id)].slice(0, 12)
}

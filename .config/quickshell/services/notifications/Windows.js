.pragma library

const BROWSER_CLASSES = /^(chrome|chromium|firefox|zen|brave|edge|vivaldi|helium)/
const BROWSER_SUFFIX = /\s*[-–—|]\s*(google chrome|chromium|mozilla firefox|firefox|zen browser|brave origin|brave|microsoft edge|vivaldi|helium)\s*$/
const GENERIC_LABELS = new Set(["www", "app", "web", "my", "m", "mail", "com", "org", "net", "io", "co", "dev", "ai", "so", "site", "uk"])

function fromToplevels(toplevels) {
  return toplevels.map(toplevel => toplevel.lastIpcObject || {}).filter(ipc => ipc.class).map(ipc => ({
    wmClass: String(ipc.class),
    title: String(ipc.title || ""),
    address: String(ipc.address || ""),
    pid: Number(ipc.pid || 0),
    focusOrder: Number(ipc.focusHistoryID !== undefined ? ipc.focusHistoryID : 9999)
  }))
}

function wordIn(text, word) {
  let at = text.indexOf(word)
  while (at >= 0) {
    const before = at === 0 ? "" : text.charAt(at - 1)
    const after = text.charAt(at + word.length)
    if (!/[a-z0-9]/.test(before) && !/[a-z0-9]/.test(after))
      return true
    at = text.indexOf(word, at + 1)
  }
  return false
}

function brandsOf(host) {
  const labels = String(host || "").toLowerCase().split(".")
  const out = []
  const telling = labels.find(label => label.length >= 4 && !GENERIC_LABELS.has(label))
  if (telling)
    out.push(telling)
  const registered = labels.length >= 2 ? labels[labels.length - 2] : ""
  if (registered.length >= 4 && !GENERIC_LABELS.has(registered) && !out.includes(registered))
    out.push(registered)
  return out
}

function byPid(windows, pid) {
  const wanted = Number(pid || 0)
  return wanted ? windows.find(window => window.pid === wanted) || null : null
}

function mostRecent(candidates) {
  return candidates.reduce((best, each) => !best || each.focusOrder < best.focusOrder ? each : best, null)
}

function forHost(windows, name) {
  const byClass = windows.filter(window => window.wmClass.toLowerCase().includes(name))
  if (byClass.length)
    return byClass
  for (const brand of brandsOf(name)) {
    const found = windows.filter(window => BROWSER_CLASSES.test(window.wmClass.toLowerCase())
      && wordIn(window.title.toLowerCase().replace(BROWSER_SUFFIX, ""), brand))
    if (found.length)
      return found
  }
  return []
}

function matchesApp(wmClass, slug, tail) {
  const lower = wmClass.toLowerCase()
  if (lower === slug)
    return true
  const dotted = "." + lower.replace(/[^a-z0-9]+/g, ".")
  if (tail && dotted.slice(-tail.length) === tail)
    return true
  if (!lower.startsWith("chrome-"))
    return false
  return lower.substring(7).split("__")[0].split(".").includes(slug)
}

function forSource(windows, source) {
  const name = String(source || "").toLowerCase()
  if (!name)
    return []
  if (name.indexOf(".") > 0)
    return forHost(windows, name)
  const slug = name.replace(/[^a-z0-9]+/g, "")
  if (slug.length < 4)
    return []
  const words = name.split(/[^a-z0-9]+/).filter(Boolean)
  const tail = words.length > 1 ? "." + words.join(".") : ""
  return windows.filter(window => matchesApp(window.wmClass, slug, tail))
}

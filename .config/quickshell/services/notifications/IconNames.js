.pragma library
.import "Security.js" as Security
.import "Markup.js" as Markup

const SITE_PREFIXES = ["www", "app", "web", "my", "m"]

function slug(text) {
  return String(text || "").slice(0, 256).toLowerCase()
    .replace(/[^a-z0-9._-]+/g, "-").replace(/^[-.]+|[-.]+$/g, "").slice(0, 100)
}

function unique(names) {
  return [...new Set(names.filter(Boolean))]
}

function siteNames(source) {
  const host = Security.canonicalHostname(String(source || ""))
  if (!host)
    return []
  const labels = host.split(".").filter(label => !SITE_PREFIXES.includes(label))
  const names = [host]
  if (labels.length >= 2)
    names.push(labels[labels.length - 2])
  if (labels.length)
    names.push(labels[0])
  return unique(names)
}

function candidates(row) {
  const entry = row || {}
  const site = String(entry.groupKey || "").startsWith("web:") ? siteNames(entry.source) : []
  const appIcon = String(entry.appIcon || "")
  const anonymous = Markup.isAnonymous(entry.app)
  const own = [appIcon, anonymous ? "" : String(entry.source || ""), anonymous ? "" : String(entry.app || "")]
  const themed = (site.length ? site : [appIcon]).concat(...own.map(name => [name, slug(name)]))
  return {
    themed: unique(themed.map(name => /^[A-Za-z0-9_][A-Za-z0-9_.-]{0,255}$/.test(name) ? name : "")),
    entries: unique(site.length ? [appIcon, own[2]] : own)
  }
}

function isSymbolic(source) {
  const text = String(source || "").split("?")[0]
  return /-symbolic$/.test(text) || text.includes("/symbolic/") || /-symbolic\.[A-Za-z]+$/.test(text)
}

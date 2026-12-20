.pragma library
.import "../../core/Format.js" as Format

const priorityNames = ["No priority", "Urgent", "High", "Medium", "Low"]
const statusOrder = ["unstarted", "started", "triage", "backlog", "completed", "canceled"]
const foldedTypes = ["backlog", "completed", "canceled"]
const groupings = ["status", "project", "priority"]
const day = 86400000

function find(list, id) {
  return (list || []).find(item => item.id === id) || null
}

function statesFor(meta, team) {
  return meta[team] ? meta[team].states : []
}

function stateOf(meta, issue, fallbackColor) {
  return find(statesFor(meta, issue.team), issue.st)
    || { id: "", name: "Unknown", type: "unstarted", color: fallbackColor, pos: 0 }
}

function projectOf(meta, issue) {
  return issue.proj && meta[issue.team] ? find(meta[issue.team].projects, issue.proj) : null
}

function isOpen(meta, issue) {
  const type = stateOf(meta, issue, "").type
  return type !== "completed" && type !== "canceled"
}

function priorityRank(priority) {
  return priority === 0 ? 5 : priority
}

function byPriority(a, b) {
  return priorityRank(a.p) - priorityRank(b.p) || a.so - b.so
}

function byStatus(meta) {
  return (a, b) => {
    const sa = stateOf(meta, a, "")
    const sb = stateOf(meta, b, "")
    return statusOrder.indexOf(sa.type) - statusOrder.indexOf(sb.type) || sa.pos - sb.pos || byPriority(a, b)
  }
}

function matches(issue, query) {
  return String(issue.title || "").toLowerCase().includes(query) || String(issue.key || "").toLowerCase().includes(query)
}

function groupByStatus(issues, meta, unfolded, fallbackColor) {
  const groups = {}
  for (const issue of issues) {
    const state = stateOf(meta, issue, fallbackColor)
    const key = "s:" + state.type + "/" + state.name
    groups[key] = groups[key] || { key, kind: "status", title: state.name, state, issues: [] }
    groups[key].issues.push(issue)
  }
  return Object.values(groups)
    .sort((a, b) => statusOrder.indexOf(a.state.type) - statusOrder.indexOf(b.state.type) || a.state.pos - b.state.pos)
    .map(group => {
      const finished = group.state.type === "completed" || group.state.type === "canceled"
      group.issues.sort(finished ? (a, b) => (a.done < b.done ? 1 : -1) : byPriority)
      group.folded = foldedTypes.includes(group.state.type) && !unfolded[group.key]
      return group
    })
}

function groupByPriority(issues) {
  return [1, 2, 3, 4, 0]
    .map(priority => ({
      key: "p:" + priority,
      kind: "priority",
      title: priorityNames[priority],
      prio: priority,
      issues: issues.filter(issue => issue.p === priority).sort(byPriority),
      folded: false
    }))
    .filter(group => group.issues.length > 0)
}

function groupByProject(issues, meta, unfolded) {
  const projects = {}
  const loose = []
  for (const issue of issues) {
    const project = projectOf(meta, issue)
    if (!project) {
      loose.push(issue)
      continue
    }
    projects[project.id] = projects[project.id] || { key: "j:" + project.id, kind: "project", title: project.name, project, issues: [], folded: false }
    projects[project.id].issues.push(issue)
  }
  const groups = Object.values(projects).sort((a, b) => a.title.localeCompare(b.title))
  groups.forEach(group => group.issues.sort(byPriority))
  if (loose.length > 0)
    groups.push({ key: "j:none", kind: "noproject", title: "No project", issues: loose.sort(byPriority), folded: !unfolded["j:none"] })
  return groups
}

function groupIssues(issues, meta, groupBy, unfolded, fallbackColor) {
  if (groupBy === "status")
    return groupByStatus(issues, meta, unfolded, fallbackColor)
  const open = issues.filter(issue => isOpen(meta, issue))
  return groupBy === "priority" ? groupByPriority(open) : groupByProject(open, meta, unfolded)
}

function searchGroups(issues, meta, query, far) {
  const here = issues.filter(issue => matches(issue, query)).sort(byStatus(meta))
  const groups = [{ key: "q:here", kind: "search", title: "In this list", issues: here, folded: false }]
  if (far && far.query === query) {
    const seen = new Set(here.map(issue => issue.id))
    groups.push({
      key: "q:far",
      kind: "far",
      title: "Elsewhere in Linear",
      issues: (far.issues || []).filter(issue => !seen.has(issue.id)),
      folded: false,
      busy: far.busy,
      failed: far.failed
    })
  }
  return groups
}

function navigation(groups, offerSearchAll) {
  const stops = []
  groups.forEach((group, g) => {
    if (group.folded)
      stops.push({ g, i: -1, group })
    else
      group.issues.forEach((issue, i) => stops.push({ g, i, issue }))
  })
  if (offerSearchAll)
    stops.push({ g: -2, i: -1, everywhere: true })
  return stops
}

function inboxNavigation(inbox) {
  return inbox.map((note, i) => ({ g: -1, i, note }))
}

function teamRows(teams, query) {
  const q = query.trim().toLowerCase()
  const rows = !q || "all teams".includes(q) ? [{ id: "all", name: "All teams", key: "", member: true, all: true }] : []
  return rows.concat(teams.filter(team => !q || team.name.toLowerCase().includes(q) || team.key.toLowerCase().includes(q)))
}

function nextGrouping(current) {
  return groupings[(groupings.indexOf(current) + 1) % groupings.length]
}

function isGrouping(value) {
  return groupings.includes(value)
}

function shortDate(date, locale) {
  return locale.toString(date, "MMM d")
}

function ago(iso, now, locale) {
  const time = Date.parse(iso || "")
  if (isNaN(time))
    return ""
  const recent = Format.ago(time, now, { hours: "day" })
  if (recent)
    return recent
  if (now - time < 7 * day)
    return locale.dayName(new Date(time).getDay(), 1)
  return shortDate(new Date(time), locale)
}

function dueText(value, now, locale) {
  if (!value)
    return ""
  const [year, month, date] = value.split("-").map(Number)
  const due = new Date(year, month - 1, date)
  const today = new Date(now)
  today.setHours(0, 0, 0, 0)
  const offset = Math.round((due - today) / day)
  return { "0": "Today", "1": "Tomorrow", "-1": "Yesterday" }[offset] || shortDate(due, locale)
}

function cycleText(cycle, now) {
  if (!cycle)
    return ""
  const left = Math.ceil((Date.parse(cycle.ends) - now) / day)
  const remaining = left > 1 ? left + " days left" : left === 1 ? "1 day left" : "ends today"
  return `${cycle.name || "Cycle " + cycle.number} · ${Math.round(cycle.progress * 100)}% · ${remaining}`
}

function healthOf(project) {
  return { onTrack: "On track", atRisk: "At risk" }[project.health] || "Off track"
}

function isLinearUrl(url) {
  return /^https:\/\/(linear\.app|github\.com)\/[^\s]{0,600}$/.test(url || "")
}

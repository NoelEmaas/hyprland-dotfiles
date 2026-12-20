.pragma library
.import "../../core/Format.js" as Format

const methods = ["squash", "merge", "rebase"]
const methodLabels = { squash: "Squash", merge: "Merge commit", rebase: "Rebase" }
const tabs = [{ id: "open", label: "Open" }, { id: "mine", label: "Mine" }, { id: "review", label: "To review" }, { id: "closed", label: "Closed" }]
const checkOrder = [
  ["fail", "failing check", "failing checks"],
  ["run", "running check", "running checks"],
  ["queued", "queued check", "queued checks"],
  ["cancel", "cancelled check", "cancelled checks"],
  ["skip", "skipped check", "skipped checks"],
  ["pass", "successful check", "successful checks"]
]
const day = 86400

function isRepo(value) {
  return typeof value === "string" && /^[A-Za-z0-9_.-]{1,100}\/[A-Za-z0-9_.-]{1,100}$/.test(value)
}

function isMethod(value) {
  return methods.includes(value)
}

function isWebUrl(url) {
  return /^https:\/\/[A-Za-z0-9.-]{1,200}(\/[^\s\x00-\x1f\x7f]{0,600})?$/.test(String(url || ""))
}

function isJobUrl(url) {
  return /^https:\/\/github\.com\/[^?#]+\/actions\/runs\/[0-9]+\/job\/[0-9]+$/.test(url)
}

function counts(pr) {
  const tally = { pass: 0, fail: 0, run: 0, queued: 0, skip: 0, cancel: 0, total: 0, running: 0 }
  for (const check of (pr && pr.checks) || []) {
    if (tally[check.state] !== undefined)
      tally[check.state]++
    tally.total++
  }
  tally.running = tally.run + tally.queued
  return tally
}

function timeOf(iso) {
  const time = Date.parse(iso || "")
  return isNaN(time) ? NaN : time
}

function duration(ms) {
  if (isNaN(ms) || ms < 0)
    return ""
  const seconds = Math.round(ms / 1000)
  if (seconds < 60)
    return `${seconds}s`
  const minutes = Math.floor(seconds / 60)
  if (minutes < 60)
    return `${minutes}m ${seconds % 60}s`
  return `${Math.floor(minutes / 60)}h ${minutes % 60}m`
}

function ago(time, now) {
  if (isNaN(time))
    return ""
  const recent = Format.ago(time, now, { now: "just now", suffix: " ago", hours: "day" })
  if (recent)
    return recent
  const seconds = Math.max(0, (now - time) / 1000)
  if (seconds < day * 30)
    return `${Math.floor(seconds / day)} d ago`
  if (seconds < day * 365)
    return `${Math.floor(seconds / (day * 30))} mo ago`
  return `${Math.floor(seconds / (day * 365))} y ago`
}

function checkName(check) {
  return (check.workflow ? check.workflow + " / " : "") + check.name
}

function checkStatus(check, now) {
  const took = duration(timeOf(check.completed) - timeOf(check.started))
  if (check.state === "pass")
    return took ? "Successful in " + took : "Successful"
  if (check.state === "fail")
    return took ? "Failing after " + took : "Failed"
  if (check.state === "cancel")
    return took ? "Cancelled after " + took : "Cancelled"
  if (check.state === "skip")
    return "Skipped"
  if (check.state === "queued")
    return "Queued"
  if (check.kind === "status")
    return check.note ? check.note : "Pending"
  const ran = duration(now - timeOf(check.started))
  return ran ? "Running for " + ran : "Running"
}

function stateTone(state) {
  return ({ pass: "green", fail: "red", run: "accent", queued: "yellow" })[state] || "faint"
}

function summaryKind(tally) {
  return !tally.total ? "skip" : tally.fail ? "fail" : tally.running ? "run" : "pass"
}

function readiness(pr, now) {
  const tally = counts(pr)
  const done = []
  if (tally.fail)
    done.push(tally.fail + " failing")
  if (tally.running)
    done.push(tally.running + " running")
  if (tally.skip + tally.cancel)
    done.push((tally.skip + tally.cancel) + " skipped")
  if (tally.pass)
    done.push(tally.pass + " successful")
  const disc = (title, sub, icon, tone) => ({ title, sub, ring: false, disc: icon, tone })
  let result
  if (pr.mergeable === "CONFLICTING")
    result = disc("This branch has conflicts", "Resolve them against " + pr.base + " first", "x", "red")
  else if (tally.fail)
    result = { title: "Some checks were not successful", sub: done.join(", "), ring: true }
  else if (tally.running)
    result = {
      title: "Checks are running",
      sub: `${tally.total - tally.running} of ${tally.total} done` + (pr.pushed ? " · pushed " + ago(timeOf(pr.pushed), now) : ""),
      ring: true
    }
  else if ((pr.changes || []).length)
    result = disc("Changes requested", "by " + pr.changes.join(", "), "dash", "yellow")
  else if (pr.review === "REVIEW_REQUIRED")
    result = disc("Review required", (pr.requested || []).length ? "Waiting on " + pr.requested.slice(0, 3).join(", ") : "An approving review is needed", "dash", "yellow")
  else if (pr.draft)
    result = disc("Still a draft", "Mark it ready for review when it is", "dash", "faint")
  else if (pr.mergeState === "BEHIND")
    result = disc("Behind " + pr.base, "Update the branch on GitHub first", "dash", "yellow")
  else if (pr.mergeState === "BLOCKED")
    result = disc("Merging is blocked", "A rule on " + pr.base + " stops it; GitHub says which", "dash", "yellow")
  else {
    const bits = []
    if ((pr.approved || []).length)
      bits.push("Approved by " + pr.approved.slice(0, 2).join(", "))
    bits.push(tally.total ? tally.pass + " successful checks" : "no checks", "no conflicts")
    result = disc("Ready to merge", bits.join(" · "), "check", "green")
  }
  if (result.ring && !tally.total)
    return disc(result.title, result.sub, "dash", "faint")
  return result
}

function checkParts(tally) {
  return [
    { size: tally.pass, tone: "green" },
    { size: tally.skip + tally.cancel, tone: "faint" },
    { size: tally.run, tone: "accent" },
    { size: tally.queued, tone: "yellow" },
    { size: tally.fail, tone: "red" }
  ].filter(part => part.size > 0)
}

function ringParts(pr) {
  const tally = counts(pr)
  return tally.total ? checkParts(tally).map(part => ({ size: part.size / tally.total, tone: part.tone })) : []
}

function stripCells(pr) {
  const tally = counts(pr)
  const whole = tone => [{ size: 1, tone }]
  const approvals = (pr.approved || []).length
  const checks = {
    label: "Checks",
    value: !tally.total ? "none" : tally.fail ? tally.fail + " failing" : tally.running ? `${tally.total - tally.running} of ${tally.total}` : "all passed",
    parts: tally.total ? checkParts(tally) : whole("track")
  }
  const reviews = (pr.changes || []).length ? { value: "changes requested", parts: whole("red") }
    : pr.review === "APPROVED" ? { value: approvals + " approved", parts: whole("green") }
    : pr.review === "REVIEW_REQUIRED" ? { value: "approval needed", parts: whole("yellow") }
    : approvals ? { value: approvals + " approved", parts: whole("green") }
    : { value: pr.draft ? "none yet, draft" : "not required", parts: whole("track") }
  const conflicts = pr.mergeable === "CONFLICTING" ? { value: "with " + pr.base, parts: whole("red") }
    : pr.mergeable === "MERGEABLE" ? { value: "none", parts: whole("green") }
    : { value: "checking", parts: whole("track") }
  return [checks, Object.assign({ label: "Reviews" }, reviews), Object.assign({ label: "Conflicts" }, conflicts)]
}

function mergePlan(pr, repo) {
  const tally = counts(pr)
  const refuse = why => ({ ok: false, auto: false, why })
  if (!repo || repo.write !== true)
    return refuse("You can’t merge in this repo")
  if (pr.draft)
    return refuse("It’s a draft: D marks it ready first")
  if (pr.mergeable === "CONFLICTING")
    return refuse("It has conflicts with " + pr.base)
  if (tally.fail)
    return refuse("Some checks failed")
  if ((repo.methods || []).length === 0)
    return refuse("The repo allows no merge method")
  const clean = ["CLEAN", "HAS_HOOKS", "UNSTABLE"].includes(pr.mergeState)
  if (clean && !tally.running)
    return { ok: true, auto: false, why: "" }
  if (repo.autoMerge && (tally.running || pr.mergeState === "BLOCKED") && !pr.auto)
    return { ok: true, auto: true, why: "" }
  if (pr.auto)
    return refuse("Auto-merge is already on")
  if (tally.running)
    return refuse("Checks are still running")
  if (pr.mergeState === "BEHIND")
    return refuse("It’s behind " + pr.base)
  if (pr.mergeState === "UNKNOWN")
    return refuse("GitHub is still working it out; R refreshes")
  return refuse("GitHub won’t merge it yet")
}

function checkRows(pr, showAll) {
  const list = (pr && pr.checks) || []
  const tally = counts(pr)
  const rows = []
  let nav = 0
  for (const [state, one, many] of checkOrder) {
    const items = list.filter(check => check.state === state)
      .sort((a, b) => checkName(a).localeCompare(checkName(b), undefined, { numeric: true }))
    if (!items.length)
      continue
    const folded = state === "pass" && (tally.fail > 0 || items.length > 8) && !showAll
    rows.push({ type: "group", label: items.length + " " + (items.length === 1 ? one : many), folded })
    if (!folded)
      items.forEach((check, i) => rows.push({ type: "check", check, nav: nav++, first: i === 0 }))
  }
  return rows
}

function checkStops(pr, showAll) {
  return checkRows(pr, showAll).filter(row => row.type === "check")
}

function inTab(pr, tab) {
  return tab === "open" || (tab === "mine" ? pr.mine : pr.reviewMe && !pr.mine)
}

function pullList(repo, tab, justMerged) {
  if (!repo)
    return []
  if (tab === "closed")
    return repo.closed.slice(0, 60)
  const merged = Object.values(justMerged).filter(pr => tab === "open" || (tab === "mine" && pr.mine))
  const open = repo.open.filter(pr => inTab(pr, tab) && !justMerged[pr.n])
  return merged.concat(open).slice(0, 60)
}

function tabCount(repo, id) {
  if (!repo)
    return ""
  if (id === "open")
    return repo.openCount
  if (id === "closed")
    return repo.closedCount
  return repo.open.filter(pr => inTab(pr, id)).length
}

function subline(pr, viewer, expanded, merging, now) {
  const bits = ["#" + pr.n, pr.author === viewer ? "you" : pr.author]
  if (pr.state === "merged")
    bits.push(merging ? "merged into " + pr.base + " just now" : "merged " + ago(timeOf(pr.merged), now))
  else if (pr.state === "closed")
    bits.push("closed " + ago(timeOf(pr.closed), now))
  else {
    if (pr.draft)
      bits.push("draft")
    bits.push(expanded ? pr.head + " → " + pr.base : ago(timeOf(pr.updated), now))
    if ((pr.changes || []).length)
      bits.push("changes requested")
    else if (pr.review === "APPROVED")
      bits.push("approved")
    else if (pr.reviewMe)
      bits.push("review requested")
    if (pr.auto)
      bits.push("auto-merge on")
  }
  return bits.join(" · ")
}

function badge(repo, error) {
  if (error && !repo)
    return { text: "Offline", tone: "red", spin: false }
  if (!repo)
    return null
  let running = 0
  let failing = 0
  for (const pr of repo.open) {
    const tally = counts(pr)
    if (tally.running)
      running++
    else if (tally.fail)
      failing++
  }
  if (running)
    return { text: running + " running", tone: "accent", spin: true }
  if (failing)
    return { text: failing + " failing", tone: "red", spin: false }
  return repo.open.length ? { text: "All green", tone: "green", spin: false } : null
}

function headerLine(repo, error) {
  if (!repo)
    return error ? error : "Loading…"
  const mine = repo.open.filter(pr => pr.mine).length
  const waiting = repo.open.filter(pr => pr.reviewMe && !pr.mine).length
  return `${repo.openCount} open · ${mine} yours · ${waiting} waiting on you`
}

function emptyText(tab, name) {
  return ({
    mine: "You have no open pull requests here",
    review: "Nobody is waiting on your review",
    closed: "Nothing merged or closed in the last 24 hours"
  })[tab] || "No open pull requests in " + name
}

function repoRows(repos, query, visits) {
  const q = query.trim().toLowerCase()
  return repos
    .filter(repo => !q || repo.repo.toLowerCase().includes(q))
    .sort((a, b) => {
      const activeA = String(a.active || "")
      const activeB = String(b.active || "")
      if (activeA !== activeB)
        return activeB.localeCompare(activeA)
      const visitsA = visits[a.repo] || 0
      const visitsB = visits[b.repo] || 0
      if (visitsA !== visitsB)
        return visitsB - visitsA
      if (q && (a.open > 0) !== (b.open > 0))
        return a.open > 0 ? -1 : 1
      return String(b.pushed).localeCompare(String(a.pushed))
    })
    .slice(0, q ? 40 : 5)
}

function repoNote(repo, viewing, now) {
  return (viewing ? "viewing now · " : "")
    + (repo.active ? "you were active " + ago(timeOf(repo.active), now) : "pushed " + ago(timeOf(repo.pushed), now))
    + (repo.private ? " · private" : "")
}

function countVisit(visits, repo) {
  const next = Object.assign({}, visits, { [repo]: (visits[repo] || 0) + 1 })
  const kept = {}
  Object.keys(next).sort((a, b) => next[b] - next[a]).slice(0, 50).forEach(key => kept[key] = next[key])
  return kept
}

function readSaved(text) {
  const value = JSON.parse(text) || {}
  const visits = {}
  if (value.visits && typeof value.visits === "object")
    Object.keys(value.visits).filter(isRepo).slice(0, 60)
      .forEach(key => visits[key] = Math.max(0, Math.min(100000, Number(value.visits[key]) || 0)))
  return { repo: isRepo(value.repo) ? value.repo : "", visits, method: isMethod(value.method) ? value.method : "squash" }
}

function commitTitle(pr, method) {
  return method === "merge" ? `Merge pull request #${pr.n} from ${pr.headOwner}/${pr.head}` : `${pr.title} (#${pr.n})`
}

function mergeNote(pr, method, auto) {
  const commits = pr.commits || 1
  if (auto)
    return "GitHub merges it when it can · turn it off on GitHub"
  if (method === "squash")
    return (commits === 1 ? "1 commit" : commits + " commits squashed into one") + " · this can’t be undone"
  if (method === "rebase")
    return (commits === 1 ? "1 commit" : commits + " commits") + " replayed onto " + pr.base + " · this can’t be undone"
  return "a merge commit on " + pr.base + " · this can’t be undone"
}

function watchResult(pr) {
  const tally = counts(pr)
  if (pr.state === "open" && tally.running > 0)
    return ""
  return pr.state !== "open" ? "It was " + pr.state
    : tally.fail ? `${tally.fail} of ${tally.total} checks failed` : `All ${tally.total} checks passed`
}

function markup(text) {
  return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
}

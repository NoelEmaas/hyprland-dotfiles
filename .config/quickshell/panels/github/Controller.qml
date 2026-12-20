import QtQuick
import Quickshell
import qs.core
import qs.ui
import "Github.js" as Github

Item {
  id: root

  readonly property int side: Style.space.panel
  readonly property int rowHeight: 54
  readonly property alias store: store
  readonly property alias flash: flash

  property bool opened: false
  property double now: Date.now()

  property string tab: "open"
  property int sel: 0
  property int openN: -1
  property int checkSel: -1
  property string mode: "checks"
  property bool showAll: false
  property var justMerged: ({})

  property bool picking: false
  property int pickSel: 0
  property string query: ""

  property string method: "squash"
  property string commitTitle: ""
  property bool mergeAuto: false
  property bool deleteBranch: true
  property bool closeDelete: false
  property string formFocus: "method"

  readonly property var tabs: Github.tabs
  readonly property var repo: store.repoData
  readonly property string viewer: repo ? repo.viewer : ""
  readonly property var pulls: Github.pullList(repo, tab, justMerged)
  readonly property var current: pulls[sel] || null
  readonly property var openPr: pulls.find(pr => pr.n === openN) || null
  readonly property var checkStops: openPr ? Github.checkStops(openPr, showAll) : []
  readonly property var selCheck: checkSel >= 0 && checkStops[checkSel] ? checkStops[checkSel].check : null
  readonly property bool canOpen: current !== null && current.state === "open" && !justMerged[current.n]
  readonly property var repoRows: Github.repoRows(store.repos, query, store.saved.visits || {})
  readonly property var badge: Github.badge(repo, store.error)
  readonly property string subtitle: picking ? "Choose a repository" : Github.headerLine(repo, store.error)
  readonly property string status: store.busy ? "Working…" : store.watchCount > 0 ? "Watching " + store.watchCount : ""
  readonly property var hints: {
    const hint = (key, label) => ({ key, label })
    if (picking)
      return [hint("↵", "View repo"), hint("Esc", "Back")]
    if (mode === "merge")
      return [hint("↵", mergeAuto ? "Merge when ready" : "Merge"), hint("Tab", "Next field"), hint("Esc", "Cancel")]
    if (mode === "close")
      return [hint("↵", "Close it"), hint("B", "Branch"), hint("Esc", "Keep open")]
    const list = [hint("↵", selCheck ? "Log" : canOpen ? (current.n === openN ? "Fold" : "Open") : "On GitHub")]
    if (canOpen || selCheck)
      list.push(hint("O", "On GitHub"))
    if (current && current.state === "open")
      list.push(hint("M", "Merge"), hint("X", "Close"))
    if (current && current.state === "closed")
      list.push(hint("⇧O", "Reopen"))
    if (current)
      list.push(hint("Y", "Copy link"))
    list.push(hint("Tab", "Tabs"), hint("/", "Repo"))
    return list
  }

  signal closeRequested()
  signal focusRequested()
  signal keysFocusRequested()
  signal revealRequested()
  signal scrollTopRequested()
  signal searchClearRequested()
  signal repoRevealRequested()
  signal repoScrollTopRequested()

  function open() {
    opened = true
    now = Date.now()
    mode = "checks"
    checkSel = -1
    if (store.repo === "")
      openPicker()
    else {
      picking = false
      store.refresh()
    }
    Qt.callLater(refocus)
  }

  function close() {
    opened = false
    justMerged = {}
  }

  function dismiss() {
    closeRequested()
  }

  function refocus() {
    focusRequested()
  }

  function focusKeys() {
    keysFocusRequested()
  }

  function setTab(id) {
    tab = id
    sel = 0
    openN = -1
    checkSel = -1
    mode = "checks"
    scrollTopRequested()
  }

  function nextTab(delta) {
    const index = tabs.findIndex(item => item.id === tab)
    setTab(tabs[(index + delta + tabs.length) % tabs.length].id)
  }

  function move(delta) {
    if (mode !== "checks" || pulls.length === 0)
      return
    const onOpen = current && current.n === openN
    if (delta > 0) {
      if (onOpen && checkSel < checkStops.length - 1)
        checkSel++
      else if (sel < pulls.length - 1) {
        sel++
        checkSel = -1
      }
    } else if (onOpen && checkSel >= 0) {
      checkSel--
    } else if (sel > 0) {
      sel--
      checkSel = current && current.n === openN ? checkStops.length - 1 : -1
    }
    revealRequested()
  }

  function toggleOpen() {
    const pr = current
    if (!pr)
      return
    if (!canOpen) {
      openUrl(pr.url)
      return
    }
    showAll = false
    openN = openN === pr.n ? -1 : pr.n
    checkSel = -1
    mode = "checks"
    revealRequested()
  }

  function select(index) {
    if (mode !== "checks")
      return
    sel = index
    checkSel = -1
    focusKeys()
    toggleOpen()
  }

  function selectCheck(index, navIndex) {
    sel = index
    checkSel = navIndex
    focusKeys()
  }

  function openUrl(url) {
    if (!/^https:\/\//.test(String(url || "")))
      return
    store.openUrl(url)
    dismiss()
  }

  function copy(text, what) {
    Quickshell.execDetached(["wl-copy", "--", text])
    flash.show("Copied " + what)
  }

  function copyBranch() {
    if (current && current.head)
      copy(current.head, current.head)
  }

  function copyLink() {
    const pr = current
    if (!pr)
      return
    const check = selCheck
    let url = String((check ? check.url : pr.url) || "")
    if (!Github.isWebUrl(url)) {
      flash.show("No link for that", true)
      return
    }
    if (check && Github.isJobUrl(url))
      url += "?pr=" + pr.n
    copy(url, check ? "the link to " + Github.checkName(check) : "the link to #" + pr.n)
  }

  function openLog() {
    const check = selCheck || (openPr ? (openPr.checks || []).find(item => item.state === "fail") || null : null)
    if (check)
      openUrl(check.url)
    else
      flash.show("Open a pull request’s checks first")
  }

  function isActionable(pr) {
    return pr && pr.state === "open" && !justMerged[pr.n]
  }

  function toggleDraft() {
    const pr = current
    if (!isActionable(pr))
      return
    if (!pr.canUpdate) {
      flash.show("You can’t change this one", true)
      return
    }
    store.act([pr.draft ? "ready" : "draft", store.repo, String(pr.n)], pr.draft ? `#${pr.n} is ready for review` : `#${pr.n} is a draft again`)
  }

  function rerunFailed() {
    const pr = openPr || current
    if (!pr || pr.state !== "open")
      return
    const runs = [...new Set((pr.checks || []).filter(check => check.state === "fail" && check.run).map(check => check.run))]
    if (runs.length === 0) {
      flash.show("No failed workflow runs to rerun")
      return
    }
    if (!store.canWrite) {
      flash.show("You can’t rerun checks in this repo", true)
      return
    }
    runs.forEach((run, i) => store.act(["rerun", store.repo, String(run)], i === runs.length - 1 ? "Rerunning the failed checks" : ""))
  }

  function startMerge() {
    const pr = current
    if (!isActionable(pr))
      return
    const plan = Github.mergePlan(pr, repo)
    if (!plan.ok) {
      flash.show(plan.why, true)
      return
    }
    openN = pr.n
    checkSel = -1
    method = repo.methods.includes(store.saved.method) ? store.saved.method : repo.methods[0]
    mergeAuto = plan.auto
    deleteBranch = repo.deleteOnMerge || pr.headOwner === repo.owner
    formFocus = "method"
    mode = "merge"
    commitTitle = Github.commitTitle(pr, method)
    revealRequested()
  }

  function confirmMerge() {
    const pr = openPr
    if (!pr)
      return
    const title = method === "rebase" ? "" : commitTitle.replace(/[\u0000-\u001f\u007f]/g, " ").trim().slice(0, 250)
    const args = ["merge", store.repo, String(pr.n), method, deleteBranch ? "1" : "0", mergeAuto ? "1" : "0", pr.headSha]
    if (title)
      args.push(title)
    store.save({ method })
    const merged = Object.assign({}, pr, { state: "merged", merged: new Date().toISOString() })
    const markMerged = () => justMerged = Object.assign({}, justMerged, { [pr.n]: merged })
    store.act(args, mergeAuto ? `Auto-merge is on for #${pr.n}` : `Merged #${pr.n} into ${pr.base}`, mergeAuto ? null : markMerged)
    mode = "checks"
    openN = -1
    checkSel = -1
    focusKeys()
  }

  function startClose() {
    const pr = current
    if (!isActionable(pr))
      return
    if (!pr.canUpdate) {
      flash.show("You can’t close this one", true)
      return
    }
    openN = pr.n
    checkSel = -1
    closeDelete = false
    mode = "close"
    revealRequested()
  }

  function confirmClose() {
    const pr = openPr
    if (!pr)
      return
    store.act(["close", store.repo, String(pr.n), closeDelete && sameRepo(pr) ? "1" : "0"], "Closed #" + pr.n)
    mode = "checks"
    openN = -1
  }

  function reopen() {
    const pr = current
    if (pr && pr.state === "closed")
      store.act(["reopen", store.repo, String(pr.n)], "Reopened #" + pr.n)
    else if (pr && pr.state === "merged")
      flash.show("Merged pull requests stay merged")
  }

  function toggleWatch() {
    const pr = openPr || current
    if (pr && pr.state === "open")
      store.toggleWatch(pr)
  }

  function sameRepo(pr) {
    return repo !== null && pr !== null && pr.headOwner === repo.owner
  }

  function canToggleBranch() {
    return sameRepo(openPr) && !repo.deleteOnMerge
  }

  function pickMethod(next) {
    chooseMethod(next)
    focusKeys()
  }

  function setFormFocus(field) {
    formFocus = field
  }

  function setCommitTitle(text) {
    commitTitle = text
  }

  function toggleCloseDelete() {
    closeDelete = !closeDelete
  }

  function focusBranch(toggle) {
    if (toggle)
      deleteBranch = !deleteBranch
    formFocus = "branch"
    focusKeys()
  }

  function showTab(id) {
    setTab(id)
    focusKeys()
  }

  function toggleDraftAt(index) {
    sel = index
    toggleDraft()
  }

  function startMergeAt(index) {
    sel = index
    startMerge()
  }

  function chooseMethod(next) {
    method = next
    formFocus = "method"
    commitTitle = Github.commitTitle(openPr, method)
  }

  function stepMethod(delta) {
    const methods = repo ? repo.methods : []
    if (methods.length < 2)
      return
    const index = Math.max(0, methods.indexOf(method))
    chooseMethod(methods[(index + delta + methods.length) % methods.length])
  }

  function nextField(delta) {
    const fields = method === "rebase" ? ["method", "branch"] : ["method", "title", "branch"]
    const index = Math.max(0, fields.indexOf(formFocus))
    formFocus = fields[(index + delta + fields.length) % fields.length]
    Qt.callLater(refocus)
  }

  function leaveForm() {
    mode = "checks"
    focusKeys()
    revealRequested()
  }

  function openPicker() {
    picking = true
    query = ""
    pickSel = 0
    searchClearRequested()
    store.loadRepos()
    Qt.callLater(refocus)
  }

  function closePicker() {
    if (store.repo === "") {
      dismiss()
      return
    }
    picking = false
    focusKeys()
  }

  function setQuery(text) {
    query = text
    pickSel = 0
    repoScrollTopRequested()
  }

  function movePick(delta) {
    pickSel = Math.max(0, Math.min(repoRows.length - 1, pickSel + delta))
    repoRevealRequested()
  }

  function hoverPick(index) {
    pickSel = index
  }

  function chooseRepo(index) {
    const row = repoRows[index]
    if (!row)
      return
    picking = false
    if (store.chooseRepo(row.repo)) {
      justMerged = {}
      setTab("open")
    }
    focusKeys()
  }

  function handleMergeKey(key) {
    const sideways = key === Qt.Key_Left || key === Qt.Key_Right
    if (key === Qt.Key_Escape)
      leaveForm()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      confirmMerge()
    else if (key === Qt.Key_Tab || key === Qt.Key_Down)
      nextField(1)
    else if (key === Qt.Key_Backtab || key === Qt.Key_Up)
      nextField(-1)
    else if (sideways && formFocus === "method")
      stepMethod(key === Qt.Key_Left ? -1 : 1)
    else if (key === Qt.Key_B || ((key === Qt.Key_Space || sideways) && formFocus === "branch")) {
      if (canToggleBranch())
        deleteBranch = !deleteBranch
    } else
      return false
    return true
  }

  function handleCloseKey(key) {
    if (key === Qt.Key_Escape)
      leaveForm()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      confirmClose()
    else if (key === Qt.Key_B || key === Qt.Key_Space) {
      if (sameRepo(openPr))
        toggleCloseDelete()
    } else
      return false
    return true
  }

  function handleTitleKey(key) {
    if (key === Qt.Key_Escape)
      leaveForm()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      confirmMerge()
    else if (key === Qt.Key_Tab || key === Qt.Key_Down)
      nextField(1)
    else if (key === Qt.Key_Backtab || key === Qt.Key_Up)
      nextField(-1)
    else
      return false
    return true
  }

  function handlePickKey(key) {
    if (key === Qt.Key_Escape)
      closePicker()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      chooseRepo(pickSel)
    else if (key === Qt.Key_Down || key === Qt.Key_Tab)
      movePick(1)
    else if (key === Qt.Key_Up || key === Qt.Key_Backtab)
      movePick(-1)
    else
      return false
    return true
  }

  function handleKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    const shift = (event.modifiers & Qt.ShiftModifier) !== 0
    if (mode === "merge")
      return handleMergeKey(key)
    if (mode === "close")
      return handleCloseKey(key)
    if (key === Qt.Key_Escape) {
      if (openN !== -1) {
        openN = -1
        checkSel = -1
      } else
        dismiss()
    } else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      move(-1)
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      move(1)
    else if (key === Qt.Key_Tab)
      nextTab(1)
    else if (key === Qt.Key_Backtab)
      nextTab(-1)
    else if (key === Qt.Key_Slash)
      openPicker()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      selCheck ? openUrl(selCheck.url) : toggleOpen()
    else if (key === Qt.Key_O && shift)
      reopen()
    else if (key === Qt.Key_O) {
      if (selCheck || current)
        openUrl(selCheck ? selCheck.url : current.url)
    } else if (key === Qt.Key_L)
      openLog()
    else if (key === Qt.Key_R && shift)
      rerunFailed()
    else if (key === Qt.Key_R)
      store.refresh()
    else if (key === Qt.Key_C)
      copyBranch()
    else if (key === Qt.Key_Y)
      copyLink()
    else if (key === Qt.Key_D)
      toggleDraft()
    else if (key === Qt.Key_M)
      startMerge()
    else if (key === Qt.Key_X)
      startClose()
    else if (key === Qt.Key_W)
      toggleWatch()
    else if (key === Qt.Key_A && openPr)
      showAll = !showAll
    else
      return false
    return true
  }

  onPullsChanged: {
    if (sel >= pulls.length)
      sel = Math.max(0, pulls.length - 1)
    if (openN !== -1 && !openPr) {
      openN = -1
      mode = "checks"
      checkSel = -1
    }
    if (checkSel >= checkStops.length)
      checkSel = checkStops.length - 1
  }
  onSelCheckChanged: store.requestNote(selCheck)
  onRepoRowsChanged: if (pickSel >= repoRows.length) pickSel = Math.max(0, repoRows.length - 1)

  Store {
    id: store
    onMessage: (text, alarming) => flash.show(text, alarming)
  }

  Flash {
    id: flash
  }

  Timer {
    running: root.opened
    interval: 1000
    repeat: true
    onTriggered: root.now = Date.now()
  }

  Timer {
    interval: store.anyRunning ? 10000 : 30000
    repeat: true
    running: root.opened && store.repo !== "" && !root.picking
    onTriggered: store.refresh()
  }
}

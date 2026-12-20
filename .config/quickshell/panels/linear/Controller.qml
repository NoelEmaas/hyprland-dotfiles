import QtQuick
import Quickshell
import qs.core
import qs.ui
import "Linear.js" as Linear

Item {
  id: root

  readonly property int side: Style.space.panel
  readonly property int rowHeight: 46
  readonly property int readerStep: 60
  readonly property alias store: store
  readonly property alias flash: flash

  property bool opened: false
  property double now: Date.now()

  property string tab: "issues"
  property bool searchOn: false
  property string findText: ""
  property var unfolded: ({})
  property int sel: 0
  property string selId: ""
  property string openId: ""
  property string menu: ""
  property int menuSel: 0
  property bool picking: false
  property int pickSel: 0
  property string teamQuery: ""
  property bool reading: false

  readonly property var tabs: [{ id: "issues", label: "Issues" }, { id: "inbox", label: "Inbox" }]
  readonly property string query: findText.trim().toLowerCase()
  readonly property bool searching: searchOn && query !== "" && tab === "issues"
  readonly property bool farHere: searching && store.far !== null && store.far.query === query
  readonly property string groupBy: store.saved.group || "status"
  readonly property var searchGroups: Linear.searchGroups(store.issues, store.meta, query, searching ? store.far : null)
  readonly property var groups: tab === "inbox" ? []
    : searching ? searchGroups
    : Linear.groupIssues(store.issues, store.meta, groupBy, unfolded, Theme.hex(Theme.muted))
  readonly property var nav: tab === "inbox" ? Linear.inboxNavigation(store.inbox) : Linear.navigation(groups, searching && !farHere)
  readonly property var current: nav[sel] || null
  readonly property var currentIssue: current && current.issue ? current.issue : null
  readonly property var openIssue: openId !== "" ? store.findIssue(openId) : null
  readonly property var openDetail: openId !== "" ? store.details[openId] || null : null
  readonly property var openPr: openDetail && openDetail.prs && openDetail.prs.length > 0 ? openDetail.prs[0] : null
  readonly property var target: openIssue && currentIssue && currentIssue.id === openId ? openIssue : currentIssue
  readonly property var teamRows: Linear.teamRows(store.teams, teamQuery)
  readonly property var menuItems: {
    if (!target)
      return []
    if (menu === "status")
      return store.statesFor(target.team).map(state => ({ value: state.id, label: state.name, state }))
    if (menu === "priority")
      return [1, 2, 3, 4, 0].map(priority => ({ value: priority, label: Linear.priorityNames[priority], prio: priority }))
    return []
  }
  readonly property string subtitle: {
    if (store.hasKey === false)
      return "Connect your Linear account"
    if (store.issues.length === 0 && store.loading)
      return ""
    if (store.error && store.issues.length === 0)
      return store.error
    if (tab === "inbox")
      return "Inbox · " + store.inbox.length + " unread"
    const open = store.openIssues
    const label = "Issues · " + open.length + " open"
    if (groupBy === "project")
      return label + " · " + new Set(open.filter(issue => issue.proj).map(issue => issue.proj)).size + " projects"
    return label + " · " + open.filter(issue => issue.p === 1).length + " urgent"
  }
  readonly property var hints: {
    const hint = (key, label) => ({ key, label })
    if (store.hasKey === false)
      return [hint("↵", "Save key"), hint("Esc", "Close")]
    if (picking)
      return [hint("0–" + Math.max(1, teamRows.length - 1), "Pick"), hint("↑↓", "Move"), hint("↵", "Switch"), hint("Esc", "Back")]
    if (reading)
      return [hint("↑↓", "Scroll"), hint("Space", "Page down"), hint("O", "Open in Linear"), hint("Esc", "Back")]
    if (menu !== "")
      return [hint(menu === "status" ? "1–" + menuItems.length : "0–4", "Pick"), hint("↑↓", "Move"), hint("↵", "Set"), hint("Z", "Undo"), hint("Esc", "Back")]
    if (searchOn && tab === "issues" && !openIssue)
      return [hint("↑↓", "Move"), hint("↵", current && current.everywhere ? "Search Linear" : "Open"), hint("Esc", "Clear")]
    if (tab === "inbox")
      return [hint("↑↓", "Move"), hint("↵", "Open issue"), hint("E", "Read"), hint("H", "Snooze"), hint("Tab", "Tabs"), hint("Esc", "Close")]
    if (openIssue) {
      const list = [hint("↵", "Fold")]
      if (openDetail && openDetail.blocks.length > 0)
        list.push(hint("Space", "Read all"))
      list.push(hint("S", "Status"), hint("P", "Priority"))
      if (openPr)
        list.push(hint("H", "Pull request"))
      else if (store.stateOf(openIssue).type !== "started")
        list.push(hint("W", "Start"))
      if (searchOn)
        list.push(hint("/", "Search"))
      list.push(hint("Esc", "Close"))
      return list
    }
    if (current && current.group)
      return [hint("↑↓", "Move"), hint("↵", "Unfold"), hint("G", "Group"), hint("T", "Team"), hint("Tab", "Tabs"), hint("Esc", "Close")]
    return [hint("↑↓", "Move"), hint("↵", "Open"), hint("/", "Search"), hint("S", "Status"), hint("P", "Priority"), hint("G", "Group"), hint("T", "Team"), hint("Esc", "Close")]
  }

  function open() {
    opened = true
    now = Date.now()
    menu = ""
    reading = false
    picking = false
    closeSearch()
    store.open()
    Qt.callLater(refocus)
  }

  function close() {
    opened = false
    store.close()
  }

  signal closeRequested()
  signal focusRequested()
  signal keysFocusRequested()
  signal searchFocusRequested()
  signal searchClearRequested()
  signal revealRequested()
  signal scrollTopRequested()
  signal pickerResetRequested()
  signal readerTopRequested()
  signal readerScrollRequested(real delta)
  signal readerPageRequested(int direction)

  function dismiss() {
    closeRequested()
  }

  function refocus() {
    focusRequested()
  }

  function focusKeys() {
    keysFocusRequested()
  }

  function focusSearch() {
    searchFocusRequested()
  }

  function syncSelection() {
    const index = selId !== "" ? nav.findIndex(stop => stop.issue && stop.issue.id === selId) : -1
    if (index >= 0)
      sel = index
    else if (sel >= nav.length)
      sel = Math.max(0, nav.length - 1)
  }

  function move(delta) {
    if (nav.length === 0)
      return
    sel = Math.max(0, Math.min(nav.length - 1, sel + delta))
    selId = currentIssue ? currentIssue.id : ""
    revealRequested()
  }

  function showIssue(id) {
    openId = id
    store.requestIssue(id)
  }

  function setTab(id) {
    if (tab === id)
      return
    tab = id
    sel = 0
    selId = ""
    showIssue("")
    scrollTopRequested()
  }

  function nextTab(delta) {
    const index = tabs.findIndex(item => item.id === tab)
    setTab(tabs[(index + delta + tabs.length) % tabs.length].id)
  }

  function nextGroup() {
    store.save({ group: Linear.nextGrouping(groupBy) })
    sel = 0
    revealRequested()
    flash.show("Grouped by " + groupBy)
  }

  function unfold(key) {
    unfolded = Object.assign({}, unfolded, { [key]: true })
    revealRequested()
  }

  function foldCurrent() {
    const group = currentIssue ? groups[current.g] : null
    if (!group)
      return
    const foldable = (group.state && ["backlog", "completed", "canceled"].includes(group.state.type)) || group.kind === "noproject"
    if (!foldable)
      return
    const next = Object.assign({}, unfolded)
    delete next[group.key]
    unfolded = next
  }

  function activate() {
    if (!current)
      return
    if (current.everywhere)
      searchAll()
    else if (current.note)
      openNote(current.note)
    else if (current.group)
      unfold(current.group.key)
    else {
      showIssue(openId === current.issue.id ? "" : current.issue.id)
      revealRequested()
    }
  }

  function select(index) {
    menu = ""
    sel = index
    focusKeys()
    activate()
  }

  function openSearch() {
    if (tab !== "issues")
      setTab("issues")
    menu = ""
    searchOn = true
    Qt.callLater(focusSearch)
  }

  function closeSearch() {
    if (!searchOn && findText === "")
      return
    searchOn = false
    findText = ""
    store.clearSearch()
    sel = 0
    selId = ""
    searchClearRequested()
    focusKeys()
    scrollTopRequested()
  }

  function setFindText(text) {
    findText = text
    sel = 0
    selId = ""
    if (openId !== "")
      showIssue("")
    scrollTopRequested()
  }

  function searchAll() {
    store.searchAll(query, findText.trim())
    revealRequested()
  }

  function openMenu(kind) {
    if (!target) {
      flash.show("Pick an issue first")
      return
    }
    menu = kind
    const value = kind === "status" ? target.st : target.p
    menuSel = Math.max(0, menuItems.findIndex(item => item.value === value))
  }

  function pick(index) {
    const item = menuItems[index]
    const issue = target
    menu = ""
    if (item && issue)
      store.change(issue, item.prio !== undefined ? "priority" : "state", item.value)
  }

  function startWork() {
    const issue = target
    if (!issue)
      return
    const state = store.stateOf(issue)
    if (state.type !== "started") {
      const started = store.statesFor(issue.team).find(candidate => candidate.type === "started")
      if (started)
        store.change(issue, "state", started.id)
    }
    if (issue.branch)
      Quickshell.execDetached(["wl-copy", "--", issue.branch])
    flash.show(state.type === "started" ? "Copied " + issue.branch : "Started " + issue.key + " · branch copied")
  }

  function openNote(note) {
    if (!note)
      return
    store.markRead(note)
    if (note.issue && store.issues.some(issue => issue.id === note.issue)) {
      setTab("issues")
      selId = note.issue
      showIssue(note.issue)
      Qt.callLater(() => {
        syncSelection()
        revealRequested()
      })
      return
    }
    openUrl(note.url)
  }

  function openUrl(url) {
    if (!Linear.isLinearUrl(url)) {
      flash.show("Nothing to open")
      return
    }
    Quickshell.execDetached(["xdg-open", url])
  }

  function copy(text, what) {
    if (!text)
      return
    Quickshell.execDetached(["wl-copy", "--", text])
    flash.show("Copied " + what)
  }

  function openPicker() {
    picking = true
    menu = ""
    teamQuery = ""
    pickSel = Math.max(0, teamRows.findIndex(row => row.id === store.listTeam))
    pickerResetRequested()
  }

  function setTeamQuery(text) {
    teamQuery = text
    pickSel = 0
  }

  function hoverPick(index) {
    pickSel = index
  }

  function hoverMenu(index) {
    menuSel = index
  }

  function stopReading() {
    reading = false
  }

  function showTab(id) {
    setTab(id)
    focusKeys()
  }

  function handlePickKey(key, queryEmpty) {
    const digit = key >= Qt.Key_0 && key <= Qt.Key_9 ? key - Qt.Key_0 : -1
    if (key === Qt.Key_Escape)
      closePicker()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      chooseTeam(pickSel)
    else if (key === Qt.Key_Down || key === Qt.Key_Tab)
      pickSel = Math.min(teamRows.length - 1, pickSel + 1)
    else if (key === Qt.Key_Up || key === Qt.Key_Backtab)
      pickSel = Math.max(0, pickSel - 1)
    else if (digit >= 0 && queryEmpty) {
      if (digit < teamRows.length)
        chooseTeam(digit)
    } else
      return false
    return true
  }

  function handleSearchKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    store.poke()
    if (key === Qt.Key_Escape)
      closeIssueOrSearch()
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      move(1)
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      move(-1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
      const opensIssue = current && current.issue
      activate()
      if (opensIssue && openId !== "")
        focusKeys()
    } else if (key !== Qt.Key_Tab && key !== Qt.Key_Backtab)
      return false
    return true
  }

  function closePicker() {
    picking = false
    focusKeys()
  }

  function chooseTeam(index) {
    const row = teamRows[index]
    if (!row)
      return
    closePicker()
    if (row.id === store.listTeam)
      return
    showIssue("")
    sel = 0
    selId = ""
    store.chooseTeam(row.id)
  }

  function startReading() {
    if (!openDetail || openDetail.blocks.length === 0) {
      flash.show("No description")
      return
    }
    reading = true
    readerTopRequested()
  }

  function closeIssueOrSearch() {
    if (openId !== "") {
      showIssue("")
      if (searchOn)
        focusSearch()
    } else if (searchOn) {
      closeSearch()
    } else {
      dismiss()
    }
  }

  function handleReaderKey(key, ctrl) {
    if (key === Qt.Key_Escape)
      reading = false
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      readerScrollRequested(readerStep)
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      readerScrollRequested(-readerStep)
    else if (key === Qt.Key_Space || key === Qt.Key_PageDown)
      readerPageRequested(1)
    else if (key === Qt.Key_PageUp)
      readerPageRequested(-1)
    else if (key === Qt.Key_O && openIssue)
      openUrl(openIssue.url)
    else
      return false
    return true
  }

  function handleMenuKey(key, ctrl, digit) {
    if (key === Qt.Key_Escape)
      menu = ""
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      menuSel = Math.min(menuItems.length - 1, menuSel + 1)
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      menuSel = Math.max(0, menuSel - 1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      pick(menuSel)
    else if (key === Qt.Key_Z) {
      menu = ""
      store.undo()
    } else if (digit >= 0) {
      const index = menu === "priority" ? menuItems.findIndex(item => item.value === digit) : digit - 1
      if (index >= 0 && index < menuItems.length)
        pick(index)
    } else
      return false
    return true
  }

  function handleInboxKey(key) {
    const note = current ? current.note : null
    if (key === Qt.Key_Return || key === Qt.Key_Enter)
      openNote(note)
    else if (key === Qt.Key_E && note)
      store.markRead(note)
    else if (key === Qt.Key_H && note)
      store.snooze(note)
    else if (key === Qt.Key_O && note)
      openUrl(note.url)
    else
      return false
    return true
  }

  function handleIssueKey(key) {
    if (key === Qt.Key_Return || key === Qt.Key_Enter)
      activate()
    else if (key === Qt.Key_Left)
      foldCurrent()
    else if (key === Qt.Key_G)
      nextGroup()
    else if (key === Qt.Key_S)
      openMenu("status")
    else if (key === Qt.Key_P)
      openMenu("priority")
    else if (key === Qt.Key_Z)
      store.undo()
    else if (key === Qt.Key_Space && openIssue)
      startReading()
    else if (key === Qt.Key_B && target)
      copy(target.branch, "branch " + target.branch)
    else if (key === Qt.Key_Y && target)
      copy(target.url, "link to " + target.key)
    else if (key === Qt.Key_O && target)
      openUrl(target.url)
    else if (key === Qt.Key_H)
      openPr ? openUrl(openPr.url) : flash.show(openIssue ? "No pull request on " + openIssue.key : "Open an issue first")
    else if (key === Qt.Key_W)
      startWork()
    else
      return false
    return true
  }

  function handleKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    const digit = key >= Qt.Key_0 && key <= Qt.Key_9 ? key - Qt.Key_0 : -1
    store.poke()
    if (reading)
      return handleReaderKey(key, ctrl)
    if (menu !== "")
      return handleMenuKey(key, ctrl, digit)
    if (key === Qt.Key_Escape)
      closeIssueOrSearch()
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      move(-1)
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      move(1)
    else if (key === Qt.Key_Tab)
      nextTab(1)
    else if (key === Qt.Key_Backtab)
      nextTab(-1)
    else if (key === Qt.Key_Slash || (ctrl && key === Qt.Key_F))
      openSearch()
    else if (key === Qt.Key_T)
      openPicker()
    else if (key === Qt.Key_R)
      store.refresh()
    else if (tab === "inbox")
      return handleInboxKey(key)
    else
      return handleIssueKey(key)
    return true
  }

  onNavChanged: syncSelection()
  onCurrentChanged: if (currentIssue) selId = currentIssue.id
  onOpenIssueChanged: if (openId !== "" && !openIssue && store.issues.length > 0) openId = ""
  onTeamRowsChanged: if (pickSel >= teamRows.length) pickSel = Math.max(0, teamRows.length - 1)

  Store {
    id: store
    onMessage: (text, alarming) => flash.show(text, alarming)
    onKeyAccepted: Qt.callLater(root.refocus)
    onListReset: {
      root.openId = ""
      root.sel = 0
    }
    onHasKeyChanged: if (root.opened) Qt.callLater(root.refocus)
  }

  Flash {
    id: flash
  }

  Timer {
    running: root.opened
    interval: 30000
    repeat: true
    onTriggered: root.now = Date.now()
  }
}

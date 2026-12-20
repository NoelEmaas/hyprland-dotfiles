import QtQuick
import Quickshell
import qs.core
import qs.ui
import "Launcher.js" as Launcher

Item {
  id: root

  property bool opened: false
  property string query: ""
  property string scope: ""
  property string appFilter: "all"
  property int cursor: 0
  property bool altHeld: false
  property bool menuOpen: false
  property int menuCursor: 0
  property var apps: DesktopEntries.applications.values

  readonly property alias flash: flash
  readonly property var appRows: apps.filter(entry => entry && !entry.noDisplay).map(Launcher.appRow)
  readonly property var bySection: ({
    apps: appRows,
    theme: themes.rows,
    capture: actions.filter(row => row.section === "capture"),
    toggle: actions.filter(row => row.section === "toggle"),
    keybindings: binds.rows,
    system: actions.filter(row => row.section === "system")
  })
  readonly property var hiddenIds: (Settings.values.session && Settings.values.session.hidden) || []
  readonly property var actions: Launcher.actions(Paths.script).filter(row => row.section !== "system" || !hiddenIds.includes(row.id.split(".")[1]))
  readonly property var everything: [...appRows, ...themes.rows, ...actions]
  readonly property var recentRows: recent.ids.map(id => everything.find(row => row.id === id)).filter(Boolean)
  readonly property var rows: Launcher.buildRows({ query, scope, appFilter, bySection, recent: recentRows })
  readonly property var current: rows[cursor] || null
  readonly property var section: Launcher.sectionOf(scope)
  readonly property var chips: scope === "apps" ? Launcher.appChips(appRows) : []
  readonly property var scopes: [{ id: "", label: "All", icon: Launcher.icons.layers }, ...Launcher.sections]
  readonly property var hints: {
    const base = [{ key: "↑↓", label: "Move" }]
    if (current && current.kind !== "bind")
      base.push({ key: "↵", label: "Open" })
    base.push({ key: "⌫", label: scope !== "" ? "All" : "Clear" }, { key: "Tab", label: "Section" })
    if (chips.length > 0)
      base.push({ key: "Ctrl ←→", label: "Filter" })
    if (rows.some(row => row.alt))
      base.push({ key: "Alt", label: "More actions" })
    return base
  }

  signal closeRequested()
  signal focusRequested()
  signal textRequested(string text)

  function open(options) {
    opened = true
    menuOpen = false
    altHeld = false
    appFilter = "all"
    scope = options && options.scope && Launcher.sectionOf(options.scope) ? options.scope : ""
    setQuery("")
    themes.refresh()
    binds.refresh()
    Qt.callLater(requestFocus)
  }

  function close() {
    opened = false
    menuOpen = false
  }

  function dismiss() {
    closeRequested()
  }

  function requestFocus() {
    focusRequested()
  }

  function setQuery(text) {
    textRequested(text)
    edit(text)
  }

  function edit(text) {
    query = text
    resetCursor()
  }

  function resetCursor() {
    cursor = Math.max(0, Launcher.nextSelectable(rows, 0, 1))
  }

  function setScope(id) {
    scope = id
    appFilter = "all"
    menuOpen = false
    setQuery("")
  }

  function stepScope(delta) {
    const at = scopes.findIndex(each => each.id === scope)
    setScope(scopes[(at + delta + scopes.length) % scopes.length].id)
  }

  function setFilter(id) {
    appFilter = id
    resetCursor()
  }

  function stepFilter(delta) {
    if (chips.length === 0)
      return
    const at = Math.max(0, chips.findIndex(chip => chip.id === appFilter))
    setFilter(chips[(at + delta + chips.length) % chips.length].id)
  }

  function move(delta) {
    const target = Math.max(0, Math.min(rows.length - 1, cursor + delta))
    const found = Launcher.nextSelectable(rows, target, delta > 0 ? 1 : -1)
    if (found >= 0)
      cursor = found
  }

  function pick(index) {
    if (rows[index] && rows[index].kind !== "header")
      cursor = index
  }

  function variant(row) {
    return row && altHeld && row.alt ? Object.assign({}, row, row.alt) : row
  }

  function activate(index) {
    const row = variant(rows[index === undefined ? cursor : index])
    if (!row || row.kind === "header")
      return
    if (row.kind === "bind") {
      flash.show("Keybindings are shown here, not run")
      return
    }
    recent.remember(rows[index === undefined ? cursor : index].id)
    dismiss()
    if (row.kind === "app")
      launch(row.entry)
    else
      Quickshell.execDetached(row.command)
  }

  function launch(entry) {
    const command = Array.from(entry.command || [])
    if (command.length === 0)
      return
    const directory = String(entry.workingDirectory || "") || Paths.home
    Quickshell.execDetached({ command: entry.runInTerminal ? [Settings.terminal, "-e", ...command] : command, workingDirectory: directory })
  }

  function back() {
    if (query !== "")
      return false
    if (scope === "")
      return false
    setScope("")
    return true
  }

  function openMenu() {
    menuOpen = true
    menuCursor = Math.max(0, scopes.findIndex(each => each.id === scope))
  }

  function closeMenu() {
    menuOpen = false
  }

  function toggleMenu() {
    if (menuOpen)
      closeMenu()
    else
      openMenu()
  }

  function hoverMenu(index) {
    menuCursor = index
  }

  function menuKey(event) {
    const key = event.key
    if (key === Qt.Key_Escape || key === Qt.Key_Backspace || key === Qt.Key_Left)
      menuOpen = false
    else if (key === Qt.Key_Down || key === Qt.Key_Tab)
      menuCursor = (menuCursor + 1) % scopes.length
    else if (key === Qt.Key_Up || key === Qt.Key_Backtab)
      menuCursor = (menuCursor - 1 + scopes.length) % scopes.length
    else if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Right)
      setScope(scopes[menuCursor].id)
    return true
  }

  function handleKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    const alt = (event.modifiers & Qt.AltModifier) !== 0
    if (key === Qt.Key_Alt) {
      altHeld = true
      return false
    }
    if (menuOpen)
      return menuKey(event)
    if (key === Qt.Key_Escape) {
      if (query !== "")
        setQuery("")
      else if (scope !== "")
        setScope("")
      else
        dismiss()
    } else if (alt && key === Qt.Key_Down)
      openMenu()
    else if (key === Qt.Key_Tab)
      stepScope(1)
    else if (key === Qt.Key_Backtab)
      stepScope(-1)
    else if (ctrl && (key === Qt.Key_Left || key === Qt.Key_Right))
      stepFilter(key === Qt.Key_Left ? -1 : 1)
    else if (key === Qt.Key_Backspace || key === Qt.Key_Left)
      return back()
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      move(1)
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      move(-1)
    else if (key === Qt.Key_PageDown)
      move(6)
    else if (key === Qt.Key_PageUp)
      move(-6)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      activate()
    else
      return false
    return true
  }

  function handleRelease(event) {
    if (event.key === Qt.Key_Alt)
      altHeld = false
  }

  onRowsChanged: if (!current || current.kind === "header") resetCursor()

  Flash {
    id: flash
  }

  Themes {
    id: themes
  }

  Keybinds {
    id: binds
  }

  Recent {
    id: recent
  }
}

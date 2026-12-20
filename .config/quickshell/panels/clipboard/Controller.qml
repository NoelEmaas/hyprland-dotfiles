import QtQuick
import qs.core
import qs.ui
import "Clipboard.js" as Clip

Item {
  id: root

  property bool opened: false
  property string query: ""
  property int scopeIndex: 0
  property int cursor: 0
  property bool confirming: false
  property double now: Date.now() / 1000

  readonly property alias history: history
  readonly property alias flash: flash
  readonly property var scope: Clip.scopes[scopeIndex]
  readonly property var matches: Clip.build(history.entries, history.meta, query, scope.id, now, history.cacheDir)
  readonly property var rows: Clip.withHeaders(matches)
  readonly property var current: rows[cursor] && !rows[cursor].header ? rows[cursor] : null
  readonly property var unpinned: history.entries.filter(entry => !(history.meta[entry.preview] || {}).pinned)
  readonly property bool filtered: query.trim() !== "" || scope.id !== ""
  readonly property var empty: Clip.emptyText(history.entries.length, query, scope.id)
  readonly property string count: !history.loaded ? "" : filtered ? `${matches.length} of ${history.entries.length}` : `${history.entries.length} items`
  readonly property string openTarget: Clip.openTarget(current)
  readonly property var hints: {
    if (!current)
      return [{ key: "Tab", label: "Filter" }]
    const list = [{ key: "↵", label: "Paste" }, { key: "Shift ↵", label: "Copy" }]
    if (openTarget !== "")
      list.push({ key: "Alt ↵", label: "Open" })
    list.push({ key: "Ctrl P", label: current.pinned ? "Unpin" : "Pin" }, { key: "Del", label: "Remove" }, { key: "Tab", label: "Filter" })
    return list
  }

  signal closeRequested()
  signal focusRequested()
  signal textRequested(string text)

  function open() {
    opened = true
    now = Date.now() / 1000
    confirming = false
    scopeIndex = 0
    setQuery("")
    history.refresh()
    Qt.callLater(requestFocus)
  }

  function close() {
    opened = false
    confirming = false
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
    cursor = rows.length > 1 ? 1 : 0
  }

  function stepScope(delta) {
    scopeIndex = (scopeIndex + delta + Clip.scopes.length) % Clip.scopes.length
    resetCursor()
  }

  function move(delta) {
    const direction = delta < 0 ? -1 : 1
    const start = Math.max(0, Math.min(rows.length - 1, cursor + delta))
    let target = start
    while (rows[target] && rows[target].header)
      target += direction
    if (!rows[target]) {
      target = start
      while (rows[target] && rows[target].header)
        target -= direction
    }
    if (rows[target] && !rows[target].header)
      cursor = target
  }

  function moveTo(index) {
    if (rows[index] && !rows[index].header)
      cursor = index
  }

  function paste(index) {
    const row = index === undefined ? current : rows[index]
    if (!row || row.header)
      return
    dismiss()
    history.paste(row)
  }

  function copy() {
    if (!current)
      return
    history.copy(current)
    flash.show("Copied")
  }

  function openCurrent() {
    if (openTarget === "")
      return
    dismiss()
    history.open(openTarget)
  }

  function removeCurrent() {
    if (!current)
      return
    const at = cursor
    history.remove([current])
    Qt.callLater(() => {
      cursor = Math.max(0, Math.min(at, rows.length - 1))
      move(0)
    })
  }

  function togglePin() {
    if (!current)
      return
    const id = current.id
    history.togglePin(current)
    const at = rows.findIndex(row => row.id === id)
    if (at >= 0)
      cursor = at
  }

  function askClear() {
    if (unpinned.length === 0) {
      flash.show("Nothing to clear")
      return
    }
    confirming = true
  }

  function clearAll() {
    confirming = false
    history.remove(unpinned.map(entry => ({ id: entry.id, line: entry.line })))
    resetCursor()
  }

  function handleKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    const shift = (event.modifiers & Qt.ShiftModifier) !== 0
    const alt = (event.modifiers & Qt.AltModifier) !== 0
    if (confirming) {
      if (key === Qt.Key_Delete && shift)
        clearAll()
      else if (key === Qt.Key_Escape)
        confirming = false
      return true
    }
    if (key === Qt.Key_Escape) {
      if (query !== "")
        setQuery("")
      else if (scopeIndex !== 0)
        stepScope(-scopeIndex)
      else
        dismiss()
    } else if (key === Qt.Key_Tab)
      stepScope(1)
    else if (key === Qt.Key_Backtab)
      stepScope(-1)
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      move(1)
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      move(-1)
    else if (key === Qt.Key_PageDown)
      move(8)
    else if (key === Qt.Key_PageUp)
      move(-8)
    else if (key === Qt.Key_Home && query === "")
      move(-rows.length)
    else if (key === Qt.Key_End && query === "")
      move(rows.length)
    else if ((key === Qt.Key_Return || key === Qt.Key_Enter) && alt)
      openCurrent()
    else if ((key === Qt.Key_Return || key === Qt.Key_Enter) && shift)
      copy()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      paste()
    else if (key === Qt.Key_Delete && shift)
      askClear()
    else if (key === Qt.Key_Delete)
      removeCurrent()
    else if (ctrl && key === Qt.Key_P)
      togglePin()
    else
      return false
    return true
  }

  onCurrentChanged: history.decode(current)
  onRowsChanged: if (!current) resetCursor()

  History {
    id: history
  }

  Flash {
    id: flash
  }

  Timer {
    interval: 30000
    running: root.opened
    repeat: true
    onTriggered: root.now = Date.now() / 1000
  }
}

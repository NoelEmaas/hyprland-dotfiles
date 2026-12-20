import QtQuick
import "../../services/bluetooth/Bluetooth.js" as Bt
import qs.ui

Item {
  id: root

  property var store: null
  property bool opened: false
  property var expanded: ({})

  readonly property alias actions: actions
  readonly property alias cursor: cursor
  readonly property alias phrases: phrases
  readonly property alias settingsApp: settingsApp

  readonly property var connectedRows: store.connectedRows
  readonly property var knownRows: store.knownRows
  readonly property var nearbyRows: Bt.discoveryRows(store.discoveredRows, expanded)
  readonly property bool phraseShown: store.powered && connectedRows.length === 0
  readonly property string subtitle: {
    const parts = phraseShown ? [] : [Bt.summary(store.hasAdapter, store.powered, connectedRows.length)]
    if (store.visibleAs !== "")
      parts.push(store.visibleAs)
    return (phraseShown && parts.length > 0 ? " · " : "") + parts.join(" · ")
  }
  readonly property int headerColumns: (settingsApp.available ? 1 : 0) + (store.hasAdapter ? 1 : 0)
  readonly property var stops: [
    ...(headerColumns > 0 ? [{ id: "header", columns: headerColumns }] : []),
    ...connectedRows.map(row => ({ id: rowStop(row), columns: 2 })),
    ...knownRows.map(row => ({ id: rowStop(row), columns: 2 })),
    ...nearbyRows.map(row => ({ id: rowStop(row), columns: 1 }))
  ]

  signal closeRequested()

  function rowStop(row) {
    return `bt:${Bt.rowKey(row)}`
  }

  function open() {
    opened = true
    expanded = ({})
    cursor.shown = false
    cursor.place(stops.length > 1 ? stops[1].id : "header")
  }

  function close() {
    opened = false
  }

  function openSettings() {
    settingsApp.launch()
    closeRequested()
  }

  function rowFor(stop) {
    return [...connectedRows, ...knownRows, ...nearbyRows].find(row => rowStop(row) === stop) || null
  }

  function toggleGroup(row) {
    const next = Object.assign({}, expanded)
    next[row.groupKey] = !row.expanded
    expanded = next
  }

  function activateRow(row) {
    if (!row)
      return
    if (row.groupKey)
      toggleGroup(row)
    else if (row.connected)
      actions.disconnect(row)
    else
      actions.connect(row)
  }

  function activate() {
    if (!cursor.shown || cursor.current === null)
      return
    if (cursor.at === "header") {
      if (cursor.column === 0 && settingsApp.available)
        openSettings()
      else
        store.togglePower()
      return
    }
    const row = rowFor(cursor.at)
    if (cursor.column === 1)
      actions.forget(row)
    else
      activateRow(row)
  }

  function forgetCurrent() {
    const row = cursor.shown ? rowFor(cursor.at) : null
    if (row)
      actions.forget(row)
  }

  function handleKey(event) {
    const key = event.key
    if (key === Qt.Key_Up || key === Qt.Key_K)
      cursor.move(-1)
    else if (key === Qt.Key_Down || key === Qt.Key_J)
      cursor.move(1)
    else if (key === Qt.Key_Left || key === Qt.Key_H)
      cursor.moveColumn(-1)
    else if (key === Qt.Key_Right || key === Qt.Key_L)
      cursor.moveColumn(1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space)
      activate()
    else if (key === Qt.Key_Delete || key === Qt.Key_X)
      forgetCurrent()
    else if (key === Qt.Key_B)
      store.togglePower()
    else
      return false
    return true
  }

  ListCursor {
    id: cursor
    stops: root.stops
  }

  PhraseCycle {
    id: phrases
    lines: Bt.phrases
    running: root.opened && root.phraseShown
  }

  Actions {
    id: actions
    store: root.store
  }

  TerminalApp {
    id: settingsApp
    program: "bluetui"
  }
}

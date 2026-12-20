import QtQuick
import Quickshell
import qs.core
import qs.ui
import "../../services/network/Network.js" as Net

Item {
  id: root

  property var store: null
  property bool opened: false
  property bool showDetails: false
  property var promptSsid: null
  property string passwordText: ""
  property string identityText: ""
  property bool revealed: false

  readonly property alias actions: actions
  readonly property alias details: details
  readonly property alias band: band
  readonly property alias summary: summary
  readonly property alias cursor: cursor
  readonly property alias phrases: phrases
  readonly property alias settingsApp: settingsApp

  readonly property bool prompting: promptSsid !== null
  readonly property var promptRow: prompting ? store.rows.find(row => row.ssid === promptSsid) || null : null
  readonly property bool bandShown: showDetails
    && (store.kind === "wifi" || band.busy || actions.switching)
    && (band.available.length > 1 || band.pinned)
  readonly property int headerColumns: (settingsApp.available ? 1 : 0) + (store.canToggleWifi ? 1 : 0)
  readonly property var stops: [
    ...(headerColumns > 0 ? [{ id: "header", columns: headerColumns }] : []),
    ...(store.hasPortal ? [{ id: "portal", columns: 1 }] : []),
    ...(summary.cardShown ? [{ id: "details", columns: 1 }] : []),
    ...(bandShown ? [{ id: "band", columns: 1 }] : []),
    ...(bandShown && band.pinned ? [{ id: "bands", columns: band.available.length }] : []),
    ...store.rows.map(row => ({ id: rowStop(row), columns: Net.canForget(row) ? 2 : 1 }))
  ]

  signal closeRequested()
  signal focusRequested()

  function rowStop(row) {
    return `wifi:${row.ssid}`
  }

  function open() {
    opened = true
    showDetails = false
    cancelPrompt()
    cursor.shown = store.hasPortal
    if (store.hasPortal)
      cursor.place("portal")
    else
      cursor.place(store.rows.length > 0 ? rowStop(store.rows[0]) : "details")
  }

  function close() {
    opened = false
    cancelPrompt()
  }

  function requestFocus() {
    focusRequested()
  }

  function toggleDetails() {
    showDetails = !showDetails
  }

  function refresh() {
    details.refresh()
    band.refresh()
    store.rescan()
    store.checkConnectivity()
  }

  function toggleWifi() {
    store.setWifi(!store.wifiEnabled)
  }

  function openPortal() {
    if (!store.hasPortal)
      return
    Quickshell.execDetached([Settings.browser, Net.portalUrl])
    closeRequested()
  }

  function openSettings() {
    settingsApp.launch()
    closeRequested()
  }

  function copy(value) {
    if (value)
      Quickshell.execDetached(["wl-copy", "--", value])
  }

  function openPrompt(ssid) {
    if (promptSsid !== ssid) {
      passwordText = ""
      identityText = ""
      revealed = false
    }
    promptSsid = ssid
    cursor.place(`wifi:${ssid}`)
  }

  function setPassword(text) {
    passwordText = text
  }

  function setIdentity(text) {
    identityText = text
  }

  function toggleReveal() {
    revealed = !revealed
  }

  function cancelPrompt() {
    if (!prompting)
      return
    promptSsid = null
    passwordText = ""
    identityText = ""
    revealed = false
    Qt.callLater(requestFocus)
  }

  function submitPrompt() {
    const row = promptRow
    if (!row || actions.busy || passwordText === "")
      return
    if (!Net.isEnterprise(row.security))
      actions.join(row, passwordText)
    else if (identityText !== "")
      actions.enterprise(row, identityText, passwordText)
  }

  function activateRow(row) {
    if (actions.busy || !row)
      return
    if (row.connected)
      actions.disconnect(row)
    else if (Net.requiresCredentials(row.security) && !row.known)
      openPrompt(row.ssid)
    else
      actions.connect(row)
  }

  function forgetRow(row) {
    if (!actions.busy && Net.canForget(row))
      actions.forget(row)
  }

  function activate() {
    const at = cursor.at
    if (!cursor.shown || cursor.current === null)
      return
    if (at === "header")
      cursor.column === 0 && settingsApp.available ? openSettings() : toggleWifi()
    else if (at === "portal")
      openPortal()
    else if (at === "details")
      toggleDetails()
    else if (at === "band" && !band.busy)
      band.toggleAuto()
    else if (at === "bands")
      band.choose(band.available[cursor.column])
    else {
      const row = store.rows.find(each => rowStop(each) === at)
      cursor.column === 1 ? forgetRow(row) : activateRow(row)
    }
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
    else if (key === Qt.Key_R)
      refresh()
    else if (key === Qt.Key_W)
      toggleWifi()
    else
      return false
    return true
  }

  Binding {
    target: root.store
    property: "holdOrder"
    value: root.prompting
  }

  Connections {
    target: root.actions

    function onFinished(ssid, kind) {
      if (kind === "connect" && ssid === root.promptSsid)
        root.cancelPrompt()
    }

    function onReprompt(ssid) {
      root.openPrompt(ssid)
    }
  }

  Connections {
    target: root.store

    function onRowsChanged() {
      if (root.promptRow && root.promptRow.connected && !root.promptRow.changing)
        root.cancelPrompt()
    }
  }

  ListCursor {
    id: cursor
    stops: root.stops
  }

  PhraseCycle {
    id: phrases
    lines: Net.phrases
    running: root.opened && root.summary.phraseShown
  }

  Summary {
    id: summary
    store: root.store
    actions: actions
    details: details
  }

  Actions {
    id: actions
    store: root.store
  }

  Details {
    id: details
    active: root.opened
    holding: band.busy || actions.switching
    connectivity: root.store.connectivity
  }

  Band {
    id: band
    active: root.opened
    holding: actions.switching
  }

  TerminalApp {
    id: settingsApp
    program: "nmtui"
  }
}

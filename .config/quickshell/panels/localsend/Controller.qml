import QtQuick
import Quickshell
import qs.core
import qs.ui
import "LocalSend.js" as LocalSend

Item {
  id: root

  readonly property int side: Style.space.panel
  readonly property int rowHeight: 44
  readonly property int rowSpacing: 2
  readonly property alias store: store
  readonly property alias flash: flash



  property bool opened: false
  property real now: Date.now() / 1000

  property string tab: "send"
  property int sel: 0
  property var picked: ({})
  property bool composing: false
  property bool devicesOpen: false
  property string target: ""

  readonly property var device: LocalSend.pickDevice(store.devices, target)
  readonly property bool ready: device !== null
  readonly property string deviceName: device ? device.alias : "the device"
  readonly property int pickedCount: Object.keys(picked).length
  readonly property bool picking: tab === "send" && !devicesOpen
  readonly property bool outShown: LocalSend.isRecent(store.outgoing, now)
  readonly property bool inShown: !store.asking && LocalSend.isRecent(store.incoming, now)
  readonly property var transfer: outShown ? store.outgoing : inShown ? store.incoming : null

  readonly property var rows: devicesOpen ? LocalSend.deviceRows(store.devices, now)
    : tab === "send" ? LocalSend.sendRows(store.snapshot, store.clipboard, device, now)
    : LocalSend.receivedRows(store.snapshot, now)
  readonly property var hints: {
    const hint = (key, label) => ({ key, label })
    if (composing)
      return [hint("↵", "Send"), hint("Esc", "Back")]
    if (store.asking)
      return [hint("Y", "Accept"), hint("A", "Always accept"), hint("N", "Decline")]
    if (devicesOpen)
      return [hint("↵", "Use"), hint("R", "Look again"), hint("Esc", "Back")]
    const list = tab === "send"
      ? [hint("↵", pickedCount > 0 ? "Send " + pickedCount : "Send"), hint("Space", "Pick"), hint("Tab", "Received"), hint("D", "Devices")]
      : [hint("↵", "Open"), hint("Ctrl ↵", "Folder"), hint("C", "Copy"), hint("Tab", "Send")]
    if (tab === "send" && !ready)
      list.push(hint("R", "Look again"))
    if (store.sending)
      list.push(hint("Esc", "Cancel send"))
    return list
  }

  signal closeRequested()
  signal focusRequested()
  signal keysFocusRequested()
  signal revealRequested(int index)
  signal scrollTopRequested()
  signal composerResetRequested()

  function open() {
    tab = "send"
    sel = 0
    picked = {}
    composing = false
    devicesOpen = false
    opened = true
    now = Date.now() / 1000
    store.refresh()
    Qt.callLater(refocus)
  }

  function close() {
    opened = false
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

  function hover(index) {
    sel = index
  }

  function tone(name) {
    const tones = { accent: Theme.accent, green: Theme.green, magenta: Theme.magenta, red: Theme.red, yellow: Theme.yellow, cyan: Theme.cyan }
    return tones[name] || "transparent"
  }

  function deviceArgs() {
    return device ? ["--to", device.fingerprint || device.ip] : []
  }

  function needDevice() {
    if (ready)
      return false
    store.run(["scan"])
    flash.show("No device available yet")
    return true
  }

  function move(delta) {
    if (rows.length === 0)
      return
    sel = Math.max(0, Math.min(rows.length - 1, sel + delta))
    revealRequested(sel)
  }

  function switchTab() {
    devicesOpen = false
    composing = false
    tab = tab === "send" ? "received" : "send"
    sel = 0
    scrollTopRequested()
  }

  function showTab(id) {
    if (tab !== id)
      switchTab()
    else {
      devicesOpen = false
      sel = 0
    }
    focusKeys()
  }

  function toggleDevices() {
    devicesOpen = !devicesOpen
    sel = 0
    store.run(["scan"])
    focusKeys()
  }

  function togglePick(index) {
    const row = rows[index]
    if (!row || !row.pickable || !picking)
      return
    const next = Object.assign({}, picked)
    if (next[row.path])
      delete next[row.path]
    else
      next[row.path] = true
    picked = next
  }

  function chooseDevice(row) {
    target = row.fingerprint
    devicesOpen = false
    sel = 0
  }

  function send(row) {
    if (needDevice())
      return
    if (pickedCount > 0) {
      store.run(["send"].concat(deviceArgs(), Object.keys(picked)))
      picked = {}
    } else if (row.kind === "clipboard")
      store.run(["clipboard"].concat(deviceArgs()))
    else if ((row.kind === "screenshot" || row.kind === "file") && row.path)
      store.run(["send"].concat(deviceArgs(), [row.path]))
    else if (row.kind === "files")
      pickFiles()
    else if (row.kind === "message")
      startCompose()
  }

  function openReceived(row, inFolder) {
    if (row.kind === "text") {
      Quickshell.execDetached(["wl-copy", "--", row.text])
      flash.show("Copied")
    } else if (row.path) {
      Quickshell.execDetached(["xdg-open", inFolder ? LocalSend.dirOf(row.path) : row.path])
      dismiss()
    }
  }

  function activate(index, inFolder) {
    const row = rows[index]
    if (!row)
      return
    if (row.kind === "device")
      chooseDevice(row)
    else if (tab === "send")
      send(row)
    else
      openReceived(row, inFolder)
  }

  function click(index, mouse) {
    sel = index
    focusKeys()
    if (mouse.button === Qt.RightButton || (mouse.modifiers & Qt.ShiftModifier))
      togglePick(index)
    else
      activate(index, (mouse.modifiers & Qt.ControlModifier) !== 0)
  }

  function copyRow(index) {
    const row = rows[index]
    if (!row || tab !== "received")
      return
    if (row.kind === "text")
      Quickshell.execDetached(["wl-copy", "--", row.text])
    else if (row.path)
      Quickshell.execDetached(["wl-copy", "--type", "text/uri-list", "--", LocalSend.fileUrl(row.path)])
    flash.show("Copied")
  }

  function pickFiles() {
    if (needDevice())
      return
    store.run(["pick"].concat(deviceArgs()))
    dismiss()
  }

  function startCompose() {
    if (needDevice())
      return
    tab = "send"
    devicesOpen = false
    composing = true
    composerResetRequested()
    Qt.callLater(refocus)
  }

  function stopCompose() {
    composing = false
    focusKeys()
  }

  function sendMessage(text) {
    if (!text.trim())
      return
    store.run(["text"].concat(deviceArgs(), [text]))
    stopCompose()
  }

  function answer(action) {
    if (store.incoming)
      store.run(["answer", store.incoming.id, action])
  }

  function lookAgain() {
    store.run(["scan"])
    flash.show("Looking…")
  }

  function openDestination() {
    Quickshell.execDetached(["xdg-open", store.destinationPath])
    dismiss()
  }

  function back() {
    if (devicesOpen) {
      devicesOpen = false
      sel = 0
    } else if (pickedCount > 0)
      picked = {}
    else if (store.sending)
      store.run(["cancel"])
    else
      dismiss()
  }

  function handleAskKey(key) {
    if (key === Qt.Key_Y)
      answer("accept")
    else if (key === Qt.Key_A)
      answer("always")
    else if (key === Qt.Key_N)
      answer("decline")
    else
      return false
    return true
  }

  function handleTabKey(key) {
    if (key === Qt.Key_F && tab === "send")
      pickFiles()
    else if (key === Qt.Key_T && tab === "send")
      startCompose()
    else if (key === Qt.Key_C && tab === "received")
      copyRow(sel)
    else if (key === Qt.Key_O && tab === "received")
      openDestination()
    else
      return false
    return true
  }

  function handleKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    if (key === Qt.Key_Escape)
      back()
    else if (store.asking && handleAskKey(key))
      return true
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      move(-1)
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      move(1)
    else if (key === Qt.Key_PageUp)
      move(-6)
    else if (key === Qt.Key_PageDown)
      move(6)
    else if (key === Qt.Key_Tab || key === Qt.Key_Backtab)
      switchTab()
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      activate(sel, ctrl)
    else if (key === Qt.Key_Space)
      togglePick(sel)
    else if (key === Qt.Key_D)
      toggleDevices()
    else if (key === Qt.Key_R)
      lookAgain()
    else
      return handleTabKey(key)
    return true
  }

  onRowsChanged: if (sel >= rows.length) sel = Math.max(0, rows.length - 1)

  Store {
    id: store
  }

  Flash {
    id: flash
  }

  Timer {
    running: root.opened
    interval: 1000
    repeat: true
    onTriggered: root.now = Date.now() / 1000
  }
}

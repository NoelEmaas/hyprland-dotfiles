import QtQuick
import Quickshell
import qs.services.system
import "Switcher.js" as Switcher

Item {
  id: root

  readonly property real gap: 12
  readonly property real tileSize: Switcher.tileSize(items.length, targetScreen ? targetScreen.width : 1920, gap)

  property var targetScreen: null
  property bool opened: false
  property bool shown: false
  property var items: []
  property int index: 0
  property var order: []
  property string pendingFocus: ""

  signal openRequested(var options)
  signal closeRequested()

  function describe(toplevel) {
    const appId = String(toplevel.wayland.appId || "")
    const entry = appId !== "" ? DesktopEntries.heuristicLookup(appId) : null
    return { address: Switcher.addressOf(toplevel), appId, app: entry && entry.name ? String(entry.name) : appId }
  }

  function collect() {
    return Compositor.toplevels.values
      .filter(toplevel => toplevel.workspace && toplevel.workspace.id > 0 && toplevel.wayland && Switcher.addressOf(toplevel))
      .map(describe)
      .sort(Switcher.byRecency(order))
  }

  function open(screen, delta) {
    const list = collect()
    if (list.length === 0) {
      closeRequested()
      return
    }
    items = list
    targetScreen = screen
    index = list.length > 1 ? (delta > 0 ? 1 : list.length - 1) : 0
    focusLater.stop()
    opened = true
    showSoon.restart()
  }

  function close() {
    showSoon.stop()
    opened = false
    shown = false
  }

  function dismiss() {
    closeRequested()
  }

  function step(delta) {
    if (!opened) {
      openRequested({ delta })
      return
    }
    index = (index + delta + items.length) % items.length
  }

  function pick(picked) {
    index = picked
  }

  function commit() {
    if (!opened)
      return
    const item = items[index]
    dismiss()
    if (item) {
      pendingFocus = item.address
      focusLater.restart()
    }
  }

  function closePicked() {
    const item = items[index]
    if (!item)
      return
    Compositor.dispatch(`hl.dsp.window.close({ window = "address:${item.address}" })`)
    const rest = items.filter(each => each !== item)
    if (rest.length === 0) {
      dismiss()
      return
    }
    items = rest
    index = Math.min(index, rest.length - 1)
  }

  function handleKey(event) {
    const key = event.key
    if ([Qt.Key_Alt, Qt.Key_AltGr, Qt.Key_Tab, Qt.Key_Backtab, Qt.Key_Shift].includes(key))
      return false
    if (key === Qt.Key_Escape)
      dismiss()
    else if (key === Qt.Key_Right || key === Qt.Key_Down)
      step(1)
    else if (key === Qt.Key_Left || key === Qt.Key_Up)
      step(-1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      commit()
    else if (key === Qt.Key_Q)
      closePicked()
    else
      return false
    return true
  }

  function handleKeyRelease(event) {
    if (event.key !== Qt.Key_Alt && event.key !== Qt.Key_AltGr)
      return false
    commit()
    return true
  }

  Component.onCompleted: {
    Compositor.refreshToplevels()
    seed.start()
  }

  Connections {
    target: Compositor

    function onActiveToplevelChanged() {
      root.order = Switcher.touched(root.order, Switcher.addressOf(Compositor.activeToplevel))
    }
  }

  Timer {
    id: seed
    interval: 600
    onTriggered: root.order = Switcher.seeded(root.order, Compositor.toplevels.values)
  }

  Timer {
    id: showSoon
    interval: 130
    onTriggered: if (root.opened) root.shown = true
  }

  Timer {
    id: focusLater
    interval: 60
    onTriggered: {
      const address = root.pendingFocus
      root.pendingFocus = ""
      if (/^0x[0-9a-f]+$/i.test(address))
        Compositor.dispatch(`hl.dsp.focus({ window = hl.get_window("address:${address}") })`)
    }
  }
}

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.services.system
import "Layout.js" as Layout

Item {
  id: root

  property var toplevels: Compositor.toplevels.values
  property var workspaces: Compositor.workspaces.values
  property var targetScreen: null
  property string monitorName: ""
  property bool opened: false
  property real shown: 0
  property int selectedWs: 1
  property int stageIndex: -1
  property string wallpaper: ""
  property var dragWindow: null
  property real dragX: 0
  property real dragY: 0
  property int dropWs: -1
  property string afterClose: ""

  readonly property var monitor: Compositor.monitors.values.find(each => each.name === monitorName) || Compositor.focusedMonitor
  readonly property var monitorInfo: monitor && monitor.lastIpcObject ? monitor.lastIpcObject : ({})
  readonly property int activeWs: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : 1
  readonly property real originX: monitorInfo.x || 0
  readonly property real originY: monitorInfo.y || 0
  readonly property real screenWidth: targetScreen ? targetScreen.width : 1920
  readonly property real screenHeight: targetScreen ? targetScreen.height : 1200
  readonly property bool dragging: dragWindow !== null
  readonly property color quietText: Theme.light ? Theme.muted : Qt.tint(Theme.muted, Theme.tint(0.2))

  readonly property var byWs: {
    const grouped = {}
    for (const toplevel of toplevels) {
      const workspace = toplevel.workspace
      if (!workspace || workspace.id <= 0 || !toplevel.wayland)
        continue
      if (workspace.monitor && monitorName !== "" && workspace.monitor.name !== monitorName)
        continue
      const info = toplevel.lastIpcObject || {}
      const at = info.at || [originX + screenWidth / 4, originY + screenHeight / 4]
      const size = info.size || [screenWidth / 2, screenHeight / 2]
      const appId = String(toplevel.wayland.appId || info["class"] || "")
      const entry = appId !== "" ? DesktopEntries.heuristicLookup(appId) : null
      grouped[workspace.id] = (grouped[workspace.id] || []).concat([{
        address: Layout.address(toplevel.address),
        wayland: toplevel.wayland,
        x: at[0] - originX,
        y: at[1] - originY,
        w: Math.max(40, size[0]),
        h: Math.max(30, size[1]),
        title: String(toplevel.title || ""),
        app: entry && entry.name ? String(entry.name) : appId,
        appId
      }])
    }
    for (const id in grouped)
      grouped[id].sort((a, b) => a.x - b.x || a.y - b.y)
    return grouped
  }

  readonly property var workspaceIds: {
    const mine = workspaces
      .filter(workspace => workspace.id > 0 && !(workspace.monitor && monitorName !== "" && workspace.monitor.name !== monitorName))
      .map(workspace => workspace.id)
    const occupied = Object.keys(byWs).map(Number).filter(id => id > 0)
    return [...new Set([1, 2, 3, 4, 5, 6, ...mine, ...occupied])].sort((a, b) => a - b)
  }

  readonly property var stageWindows: byWs[selectedWs] || []
  readonly property real tileGap: 20
  readonly property real sheetPadding: 32
  readonly property real tileWidth: {
    const count = Math.max(1, workspaceIds.length)
    const fit = (screenWidth - 2 * 120 - 2 * sheetPadding - (count - 1) * tileGap) / count
    return Math.floor(Math.max(120, Math.min(screenWidth * 0.1354, fit)))
  }
  readonly property real tileHeight: Math.round(tileWidth * screenHeight / screenWidth)
  readonly property real tileTop: 36
  readonly property real sheetWidth: workspaceIds.length * tileWidth + (workspaceIds.length - 1) * tileGap + 2 * sheetPadding
  readonly property real sheetHeight: tileTop + tileHeight + 10 + 22 + 15

  signal faded()

  function open(wantedMonitor, screen) {
    monitorName = wantedMonitor
    targetScreen = screen
    Compositor.refreshMonitors()
    Compositor.refreshWorkspaces()
    Compositor.refreshToplevels()
    wallpaperProcess.running = true
    selectedWs = activeWs > 0 ? activeWs : 1
    stageIndex = -1
    cancelDrag()
    opened = true
    fadeOut.stop()
    fadeIn.restart()
  }

  function close() {
    cancelDrag()
    if (!opened)
      return
    opened = false
    fadeIn.stop()
    fadeOut.restart()
  }

  function closeThen(expression) {
    close()
    afterClose = expression
    afterCloseSoon.restart()
  }

  function goWorkspace(id) {
    if (id > 0)
      closeThen(`hl.dsp.focus({ workspace = "${Math.floor(id)}" })`)
  }

  function focusWindow(item) {
    if (item && item.address)
      closeThen(`hl.dsp.focus({ window = hl.get_window("address:${item.address}") })`)
  }

  function closeWindow(item) {
    if (!item || !item.address)
      return
    Compositor.dispatch(`hl.dsp.window.close({ window = "address:${item.address}" })`)
    refreshSoon.restart()
  }

  function moveWindow(item, id) {
    if (!item || !item.address || !(id > 0))
      return
    Compositor.dispatch(`hl.dsp.window.move({ workspace = "${Math.floor(id)}", follow = false, window = "address:${item.address}" })`)
    refreshSoon.restart()
  }

  function activate() {
    if (stageIndex >= 0 && stageIndex < stageWindows.length)
      focusWindow(stageWindows[stageIndex])
    else
      goWorkspace(selectedWs)
  }

  function stepWorkspace(delta) {
    const at = workspaceIds.indexOf(selectedWs)
    selectedWs = workspaceIds[at < 0 ? 0 : Math.max(0, Math.min(workspaceIds.length - 1, at + delta))]
    stageIndex = -1
  }

  function hoverStage(index) {
    if (!dragging)
      stageIndex = index
  }

  function stepWindow(delta) {
    const count = stageWindows.length
    if (count > 0)
      stageIndex = stageIndex < 0 ? (delta > 0 ? 0 : count - 1) : (stageIndex + delta + count) % count
  }

  function goEmpty() {
    goWorkspace(Layout.firstEmpty(byWs, activeWs))
  }

  function closePicked() {
    if (stageIndex >= 0)
      closeWindow(stageWindows[stageIndex])
  }

  function startDrag(item) {
    dragWindow = item
    stageIndex = -1
  }

  function dragTo(x, y, workspaceId) {
    dragX = x
    dragY = y
    dropWs = workspaceId
  }

  function endDrag() {
    const item = dragWindow
    const target = dropWs
    cancelDrag()
    if (item && target > 0 && target !== selectedWs)
      moveWindow(item, target)
  }

  function cancelDrag() {
    dragWindow = null
    dropWs = -1
  }

  function handleKey(event) {
    const key = event.key
    const shift = (event.modifiers & Qt.ShiftModifier) !== 0
    if (key === Qt.Key_Escape)
      close()
    else if (key === Qt.Key_Left)
      stepWorkspace(-1)
    else if (key === Qt.Key_Right)
      stepWorkspace(1)
    else if (key === Qt.Key_Down || (key === Qt.Key_Tab && !shift))
      stepWindow(1)
    else if (key === Qt.Key_Up || key === Qt.Key_Backtab || key === Qt.Key_Tab)
      stepWindow(-1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      activate()
    else if (key >= Qt.Key_1 && key <= Qt.Key_9)
      goWorkspace(key - Qt.Key_0)
    else if (key === Qt.Key_N)
      goEmpty()
    else if (key === Qt.Key_Delete)
      closePicked()
    else
      return false
    return true
  }

  NumberAnimation {
    id: fadeIn
    target: root
    property: "shown"
    to: 1
    duration: Style.duration(Style.motion.slowest)
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeOut
  }

  NumberAnimation {
    id: fadeOut
    target: root
    property: "shown"
    to: 0
    duration: Style.duration(Style.motion.slow)
    easing.type: Easing.OutCubic
    onFinished: if (!root.opened) root.faded()
  }

  Timer {
    id: afterCloseSoon
    interval: 60
    onTriggered: {
      const expression = root.afterClose
      root.afterClose = ""
      if (expression)
        Compositor.dispatch(expression)
    }
  }

  Timer {
    id: refreshSoon
    interval: 180
    onTriggered: Compositor.refreshToplevels()
  }

  Process {
    id: wallpaperProcess
    command: ["sh", "-c", "readlink -e \"$1/background\" || ls -1d \"$1\"/current/backgrounds/* 2>/dev/null | head -n 1", "sh", Paths.stateOf("theme")]
    stdout: StdioCollector {
      onStreamFinished: {
        const path = text.trim()
        if (path.startsWith("/"))
          root.wallpaper = "file://" + path.split("/").map(encodeURIComponent).join("/")
      }
    }
  }
}

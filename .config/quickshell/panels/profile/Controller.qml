import QtQuick
import Quickshell
import qs.core
import qs.services.notifications
import qs.services.system
import "Profile.js" as Profile

Item {
  id: root

  property bool live: false
  property int current: -1
  property bool modeOpen: false
  property bool confirmShutdown: false
  property string pendingMode: ""
  property real modeProgress: modeOpen ? 1 : 0

  readonly property var system: SystemState
  readonly property int optRowFull: 32
  readonly property int optRow: Math.round(optRowFull * modeProgress)
  readonly property string themeName: String(Theme.values.name || "")
  readonly property string mode: String(Theme.values.mode || "")
  readonly property string shownMode: pendingMode !== "" ? pendingMode : mode
  readonly property string modeLabel: Profile.modeLabel(shownMode, themeName)
  readonly property var hiddenIds: (Settings.values.session && Settings.values.session.hidden) || []
  readonly property var toggles: Profile.toggles()
  readonly property var items: Profile.menuItems(Paths.script("lock.sh"), hiddenIds)
  readonly property var actionable: items.map((item, index) => item.kind === "sep" || (item.kind === "opt" && !modeOpen) ? -1 : index).filter(index => index >= 0)
  readonly property var currentItem: current >= 0 ? items[current] : null

  signal closeRequested()

  function open() {
    system.refresh()
    confirmShutdown = false
    modeOpen = false
    pendingMode = ""
    current = -1
  }

  function close() {
  }

  function setCurrent(index) {
    current = index
  }

  function toggleOn(key) {
    if (key === "silence")
      return Notifications.doNotDisturb
    if (key === "night")
      return system.nightLight
    if (key === "awake")
      return system.stayAwake
    return false
  }

  function flip(key) {
    if (key === "silence")
      Notifications.toggleDoNotDisturb()
    else if (key === "night")
      system.toggleNightLight()
    else if (key === "awake")
      system.toggleStayAwake()
  }

  function setMode(next) {
    if (modeTimer.running)
      return
    if (next === mode) {
      closeRequested()
      return
    }
    pendingMode = next
    modeTimer.restart()
  }

  function act(item) {
    if (item.kind === "mode") {
      modeOpen = !modeOpen
    } else if (item.kind === "opt") {
      setMode(item.key)
    } else if (item.kind === "shutdown" && !confirmShutdown) {
      confirmShutdown = true
      confirmTimer.restart()
    } else if (item.kind === "nav") {
      closeRequested()
      Panels.open("launcher", { scope: item.id })
    } else {
      closeRequested()
      Quickshell.execDetached(item.command)
    }
  }

  function step(delta) {
    const at = actionable.indexOf(current)
    const count = actionable.length
    current = actionable[at < 0 ? (delta > 0 ? 0 : count - 1) : (at + delta + count) % count]
  }

  function fold() {
    modeOpen = false
    current = 0
  }

  function handleKey(event) {
    const kind = currentItem ? currentItem.kind : ""
    const key = event.key
    if (key === Qt.Key_Up)
      step(-1)
    else if (key === Qt.Key_Down)
      step(1)
    else if (key === Qt.Key_Right && kind === "mode")
      modeOpen = true
    else if (key === Qt.Key_Left && (kind === "mode" || kind === "opt"))
      fold()
    else if ((key === Qt.Key_Return || key === Qt.Key_Enter) && currentItem)
      act(currentItem)
    else
      return false
    return true
  }

  onModeOpenChanged: if (!modeOpen && currentItem && currentItem.kind === "opt") current = 0

  visible: false

  Behavior on modeProgress {
    enabled: root.live
    NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
  }

  Timer {
    id: modeTimer
    interval: Style.duration(Style.motion.base)
    onTriggered: {
      const next = root.pendingMode
      root.closeRequested()
      Quickshell.execDetached([Paths.script("theme-set.sh"), next])
    }
  }

  Timer {
    id: confirmTimer
    interval: 3000
    onTriggered: root.confirmShutdown = false
  }
}

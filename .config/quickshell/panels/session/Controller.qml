import QtQuick
import Quickshell

Item {
  id: root

  readonly property var actions: catalog.actions

  property var targetScreen: null
  property bool opened: false
  property int index: 0
  property bool armed: false
  property var pending: null

  signal closeRequested()

  function open(screen) {
    if (opened)
      return
    if (actions.length === 0) {
      closeRequested()
      return
    }
    targetScreen = screen
    index = 0
    armed = false
    opened = true
  }

  function close() {
    opened = false
    armed = false
  }

  function dismiss() {
    closeRequested()
  }

  function step(delta) {
    if (actions.length > 0)
      index = (index + delta + actions.length) % actions.length
  }

  function pick(picked) {
    index = picked
  }

  function back() {
    if (armed)
      armed = false
    else
      dismiss()
  }

  function run() {
    if (!opened)
      return
    if (!armed) {
      armed = true
      return
    }
    pending = actions[index].command
    dismiss()
    runLater.restart()
  }

  function handleKey(event) {
    const key = event.key
    if (key === Qt.Key_Escape)
      back()
    else if (key === Qt.Key_Right || key === Qt.Key_Down || key === Qt.Key_Tab)
      step(1)
    else if (key === Qt.Key_Left || key === Qt.Key_Up || key === Qt.Key_Backtab)
      step(-1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space)
      run()
    else
      return false
    return true
  }

  onIndexChanged: armed = false

  Actions {
    id: catalog
  }

  Timer {
    id: runLater
    interval: 180
    onTriggered: {
      const command = root.pending
      root.pending = null
      if (command)
        Quickshell.execDetached(command)
    }
  }
}

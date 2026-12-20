import QtQuick

Item {
  id: root

  property string message: ""
  property string tone: "info"

  function show(text, newTone, duration) {
    message = text
    tone = newTone || "info"
    timer.interval = duration > 0 ? duration : 2600
    timer.restart()
  }

  function clear() {
    timer.stop()
    message = ""
  }

  visible: false

  Timer {
    id: timer
    interval: 2600
    onTriggered: root.message = ""
  }
}

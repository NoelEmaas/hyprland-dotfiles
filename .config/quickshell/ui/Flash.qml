import QtQuick

Item {
  id: root

  property string message: ""
  property bool alarming: false

  function show(text, isAlarming) {
    if (!text)
      return
    message = text
    alarming = isAlarming === true
    timer.restart()
  }

  visible: false

  Timer {
    id: timer
    interval: 2600
    onTriggered: root.message = ""
  }
}

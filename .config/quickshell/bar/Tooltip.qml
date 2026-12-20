import QtQuick
import Quickshell
import qs.core
import qs.ui

PopupWindow {
  id: root

  property Item target: null
  property string text: ""

  function show(item, value) {
    target = item
    text = value
    delay.restart()
  }

  function hide(item) {
    if (item !== target)
      return
    delay.stop()
    visible = false
    target = null
  }

  anchor.item: target
  anchor.rect.x: target ? (target.width - implicitWidth) / 2 : 0
  anchor.rect.y: target ? target.height + 6 : 0
  implicitWidth: label.implicitWidth + 20
  implicitHeight: 28
  color: "transparent"
  visible: false

  Timer {
    id: delay
    interval: 450
    onTriggered: root.visible = root.target !== null && root.text !== ""
  }

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.tooltip
    color: Theme.popup
    border.width: 1
    border.color: Theme.border

    Label {
      id: label
      anchors.centerIn: parent
      text: root.text
      font.pixelSize: Style.font.body
    }
  }
}

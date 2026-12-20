import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string text: ""
  property bool shown: false
  property bool above: false

  anchors.horizontalCenter: parent.horizontalCenter
  y: above ? -height - 6 : parent.height + 6
  z: 10
  width: label.implicitWidth + 20
  height: Style.size.control
  radius: Style.radius.control
  color: Theme.popup
  border.width: 1
  border.color: Theme.border
  opacity: 0
  visible: opacity > 0.01

  states: State {
    when: root.shown && root.text !== ""
    PropertyChanges { root.opacity: 1 }
  }

  transitions: [
    Transition {
      to: "*"
      SequentialAnimation {
        PauseAnimation { duration: root.shown ? Style.duration(450) : 0 }
        NumberAnimation { property: "opacity"; duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
      }
    }
  ]

  Label {
    id: label
    anchors.centerIn: parent
    text: root.text
    font.pixelSize: Style.font.body
  }
}

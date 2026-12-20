import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string number: ""
  property bool done: false

  width: 22
  height: 22
  radius: 11
  color: done ? Theme.alpha(Theme.green, 0.16) : Theme.raised

  Label {
    anchors.centerIn: parent
    text: root.done ? "✓" : root.number
    font.pixelSize: Style.font.small
    font.weight: Style.weight.bold
    color: root.done ? Theme.green : Theme.text
  }
}

import QtQuick
import qs.core

Rectangle {
  id: root

  property var lines: []

  width: parent.width
  height: code.implicitHeight + 36
  radius: 10
  color: Theme.light ? Theme.group : Theme.raised

  Column {
    id: code
    x: 20
    y: 18
    spacing: 8

    Repeater {
      model: root.lines

      Text {
        required property string modelData
        text: modelData
        color: modelData.startsWith("$") ? Theme.text : Theme.muted
        font.family: Theme.mono
        font.pixelSize: 16
        font.preferShaping: false
      }
    }
  }
}

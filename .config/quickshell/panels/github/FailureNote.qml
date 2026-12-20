import QtQuick
import qs.core

Rectangle {
  id: root

  property var lines: []

  height: column.implicitHeight + 16
  radius: 8
  color: Theme.light ? Theme.group : Theme.inset
  border.width: 1
  border.color: Theme.edge

  Column {
    id: column
    x: 10
    y: 8
    width: parent.width - 20

    Repeater {
      model: root.lines

      Text {
        required property var modelData
        width: column.width
        textFormat: Text.PlainText
        elide: Text.ElideRight
        text: String(modelData)
        color: Theme.muted
        font.family: Theme.mono
        font.pixelSize: Style.font.body
        lineHeight: 1.2
      }
    }
  }
}

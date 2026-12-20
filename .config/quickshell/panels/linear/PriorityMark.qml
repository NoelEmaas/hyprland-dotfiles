import QtQuick
import qs.core

Item {
  id: root

  property int priority: 0

  width: 14
  height: 14

  Rectangle {
    visible: root.priority === 1
    anchors.fill: parent
    radius: 3.5
    color: Theme.yellow

    Text {
      anchors.centerIn: parent
      anchors.verticalCenterOffset: -0.5
      textFormat: Text.PlainText
      text: "!"
      color: Theme.onColor
      font.family: Theme.font
      font.pixelSize: Style.font.small
      font.weight: Style.weight.black
    }
  }

  Repeater {
    model: root.priority > 1 ? 3 : 0

    Rectangle {
      required property int index

      x: 1 + index * 4.5
      width: 3
      radius: 1
      height: 5 + index * 3.5
      y: 13 - height
      color: index < 5 - root.priority ? Theme.muted : Theme.tint(0.16)
    }
  }

  Text {
    visible: root.priority === 0
    anchors.centerIn: parent
    anchors.verticalCenterOffset: -3
    textFormat: Text.PlainText
    text: "···"
    color: Theme.faint
    font.pixelSize: Style.font.body
    font.weight: Style.weight.bold
  }
}

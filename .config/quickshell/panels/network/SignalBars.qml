import QtQuick
import qs.core

Row {
  id: root

  property int bars: 0
  property color color: Theme.text

  width: 18
  height: 14
  spacing: Style.space.xxs

  Repeater {
    model: [4, 7, 10, 14]

    Rectangle {
      required property int modelData
      required property int index

      anchors.bottom: parent.bottom
      width: 3
      height: modelData
      radius: 1
      color: index < root.bars ? root.color : Theme.track
    }
  }
}

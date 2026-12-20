import QtQuick
import qs.core

Row {
  spacing: Style.space.xxs

  Repeater {
    model: [11, 5, 8]

    Rectangle {
      required property var modelData

      anchors.bottom: parent.bottom
      width: 3
      height: modelData
      radius: 1
      color: Theme.accent
    }
  }
}

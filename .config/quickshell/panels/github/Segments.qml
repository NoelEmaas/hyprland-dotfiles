import QtQuick
import qs.core

Row {
  id: root

  property var parts: []

  readonly property real total: parts.reduce((sum, part) => sum + part.size, 0) || 1

  spacing: Style.space.xxs
  height: 4

  Repeater {
    model: root.parts

    Rectangle {
      required property var modelData
      height: 4
      radius: 2
      width: Math.max(3, (root.width - root.spacing * (root.parts.length - 1)) * modelData.size / root.total)
      color: Theme[modelData.tone]
    }
  }
}

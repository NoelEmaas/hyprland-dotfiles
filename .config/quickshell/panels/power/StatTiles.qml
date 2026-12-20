import QtQuick
import qs.core
import qs.ui

Flow {
  id: root

  property var stats: []

  width: parent ? parent.width : 0
  spacing: Style.space.md

  Repeater {
    model: root.stats.length

    Rectangle {
      id: tile

      required property int index

      readonly property var stat: root.stats[index] || ({})
      readonly property bool spans: index === root.stats.length - 1 && root.stats.length % 2 === 1

      width: spans ? root.width : (root.width - 8) / 2
      implicitHeight: column.implicitHeight + 24
      radius: Style.radius.group
      color: Theme.group

      Column {
        id: column
        x: 12
        y: 12
        width: parent.width - 24
        spacing: Style.space.xs

        Label {
          width: parent.width
          text: tile.stat.label || ""
          color: Theme.muted
          font.pixelSize: Style.font.body
        }

        Label {
          width: parent.width
          text: tile.stat.value || "—"
          font.pixelSize: 17
          font.weight: Style.weight.semibold
          font.letterSpacing: -0.17
          font.features: { "tnum": 1 }
        }
      }
    }
  }
}

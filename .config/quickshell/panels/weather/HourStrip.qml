import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property var hours: []
  property color rainColor: Theme.accent

  readonly property real coldest: Math.min(...hours.map(hour => hour.temp))
  readonly property real warmest: Math.max(...hours.map(hour => hour.temp))

  spacing: Style.space.md

  SectionLabel {
    text: "Next hours"
  }

  Card {
    width: parent.width
    height: row.height + 24
    radius: Style.radius.card

    Row {
      id: row
      x: 6
      y: 12
      width: parent.width - 12

      Repeater {
        model: root.hours

        HourColumn {
          required property var modelData
          required property int index

          width: row.width / Math.max(1, root.hours.length)
          hour: modelData
          now: index === 0
          level: root.warmest > root.coldest ? (modelData.temp - root.coldest) / (root.warmest - root.coldest) : 0.5
          rainColor: root.rainColor
        }
      }
    }
  }
}

import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons
import "../../services/weather/Weather.js" as Weather

Row {
  id: root

  property var days: []
  property color rainColor: Theme.accent

  readonly property real tileWidth: (width - spacing * (Math.max(1, days.length) - 1)) / Math.max(1, days.length)

  function dayName(date, index) {
    return index === 0 ? "Today" : date.toLocaleDateString(Qt.locale(), "ddd")
  }

  spacing: Style.space.sm

  Repeater {
    model: root.days

    DayCard {
      id: tile

      required property var modelData
      required property int index

      readonly property string icon: Weather.tileFor(Weather.kindFor(modelData.code, true)).icon

      width: root.tileWidth
      height: 108
      radius: Style.radius.card
      color: today ? Theme.raised : Theme.group
      today: index === 0
      markWidth: 0.46

      Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 12
        spacing: Style.space.sm

        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          text: root.dayName(tile.modelData.date, tile.index)
          color: tile.today ? Theme.accent : Theme.muted
          font.pixelSize: Style.font.small
          font.weight: Style.weight.medium
        }

        Icon {
          anchors.horizontalCenter: parent.horizontalCenter
          size: 17
          strokeWidth: 1.75
          color: tile.modelData.code >= 51 ? root.rainColor : tile.icon === Icons.sun ? Theme.yellow : Theme.text
          path: tile.icon
        }

        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          text: Weather.degrees(tile.modelData.high)
          color: tile.today ? Theme.strong : Theme.text
          font.pixelSize: Style.font.title
          font.weight: Style.weight.semibold
          font.features: { "tnum": 1 }
        }

        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          text: Weather.degrees(tile.modelData.low)
          color: Theme.faint
          font.pixelSize: Style.font.body
          font.features: { "tnum": 1 }
        }
      }
    }
  }
}

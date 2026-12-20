import QtQuick
import qs.core
import qs.ui

Row {
  id: root

  property Controller controller: null

  readonly property real tileWidth: (width - spacing * 6) / 7

  spacing: 5

  Repeater {
    model: root.controller.weekDays

    DayCard {
      id: tile

      required property var modelData

      width: root.tileWidth
      height: 64
      today: modelData.today
      markWidth: 0.52

      Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -3
        spacing: 3

        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          text: root.controller.locale.dayName(tile.modelData.weekday, Locale.ShortFormat).slice(0, 2)
          color: tile.today ? Theme.accent : Theme.faint
          font.pixelSize: Style.font.small
          font.weight: Style.weight.medium
        }

        Label {
          anchors.horizontalCenter: parent.horizontalCenter
          text: tile.modelData.day
          color: tile.today ? Theme.strong : tile.modelData.past ? Theme.muted : Theme.text
          font.pixelSize: 17
          font.weight: Style.weight.semibold
          font.features: { "tnum": 1 }
        }
      }
    }
  }
}

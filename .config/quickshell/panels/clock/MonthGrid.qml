import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null

  readonly property real cellWidth: width / 7

  WheelHandler {
    onWheel: event => root.controller.wheel(event.angleDelta.y)
  }

  Item {
    width: parent.width
    height: 28

    Row {
      anchors.fill: parent

      Repeater {
        model: root.controller.weekdays

        Label {
          required property int modelData

          width: root.cellWidth
          height: 28
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          text: root.controller.locale.dayName(modelData, Locale.ShortFormat).toUpperCase()
          color: weekStart.containsMouse ? Theme.muted : Theme.faint
          font.family: Theme.mono
          font.pixelSize: Style.font.caption
          font.letterSpacing: 0.8
        }
      }
    }

    MouseArea {
      id: weekStart
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.toggleWeekStart()
    }

    Tip {
      text: `Start weeks on ${root.controller.nextWeekStartName}`
      shown: weekStart.containsMouse
    }
  }

  Repeater {
    model: root.controller.weeks

    Row {
      id: week

      required property var modelData

      Repeater {
        model: week.modelData

        DayCell {
          required property var modelData

          width: root.cellWidth
          day: modelData
        }
      }
    }
  }
}

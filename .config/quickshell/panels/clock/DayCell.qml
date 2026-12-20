import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property var day: ({})

  height: 38

  Rectangle {
    visible: root.day.today
    anchors.centerIn: parent
    width: 46
    height: 46
    radius: 23
    color: Theme.accent
    opacity: 0.16
  }

  Rectangle {
    anchors.centerIn: parent
    width: 34
    height: 34
    radius: 17
    color: root.day.today ? Theme.accent : "transparent"

    Label {
      anchors.centerIn: parent
      text: root.day.day
      color: root.day.today ? Theme.onAccent : root.day.inMonth ? Theme.text : Theme.faint
      opacity: root.day.inMonth || root.day.today ? 1 : 0.6
      font.pixelSize: Style.font.title
      font.weight: root.day.today ? Style.weight.semibold : Style.weight.regular
      font.features: { "tnum": 1 }
    }
  }
}

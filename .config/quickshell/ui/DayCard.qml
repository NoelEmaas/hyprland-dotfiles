import QtQuick
import qs.core

Rectangle {
  id: root

  property bool today: false
  property real markWidth: 0.5

  radius: 10
  color: today ? Theme.raised : Theme.tint(0.025)
  border.width: 1
  border.color: today ? Theme.alpha(Theme.accent, 0.55) : Theme.tint(0.05)

  Rectangle {
    visible: root.today
    anchors.fill: parent
    anchors.margins: 1
    radius: root.radius - 1
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.alpha(Theme.accent, 0.16) }
      GradientStop { position: 0.7; color: "transparent" }
    }
  }

  TodayMark {
    visible: root.today
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: 7
    width: Math.round(parent.width * root.markWidth)
  }
}

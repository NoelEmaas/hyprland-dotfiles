import QtQuick
import Quickshell
import qs.core

Column {
  id: block

  required property Item backdrop

  spacing: -34

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    text: Qt.locale().toString(clock.date, "dddd d MMMM")
    color: Theme.alpha(Theme.text, 0.86)
    font.pixelSize: 26
    font.weight: Style.weight.medium
  }

  GlassText {
    anchors.horizontalCenter: parent.horizontalCenter
    backdrop: block.backdrop
    text: Qt.locale().toString(clock.date, "H:mm")
  }
}

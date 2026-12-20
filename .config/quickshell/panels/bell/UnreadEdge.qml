import QtQuick
import qs.core

Item {
  width: 3

  Rectangle {
    anchors.centerIn: parent
    width: parent.width + 8
    height: parent.height + 6
    radius: width / 2
    color: Theme.accent
    opacity: 0.18
  }

  Rectangle {
    anchors.fill: parent
    radius: 1.5
    color: Theme.accent

    Repeater {
      model: Math.max(0, Math.floor(parent.height / 6))

      Rectangle {
        required property int index

        y: index * 6 + 3
        width: 3
        height: 2
        color: Theme.shade(0.35)
      }
    }
  }
}

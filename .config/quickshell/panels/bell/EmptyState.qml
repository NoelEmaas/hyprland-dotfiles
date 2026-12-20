import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  height: 180

  Column {
    anchors.centerIn: parent
    spacing: Style.space.md

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      width: 40
      height: 40
      radius: 12
      color: Theme.tint(0.04)
      border.width: 1
      border.color: Theme.tint(0.06)

      Icon {
        anchors.centerIn: parent
        size: 18
        strokeWidth: 1.75
        color: Theme.muted
        path: Icons.inbox
      }
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "All caught up"
      font.weight: Style.weight.medium
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Nothing in the last 24 hours"
      color: Theme.faint
      font.pixelSize: Style.font.body
    }
  }
}

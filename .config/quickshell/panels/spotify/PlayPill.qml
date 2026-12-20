import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  signal clicked()

  width: row.implicitWidth + 22
  height: 30

  Rectangle {
    anchors.fill: parent
    radius: 15
    color: mouse.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Style.space.xs

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.play
      filled: true
      size: 14
      color: Theme.onColor
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: "Play"
      font.weight: Style.weight.semibold
      color: Theme.onColor
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}

import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property int count: 0

  signal clearClicked()

  height: 38

  Rectangle {
    anchors.fill: parent
    radius: 12
    color: Theme.popup
    border.width: 1
    border.color: Theme.border
  }

  Row {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    spacing: 9

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: "M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9M13.7 21a2 2 0 0 1-3.4 0"
      size: 13
      strokeWidth: 2
      color: Theme.muted
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: `${root.count} on screen`
      font.pixelSize: Style.font.body
      font.weight: Style.weight.medium
    }
  }

  Rectangle {
    anchors.right: parent.right
    anchors.rightMargin: Style.space.sm
    anchors.verticalCenter: parent.verticalCenter
    width: clearRow.implicitWidth + 20
    height: 26
    radius: 7
    color: clearMouse.containsMouse ? Theme.tint(0.08) : "transparent"
    border.width: 1
    border.color: Theme.tint(clearMouse.containsMouse ? 0.16 : 0.10)

    Row {
      id: clearRow
      anchors.centerIn: parent
      spacing: Style.space.sm

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        path: "M7 7l10 10M17 7L7 17"
        size: 11
        strokeWidth: 2.2
        color: Theme.muted
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: "Clear all"
        font.pixelSize: Style.font.body
        font.weight: Style.weight.semibold
      }
    }

    MouseArea {
      id: clearMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.clearClicked()
    }
  }
}

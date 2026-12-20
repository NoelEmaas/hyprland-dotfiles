import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Rectangle {
  id: root

  signal turnOff()

  height: 52
  radius: Style.radius.card
  color: Theme.alpha(Theme.accent, 0.10)
  border.width: 1
  border.color: Theme.alpha(Theme.accent, 0.32)

  Icon {
    id: moon
    x: 16
    anchors.verticalCenter: parent.verticalCenter
    size: 16
    strokeWidth: 2
    color: Theme.accent
    path: Icons.moon
  }

  Column {
    anchors.left: moon.right
    anchors.leftMargin: Style.space.xl
    anchors.right: offButton.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    Label {
      text: "Silenced"
      font.weight: Style.weight.semibold
    }

    Label {
      width: parent.width
      text: "No pop-ups. New notifications still land here."
      color: Theme.muted
      font.pixelSize: Style.font.body
    }
  }

  Rectangle {
    id: offButton
    anchors.right: parent.right
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    width: offLabel.implicitWidth + 20
    height: Style.size.control
    radius: Style.radius.control
    color: offMouse.containsMouse ? Theme.hover : Theme.raised
    border.width: 1
    border.color: Theme.tint(0.08)

    Label {
      id: offLabel
      anchors.centerIn: parent
      text: "Turn off"
      font.pixelSize: Style.font.body
      font.weight: Style.weight.semibold
    }

    MouseArea {
      id: offMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.turnOff()
    }
  }
}

import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property real titleLeft: titleColumn.x + title.x

  height: 40

  Rectangle {
    id: badge
    width: 38
    height: 38
    radius: 10
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.raised
    border.width: 1
    border.color: Theme.tint(0.07)

    Icon {
      anchors.centerIn: parent
      size: 17
      strokeWidth: 1.9
      color: Theme.text
      path: Icons.bell
    }
  }

  Column {
    id: titleColumn
    anchors.left: badge.right
    anchors.leftMargin: Style.space.xl
    anchors.right: buttons.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    SourceTitle {
      id: title
      x: -7
      controller: root.controller
    }

    Label {
      width: parent.width
      text: root.controller.subtitle
      color: Theme.faint
      font.pixelSize: Style.font.body
    }
  }

  Row {
    id: buttons
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.sm

    IconButton {
      path: Icons.trash
      tip: root.controller.currentSource ? `Clear ${root.controller.currentSource.name}’s` : "Clear all"
      usable: root.controller.shown.length > 0
      onTriggered: root.controller.clearShown()
    }

    IconButton {
      path: Icons.moon
      tip: root.controller.silenced ? "Turn silence off" : "Silence pop-ups"
      lit: root.controller.silenced
      onTriggered: root.controller.toggleSilence()
    }
  }
}

import QtQuick
import Quickshell
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Linear.js" as Linear

Rectangle {
  id: root

  property var project: ({})
  property string title: ""
  property double now: Date.now()

  width: parent.width
  height: visible ? 50 : 0
  topLeftRadius: Style.radius.card
  topRightRadius: Style.radius.card
  color: Theme.heading
  border.width: 1
  border.color: Theme.solidEdge

  Item {
    id: tile
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    width: 26
    height: 26

    Rectangle {
      anchors.fill: parent
      radius: Style.radius.tileSmall
      color: Theme.selected
      border.width: 1
      border.color: Theme.tint(0.09)
    }

    Icon {
      anchors.centerIn: parent
      path: Icons.box
      size: 14
      strokeWidth: 1.9
      color: root.project.color || Theme.muted
    }
  }

  Label {
    anchors.left: tile.right
    anchors.leftMargin: Style.space.xl
    anchors.right: chips.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    text: root.title
    font.pixelSize: Style.font.title
    font.weight: Style.weight.semibold
  }

  Row {
    id: chips
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Chip {
      visible: !!root.project.health
      dotted: true
      text: Linear.healthOf(root.project)
      tint: ({ onTrack: Theme.green, atRisk: Theme.yellow })[root.project.health] || Theme.red
    }

    Chip {
      text: Math.round((root.project.progress || 0) * 100) + "%"
      progress: root.project.progress || 0
    }

    Chip {
      visible: !!root.project.target
      outline: true
      icon: Icons.cal
      text: Linear.dueText(root.project.target, root.now, Qt.locale())
    }
  }
}

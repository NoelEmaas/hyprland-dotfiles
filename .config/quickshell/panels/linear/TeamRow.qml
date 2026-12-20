import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Column {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null
  property var rows: []

  readonly property var team: modelData
  readonly property var previous: index > 0 ? rows[index - 1] : null
  readonly property bool heading: !team.all && (previous === null || previous.all || previous.member !== team.member)
  readonly property color tint: team.all ? Theme.muted : team.color

  width: parent ? parent.width : 0

  Label {
    visible: root.heading
    x: 10
    height: visible ? 26 : 0
    verticalAlignment: Text.AlignVCenter
    text: root.team.member ? "YOUR TEAMS" : "EXPLORING"
    font.pixelSize: Style.font.small
    font.weight: Style.weight.semibold
    font.letterSpacing: 0.6
    color: Theme.faint
  }

  Rectangle {
    width: parent.width
    height: Style.size.menuRow
    radius: 8
    color: root.index === root.controller.pickSel ? Theme.selected : "transparent"

    Row {
      x: 10
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.lg

      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: 18
        radius: 5
        color: root.team.all ? Theme.tint(0.08) : Theme.alpha(root.team.color, 0.18)

        Icon {
          anchors.centerIn: parent
          path: root.team.all ? Icons.group : Icons.team
          size: 11
          strokeWidth: 2.2
          color: root.tint
        }
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.team.name
        font.weight: Style.weight.medium
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.team.key
        font.family: Theme.mono
        font.pixelSize: Style.font.small
        color: Theme.faint
      }
    }

    Row {
      anchors.right: parent.right
      anchors.rightMargin: Style.space.md
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.lg

      Icon {
        visible: root.team.id === root.controller.store.listTeam
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.check
        size: 13
        strokeWidth: 2.4
      }

      KeyCap {
        visible: root.index <= 9
        anchors.verticalCenter: parent.verticalCenter
        label: String(root.index)
      }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onEntered: root.controller.hoverPick(root.index)
      onClicked: root.controller.chooseTeam(root.index)
    }
  }
}

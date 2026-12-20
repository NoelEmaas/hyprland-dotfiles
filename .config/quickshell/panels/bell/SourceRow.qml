import QtQuick
import qs.core
import qs.ui
import "../../core/Format.js" as Format
import "Icons.js" as Icons

Rectangle {
  id: root

  property var source: ({})
  property bool chosen: false
  property bool lit: false
  property real quietUntil: 0

  readonly property bool isAll: source.key === ""

  signal hovered()
  signal picked()
  signal quietToggled()

  height: 34
  radius: 7
  color: lit || mouse.containsMouse ? Theme.hover : "transparent"

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: root.hovered()
    onClicked: root.picked()
  }

  Icon {
    id: allIcon
    visible: root.isAll
    x: 10
    anchors.verticalCenter: parent.verticalCenter
    size: 16
    strokeWidth: 1.9
    color: root.chosen ? Theme.text : Theme.muted
    path: Icons.layers
  }

  AppIcon {
    visible: !root.isAll
    x: 10
    anchors.verticalCenter: parent.verticalCenter
    appId: root.isAll ? "" : root.source.entry.app
    name: root.source.name
    iconName: root.isAll ? "" : root.source.entry.appIcon
    size: 16
    color: root.chosen ? Theme.text : Theme.muted
  }

  Label {
    anchors.left: allIcon.right
    anchors.leftMargin: Style.space.lg
    anchors.right: trailing.left
    anchors.rightMargin: Style.space.md
    anchors.verticalCenter: parent.verticalCenter
    text: root.source.name
    font.weight: root.chosen ? Style.weight.semibold : Style.weight.regular
  }

  Row {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xs
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.quietUntil > 0
      text: `quiet till ${Format.clock(root.quietUntil * 1000)}`
      color: Theme.faint
      font.pixelSize: Style.font.small
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: String(root.source.count)
      color: Theme.faint
      font.family: Theme.mono
      font.pixelSize: Style.font.small
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: 26
      height: 24
      radius: Style.radius.chip
      color: moonMouse.containsMouse ? Theme.tint(0.08) : "transparent"

      Icon {
        anchors.centerIn: parent
        size: 13
        strokeWidth: root.isAll ? 2.4 : 2
        color: root.isAll ? (root.chosen ? Theme.text : "transparent")
          : root.quietUntil > 0 ? Theme.accent
          : moonMouse.containsMouse ? Theme.muted : Theme.tint(0.2)
        path: root.isAll ? Icons.check : Icons.moon
      }

      MouseArea {
        id: moonMouse
        anchors.fill: parent
        enabled: !root.isAll
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.quietToggled()
      }
    }
  }
}

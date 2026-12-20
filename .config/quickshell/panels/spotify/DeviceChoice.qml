import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Spotify.js" as Spotify

Item {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null

  readonly property bool active: !!modelData.active
  readonly property string kind: active ? "playing" : modelData.type

  width: parent ? parent.width : 0
  height: 46

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.menuRow
    color: root.index === root.controller.deviceSel ? Theme.hover : "transparent"
  }

  Rectangle {
    id: badge
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    width: Style.size.tileSmall
    height: Style.size.tileSmall
    radius: 8
    color: root.active ? Theme.alpha(Theme.green, 0.16) : Theme.group

    Icon {
      anchors.centerIn: parent
      path: Spotify.deviceIcon(root.modelData.type)
      size: 14
      color: root.active ? Theme.green : Theme.muted
    }
  }

  Column {
    anchors.left: badge.right
    anchors.leftMargin: Style.space.lg
    anchors.right: check.left
    anchors.rightMargin: Style.space.md
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    Label {
      width: parent.width
      text: root.modelData.local ? "This PC" : root.modelData.name
      font.weight: Style.weight.medium
    }

    Label {
      width: parent.width
      text: root.modelData.local ? `${root.modelData.name} · ${root.kind}` : root.kind
      font.pixelSize: Style.font.small
      color: root.active ? Theme.green : Theme.muted
    }
  }

  Icon {
    id: check
    visible: root.active
    anchors.right: parent.right
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    path: Icons.check
    size: 14
    strokeWidth: 2
    color: Theme.green
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: root.controller.hoverDevice(root.index)
    onClicked: {
      root.controller.pickDevice(root.index)
      root.controller.focusField()
    }
  }
}

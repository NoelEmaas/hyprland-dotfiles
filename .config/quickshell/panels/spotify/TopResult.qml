import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null
  property var block: null

  readonly property var item: block.item
  readonly property bool current: block.idx === controller.sel

  width: parent ? parent.width : 0
  height: 64

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.card
    color: Theme.group
    border.width: root.current ? 2 : 1
    border.color: root.current ? Theme.accent : root.controller.edge
  }

  Cover {
    id: cover
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    width: 48
    height: 48
    corner: 8
    round: root.item.kind === "artist"
    item: root.item
  }

  Column {
    anchors.left: cover.right
    anchors.leftMargin: Style.space.xl
    anchors.right: play.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Label {
      width: parent.width
      text: root.item.title || ""
      font.pixelSize: Style.font.heading
      font.weight: Style.weight.bold
    }

    Label {
      width: parent.width
      text: "Top result · " + (root.item.sub || "")
      font.pixelSize: Style.font.body
      color: Theme.muted
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPositionChanged: root.controller.hover(root.block.idx)
    onClicked: mouse => {
      root.controller.focusField()
      root.controller.activate(root.block.idx, (mouse.modifiers & Qt.ControlModifier) !== 0)
    }
  }

  RoundButton {
    id: play
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    width: 36
    height: 36
    icon: Icons.play
    iconSize: 16
    fill: Theme.accent
    ink: Theme.onColor
    onClicked: root.controller.play(root.item)
  }
}

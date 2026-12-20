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

  readonly property bool first: index === 0
  readonly property bool current: modelData.id === controller.menuCurrent
  readonly property bool lit: index === controller.menuSel

  width: parent ? parent.width : 0
  height: 32 + (first ? 9 : 0)

  Item {
    width: parent.width
    height: Style.size.menuRow

    RaisedTile {
      visible: root.lit
      anchors.fill: parent
      radius: Style.radius.menuRow
      inset: 2
    }

    Icon {
      anchors.left: parent.left
      anchors.leftMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      size: 15
      strokeWidth: 1.75
      path: root.modelData.icon
      color: root.lit || root.current ? Theme.text : Theme.muted
    }

    Label {
      anchors.left: parent.left
      anchors.leftMargin: 35
      anchors.right: parent.right
      anchors.rightMargin: 44
      anchors.verticalCenter: parent.verticalCenter
      text: root.modelData.label
      font.weight: Style.weight.medium
    }

    Icon {
      visible: root.current
      anchors.right: parent.right
      anchors.rightMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      size: 14
      strokeWidth: 2
      path: Icons.check
      color: Theme.accent
    }

    Label {
      visible: !root.current
      anchors.right: parent.right
      anchors.rightMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      text: Spotify.count(root.modelData.count)
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }
      color: Theme.faint
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onEntered: root.controller.hoverMenu(root.index)
      onClicked: {
        root.controller.pickMenu(root.index)
        root.controller.focusField()
      }
    }
  }

  Rectangle {
    visible: root.first
    x: 6
    y: 36
    width: parent.width - 12
    height: 1
    color: Theme.divider
  }
}

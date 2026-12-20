import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property var mixer: null
  property Controller controller: null
  property var node: null
  property bool first: false
  property bool last: false
  property bool hasCursor: false

  readonly property real volume: node && node.audio ? node.audio.volume : 0
  readonly property bool muted: !!(node && node.audio && node.audio.muted)
  readonly property string label: mixer.streamLabel(node)

  signal hovered()

  width: parent ? parent.width : 0
  height: Style.size.row

  onHasCursorChanged: if (hasCursor) controller.reveal(root)

  CursorFill {
    shown: root.hasCursor
    roundTop: root.first
    roundBottom: root.last
  }

  Rectangle {
    visible: !root.first
    width: parent.width
    height: 1
    color: Theme.divider
  }

  Rectangle {
    id: appTile
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    width: Style.size.tileMini
    height: Style.size.tileMini
    radius: Style.radius.tileMini
    color: Theme.raised
    opacity: root.muted ? 0.5 : 1

    Icon {
      anchors.centerIn: parent
      size: 14
      strokeWidth: 1.75
      path: root.muted ? Icons.speakerMute : Icons.forApp(root.label)
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.mixer.toggleStreamMute(root.node)
    }
  }

  Label {
    id: name
    anchors.left: appTile.right
    anchors.leftMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    width: 96
    text: root.label
    font.weight: Style.weight.medium
  }

  Slider {
    id: slider
    anchors.left: name.right
    anchors.leftMargin: 12 - knobSize / 2
    anchors.right: percent.left
    anchors.rightMargin: 12 - knobSize / 2
    anchors.verticalCenter: parent.verticalCenter
    value: root.volume
    opacity: root.muted ? 0.5 : 1
    onMoved: next => root.mixer.setStreamVolume(root.node, next)
    onRightClicked: root.mixer.toggleStreamMute(root.node)
  }

  Percent {
    id: percent
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    level: slider.dragging ? slider.liveValue : root.volume
    color: Theme.muted
    font.pixelSize: Style.font.body
    font.weight: Style.weight.regular
  }

  HoverHandler {
    onHoveredChanged: if (hovered) root.hovered()
  }
}

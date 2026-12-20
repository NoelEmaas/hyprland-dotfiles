import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property int index
  property string kind: ""

  readonly property var widths: [0.46, 0.34, 0.52, 0.4, 0.28, 0.44, 0.36, 0.5, 0.3]
  readonly property bool track: kind === "track"
  readonly property real lineWidth: width - 140

  width: parent ? parent.width : 0
  opacity: Math.max(0.3, 1 - index * 0.12)

  Skeleton {
    id: lead
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    width: root.track ? 14 : root.kind === "playlist" ? 32 : 34
    height: root.track ? 8 : width
    radius: root.track ? 3 : 5
  }

  Column {
    anchors.left: lead.right
    anchors.leftMargin: root.track ? 22 : 10
    anchors.verticalCenter: parent.verticalCenter
    spacing: 7

    Skeleton {
      width: root.lineWidth * root.widths[root.index % root.widths.length]
      height: 9
      radius: Style.radius.line
    }

    Skeleton {
      visible: root.kind === "song"
      width: root.lineWidth * root.widths[(root.index + 4) % root.widths.length] * 0.55
      height: 7
      radius: Style.radius.line
    }
  }

  Skeleton {
    anchors.right: parent.right
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    width: root.kind === "playlist" ? 44 : 30
    height: 8
    radius: Style.radius.line
  }
}

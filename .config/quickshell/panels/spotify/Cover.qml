import QtQuick
import Quickshell.Widgets
import qs.core
import qs.ui
import "Icons.js" as Icons

ClippingRectangle {
  id: root

  property var item: null
  property real corner: 5
  property bool round: false

  readonly property bool liked: !!item && item.kind === "liked"
  readonly property string picture: item && item.image ? "file://" + item.image : ""

  radius: round ? width / 2 : corner
  color: liked ? Qt.darker(Theme.accent, 1.55) : Theme.group

  Image {
    anchors.fill: parent
    visible: root.picture !== "" && status === Image.Ready
    source: root.picture
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    sourceSize.width: Math.ceil(root.width * 2)
    sourceSize.height: Math.ceil(root.height * 2)
  }

  Icon {
    visible: root.picture === ""
    anchors.centerIn: parent
    path: root.liked ? Icons.heart : root.item && root.item.kind === "artist" ? Icons.user : Icons.note
    filled: root.liked
    size: Math.max(12, Math.round(root.width * 0.42))
    strokeWidth: 1.6
    color: root.liked ? Theme.onAccent : Theme.faint
  }
}

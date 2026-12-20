import QtQuick
import Quickshell.Widgets
import qs.core
import qs.ui
import "Clipboard.js" as Clip

ClippingRectangle {
  id: root

  property var row: null
  property int revision: 0
  property var ready: ({})
  property real tile: 28

  readonly property bool swatch: row !== null && row.kind === "color"
  readonly property bool picture: row !== null && row.kind === "image" && thumb.status === Image.Ready

  width: tile
  height: tile
  radius: Math.round(tile / 4)
  color: swatch ? row.preview.trim() : Theme.group
  border.width: 1
  border.color: Theme.tint(0.08)

  Image {
    id: thumb
    anchors.fill: parent
    visible: root.picture
    source: root.row && root.row.kind === "image" && root.ready[root.row.cache] ? `file://${root.row.cache}?v=${root.revision}` : ""
    sourceSize: Qt.size(root.tile * 2, root.tile * 2)
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
  }

  Icon {
    anchors.centerIn: parent
    visible: !root.swatch && !root.picture
    path: root.row ? Clip.icons[root.row.kind] : ""
    size: Math.round(root.tile * 0.52)
    color: Theme.muted
  }
}

import QtQuick
import "Spotify.js" as Spotify

Item {
  id: root

  property string kind: ""
  property int count: 0

  readonly property real tileWidth: Math.floor((width - 6 - 12 * (Spotify.tilesPerRow - 1)) / Spotify.tilesPerRow)
  readonly property bool listed: kind !== "tiles" && kind !== "top"
  readonly property real rowHeight: kind === "track" ? 34 : kind === "playlist" ? 44 : 46

  width: parent ? parent.width : 0
  height: kind === "tiles" ? tileWidth + 32 : kind === "top" ? 64 : count * rowHeight

  GhostTiles {
    visible: root.kind === "tiles"
    x: 3
    y: 4
    size: root.tileWidth
  }

  GhostTop {
    visible: root.kind === "top"
    anchors.fill: parent
  }

  Column {
    visible: root.listed
    width: parent.width

    Repeater {
      model: root.listed ? root.count : 0

      GhostRow {
        kind: root.kind
        height: root.rowHeight
      }
    }
  }
}

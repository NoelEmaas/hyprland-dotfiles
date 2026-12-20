import QtQuick
import "Spotify.js" as Spotify
import qs.core

Item {
  id: root

  property Controller controller: null
  property var tiles: []

  readonly property real tileWidth: Math.floor((width - 6 - 12 * (Spotify.tilesPerRow - 1)) / Spotify.tilesPerRow)

  width: parent ? parent.width : 0
  height: tileWidth + 32

  Row {
    x: 3
    y: 4
    spacing: Style.space.xl

    Repeater {
      model: root.tiles

      CoverTile {
        controller: root.controller
        size: root.tileWidth
      }
    }
  }
}

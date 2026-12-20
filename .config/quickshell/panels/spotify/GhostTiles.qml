import QtQuick
import qs.core
import qs.ui
import "Spotify.js" as Spotify

Row {
  id: root

  property real size: 80

  spacing: Style.space.xl

  Repeater {
    model: [0.72, 0.58, 0.8, 0.64, 0.5, 0.7].slice(0, Spotify.tilesPerRow)

    Column {
      id: ghost

      required property var modelData

      spacing: 9

      Skeleton {
        width: root.size
        height: root.size
        radius: 8
      }

      Skeleton {
        width: root.size * ghost.modelData
        height: 9
        radius: Style.radius.line
      }
    }
  }
}

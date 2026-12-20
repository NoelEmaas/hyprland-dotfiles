import QtQuick
import qs.core
import qs.ui
import "Glyphs.js" as Glyphs

Card {
  id: root

  property var player: null

  readonly property real volume: player ? Math.max(0, Math.min(1, Number(player.volume) || 0)) : 0

  height: Style.size.row
  radius: Style.radius.card

  Icon {
    id: speaker
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    path: Glyphs.speaker
    size: 16
    color: Theme.muted
  }

  Slider {
    anchors.left: speaker.right
    anchors.leftMargin: Style.space.xl
    anchors.right: percent.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    value: root.volume
    onMoved: value => {
      if (root.player)
        root.player.volume = value
    }
  }

  Label {
    id: percent
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    width: 40
    horizontalAlignment: Text.AlignRight
    text: `${Math.round(root.volume * 100)}%`
    color: Theme.muted
    font.pixelSize: Style.font.body
    font.features: { "tnum": 1 }
  }
}

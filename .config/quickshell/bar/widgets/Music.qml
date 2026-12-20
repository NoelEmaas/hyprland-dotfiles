import QtQuick
import Quickshell
import qs.core
import qs.ui
import qs.services.media
import ".."
import "wing"
import qs.panels.music
import "../../panels/music/Music.js" as Music
import "../../core/Format.js" as Format

BarItem {
  id: root

  readonly property var screen: QsWindow.window ? QsWindow.window.screen : null
  readonly property bool landscape: screen === null || screen.width >= screen.height
  readonly property var player: Media.activePlayer
  readonly property bool hasTrack: Music.hasTrack(player)

  function press(button) {
    if (button === Qt.LeftButton) {
      if (!opener.claimPress())
        panel.toggle()
      return
    }
    if (button === Qt.MiddleButton)
      Media.runAction("playPause", false)
    else if (button === Qt.RightButton)
      Media.runAction("next", false)
  }

  function scroll(delta) {
    if (delta !== 0)
      Media.runAction(delta < 0 ? "next" : "previous", false)
  }

  visible: landscape
  implicitWidth: landscape ? 220 : 0

  HoverOpen {
    id: opener
    panel: panel
    hovered: wing.hovered
  }

  Wing {
    id: wing
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    mirrored: true
    title: root.hasTrack ? Format.cleanText(root.player.trackTitle) : "Not playing"
    subtitle: root.hasTrack ? Music.subtitle(root.player) : "Music"
    rollKey: root.hasTrack ? `${root.player.trackTitle}\n${root.player.trackArtist}` : ""
    panelOpen: panel.opened
    pinned: panel.opened && !opener.hoverMode
    onPressed: button => root.press(button)
    onWheelMoved: delta => root.scroll(delta)

    CoverArt {
      anchors.fill: parent
      radius: Style.radius.tileMini
      source: Music.artUrl(root.player)
      placeholder: !root.hasTrack
    }
  }

  Item {
    id: cardAnchor
    anchors.right: wing.right
    anchors.rightMargin: -8
    width: panel.contentWidth + panel.padding * 2
    height: 1
  }

  MusicPanel {
    id: panel
    screen: root.screen
    anchorItem: cardAnchor
  }
}

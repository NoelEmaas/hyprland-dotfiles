import QtQuick
import Quickshell.Services.Mpris
import "Glyphs.js" as Glyphs
import qs.core

Item {
  id: root

  property Controller controller: null

  readonly property var player: controller.current

  height: 56

  Row {
    anchors.centerIn: parent
    spacing: Style.space.xxl

    ControlButton {
      anchors.verticalCenter: parent.verticalCenter
      iconPath: Glyphs.shuffle
      stroke: true
      available: !!root.player && root.player.shuffleSupported
      active: available && root.player.shuffle === true
      onActivated: root.player.shuffle = !root.player.shuffle
    }

    ControlButton {
      anchors.verticalCenter: parent.verticalCenter
      iconPath: Glyphs.next
      mirrored: true
      available: !!root.player && root.player.canGoPrevious
      onActivated: root.controller.skip(-1)
    }

    PlayButton {
      anchors.verticalCenter: parent.verticalCenter
      playing: root.controller.playing
      onActivated: root.controller.togglePlaying()
    }

    ControlButton {
      anchors.verticalCenter: parent.verticalCenter
      iconPath: Glyphs.next
      available: !!root.player && root.player.canGoNext
      onActivated: root.controller.skip(1)
    }

    ControlButton {
      anchors.verticalCenter: parent.verticalCenter
      iconPath: Glyphs.repeat
      stroke: true
      available: !!root.player && root.player.loopSupported
      active: available && root.player.loopState !== MprisLoopState.None
      badge: available && root.player.loopState === MprisLoopState.Track ? "1" : ""
      onActivated: root.controller.cycleLoop()
    }
  }
}

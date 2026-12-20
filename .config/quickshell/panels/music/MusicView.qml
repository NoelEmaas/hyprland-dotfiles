import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null

  function focusKeys() {
    keys.forceActiveFocus()
  }

  implicitHeight: column.implicitHeight

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Stagger {
    target: column
    play: root.controller.opened
    distance: 8
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space.xl

    EmptyState {
      visible: !root.controller.hasTrack
      width: parent.width
    }

    TrackHero {
      visible: root.controller.hasTrack
      width: parent.width
      controller: root.controller
    }

    SeekBar {
      visible: root.controller.hasTrack && root.controller.length > 0
      width: parent.width
      controller: root.controller
    }

    Controls {
      visible: root.controller.hasTrack
      width: parent.width
      controller: root.controller
    }

    VolumeRow {
      visible: root.controller.hasTrack && root.controller.current.volumeSupported
      width: parent.width
      player: root.controller.current
    }

    PlayerPicker {
      visible: root.controller.players.length > 1
      width: parent.width
      controller: root.controller
    }
  }
}

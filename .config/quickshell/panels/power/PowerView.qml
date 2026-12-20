import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property var battery: null
  property Controller controller: null
  property bool playing: false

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

  Column {
    id: column
    width: parent.width
    spacing: Style.space.section

    Header {
      battery: root.battery
      playing: root.playing
    }

    StatTiles {
      stats: root.battery.stats
    }

    UsageChart {
      usage: root.battery.usage
    }

    ProfilePicker {
      battery: root.battery
      controller: root.controller
    }
  }

  Stagger {
    target: column
    play: root.playing
    fade: false
    distance: 8
  }
}

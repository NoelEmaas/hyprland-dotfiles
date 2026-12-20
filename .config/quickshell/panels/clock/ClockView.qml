import QtQuick
import qs.core
import qs.ui

Item {
  id: root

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

  Connections {
    target: root.controller
    function onEditingFinished() { root.focusKeys() }
  }

  Stagger {
    target: column
    play: root.playing
    fade: false
    distance: 8
  }

  Column {
    id: column
    width: parent.width
    spacing: 18

    Card {
      width: parent.width
      height: top.implicitHeight + 24

      Column {
        id: top
        x: 12
        y: 12
        width: parent.width - 24
        spacing: Style.space.xl

        MonthHeader {
          width: parent.width
          controller: root.controller
        }

        WeekStrip {
          width: parent.width
          controller: root.controller
        }
      }
    }

    Card {
      width: parent.width
      height: grid.implicitHeight + 14

      MonthGrid {
        id: grid
        x: 8
        y: 6
        width: parent.width - 16
        controller: root.controller
      }
    }

    ProgressSection {
      width: parent.width
      controller: root.controller
    }

    LifeEditor {
      width: parent.width
      controller: root.controller
    }
  }
}

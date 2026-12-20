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

  implicitHeight: content.implicitHeight

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Column {
    id: content
    width: parent.width

    Identity {
      width: parent.width
      system: root.controller.system
    }

    Rectangle { x: 4; width: parent.width - 8; height: 1; color: Theme.divider }
    Item { width: 1; height: 10 }

    Row {
      id: toggleRow
      x: 4
      spacing: Style.space.sm

      Repeater {
        model: root.controller.toggles

        QuickToggle {
          required property var modelData

          width: Math.floor((content.width - 8 - toggleRow.spacing * (root.controller.toggles.length - 1)) / root.controller.toggles.length)
          iconPath: modelData.icon
          lit: root.controller.toggleOn(modelData.key)
          onFlipped: root.controller.flip(modelData.key)
        }
      }
    }

    Item { width: 1; height: 10 }
    Rectangle { x: 4; width: parent.width - 8; height: 1; color: Theme.divider }
    Item { width: 1; height: 6 }

    Repeater {
      model: root.controller.items

      MenuRow {
        required property var modelData
        required property int index

        width: content.width
        item: modelData
        controller: root.controller
        lit: root.controller.current === index
        onHovered: root.controller.setCurrent(index)
        onTriggered: root.controller.act(modelData)
      }
    }
  }

  Stagger {
    target: content
    play: root.playing
    distance: 8
    step: 20
  }

  Stagger {
    target: toggleRow
    play: root.playing
    distance: 6
    step: 40
    overshoot: 1.6
  }
}

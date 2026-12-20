import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store

  function focusKeys() {
    keys.forceActiveFocus()
  }

  implicitHeight: column.implicitHeight

  MouseArea {
    anchors.fill: parent
    onClicked: root.focusKeys()
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Stagger {
    target: column
    play: root.controller.opened
    fade: false
    distance: 8
  }

  Column {
    id: column
    width: parent.width
    spacing: Style.space.section

    PanelHeader {
      cursor: root.controller.cursor
      iconPath: Icons.bluetooth
      lit: root.store.powered
      title: "Bluetooth"
      phrase: root.controller.phraseShown ? root.controller.phrases.current : ""
      subtitle: root.controller.subtitle
      settingsShown: root.controller.settingsApp.available
      toggleShown: root.store.hasAdapter
      toggleChecked: root.store.powered
      onToggled: root.store.togglePower()
      onSettingsOpened: root.controller.openSettings()
    }

    DeviceSection {
      visible: root.controller.connectedRows.length > 0
      title: "Connected"
      rows: root.controller.connectedRows
      controller: root.controller
    }

    DeviceList {
      visible: root.controller.knownRows.length > 0 || root.store.discovering
      controller: root.controller
    }

    EmptyNote {
      visible: !root.store.powered
      text: root.store.hasAdapter ? "Turn Bluetooth on to scan" : "No Bluetooth adapter"
    }
  }
}

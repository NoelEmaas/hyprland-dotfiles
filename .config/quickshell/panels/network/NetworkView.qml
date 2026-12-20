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

  Connections {
    target: root.controller

    function onFocusRequested() {
      root.focusKeys()
    }
  }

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
      iconPath: root.controller.summary.heroIcon
      lit: root.controller.summary.lit
      dimmed: !root.controller.store.managed
      title: root.controller.summary.title
      subtitle: root.controller.summary.subtitle
      subtitleColor: root.controller.store.restricted ? Theme.yellow : Theme.muted
      settingsShown: root.controller.settingsApp.available
      toggleShown: root.controller.store.canToggleWifi
      toggleChecked: root.controller.store.wifiEnabled
      onToggled: root.controller.toggleWifi()
      onSettingsOpened: root.controller.openSettings()
    }

    PortalButton {
      visible: root.controller.store.hasPortal
      controller: root.controller
    }

    ConnectionCard {
      visible: root.controller.summary.cardShown
      controller: root.controller
    }

    BandSection {
      visible: root.controller.bandShown
      controller: root.controller
    }

    NetworkList {
      visible: root.controller.store.hasWifi
      controller: root.controller
    }
  }
}

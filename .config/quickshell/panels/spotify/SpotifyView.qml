import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null

  readonly property bool ready: controller.store.ready

  width: parent ? parent.width : 0
  implicitHeight: column.implicitHeight

  function focusField() {
    if (controller.store.ready)
      searchBar.focusField()
    else if (setup.visible)
      setup.focusField()
    else
      keys.forceActiveFocus()
  }

  Connections {
    target: root.controller

    function onFocusRequested() {
      root.focusField()
    }

    function onSearchFocusRequested() {
      searchBar.focusField()
    }

    function onSearchClearRequested() {
      searchBar.clear()
    }

    function onRevealRequested() {
      Qt.callLater(() => list.ensureVisible(root.controller.sel))
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: {
      root.controller.closePopups()
      root.controller.focusField()
    }
  }

  Item {
    id: keys
    focus: true
    Keys.onEscapePressed: root.controller.dismiss()
  }

  Column {
    id: column
    width: parent.width

    Item {
      width: 1
      height: 14
    }

    SearchBar {
      id: searchBar
      controller: root.controller
    }

    Item {
      visible: root.ready
      width: parent.width
      height: visible ? 15 : 0

      Rectangle {
        y: 14
        width: parent.width
        height: 1
        color: Theme.divider
      }

      Runner {
        y: 13
        width: parent.width
        height: 3
        busy: root.controller.busy
      }
    }

    BlockList {
      id: list
      controller: root.controller
    }

    Item {
      visible: root.ready
      width: parent.width
      height: visible ? 13 : 0

      Rectangle {
        width: parent.width
        height: 1
        color: Theme.divider
      }
    }

    NowPlaying {
      id: nowPlaying
      controller: root.controller
    }

    Setup {
      id: setup
      controller: root.controller
    }

    Item {
      width: 1
      height: 16
    }
  }

  SectionMenu {
    controller: root.controller
    y: 14 + 50 + 6
  }

  DeviceMenu {
    controller: root.controller
    y: nowPlaying.y - height - 8
  }
}

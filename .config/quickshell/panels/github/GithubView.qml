import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property real sheetHeight: 0

  readonly property alias keys: keys
  readonly property int breathingRoom: 58
  readonly property real chromeHeight: header.height + tabs.height + search.height + searchGap.height + footerGap.height + footerRow.height
  readonly property int listMax: Math.max(260, sheetHeight - Style.size.bar - chromeHeight - breathingRoom)

  function focusByState() {
    if (controller.picking)
      search.focusField()
    else if (controller.mode !== "merge" || controller.formFocus !== "title")
      keys.forceActiveFocus()
  }

  function revealSoon() {
    Qt.callLater(list.reveal)
    revealLater.restart()
  }

  width: parent ? parent.width : 0
  implicitHeight: column.implicitHeight

  Connections {
    target: root.controller

    function onFocusRequested() {
      root.focusByState()
    }

    function onKeysFocusRequested() {
      keys.forceActiveFocus()
    }

    function onRevealRequested() {
      root.revealSoon()
    }

    function onScrollTopRequested() {
      list.scrollToTop()
    }

    function onSearchClearRequested() {
      search.clear()
    }

    function onRepoRevealRequested() {
      repoList.reveal()
    }

    function onRepoScrollTopRequested() {
      repoList.scrollToTop()
    }
  }

  Timer {
    id: revealLater
    interval: Style.duration(Style.motion.slow) + 20
    onTriggered: list.reveal()
  }

  MouseArea {
    anchors.fill: parent
    onClicked: root.controller.refocus()
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.priority: Keys.BeforeItem
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Column {
    id: column
    width: parent.width

    Header {
      id: header
      controller: root.controller
    }

    Tabs {
      id: tabs
      controller: root.controller
    }

    RepoSearch {
      id: search
      controller: root.controller
    }

    Item {
      id: searchGap
      width: 1
      height: 2
    }

    RepoList {
      id: repoList
      controller: root.controller
      maxHeight: root.listMax
    }

    PullList {
      id: list
      controller: root.controller
      maxHeight: root.listMax
    }

    Item {
      id: footerGap
      width: 1
      height: 16
    }

    Item {
      id: footerRow
      width: parent.width
      height: footer.height

      HintBar {
        id: footer
        width: parent.width
        hints: root.controller.hints
        message: root.controller.flash.message
        alarming: root.controller.flash.alarming
      }

      Label {
        visible: root.controller.flash.message === "" && text !== ""
        anchors.right: parent.right
        anchors.rightMargin: 28
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -1
        font.pixelSize: Style.font.body
        color: Theme.muted
        text: root.controller.status
      }
    }
  }
}

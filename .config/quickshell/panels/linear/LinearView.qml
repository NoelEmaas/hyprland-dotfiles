import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property real sheetHeight: 0

  readonly property alias keys: keys
  readonly property int breathingRoom: 60
  readonly property int readerOverlap: 60
  readonly property real chromeHeight: header.height + keySetup.height + toolbar.height + footerGap.height + footer.height
  readonly property int listMax: Math.max(260, sheetHeight - Style.size.bar - chromeHeight - breathingRoom)

  function focusByState() {
    if (controller.store.hasKey === false)
      keySetup.focusField()
    else if (controller.picking)
      picker.focusField()
    else if (controller.searchOn && controller.openId === "")
      toolbar.focusSearch()
    else
      keys.forceActiveFocus()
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

    function onSearchFocusRequested() {
      toolbar.focusSearch()
    }

    function onSearchClearRequested() {
      toolbar.clearSearch()
    }

    function onRevealRequested() {
      Qt.callLater(list.reveal)
      revealLater.restart()
    }

    function onScrollTopRequested() {
      list.scrollToTop()
    }

    function onPickerResetRequested() {
      picker.reset()
    }

    function onReaderTopRequested() {
      reader.scrollToTop()
    }

    function onReaderScrollRequested(delta) {
      reader.scrollBy(delta)
    }

    function onReaderPageRequested(direction) {
      reader.scrollBy(direction * (reader.height - root.readerOverlap))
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

    KeySetup {
      id: keySetup
      controller: root.controller
    }

    Toolbar {
      id: toolbar
      controller: root.controller
    }

    IssueList {
      id: list
      controller: root.controller
      maxHeight: root.listMax
    }

    Reader {
      id: reader
      controller: root.controller
      maxHeight: root.listMax
    }

    Item {
      id: footerGap
      width: 1
      height: 16
    }

    HintBar {
      id: footer
      width: parent.width
      hints: root.controller.hints
      message: root.controller.flash.message
      alarming: root.controller.flash.alarming
    }
  }

  ChoiceMenu {
    controller: root.controller
    list: list
    sheetHeight: root.height
  }

  TeamPicker {
    id: picker
    controller: root.controller
    sheetHeight: root.height
  }
}

import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property real sheetHeight: 0

  readonly property alias keys: keys
  readonly property int breathingRoom: 159
  readonly property int listFloor: 176
  readonly property int listCeiling: 359
  readonly property real chromeHeight: header.height + tabs.height + divider.height + footerGap.height + footer.height
  readonly property int listMax: Math.min(listCeiling, Math.max(listFloor, sheetHeight - Style.size.bar - chromeHeight - breathingRoom))

  width: parent ? parent.width : 0
  implicitHeight: column.implicitHeight

  Connections {
    target: root.controller

    function onFocusRequested() {
      if (root.controller.composing)
        composer.focusField()
      else
        keys.forceActiveFocus()
    }

    function onKeysFocusRequested() {
      keys.forceActiveFocus()
    }

    function onRevealRequested(index) {
      list.reveal(index)
    }

    function onScrollTopRequested() {
      list.scrollToTop()
    }

    function onComposerResetRequested() {
      composer.reset()
    }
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

    AskBox {
      controller: root.controller
    }

    Tabs {
      id: tabs
      controller: root.controller
    }

    Item {
      id: divider
      width: parent.width
      height: 9

      Rectangle {
        x: 20
        y: 8
        width: parent.width - 40
        height: 1
        color: Theme.divider
      }
    }

    Composer {
      id: composer
      controller: root.controller
    }

    RowList {
      id: list
      controller: root.controller
      maxHeight: root.listMax
    }

    TransferStrip {
      controller: root.controller
    }

    Item {
      id: footerGap
      width: 1
      height: 20
    }

    Footer {
      id: footer
      controller: root.controller
    }
  }
}

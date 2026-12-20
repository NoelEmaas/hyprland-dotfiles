import QtQuick
import qs.core
import qs.ui
import "Launcher.js" as Launcher

Item {
  id: root

  property Controller controller: null

  function focusField() {
    header.focusField()
  }

  width: parent ? parent.width : 0
  implicitHeight: 560

  Connections {
    target: root.controller

    function onFocusRequested() {
      root.focusField()
    }

    function onTextRequested(text) {
      header.setText(text)
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: {
      root.controller.closeMenu()
      root.focusField()
    }
  }

  SearchHeader {
    id: header
    icon: root.controller.section ? root.controller.section.icon : Launcher.icons.layers
    scopeLabel: root.controller.section ? root.controller.section.label : "All"
    scoped: root.controller.scope !== ""
    expanded: root.controller.menuOpen
    placeholder: root.controller.section ? `Search ${root.controller.section.label.toLowerCase()}` : "Search apps, settings and commands"
    keyHandler: event => root.controller.handleKey(event)
    releaseHandler: event => root.controller.handleRelease(event)
    onEdited: text => root.controller.edit(text)
    onScopeClicked: root.controller.toggleMenu()
    onEscClicked: root.controller.dismiss()
  }

  FilterChips {
    id: chips
    y: header.height + 6
    visible: root.controller.chips.length > 0
    controller: root.controller
  }

  ResultList {
    y: header.height + (chips.visible ? chips.height + 6 : 8)
    width: parent.width
    height: footer.y - y
    controller: root.controller
  }

  HintBar {
    id: footer
    y: root.height - height
    width: parent.width
    hints: root.controller.hints
    message: root.controller.flash.message
    alarming: root.controller.flash.alarming
  }

  ScopeMenu {
    x: 27
    y: header.height + 2
    controller: root.controller
  }
}

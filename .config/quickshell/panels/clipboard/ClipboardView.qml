import QtQuick
import qs.core
import qs.ui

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
    onClicked: root.focusField()
  }

  SearchHeader {
    id: header
    icon: root.controller.scope.icon
    scopeLabel: root.controller.scope.label
    scoped: root.controller.scope.id !== ""
    placeholder: root.controller.scope.id !== "" ? `Search ${root.controller.scope.label.toLowerCase()}` : "Search clipboard history"
    count: root.controller.count
    keyHandler: event => root.controller.handleKey(event)
    onEdited: text => root.controller.edit(text)
    onScopeClicked: root.controller.stepScope(1)
    onEscClicked: root.controller.dismiss()
  }

  Item {
    id: body
    y: header.height + 10
    width: parent.width
    height: footer.y - y

    ClipList {
      id: list
      width: 404
      height: parent.height
      visible: root.controller.matches.length > 0
      controller: root.controller
    }

    Preview {
      anchors.left: list.right
      anchors.leftMargin: Style.space.md
      anchors.right: parent.right
      anchors.rightMargin: 20
      height: parent.height - 12
      visible: list.visible
      controller: root.controller
    }

    EmptyState {
      anchors.centerIn: parent
      anchors.verticalCenterOffset: -16
      visible: root.controller.history.loaded && root.controller.matches.length === 0 || root.controller.history.failed
      controller: root.controller
    }
  }

  HintBar {
    id: footer
    y: root.height - height
    width: parent.width
    visible: !root.controller.confirming
    hints: root.controller.hints
    message: root.controller.flash.message
    alarming: root.controller.flash.alarming
  }

  ClearBar {
    y: footer.y
    width: parent.width
    visible: root.controller.confirming
    total: root.controller.unpinned.length
    keepsPinned: root.controller.unpinned.length < root.controller.history.entries.length
  }
}

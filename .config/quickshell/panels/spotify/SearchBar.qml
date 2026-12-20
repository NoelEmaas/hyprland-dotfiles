import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property bool typed: field.text !== ""

  function focusField() {
    field.forceActiveFocus()
  }

  function clear() {
    field.text = ""
  }

  visible: controller.store.ready
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? 50 : 0

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.well
    color: root.controller.fieldColor
    border.width: 1
    border.color: root.controller.edge
  }

  ScopeButton {
    id: scopeButton
    anchors.left: parent.left
    anchors.leftMargin: 7
    anchors.verticalCenter: parent.verticalCenter
    controller: root.controller
  }

  Rectangle {
    id: divider
    anchors.left: scopeButton.right
    anchors.leftMargin: 11
    anchors.verticalCenter: parent.verticalCenter
    width: 1
    height: 20
    color: Theme.tint(0.1)
  }

  TextInput {
    id: field
    anchors.left: divider.right
    anchors.leftMargin: Style.space.xl
    anchors.right: trailing.left
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Style.font.heading
    clip: true
    selectByMouse: true
    selectionColor: Theme.soft
    activeFocusOnTab: false
    cursorDelegate: Rectangle {
      width: 2
      height: 20
      y: (field.height - 20) / 2
      color: Theme.accent
      visible: field.text !== "" && field.activeFocus
    }
    onTextChanged: root.controller.setQuery(text)
    Keys.priority: Keys.BeforeItem
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)

    Label {
      anchors.fill: parent
      verticalAlignment: Text.AlignVCenter
      visible: field.text === "" && field.preeditText === ""
      text: "Search Spotify"
      color: Theme.muted
      font.pixelSize: Style.font.heading
    }
  }

  Item {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    width: root.typed ? (root.controller.searching ? 56 : 26) : tabCap.width
    height: 26

    KeyCap {
      id: tabCap
      visible: !root.typed
      anchors.centerIn: parent
      label: "Tab"
    }

    Spinner {
      visible: root.typed && root.controller.searching
      x: 2
      spinning: root.controller.opened && root.controller.searching
    }

    RoundButton {
      visible: root.typed
      anchors.right: parent.right
      width: 26
      height: 26
      icon: Icons.cross
      filled: false
      iconSize: 13
      ink: Theme.muted
      onClicked: {
        root.clear()
        root.focusField()
      }
    }
  }
}

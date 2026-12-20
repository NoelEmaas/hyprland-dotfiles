import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Rectangle {
  id: root

  property Controller controller: null

  readonly property var here: controller.searchGroups[0]
  readonly property var far: controller.searchGroups.length > 1 ? controller.searchGroups[1] : null
  readonly property string count: !controller.searching ? ""
    : far && !far.busy && !far.failed ? here.issues.length + " here · " + far.issues.length + " elsewhere"
    : here.issues.length + " of " + controller.store.issues.length

  function focusField() {
    field.forceActiveFocus()
    field.selectAll()
  }

  function clear() {
    field.text = ""
  }

  height: 32
  radius: Style.radius.input
  color: Theme.light ? Theme.white : Theme.shade(0.3)
  border.width: 1
  border.color: field.activeFocus ? Theme.alpha(Theme.accent, 0.6) : Theme.tint(0.1)

  Rectangle {
    visible: field.activeFocus
    anchors.fill: parent
    anchors.margins: -3
    radius: 13
    color: "transparent"
    border.width: 3
    border.color: Theme.alpha(Theme.accent, 0.14)
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.IBeamCursor
    onClicked: field.forceActiveFocus()
  }

  Icon {
    id: icon
    x: 11
    anchors.verticalCenter: parent.verticalCenter
    path: Icons.search
    size: 14
    strokeWidth: 2
    color: Theme.muted
  }

  TextInput {
    id: field
    anchors.left: icon.right
    anchors.leftMargin: 9
    anchors.right: counter.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.text
    selectionColor: Theme.alpha(Theme.accent, 0.4)
    selectedTextColor: Theme.text
    font.family: Theme.font
    font.pixelSize: Style.font.text
    clip: true
    maximumLength: 100
    onTextChanged: root.controller.setFindText(text)
    Keys.onPressed: event => event.accepted = root.controller.handleSearchKey(event)

    Label {
      visible: field.text === ""
      text: "Search by title or ID"
      color: Theme.faint
    }
  }

  Label {
    id: counter
    anchors.right: escapeCap.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    font.pixelSize: Style.font.body
    color: Theme.faint
    text: root.count
  }

  KeyCap {
    id: escapeCap
    anchors.right: parent.right
    anchors.rightMargin: Style.space.sm
    anchors.verticalCenter: parent.verticalCenter
    label: "Esc"
  }
}

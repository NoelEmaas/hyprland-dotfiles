import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string icon: ""
  property string scopeLabel: ""
  property bool scoped: false
  property bool expanded: false
  property string placeholder: ""
  property string count: ""
  property var keyHandler: event => false
  property var releaseHandler: event => {}

  readonly property alias scopeButton: scopeButton

  signal edited(string text)
  signal scopeClicked()
  signal escClicked()

  function setText(text) {
    if (input.text !== text)
      input.text = text
  }

  function focusField() {
    input.forceActiveFocus()
  }

  width: parent ? parent.width : 0
  height: 64

  Rectangle {
    id: well
    x: 20
    y: 14
    width: parent.width - 40
    height: 50
    radius: Style.radius.well
    color: Theme.light ? Theme.group : Theme.inset
    border.width: 1
    border.color: Theme.tint(0.09)

    ScopePicker {
      id: scopeButton
      x: 7
      anchors.verticalCenter: parent.verticalCenter
      icon: root.icon
      label: root.scopeLabel
      scoped: root.scoped
      expanded: root.expanded
      onClicked: root.scopeClicked()
    }

    Rectangle {
      id: divider
      anchors.left: scopeButton.right
      anchors.leftMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      width: 1
      height: 20
      color: Theme.tint(0.1)
    }

    TextInput {
      id: input
      anchors.left: divider.right
      anchors.leftMargin: Style.space.xl
      anchors.right: tail.left
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      clip: true
      color: Theme.text
      selectionColor: Theme.selection
      selectedTextColor: Theme.text
      font.family: Theme.font
      font.pixelSize: Style.font.heading
      focus: true
      Keys.priority: Keys.BeforeItem
      Keys.onPressed: event => event.accepted = root.keyHandler(event)
      Keys.onReleased: event => root.releaseHandler(event)
      onTextEdited: root.edited(text)
      cursorDelegate: Rectangle {
        width: 2
        height: 20
        radius: 1
        color: Theme.accent
        visible: input.activeFocus
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        visible: input.text === ""
        text: root.placeholder
        color: Theme.faint
        font.pixelSize: Style.font.heading
      }
    }

    Row {
      id: tail
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xxl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xl

      Label {
        anchors.verticalCenter: parent.verticalCenter
        visible: text !== ""
        text: root.count
        color: Theme.faint
        font.pixelSize: Style.font.body
      }

      EscChip {
        anchors.verticalCenter: parent.verticalCenter
        onClicked: root.escClicked()
      }
    }
  }
}

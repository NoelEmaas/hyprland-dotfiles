import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property int repoCount: controller.store.repos.length

  function focusField() {
    field.forceActiveFocus()
  }

  function clear() {
    field.text = ""
  }

  visible: controller.picking
  width: parent.width
  height: visible ? 58 : 0

  Rectangle {
    x: root.controller.side
    y: 12
    width: parent.width - root.controller.side * 2
    height: 40
    radius: Style.radius.input
    color: Theme.light ? Theme.group : Theme.inset
    border.width: 1
    border.color: Theme.tint(field.activeFocus ? 0.14 : 0.09)

    Icon {
      id: icon
      x: 14
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.search
      size: 15
      strokeWidth: 1.9
      color: Theme.muted
    }

    TextInput {
      id: field
      anchors.left: icon.right
      anchors.leftMargin: Style.space.lg
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xxl
      anchors.verticalCenter: parent.verticalCenter
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: Style.font.title
      clip: true
      maximumLength: 100
      selectionColor: Theme.soft
      onTextChanged: root.controller.setQuery(text)
      Keys.onPressed: event => event.accepted = root.controller.handlePickKey(event.key)

      Label {
        visible: field.text === ""
        text: root.repoCount > 5 ? "Search all " + root.repoCount + " repositories" : "Search your repositories"
        color: Theme.faint
        font.pixelSize: Style.font.title
      }
    }
  }
}

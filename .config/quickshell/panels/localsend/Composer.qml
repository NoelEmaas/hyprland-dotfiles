import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  function reset() {
    field.text = ""
  }

  function focusField() {
    field.forceActiveFocus()
  }

  visible: controller.composing
  width: parent.width
  height: visible ? 70 : 0

  Rectangle {
    x: root.controller.side
    y: 14
    width: parent.width - root.controller.side * 2
    height: 46
    radius: Style.radius.well
    color: Theme.light ? Theme.group : Theme.inset
    border.width: 1
    border.color: Theme.tint(field.activeFocus ? 0.14 : 0.09)

    Icon {
      id: icon
      x: 16
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.message
      size: 16
      strokeWidth: 1.75
      color: Theme.muted
    }

    TextInput {
      id: field
      anchors.left: icon.right
      anchors.leftMargin: Style.space.xl
      anchors.right: hint.left
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: Style.font.title
      clip: true
      selectByMouse: true
      selectionColor: Theme.soft
      Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape)
          root.controller.stopCompose()
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
          root.controller.sendMessage(field.text)
        else
          return
        event.accepted = true
      }

      Label {
        visible: field.text === ""
        text: "Message to " + root.controller.deviceName
        color: Theme.faint
        font.pixelSize: Style.font.title
      }
    }

    Row {
      id: hint
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.md
      opacity: field.text.trim() !== "" ? 1 : 0.45

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: "Send"
        font.pixelSize: Style.font.body
        color: Theme.muted
      }

      KeyCap {
        anchors.verticalCenter: parent.verticalCenter
        label: "↵"
      }
    }
  }
}

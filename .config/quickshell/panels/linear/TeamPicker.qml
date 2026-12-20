import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null
  property real sheetHeight: 0

  function reset() {
    field.text = ""
    field.forceActiveFocus()
  }

  function focusField() {
    field.forceActiveFocus()
  }

  function handleKey(event) {
    return controller.handlePickKey(event.key, field.text === "")
  }

  visible: controller.picking
  anchors.fill: parent
  z: 19

  Rectangle {
    y: 74
    width: parent.width
    height: root.sheetHeight - 74 - 50
    color: Theme.alpha(Theme.background, 0.55)

    MouseArea {
      anchors.fill: parent
      onClicked: root.controller.closePicker()
    }
  }

  PopupBox {
    x: root.controller.side
    y: 78
    width: 330
    height: Math.min(column.implicitHeight + 8, root.sheetHeight - 78 - 60)

    Column {
      id: column
      x: 4
      y: 4
      width: parent.width - 8

      Item {
        width: parent.width
        height: 36

        Icon {
          id: icon
          x: 10
          anchors.verticalCenter: parent.verticalCenter
          path: Icons.search
          size: 13
          strokeWidth: 2
          color: Theme.faint
        }

        TextInput {
          id: field
          anchors.left: icon.right
          anchors.leftMargin: Style.space.md
          anchors.right: parent.right
          anchors.rightMargin: Style.space.lg
          anchors.verticalCenter: parent.verticalCenter
          color: Theme.text
          font.family: Theme.font
          font.pixelSize: Style.font.text
          clip: true
          maximumLength: 60
          selectionColor: Theme.soft
          onTextChanged: root.controller.setTeamQuery(text)
          Keys.onPressed: event => event.accepted = root.handleKey(event)

          Label {
            visible: field.text === ""
            text: "Switch team…"
            color: Theme.faint
          }
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Theme.edge
      }

      Item {
        width: 1
        height: 4
      }

      Repeater {
        model: root.controller.teamRows

        TeamRow {
          controller: root.controller
          rows: root.controller.teamRows
        }
      }
    }
  }
}

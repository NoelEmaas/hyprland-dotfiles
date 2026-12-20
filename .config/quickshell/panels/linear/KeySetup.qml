import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store

  function focusField() {
    field.forceActiveFocus()
  }

  function submit() {
    const key = field.text.trim()
    if (key !== "")
      store.submitKey(key)
  }

  visible: store.hasKey === false
  width: parent.width
  height: visible ? box.height + 28 : 0

  Connections {
    target: root.store
    function onKeyAccepted() { field.text = "" }
  }

  Box {
    id: box
    x: root.controller.side
    y: 14
    width: parent.width - root.controller.side * 2
    height: column.implicitHeight + 36

    Column {
      id: column
      x: 18
      y: 18
      width: parent.width - 36
      spacing: Style.space.xl

      Label {
        text: "Connect Linear with a personal API key"
        font.pixelSize: Style.font.title
        font.weight: Style.weight.semibold
      }

      Paragraph {
        width: parent.width
        color: Theme.muted
        text: "Make one in Linear under Settings › Security & access › Personal API keys, with read and write access, then paste it here. It is kept in ~/.local/state/linear-panel, readable only by you, and only ever sent to Linear. Linear’s API is free; the panel asks only for what changed, and nothing while it is closed."
      }

      Rectangle {
        width: parent.width
        height: 40
        radius: Style.radius.input
        color: Theme.light ? Theme.group : Theme.inset
        border.width: 1
        border.color: root.store.keyError ? Theme.alpha(Theme.red, 0.5) : Theme.tint(field.activeFocus ? 0.14 : 0.09)

        Icon {
          id: keyIcon
          x: 14
          anchors.verticalCenter: parent.verticalCenter
          path: Icons.key
          size: 15
          strokeWidth: 1.9
          color: Theme.muted
        }

        Runner {
          x: 10
          y: parent.height - 3
          width: parent.width - 20
          busy: root.store.keyBusy
        }

        TextInput {
          id: field
          anchors.left: keyIcon.right
          anchors.leftMargin: Style.space.lg
          anchors.right: parent.right
          anchors.rightMargin: Style.space.xxl
          anchors.verticalCenter: parent.verticalCenter
          color: Theme.text
          font.family: Theme.mono
          font.pixelSize: Style.font.text
          clip: true
          echoMode: TextInput.Password
          maximumLength: 120
          enabled: !root.store.keyBusy
          Keys.onEscapePressed: root.controller.dismiss()
          Keys.onReturnPressed: root.submit()
          Keys.onEnterPressed: root.submit()

          Label {
            visible: field.text === ""
            text: "lin_api_…"
            color: Theme.faint
            font.family: Theme.mono
          }
        }
      }

      Row {
        spacing: 16

        ActionButton {
          label: "Open Linear’s API key settings"
          icon: Icons.external
          key: "↗"
          onTriggered: root.controller.openUrl("https://linear.app/settings/account/security")
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          font.pixelSize: Style.font.body
          color: Theme.red
          text: root.store.keyBusy ? "" : root.store.keyError
        }
      }
    }
  }
}

import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "LocalSend.js" as LocalSend

Item {
  id: root

  property Controller controller: null

  readonly property var incoming: controller.store.incoming
  readonly property real buttonWidth: (content.width - 16) / 3

  visible: controller.store.asking
  width: parent.width
  height: visible ? box.height + 12 : 0

  Box {
    id: box
    x: root.controller.side
    y: 12
    width: parent.width - root.controller.side * 2
    height: content.implicitHeight + 24

    Column {
      id: content
      x: 12
      y: 12
      width: parent.width - 24
      spacing: Style.space.xl

      Row {
        width: parent.width
        spacing: Style.space.xl

        KindTile {
          anchors.verticalCenter: parent.verticalCenter
          icon: Icons.download
          iconColor: Theme.accent
        }

        Column {
          anchors.verticalCenter: parent.verticalCenter
          width: parent.width - 40
          spacing: Style.space.xxs

          Label {
            width: parent.width
            font.weight: Style.weight.medium
            text: LocalSend.askTitle(root.incoming)
          }

          Label {
            width: parent.width
            font.pixelSize: Style.font.body
            color: Theme.muted
            text: LocalSend.askDetail(root.incoming, root.controller.store.destination)
          }
        }
      }

      Row {
        width: parent.width
        spacing: Style.space.md

        ActionButton {
          width: root.buttonWidth
          label: "Decline"
          key: "N"
          onClicked: root.controller.answer("decline")
        }

        ActionButton {
          width: root.buttonWidth
          label: "Accept"
          key: "Y"
          onClicked: root.controller.answer("accept")
        }

        ActionButton {
          width: root.buttonWidth
          label: "Always accept"
          primary: true
          onClicked: root.controller.answer("always")
        }
      }

      Label {
        width: parent.width
        font.pixelSize: Style.font.body
        color: Theme.faint
        text: "Always accept trusts " + (root.incoming ? root.incoming.from : "this device") + "; later transfers skip this question."
      }
    }
  }
}

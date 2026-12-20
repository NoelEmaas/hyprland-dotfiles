import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null
  property var pr: null

  readonly property bool sameRepo: controller.sameRepo(pr)

  width: parent ? parent.width : 0

  Divider {}

  ConfirmBar {
    title: `Close #${root.pr.n} without merging?`
    note: "It stays on GitHub; ⇧O reopens it"

    Row {
      visible: root.sameRepo
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.md

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: "Delete branch"
        font.pixelSize: Style.font.body
        color: Theme.muted
      }

      Switch {
        anchors.verticalCenter: parent.verticalCenter
        on: root.controller.closeDelete
        onToggled: root.controller.toggleCloseDelete()
      }
    }

    Rectangle {
      visible: root.sameRepo
      anchors.verticalCenter: parent.verticalCenter
      width: 1
      height: 20
      color: Theme.tint(0.1)
    }

    KeyHint {
      anchors.verticalCenter: parent.verticalCenter
      key: "Esc"
      label: "Keep open"
    }

    Button {
      anchors.verticalCenter: parent.verticalCenter
      label: "Close"
      key: "↵"
      onTriggered: root.controller.confirmClose()
    }
  }
}

import QtQuick
import qs.core
import qs.ui

StepBox {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property bool possible: !!store.status.client_id

  height: 58
  opacity: possible ? 1 : 0.5

  Row {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.lg

    StepBadge {
      anchors.verticalCenter: parent.verticalCenter
      number: "3"
    }

    Column {
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxs

      Label {
        text: "Sign in with Spotify"
        font.weight: Style.weight.semibold
      }

      Label {
        text: root.store.signingIn ? "Finish in the browser; this waits for it" : "Opens in the browser. Nothing is kept in your dotfiles."
        font.pixelSize: Style.font.body
        color: Theme.muted
      }
    }
  }

  PillButton {
    x: parent.width - 14 - width
    anchors.verticalCenter: parent.verticalCenter
    label: root.store.signingIn ? "Waiting…" : "Sign in"
    busy: root.store.signingIn
    primary: root.possible
    onClicked: if (root.possible) root.store.signIn()
  }
}

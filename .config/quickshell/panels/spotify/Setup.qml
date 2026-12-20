import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null

  readonly property var store: controller.store

  function focusField() {
    clientStep.focusField()
  }

  visible: store.statusKnown && !store.ready
  x: controller.side
  width: parent.width - controller.side * 2
  spacing: Style.space.lg

  Item {
    width: parent.width
    height: 40

    Label {
      y: 6
      text: "Connect Spotify"
      font.pixelSize: Style.font.heading
      font.weight: Style.weight.bold
    }

    Label {
      anchors.right: parent.right
      y: 9
      text: "Free with your Premium · nothing to pay"
      font.pixelSize: Style.font.body
      color: Theme.faint
    }
  }

  AppStep {
    controller: root.controller
  }

  ClientStep {
    id: clientStep
    controller: root.controller
  }

  SignInStep {
    controller: root.controller
  }

  StartOnStep {
    controller: root.controller
  }

  Label {
    visible: root.store.setupError !== ""
    width: parent.width
    text: root.store.setupError
    font.pixelSize: Style.font.body
    color: Theme.red
  }
}

import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons
import "../../services/network/Network.js" as Net

Item {
  id: root

  property Controller controller: null
  property bool open: false
  property bool enterprise: false
  property bool busy: false
  property bool failed: false

  readonly property bool editing: open && !busy && !failed

  function focusFirst() {
    if (!editing)
      return
    if (enterprise && identity.text === "")
      identity.focusField()
    else
      password.focusField()
  }

  implicitHeight: (identity.visible ? identity.height + 6 : 0) + 30
  opacity: open ? 1 : 0
  visible: opacity > 0

  Behavior on opacity {
    NumberAnimation { duration: Style.duration(root.open ? Style.motion.medium : Style.motion.instant); easing.type: Easing.OutCubic }
  }

  onEditingChanged: if (editing) Qt.callLater(focusFirst)
  Component.onCompleted: if (editing) Qt.callLater(focusFirst)

  PromptField {
    id: identity
    visible: root.enterprise && root.editing
    anchors.left: parent.left
    anchors.right: buttons.left
    anchors.rightMargin: Style.space.sm
    placeholder: "Identity (user@domain)"
    initial: root.controller.identityText
    onEdited: text => root.controller.setIdentity(text)
    onAccepted: password.focusField()
    onCancelled: root.controller.cancelPrompt()
  }

  PromptField {
    id: password
    visible: root.editing
    anchors.left: parent.left
    anchors.right: buttons.left
    anchors.rightMargin: Style.space.sm
    anchors.bottom: parent.bottom
    placeholder: "Passphrase"
    secret: true
    revealed: root.controller.revealed
    initial: root.controller.passwordText
    onEdited: text => root.controller.setPassword(text)
    onAccepted: root.controller.submitPrompt()
    onCancelled: root.controller.cancelPrompt()
  }

  Rectangle {
    visible: root.busy || root.failed
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    height: 30
    radius: 7
    color: Theme.raised

    Label {
      anchors.centerIn: parent
      width: Math.min(implicitWidth, parent.width - 16)
      text: root.failed ? root.controller.actions.failure : "Connecting…"
      color: root.failed ? Theme.red : Theme.text
      font.pixelSize: Style.font.body
    }
  }

  Row {
    id: buttons
    visible: root.editing
    anchors.right: parent.right
    anchors.verticalCenter: password.verticalCenter
    spacing: Style.space.xs

    GlyphButton {
      implicitWidth: Style.size.control
      implicitHeight: Style.size.control
      iconSize: 14
      iconPath: root.controller.revealed ? Net.glyphs.eyeOff : Net.glyphs.eye
      onClicked: root.controller.toggleReveal()
    }

    GlyphButton {
      implicitWidth: Style.size.control
      implicitHeight: Style.size.control
      iconSize: 14
      iconPath: Icons.check
      enabled: password.text !== "" && (!root.enterprise || identity.text !== "")
      onClicked: root.controller.submitPrompt()
    }

    GlyphButton {
      implicitWidth: Style.size.control
      implicitHeight: Style.size.control
      iconSize: 14
      iconPath: Icons.close
      onClicked: root.controller.cancelPrompt()
    }
  }

  Timer {
    interval: 2000
    running: root.failed && root.open
    onTriggered: root.controller.actions.clearFailure()
  }
}

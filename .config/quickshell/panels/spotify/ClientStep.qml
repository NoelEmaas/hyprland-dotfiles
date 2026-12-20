import QtQuick
import qs.core
import qs.ui

StepBox {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property bool saved: !!store.status.client_id

  function focusField() {
    field.forceActiveFocus()
  }

  function save() {
    store.saveClientId(field.text)
  }

  height: 74

  Connections {
    target: root.store
    function onClientSaved() { field.text = "" }
  }

  Row {
    x: 14
    y: 12
    spacing: Style.space.lg

    StepBadge {
      number: "2"
      done: root.saved
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.saved ? "Client ID saved · paste another to change it" : "Paste the Client ID"
      font.weight: Style.weight.semibold
    }
  }

  Rectangle {
    x: 14
    y: 40
    width: parent.width - 28 - saveButton.width - 8
    height: 26
    radius: 7
    color: root.controller.fieldColor
    border.width: 1
    border.color: field.activeFocus ? Theme.alpha(Theme.accent, 0.7) : Theme.tint(0.09)

    TextInput {
      id: field
      anchors.fill: parent
      anchors.leftMargin: Style.space.lg
      anchors.rightMargin: Style.space.lg
      verticalAlignment: TextInput.AlignVCenter
      color: Theme.text
      font.family: Theme.mono
      font.pixelSize: Style.font.body
      clip: true
      maximumLength: 64
      selectByMouse: true
      selectionColor: Theme.soft
      Keys.onReturnPressed: root.save()
      Keys.onEnterPressed: root.save()
      Keys.onEscapePressed: root.controller.dismiss()

      Label {
        visible: field.text === ""
        anchors.verticalCenter: parent.verticalCenter
        text: "32 letters and digits, from the app’s Settings"
        font.pixelSize: Style.font.body
        color: Theme.faint
      }
    }
  }

  PillButton {
    id: saveButton
    x: parent.width - 14 - width
    y: 38
    height: 30
    label: "Save"
    primary: field.text.trim() !== ""
    onClicked: root.save()
  }
}

import QtQuick
import qs.core

Rectangle {
  id: root

  property Controller controller: null

  height: 30
  radius: Style.radius.control
  color: Theme.light ? Theme.group : Theme.inset
  border.width: 1
  border.color: controller.formFocus === "title" ? Theme.alpha(Theme.accent, 0.6) : Theme.tint(0.09)

  TextInput {
    id: field
    x: 10
    width: parent.width - 20
    anchors.verticalCenter: parent.verticalCenter
    text: root.controller.commitTitle
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Style.font.text
    clip: true
    maximumLength: 250
    selectionColor: Theme.soft
    onTextEdited: root.controller.setCommitTitle(text)
    onActiveFocusChanged: if (activeFocus) root.controller.setFormFocus("title")
    Keys.onPressed: event => event.accepted = root.controller.handleTitleKey(event.key)
  }

  Connections {
    target: root.controller

    function onFocusRequested() {
      if (!root.controller.picking && root.controller.mode === "merge" && root.controller.formFocus === "title")
        field.forceActiveFocus()
    }
  }
}

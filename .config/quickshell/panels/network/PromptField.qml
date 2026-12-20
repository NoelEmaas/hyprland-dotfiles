import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string placeholder: ""
  property bool secret: false
  property bool revealed: false
  property string initial: ""

  readonly property alias text: input.text

  signal edited(string text)
  signal accepted()
  signal cancelled()

  function focusField() {
    input.forceActiveFocus()
  }

  height: 30
  radius: 7
  color: Theme.raised
  border.width: 1
  border.color: input.activeFocus ? Theme.accent : Theme.border

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.IBeamCursor
    onClicked: root.focusField()
  }

  TextInput {
    id: input
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.text
    selectionColor: Theme.alpha(Theme.accent, 0.4)
    selectedTextColor: Theme.text
    font.family: Theme.font
    font.pixelSize: Style.font.text
    clip: true
    maximumLength: 128
    echoMode: root.secret && !root.revealed ? TextInput.Password : TextInput.Normal
    Component.onCompleted: text = root.initial
    onTextEdited: root.edited(text)
    onAccepted: root.accepted()
    Keys.onEscapePressed: root.cancelled()

    Label {
      visible: input.text === ""
      text: root.placeholder
      color: Theme.faint
    }
  }
}

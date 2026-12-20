import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property alias text: input.text
  property string placeholder: ""
  property int maximumLength: 4

  readonly property alias input: input

  signal submitted()
  signal cancelled()
  signal tabbed()

  function selectAndFocus() {
    input.selectAll()
    input.forceActiveFocus()
  }

  height: 30
  radius: Style.radius.control
  color: Theme.inset
  border.width: 1
  border.color: input.activeFocus ? Theme.alpha(Theme.accent, 0.6) : Theme.tint(0.06)

  TextInput {
    id: input
    anchors.fill: parent
    anchors.leftMargin: 9
    anchors.rightMargin: 9
    verticalAlignment: TextInput.AlignVCenter
    color: Theme.text
    selectionColor: Theme.selection
    selectedTextColor: Theme.text
    font.family: Theme.font
    font.pixelSize: Style.font.label
    font.features: { "tnum": 1 }
    maximumLength: root.maximumLength
    validator: RegularExpressionValidator { regularExpression: /\d*/ }
    inputMethodHints: Qt.ImhDigitsOnly
    clip: true
    Keys.onReturnPressed: root.submitted()
    Keys.onEnterPressed: root.submitted()
    Keys.onEscapePressed: root.cancelled()
    Keys.onTabPressed: root.tabbed()
    Keys.onBacktabPressed: root.tabbed()
  }

  Label {
    anchors.fill: input
    verticalAlignment: Text.AlignVCenter
    visible: input.text === ""
    text: root.placeholder
    color: Theme.faint
  }
}

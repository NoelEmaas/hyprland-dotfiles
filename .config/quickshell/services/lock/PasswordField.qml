import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string passwordText: ""
  property bool authenticating: false
  property string failureMessage: ""
  property int failedAttempts: 0
  property bool inputEnabled: true

  readonly property LockGlass glass: LockGlass {}
  readonly property bool failed: failureMessage !== ""
  readonly property bool lit: input.text.length > 0 || authenticating || failed
  readonly property real dotScale: dots.advanceWidth > 0 ? Math.min(1, (input.width - 4) / dots.advanceWidth) : 1
  property bool syncing: false

  signal edited(string text)
  signal submitted(string password)
  signal activity()

  function focusInput() {
    input.forceActiveFocus()
  }

  function submit() {
    const password = passwordText
    edited("")
    if (password.length > 0)
      submitted(password)
  }

  function sync() {
    if (input.text === passwordText)
      return
    syncing = true
    input.text = passwordText
    syncing = false
  }

  onPasswordTextChanged: sync()
  onFailedAttemptsChanged: {
    if (failedAttempts > 0 && Settings.animations)
      shake.restart()
  }
  onInputEnabledChanged: {
    if (inputEnabled)
      Qt.callLater(focusInput)
  }
  Component.onCompleted: {
    sync()
    if (inputEnabled)
      Qt.callLater(focusInput)
  }

  width: 300
  height: 46

  transform: Translate {
    id: offset
  }

  SequentialAnimation {
    id: shake

    NumberAnimation { target: offset; property: "x"; to: -14; duration: Style.duration(45); easing.type: Easing.OutQuad }
    NumberAnimation { target: offset; property: "x"; to: 12; duration: Style.duration(65); easing.type: Easing.InOutSine }
    NumberAnimation { target: offset; property: "x"; to: -8; duration: Style.duration(55); easing.type: Easing.InOutSine }
    NumberAnimation { target: offset; property: "x"; to: 4; duration: Style.duration(45); easing.type: Easing.InOutSine }
    NumberAnimation { target: offset; property: "x"; to: 0; duration: Style.duration(40); easing.type: Easing.OutQuad }
  }

  TextMetrics {
    id: dots
    font.family: Theme.font
    font.pixelSize: Style.font.text
    font.letterSpacing: 3
    text: "●".repeat(input.text.length)
  }

  Rectangle {
    anchors.fill: parent
    anchors.margins: -4
    radius: height / 2
    color: "transparent"
    border.width: 4
    border.color: Theme.alpha(root.failed ? Theme.red : Theme.accent, 0.17)
    opacity: root.lit ? 1 : 0

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.quick) }
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: root.glass.frosted(0.55)
    border.width: 1
    border.color: root.failed ? Theme.red : root.lit ? Theme.accent : Theme.tint(0.14)
    clip: true

    Behavior on border.color {
      ColorAnimation { duration: Style.duration(Style.motion.quick) }
    }

    TextInput {
      id: input
      anchors.fill: parent
      anchors.leftMargin: 20
      anchors.rightMargin: 6 + go.width + 10
      verticalAlignment: TextInput.AlignVCenter
      activeFocusOnPress: true
      clip: true
      enabled: root.inputEnabled && !root.authenticating
      readOnly: root.authenticating
      echoMode: TextInput.Password
      passwordCharacter: "●"
      passwordMaskDelay: 0
      color: root.authenticating ? root.glass.textAt(0.45) : Theme.text
      selectionColor: Theme.alpha(Theme.accent, 0.4)
      selectedTextColor: Theme.text
      font.family: Theme.font
      font.pixelSize: text.length > 0 ? Math.max(1, Math.floor(13 * root.dotScale)) : 14
      font.letterSpacing: text.length > 0 ? 3 * root.dotScale : 0
      cursorVisible: activeFocus && !root.authenticating && !root.failed && text.length > 0
      cursorDelegate: Rectangle {
        width: 1.5
        color: Theme.accent
        visible: input.cursorVisible
      }
      onTextChanged: {
        if (!root.syncing)
          root.edited(text)
        if (text.length > 0)
          root.activity()
      }
      onAccepted: root.submit()
      Keys.onPressed: event => {
        root.activity()
        if (event.isAutoRepeat && event.key !== Qt.Key_Backspace && event.key !== Qt.Key_Delete) {
          event.accepted = true
          return
        }
        if (event.key === Qt.Key_Escape || ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_U)) {
          root.edited("")
          event.accepted = true
        }
      }
    }

    Label {
      anchors.fill: input
      visible: input.text.length === 0
      text: root.authenticating ? "Checking…" : root.failed ? root.failureMessage : "Enter Password"
      color: root.authenticating ? Theme.text : root.failed ? Theme.red : root.glass.textAt(0.45)
      font.pixelSize: Style.font.title
      font.weight: root.failed ? Style.weight.medium : Style.weight.regular
      verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
      id: go

      readonly property bool ready: input.text.length > 0 && !root.authenticating

      anchors.right: parent.right
      anchors.rightMargin: Style.space.sm
      anchors.verticalCenter: parent.verticalCenter
      width: 34
      height: 34
      radius: 17
      color: root.authenticating ? "transparent" : ready ? Theme.accent : Theme.tint(0.08)

      Behavior on color {
        ColorAnimation { duration: Style.duration(Style.motion.quick) }
      }

      Icon {
        anchors.centerIn: parent
        visible: !root.authenticating
        path: "M5 12h14M12 5l7 7-7 7"
        size: 16
        strokeWidth: 2
        color: go.ready ? Theme.onColor : root.glass.textAt(0.55)
      }

      Spinner {
        anchors.centerIn: parent
        visible: root.authenticating
      }

      MouseArea {
        anchors.fill: parent
        enabled: go.ready
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          root.activity()
          root.submit()
          root.focusInput()
        }
      }
    }
  }
}

import QtQuick
import qs.core
import qs.session

Item {
  id: field

  required property Password password
  property bool checking: false

  readonly property bool failed: password.failed
  readonly property int typed: password.length
  readonly property bool lit: typed > 0 || checking || failed
  readonly property real contentStart: 20
  readonly property real contentEnd: eye.x - 10

  signal submitted()

  width: 300
  height: 46

  onFailedChanged: if (failed) shake.restart()

  transform: Translate {
    SequentialAnimation on x {
      id: shake
      running: false
      NumberAnimation { to: -14; duration: 45; easing.type: Easing.OutQuad }
      NumberAnimation { to: 12; duration: 65; easing.type: Easing.InOutSine }
      NumberAnimation { to: -8; duration: 55; easing.type: Easing.InOutSine }
      NumberAnimation { to: 4; duration: 45; easing.type: Easing.InOutSine }
      NumberAnimation { to: 0; duration: 40; easing.type: Easing.OutQuad }
    }
  }

  Rectangle {
    anchors.fill: parent
    anchors.margins: -4
    radius: height / 2
    color: "transparent"
    border.width: 4
    border.color: Theme.alpha(field.failed ? Theme.red : Theme.accent, field.failed ? 0.16 : 0.18)
    opacity: field.lit ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: Style.motion.quick } }
  }

  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: Theme.dim(0.55)
    border.width: 1
    border.color: field.failed ? Theme.red : (field.lit ? Theme.accent : Theme.tint(0.14))

    Behavior on border.color { ColorAnimation { duration: Style.motion.quick } }
  }

  Label {
    x: field.contentStart
    anchors.verticalCenter: parent.verticalCenter
    width: field.contentEnd - x
    visible: field.typed === 0
    text: field.checking ? "Signing in…" : (field.failed ? "Wrong password" : "Enter password")
    color: field.checking ? Theme.text : (field.failed ? Theme.red : Theme.alpha(Theme.text, 0.45))
    font.pixelSize: Style.font.title
    font.weight: field.failed ? Style.weight.medium : Style.weight.regular
    elide: Text.ElideRight
  }

  Item {
    x: field.contentStart
    width: field.contentEnd - x
    height: parent.height
    clip: true
    visible: field.password.revealed && field.typed > 0

    Label {
      x: Math.min(0, parent.width - width)
      anchors.verticalCenter: parent.verticalCenter
      text: field.password.text
      font.pixelSize: Style.font.subheading
    }
  }

  Repeater {
    model: field.password.revealed ? 0 : Math.max(0, Math.min(Math.floor((field.contentEnd - field.contentStart) / 13), field.typed))

    Rectangle {
      required property int index
      x: field.contentStart + index * 13
      y: (field.height - height) / 2
      width: 7
      height: 7
      radius: 3.5
      color: Theme.text
    }
  }

  Eye {
    id: eye
    anchors.right: go.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    height: 12
    visible: !field.checking
    color: Theme.alpha(Theme.text, 0.55)
    cutout: Theme.veil
    crossed: !field.password.revealed

    MouseArea {
      anchors.fill: parent
      anchors.margins: -8
      onClicked: field.password.reveal(!field.password.revealed)
    }
  }

  GoButton {
    id: go
    anchors.right: parent.right
    anchors.rightMargin: Style.space.sm
    anchors.verticalCenter: parent.verticalCenter
    ready: field.typed > 0 && !field.checking
    busy: field.checking
    onActivated: field.submitted()
  }
}

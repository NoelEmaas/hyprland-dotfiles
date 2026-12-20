import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  required property var deed
  required property var toast
  property string hint: ""
  property bool primary: false
  property bool down: false

  readonly property bool taken: deed.kind === "code" && toast.copiedCode === String(deed.value)
  readonly property bool hot: toast.pointerOver(root)
  readonly property real hintRoom: hintText.visible ? hintText.implicitWidth + content.spacing : 0
  readonly property real labelRoom: width - 24 - hintRoom

  implicitWidth: (taken ? 14 : Math.ceil(metrics.advanceWidth)) + 24 + hintRoom
  implicitHeight: 28

  Rectangle {
    anchors.fill: parent
    radius: 7
    color: root.primary
      ? (root.hot ? Qt.lighter(Theme.text, 1.04) : Theme.text)
      : Theme.tint((root.hot ? 0.08 : 0) + (root.down ? 0.04 : 0))
    border.width: root.primary ? 0 : 1
    border.color: Theme.tint(root.hot ? 0.16 : 0.10)
    scale: root.down ? 0.98 : 1

    Behavior on color {
      ColorAnimation { duration: Style.duration(Style.motion.fast) }
    }

    Behavior on scale {
      NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
    }
  }

  Row {
    id: content
    anchors.centerIn: parent
    spacing: Style.space.sm

    Text {
      id: hintText
      anchors.verticalCenter: parent.verticalCenter
      visible: root.hint !== ""
      text: root.hint
      textFormat: Text.PlainText
      color: root.primary ? Theme.onColor : Theme.accent
      font.family: Theme.font
      font.pixelSize: Style.font.body
      font.weight: Style.weight.bold
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.taken
      path: Icons.check
      size: 14
      strokeWidth: 2.2
      color: Theme.green
    }

    Text {
      id: label
      anchors.verticalCenter: parent.verticalCenter
      visible: !root.taken
      width: Math.max(1, Math.min(Math.ceil(metrics.advanceWidth), root.labelRoom))
      text: String(root.deed.label || "")
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: root.primary ? Theme.onColor : Theme.text
      font.family: Theme.font
      font.pixelSize: Style.font.body
      font.weight: Style.weight.semibold
    }
  }

  TextMetrics {
    id: metrics
    font: label.font
    text: label.text
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onPressed: root.down = true
    onReleased: root.down = false
    onCanceled: root.down = false
    onClicked: root.toast.doDeed(root.deed)
  }
}

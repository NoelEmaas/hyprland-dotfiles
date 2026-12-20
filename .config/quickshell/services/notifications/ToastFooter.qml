import QtQuick
import qs.core

Item {
  id: root

  required property var toast
  property real radius: Style.radius.toast - 1

  readonly property bool shown: toast.deeds.length > 0 && toast.hovered
  readonly property real pad: 10
  readonly property real barHeight: flow.implicitHeight + pad * 2 + 1
  readonly property real wanted: shown ? barHeight : 0

  visible: height > 0
  clip: true

  Item {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    height: root.barHeight
    opacity: root.shown ? 1 : 0
    visible: opacity > 0.01

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(root.shown ? 200 : 130); easing.type: Easing.OutCubic }
    }

    transform: Translate {
      y: root.shown ? 0 : 6

      Behavior on y {
        NumberAnimation { duration: Style.duration(220); easing.type: Easing.OutCubic }
      }
    }

    Rectangle {
      anchors.fill: parent
      bottomLeftRadius: root.radius
      bottomRightRadius: root.radius
      color: Theme.tint(0.018)
    }

    Rectangle {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      height: 1
      color: Theme.tint(0.07)
    }

    Flow {
      id: flow
      x: 12
      y: root.pad + 1
      width: parent.width - 24
      spacing: Style.space.md
      layoutDirection: Qt.RightToLeft

      Repeater {
        model: root.toast.deeds

        DeedButton {
          required property var modelData
          required property int index
          deed: modelData
          toast: root.toast
          primary: index === 0
          hint: root.toast.selected && index < 9 ? String(index + 1) : ""
          width: Math.min(implicitWidth, flow.width)
          height: Style.size.control
        }
      }
    }
  }
}

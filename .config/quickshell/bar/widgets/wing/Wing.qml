import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string title: ""
  property string subtitle: ""
  property bool mirrored: false
  property string rollKey: ""
  property bool panelOpen: false
  property bool pinned: false
  property real roll: 1
  property real textMaxWidth: 130
  default property alias tile: tileSlot.data

  readonly property bool hovered: mouse.containsMouse

  signal pressed(int button)
  signal wheelMoved(int delta)

  width: row.implicitWidth + 16
  height: Style.size.bar

  onRollKeyChanged: rollIn.restart()

  NumberAnimation {
    id: rollIn
    target: root
    property: "roll"
    from: 0
    to: 1
    duration: Style.duration(Style.motion.slowest)
    easing.type: Easing.OutBack
    easing.overshoot: 1.3
  }

  Rectangle {
    anchors.centerIn: parent
    width: parent.width
    height: Math.min(parent.height - 4, 36)
    radius: Style.radius.bar
    color: "transparent"

    Hover {
      hot: root.hovered || root.panelOpen
      strength: root.pinned ? 1 / 0.65 : 1
    }
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Style.space.lg
    layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

    Item {
      id: tileSlot
      anchors.verticalCenter: parent.verticalCenter
      width: 22
      height: 22
      scale: 0.82 + 0.18 * root.roll
    }

    Column {
      id: lines
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(root.textMaxWidth, Math.max(titleLabel.implicitWidth, subtitleLabel.implicitWidth))
      spacing: 1
      opacity: Math.min(1, root.roll * 1.4)
      transform: Translate { y: 7 * (1 - root.roll) }

      Label {
        id: titleLabel
        width: parent.width
        horizontalAlignment: root.mirrored ? Text.AlignRight : Text.AlignLeft
        text: root.title
        font.pixelSize: Style.font.body
        font.weight: Style.weight.medium
        font.features: { "tnum": 1 }
      }

      Label {
        id: subtitleLabel
        width: parent.width
        visible: text !== ""
        horizontalAlignment: root.mirrored ? Text.AlignRight : Text.AlignLeft
        text: root.subtitle
        color: Theme.muted
        font.pixelSize: Style.font.small
        font.features: { "tnum": 1 }
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: event => root.pressed(event.button)
    onWheel: event => root.wheelMoved(event.angleDelta.y)
  }
}

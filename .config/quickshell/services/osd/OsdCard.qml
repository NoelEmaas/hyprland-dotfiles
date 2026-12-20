import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui
import "OsdModel.js" as OsdModel

Item {
  id: root

  property string key: ""
  property bool hasProgress: true
  property real level: 0
  property string message: ""
  property bool animate: true

  readonly property string kind: OsdModel.kindOf(key, hasProgress)
  readonly property bool muted: OsdModel.isMuted(key, kind, hasProgress, level)
  readonly property string label: OsdModel.labelOf(kind)
  readonly property color hue: Theme[OsdModel.hueOf(kind, muted)]
  readonly property real messageRoom: 420 - 11 - 34 - 12 - 22

  function pulse() {
    tile.pulse()
  }

  function bump() {
    tile.bump()
  }

  width: hasProgress ? 320 : Math.min(420, 11 + 34 + 12 + messageColumn.implicitWidth + 22)
  height: 56

  Behavior on width {
    NumberAnimation { duration: Style.duration(Style.motion.slow); easing.type: Easing.OutCubic }
  }

  RectangularShadow {
    anchors.fill: parent
    radius: Style.radius.osd
    offset: Qt.vector2d(0, 3)
    blur: 10
    color: Theme.shade(0.55)
  }

  RectangularShadow {
    anchors.fill: parent
    radius: Style.radius.osd
    offset: Qt.vector2d(0, 18)
    blur: 44
    spread: 1
    color: Theme.shade(0.7)
  }

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.osd
    color: Theme.popup
    border.width: 1
    border.color: Theme.border

    Rectangle {
      anchors.fill: parent
      anchors.margins: 1
      radius: Style.radius.osd - 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Theme.alpha(root.hue, 0.10) }
        GradientStop { position: 0.45; color: Theme.alpha(root.hue, 0) }
      }
    }
  }

  Row {
    x: 11
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xl

    OsdTile {
      id: tile
      anchors.verticalCenter: parent.verticalCenter
      hue: root.hue
      iconPath: OsdModel.iconOf(root.kind, root.key, root.muted, root.hasProgress ? root.level : 1)
      filled: OsdModel.filled(root.kind, root.key)
    }

    Column {
      visible: root.hasProgress
      anchors.verticalCenter: parent.verticalCenter
      width: root.width - 11 - 34 - 12 - 12 - 48 - 16
      spacing: 7

      Label {
        text: root.muted && root.kind === "volume" ? "Muted" : root.label
        color: Theme.muted
        font.pixelSize: Style.font.small
        font.weight: Style.weight.medium
        font.letterSpacing: 0.2
      }

      Stripes {
        width: parent.width
        height: 8
        radius: 4
        progress: root.level
        color: root.muted ? Theme.faint : root.hue
        hot: true
        animate: root.animate
      }
    }

    Label {
      visible: root.hasProgress
      anchors.verticalCenter: parent.verticalCenter
      width: 48
      horizontalAlignment: Text.AlignRight
      text: root.message
      color: root.muted ? Theme.faint : Theme.text
      font.pixelSize: Style.font.heading
      font.weight: Style.weight.semibold
      font.features: { "tnum": 1 }
    }

    Column {
      id: messageColumn
      visible: !root.hasProgress
      anchors.verticalCenter: parent.verticalCenter
      spacing: 1

      Label {
        visible: root.label !== "" && root.label !== root.message
        text: root.label
        color: Theme.muted
        font.pixelSize: Style.font.small
        font.weight: Style.weight.medium
      }

      Label {
        width: Math.min(implicitWidth, root.messageRoom)
        text: root.message
        font.pixelSize: Style.font.title
        font.weight: Style.weight.semibold
      }
    }
  }
}

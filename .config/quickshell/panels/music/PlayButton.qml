import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui
import "Glyphs.js" as Glyphs

Item {
  id: root

  property bool playing: false

  signal activated()

  width: 54
  height: 54

  Rectangle {
    anchors.fill: parent
    radius: 27
    color: Theme.accent
    opacity: root.playing ? 0.28 : 0
    scale: root.playing ? 1.18 : 1
    layer.enabled: true
    layer.effect: MultiEffect { blurEnabled: true; blur: 0.8; blurMax: 24 }

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.slower); easing.type: Easing.OutCubic }
    }

    Behavior on scale {
      NumberAnimation { duration: Style.duration(Style.motion.slower); easing.type: Easing.OutCubic }
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: 27
    color: mouse.containsMouse ? Qt.lighter(Theme.accent, 1.1) : Theme.accent
    scale: mouse.pressed ? 0.94 : 1

    Behavior on scale {
      NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
    }

    Icon {
      anchors.centerIn: parent
      anchors.horizontalCenterOffset: root.playing ? 0 : 1.5
      path: root.playing ? Glyphs.pause : Glyphs.play
      filled: true
      size: 22
      color: Theme.onColor
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.activated()
  }
}

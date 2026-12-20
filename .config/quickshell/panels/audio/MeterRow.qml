import QtQuick
import Quickshell.Services.Pipewire
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons
import "../../services/audio/Audio.js" as Audio

Item {
  id: root

  property var mixer: null
  property Controller controller: null
  property bool live: false
  property bool hasCursor: false
  property bool roundBottom: true
  property var levels: Audio.restLevels

  readonly property real level: pointer.pressed ? pointer.liveValue : mixer.inputVolume

  signal hovered()

  width: parent ? parent.width : 0
  height: 48

  onHasCursorChanged: if (hasCursor) controller.reveal(root)

  PwNodePeakMonitor {
    id: peak
    node: root.mixer.peakNode
    enabled: root.live && !!root.mixer.peakNode
  }

  Timer {
    interval: 70
    repeat: true
    running: peak.enabled
    onRunningChanged: if (!running) root.levels = Audio.restLevels
    onTriggered: root.levels = [...root.levels.slice(1), 0.12 + 0.88 * Audio.clamp(peak.peak, 0, 1)]
  }

  CursorFill {
    shown: root.hasCursor
    roundBottom: root.roundBottom
  }

  Icon {
    id: icon
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    size: 16
    strokeWidth: 1.75
    color: Theme.muted
    path: Icons.mic
  }

  Item {
    id: meter
    anchors.left: icon.right
    anchors.leftMargin: Style.space.xl
    anchors.right: percent.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    height: 16

    Row {
      anchors.fill: parent
      spacing: Style.space.xxs

      Repeater {
        model: root.levels.length

        Rectangle {
          required property int index

          width: (meter.width - (root.levels.length - 1) * 2) / root.levels.length
          height: Math.max(2, Math.round((root.levels[index] || 0) * 16))
          anchors.verticalCenter: parent.verticalCenter
          radius: 1
          color: (index + 0.5) / root.levels.length <= root.level ? Theme.text : Theme.track
          opacity: root.mixer.inputMuted ? 0.4 : 1

          Behavior on height {
            NumberAnimation { duration: Style.duration(70) }
          }
        }
      }
    }

    MouseArea {
      id: pointer

      property real liveValue: 0

      function valueAt(x) {
        return Audio.clamp(Math.round(x / width * 20) / 20, 0, 1)
      }

      function slide(x) {
        liveValue = valueAt(x)
        root.mixer.setInputVolume(liveValue)
      }

      anchors.fill: parent
      anchors.topMargin: -16
      anchors.bottomMargin: -16
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      enabled: root.mixer.hasInput
      onPressed: event => {
        if (event.button === Qt.RightButton)
          root.mixer.toggleInputMute()
        else
          slide(event.x)
      }
      onPositionChanged: event => {
        if (pressed && (event.buttons & Qt.LeftButton))
          slide(event.x)
      }
      onWheel: event => root.mixer.setInputVolume(root.mixer.inputVolume + (event.angleDelta.y > 0 ? 0.05 : -0.05))
    }
  }

  Percent {
    id: percent
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    level: root.level
    known: root.mixer.inputKnown
  }

  HoverHandler {
    onHoveredChanged: if (hovered) root.hovered()
  }
}

import QtQuick
import qs.core
import qs.ui
import "../../core/Format.js" as Format

Item {
  id: root

  property Controller controller: null

  height: 30

  Stripes {
    y: 2
    width: parent.width
    height: 8
    radius: 4
    progress: root.controller.progress
    hot: seek.containsMouse
    animate: !seek.pressed
  }

  MouseArea {
    id: seek
    y: -6
    width: parent.width
    height: 20
    hoverEnabled: true
    enabled: !!root.controller.current && root.controller.current.canSeek
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onPressed: event => root.controller.seek(event.x / width)
    onPositionChanged: event => {
      if (pressed)
        root.controller.seek(event.x / width)
    }
  }

  Label {
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    text: Format.duration(root.controller.position * 1000)
    color: Theme.muted
    font.pixelSize: Style.font.small
    font.features: { "tnum": 1 }
  }

  Label {
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    text: `-${Format.duration((root.controller.length - root.controller.position) * 1000)}`
    color: Theme.faint
    font.pixelSize: Style.font.small
    font.features: { "tnum": 1 }
  }
}

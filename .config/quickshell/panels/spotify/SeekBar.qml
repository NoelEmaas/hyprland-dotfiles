import QtQuick
import qs.core
import qs.ui
import "../../core/Format.js" as Format

Item {
  id: root

  property var store: null

  height: 14

  Label {
    id: elapsed
    anchors.verticalCenter: parent.verticalCenter
    text: Format.duration(root.store.position, { hours: false })
    font.pixelSize: Style.font.small
    font.features: { "tnum": 1 }
    color: Theme.faint
  }

  Label {
    id: total
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    text: Format.duration(root.store.duration, { hours: false })
    font.pixelSize: Style.font.small
    font.features: { "tnum": 1 }
    color: Theme.faint
  }

  Stripes {
    id: track
    anchors.left: elapsed.right
    anchors.leftMargin: Style.space.lg
    anchors.right: total.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    height: 6
    radius: 3
    animate: false
    showCap: mouse.containsMouse
    hot: mouse.containsMouse
    progress: root.store.duration > 0 ? root.store.position / root.store.duration : 0

    MouseArea {
      id: mouse
      anchors.fill: parent
      anchors.margins: -6
      hoverEnabled: true
      cursorShape: root.store.now.active ? Qt.PointingHandCursor : Qt.ArrowCursor
      onClicked: event => root.store.seek((event.x - 6) / track.width)
    }
  }
}

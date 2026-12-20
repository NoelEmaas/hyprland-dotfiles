import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Spotify.js" as Spotify

Item {
  id: root

  property Controller controller: null

  readonly property var now: controller.store.now

  width: 32
  height: 32

  RaisedTile {
    anchors.fill: parent
    radius: 9
    ring: false
    hot: mouse.containsMouse || root.controller.devicesOpen
  }

  Icon {
    anchors.centerIn: parent
    path: root.now.active && root.now.device ? Spotify.deviceIcon(root.now.device.type) : Icons.speaker
    size: 15
    color: root.now.active ? Theme.green : Theme.muted
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      root.controller.toggleDevices()
      root.controller.focusField()
    }
  }
}

import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.ui

ClippingRectangle {
  id: root

  property var source: null
  property string appId: ""
  property real iconSize: 32

  color: Theme.light ? Theme.popup : Theme.background

  AppIcon {
    visible: root.source === null && root.iconSize > 0
    anchors.centerIn: parent
    size: root.iconSize
    appId: root.appId
  }

  ScreencopyView {
    anchors.fill: parent
    visible: root.source !== null
    captureSource: root.source
    live: true
    paintCursor: false
  }
}

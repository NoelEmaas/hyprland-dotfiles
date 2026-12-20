import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services.system

PanelWindow {
  id: root

  required property var modelData

  readonly property var monitor: Compositor.monitorFor(modelData)
  readonly property bool fullscreen: monitor !== null && monitor.activeWorkspace !== null && monitor.activeWorkspace.hasFullscreen

  function showTooltip(item, text) {
    tooltip.show(item, text)
  }

  function hideTooltip(item) {
    tooltip.hide(item)
  }

  screen: modelData
  visible: !fullscreen
  anchors { top: true; left: true; right: true }
  implicitHeight: Style.size.bar + shape.corner + 28
  exclusiveZone: Style.size.bar
  color: "transparent"
  WlrLayershell.namespace: "bar"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region { item: content }

  BarShape {
    id: shape
    anchors.fill: parent
    devicePixelRatio: root.devicePixelRatio
  }

  BarContent {
    id: content
    width: parent.width
    bar: root
  }

  Tooltip {
    id: tooltip
  }
}

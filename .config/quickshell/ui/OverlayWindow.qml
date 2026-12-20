import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
  id: root

  property string namespace: ""
  property bool focused: false
  property bool belowBar: false
  property Item maskItem: null

  anchors { top: true; left: true; right: true; bottom: true }
  color: "transparent"
  exclusionMode: belowBar ? ExclusionMode.Normal : ExclusionMode.Ignore
  WlrLayershell.namespace: namespace
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  mask: maskItem ? region : null

  Region {
    id: region
    item: root.maskItem
  }
}

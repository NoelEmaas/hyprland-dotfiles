import QtQuick
import Quickshell
import qs.core
import "../../ui/Solid.js" as Solid
import qs.services.bluetooth
import qs.panels.bluetooth
import ".."

BarButton {
  id: root

  readonly property color hue: BluetoothStatus.powered ? Theme.accent : Theme.faint
  readonly property var connected: BluetoothStatus.connectedRows

  visible: BluetoothStatus.hasAdapter
  implicitWidth: BluetoothStatus.hasAdapter ? tileWidth : 0
  iconBody: Solid.bluetooth(hue)
  iconColor: hue
  iconSize: 17
  tooltipText: !BluetoothStatus.powered ? "Bluetooth off"
    : connected.length === 1 ? connected[0].name
    : connected.length > 1 ? `${connected.length} devices connected`
    : "Bluetooth on"
  panel: panel
  onPressed: button => {
    if (button === Qt.RightButton)
      BluetoothStatus.togglePower()
  }

  BluetoothPanel {
    id: panel
    screen: root.QsWindow.window ? root.QsWindow.window.screen : null
    anchorItem: root
  }
}

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../../services/bluetooth/Bluetooth.js" as Bt

Item {
  id: root

  property string address: ""
  property string label: ""
  property int attempts: 0

  readonly property var nodes: Pipewire.nodes ? Pipewire.nodes.values : []

  function follow(device) {
    address = device.address || ""
    label = Bt.deviceLabel(device)
    attempts = 0
    retry.restart()
  }

  function trySwitch() {
    const sink = nodes.find(node => Bt.sinkMatches(node, address, label))
    if (sink) {
      Quickshell.execDetached(["wpctl", "set-default", String(sink.id)])
      address = ""
      return
    }
    attempts += 1
    if (attempts < 8)
      retry.restart()
    else
      address = ""
  }

  Timer {
    id: retry
    interval: 500
    onTriggered: root.trySwitch()
  }
}

pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property var adapter: adapter
  readonly property var devices: [
    { address: "3C:4A:92:1E:7B:05", name: "Aurora Buds Pro", icon: "audio-headset", connected: true, paired: true, batteryAvailable: true, battery: 0.78 },
    { address: "D2:61:0F:88:3A:C4", name: "Keys K3", icon: "input-keyboard", connected: false, paired: true, batteryAvailable: true, battery: 0.55 },
    { address: "E8:17:5B:20:9D:31", name: "Glide Mouse", icon: "input-mouse", connected: false, paired: true, batteryAvailable: false, battery: 0 },
    { address: "5A:B3:77:C1:04:EE", name: "Soundbar S2", icon: "audio-card", connected: false, paired: false, batteryAvailable: false, battery: 0 },
    { address: "71:2C:D9:46:A8:13", name: "Nova Phone", icon: "phone", connected: false, paired: false, batteryAvailable: false, battery: 0 }
  ]

  function setPower(on) {
    adapter.enabled = on
  }

  QtObject {
    id: adapter

    property bool enabled: true
    property bool discoverable: false
    property bool discovering: false
    property string name: "nimbus"
  }
}

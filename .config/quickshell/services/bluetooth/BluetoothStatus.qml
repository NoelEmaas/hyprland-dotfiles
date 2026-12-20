pragma Singleton
import QtQuick
import Quickshell
import qs.core
import qs.services.system
import "Bluetooth.js" as Bt

Singleton {
  id: root

  property bool owesDiscoveryStop: false

  readonly property bool active: Panels.currentName === "bluetooth"
  readonly property var adapter: BluetoothLink.adapter
  readonly property bool hasAdapter: adapter !== null
  readonly property bool powered: hasAdapter && adapter.enabled
  readonly property bool discovering: powered && adapter.discovering
  readonly property string visibleAs: hasAdapter ? Bt.visibleAs(adapter.enabled, adapter.discoverable, adapter.name) : ""
  readonly property var devices: BluetoothLink.devices
  readonly property var lists: Bt.deviceLists(devices)
  readonly property var connectedRows: lists.connected
  readonly property var knownRows: lists.known
  readonly property var discoveredRows: discovering ? lists.discovered : []

  function deviceFor(address) {
    return devices.find(device => device && device.address === address) || null
  }

  function setPower(on) {
    if (hasAdapter)
      BluetoothLink.setPower(on)
  }

  function togglePower() {
    setPower(!powered)
  }

  Component.onDestruction: if (owesDiscoveryStop && hasAdapter && adapter.discovering) adapter.discovering = false

  Timer {
    interval: 1000
    repeat: true
    triggeredOnStart: true
    running: root.active && root.powered && !root.adapter.discovering
    onTriggered: {
      root.owesDiscoveryStop = true
      root.adapter.discovering = true
    }
  }

  Timer {
    id: discoveryStop

    property int attempts: 0

    interval: 1000
    repeat: true
    running: !root.active && root.owesDiscoveryStop && root.hasAdapter && root.adapter.discovering
    onRunningChanged: if (running) attempts = 0
    onTriggered: {
      attempts += 1
      if (attempts > 3)
        root.owesDiscoveryStop = false
      else
        root.adapter.discovering = false
    }
  }

  Connections {
    target: root.adapter

    function onDiscoveringChanged() {
      if (!root.adapter.discovering)
        root.owesDiscoveryStop = false
    }
  }
}

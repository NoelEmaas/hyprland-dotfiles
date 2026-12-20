import QtQuick
import Quickshell
import qs.core
import "../../services/bluetooth/Bluetooth.js" as Bt

Item {
  id: root

  property var store: null
  property var pending: ({})

  readonly property string script: Paths.script("bluetooth.sh")

  function pendingFor(address) {
    return pending[address] || ""
  }

  function run(row, command, action) {
    if (!row || !row.address || pendingFor(row.address) !== "")
      return
    pending = Bt.withPending(pending, row.address, action)
    timeout.restart()
    Quickshell.execDetached([script, command, row.address])
  }

  function connect(row) {
    if (row && !row.connected)
      run(row, row.paired ? "connect" : "pair", "connecting")
  }

  function disconnect(row) {
    if (row && row.connected)
      run(row, "disconnect", "disconnecting")
  }

  function forget(row) {
    if (row && row.paired)
      run(row, "forget", "forgetting")
  }

  function settle() {
    if (Object.keys(pending).length === 0)
      return
    const result = Bt.settledPending(pending, store.devices)
    if (Object.keys(result.pending).length === Object.keys(pending).length)
      return
    pending = result.pending
    result.connected.forEach(address => {
      const device = store.deviceFor(address)
      if (device)
        audio.follow(device)
    })
  }

  Connections {
    target: root.store

    function onListsChanged() {
      root.settle()
    }
  }

  AudioSwitch {
    id: audio
  }

  Timer {
    id: timeout
    interval: 20000
    onTriggered: root.pending = ({})
  }
}

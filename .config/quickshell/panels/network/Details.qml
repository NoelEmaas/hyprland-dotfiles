import QtQuick
import Quickshell.Io
import qs.core
import "../../services/network/Network.js" as Net

Item {
  id: root

  property bool active: false
  property bool holding: false
  property string connectivity: "unknown"
  property var info: ({})
  property var traffic: ({ iface: "", rx: 0, tx: 0, time: 0, down: 0, up: 0 })
  property var pings: []

  readonly property bool hasTraffic: info.rx_bytes !== undefined && info.rx_bytes !== ""
  readonly property bool pingReadable: Net.pingReadable(pings, connectivity)
  readonly property real ping: Net.averagePing(pings)
  readonly property int loss: Net.packetLoss(pings)

  function update(raw) {
    const next = Net.parseKeyValue(raw)
    if (holding && !next.iface)
      return
    const sameLink = next.iface && next.iface === info.iface
    pings = next.iface ? Net.withPing(sameLink ? pings : [], next.internet_ping_ms) : []
    traffic = Net.throughput(traffic, next, Date.now() / 1000)
    info = next
  }

  function refresh() {
    if (!reader.running)
      reader.running = true
  }

  onActiveChanged: {
    if (active)
      return
    traffic = { iface: "", rx: 0, tx: 0, time: 0, down: 0, up: 0 }
    pings = []
  }

  Process {
    id: reader
    command: [Paths.script("network.sh"), "status"]
    stdout: StdioCollector {
      onStreamFinished: root.update(text)
    }
  }

  Timer {
    interval: 1500
    repeat: true
    triggeredOnStart: true
    running: root.active
    onTriggered: root.refresh()
  }
}

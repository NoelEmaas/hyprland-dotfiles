import QtQuick
import qs.core
import "../../services/network/Network.js" as Net
import "../../core/Format.js" as Format

Grid {
  id: root

  property Controller controller: null

  readonly property var details: controller.details
  readonly property var info: details.info
  readonly property bool traffic: details.hasTraffic
  readonly property color pingColor: details.pingReadable && details.loss > 0 ? Theme.red : Theme.text
  readonly property real cellWidth: (width - columnSpacing * 2) / 3
  readonly property var cells: [
    { label: "Speed", value: Net.speedValue(info) },
    { label: "IP address", value: info.ip || "--", copy: !!info.ip },
    { label: "Ping", value: Net.formatPing(details.ping, details.pingReadable), color: pingColor },
    { label: "Band", value: Net.bandValue(info) },
    { label: "Packet loss", value: Net.formatLoss(details.loss, details.pingReadable), color: pingColor },
    { label: "Gateway", value: info.gateway || "--", copy: !!info.gateway },
    { label: "Receiving", value: traffic ? `${Format.bytes(details.traffic.down)}/s` : "--" },
    { label: "Sending", value: traffic ? `${Format.bytes(details.traffic.up)}/s` : "--" },
    { label: "Signal", value: controller.store.signalStrength > 0 ? `${controller.store.signalStrength}%` : "--" },
    { label: "Downloaded", value: traffic ? Format.bytes(parseFloat(info.rx_bytes)) : "--" },
    { label: "Uploaded", value: traffic ? Format.bytes(parseFloat(info.tx_bytes)) : "--" },
    { label: "Interface", value: info.iface || "--" }
  ]

  columns: 3
  columnSpacing: Style.space.md
  rowSpacing: Style.space.lg

  Repeater {
    model: root.controller.showDetails ? root.cells.length : 3

    StatCell {
      required property int index

      readonly property var cell: root.cells[index]

      width: root.cellWidth
      label: cell.label
      value: cell.value
      valueColor: cell.color || Theme.text
      copyable: cell.copy === true
      onCopied: root.controller.copy(value)
    }
  }
}

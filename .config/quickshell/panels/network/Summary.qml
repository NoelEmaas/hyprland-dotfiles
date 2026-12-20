import QtQuick
import qs.core
import "../../ui/Icons.js" as Icons
import "../../services/network/Network.js" as Net

QtObject {
  id: root

  property var store: null
  property var actions: null
  property var details: null

  readonly property var info: details.info
  readonly property bool switching: actions.switching
  readonly property string target: actions.ssid || "Hidden"
  readonly property string kind: store.kind
  readonly property string securityName: Net.securityLabel(store.security)
  readonly property string networkName: store.connectionName || info.ssid || "Wi-Fi"

  readonly property string title: store.hasWifi ? "Wi-Fi" : "Network"
  readonly property string subtitle: {
    if (switching)
      return `Connecting to ${target}…`
    if (store.hasPortal)
      return "Sign-in required"
    if (store.restricted && kind !== "disconnected")
      return "Limited internet access"
    if (kind === "ethernet")
      return "Connected via Ethernet"
    if (kind === "wifi")
      return `Connected to ${networkName}`
    if (store.hasWifi && !store.wifiEnabled)
      return "Off"
    return "Not connected"
  }
  readonly property string heroIcon: {
    if (kind === "ethernet")
      return Icons.ethernet
    if (kind === "wifi" || switching)
      return store.signalStrength > 0 && store.signalStrength < 40 ? Icons.wifiLow : Icons.wifi
    return Icons.wifiOff
  }
  readonly property bool lit: kind !== "disconnected" || switching

  readonly property bool cardShown: !!info.iface || kind !== "disconnected" || switching
  readonly property string cardIcon: kind === "ethernet" ? Icons.ethernet : Icons.wifi
  readonly property string cardTitle: {
    if (switching)
      return target
    if (kind === "wifi" && store.connectionName !== "")
      return store.connectionName
    if (info.type === "wifi")
      return info.ssid || "Wi-Fi"
    if (info.type === "ethernet")
      return "Ethernet"
    return info.iface || (kind === "disconnected" ? "Disconnected" : "No connection")
  }
  readonly property string cardStatus: {
    if (switching)
      return "Connecting…"
    if (store.hasPortal)
      return "Sign-in required"
    if (store.restricted)
      return "Limited access"
    if (kind === "wifi")
      return securityName !== "" ? `Connected · ${securityName}` : "Connected"
    if (kind === "ethernet")
      return "Connected · Wired"
    return "Not connected"
  }
  readonly property color cardDot: switching ? Theme.accent
    : store.restricted ? Theme.yellow
    : kind !== "disconnected" ? Theme.green
    : Theme.faint
  readonly property bool phraseShown: !switching && !store.restricted
    && (info.type === "ethernet" || (info.type === "wifi" && store.connectionName !== ""))
}

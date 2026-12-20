import QtQuick
import Quickshell
import qs.core
import "../../ui/Solid.js" as Solid
import qs.services.network
import qs.panels.network
import "../../services/network/Network.js" as Net
import ".."

BarButton {
  id: root

  readonly property string kind: NetworkStatus.kind

  iconBody: kind === "ethernet" ? Solid.ethernet(Theme.cyan)
    : kind === "wifi" ? Solid.wifi(Net.tileLevel(NetworkStatus.signalStrength), Theme.cyan, Theme.tint(0.22))
    : Solid.wifiOff(Theme.faint, Theme.tint(0.18))
  iconSize: kind === "ethernet" ? 15 : 18
  iconColor: kind === "disconnected" ? Theme.faint : Theme.cyan
  tooltipText: NetworkStatus.hasPortal ? "Sign in to this network"
    : NetworkStatus.restricted ? "Limited internet access"
    : kind === "ethernet" ? "Wired"
    : kind === "wifi" ? NetworkStatus.connectionName || "Wi-Fi"
    : "Offline"
  panel: panel

  NetworkPanel {
    id: panel
    screen: root.QsWindow.window ? root.QsWindow.window.screen : null
    anchorItem: root
  }
}

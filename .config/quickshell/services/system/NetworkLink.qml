pragma Singleton
import Quickshell
import Quickshell.Networking

Singleton {
  readonly property bool managed: Networking.backend === NetworkBackendType.NetworkManager
  readonly property var devices: Networking.devices ? Networking.devices.values : []
  readonly property bool wifiEnabled: Networking.wifiEnabled
  readonly property bool checksEnabled: managed && Networking.canCheckConnectivity && Networking.connectivityCheckEnabled
  readonly property int connectivity: Networking.connectivity

  function checkConnectivity() {
    Networking.checkConnectivity()
  }

  function setWifi(enabled) {
    Quickshell.execDetached(["nmcli", "radio", "wifi", enabled ? "on" : "off"])
  }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
  id: root

  component Wifi: QtObject {
    property string name
    property real signalStrength
    property bool connected: false
    property bool known: false
    property bool stateChanging: false
    property int security

    signal connectionFailed(int reason)
  }

  property bool wifiEnabled: true

  readonly property bool managed: true
  readonly property var devices: [wifi]
  readonly property bool checksEnabled: true
  readonly property int connectivity: NetworkConnectivity.Full

  function checkConnectivity() {}

  function setWifi(enabled) {
    wifiEnabled = enabled
  }

  QtObject {
    id: wifi

    readonly property int type: DeviceType.Wifi
    readonly property string name: "wlan0"
    readonly property bool connected: root.wifiEnabled
    readonly property var networks: ({ values: root.wifiEnabled ? [harbor, meridian, lighthouse, fernwood, northside] : [] })
    property bool scannerEnabled: false
  }

  Wifi { id: harbor; name: "Harbor Loft"; signalStrength: 0.84; connected: true; known: true; security: WifiSecurityType.Sae }
  Wifi { id: meridian; name: "Cafe Meridian"; signalStrength: 0.46; known: true; security: WifiSecurityType.Wpa2Psk }
  Wifi { id: lighthouse; name: "Lighthouse Guest"; signalStrength: 0.63; security: WifiSecurityType.Open }
  Wifi { id: fernwood; name: "Fernwood 5G"; signalStrength: 0.41; security: WifiSecurityType.Wpa2Psk }
  Wifi { id: northside; name: "Northside Studio"; signalStrength: 0.27; security: WifiSecurityType.Wpa2Eap }
}

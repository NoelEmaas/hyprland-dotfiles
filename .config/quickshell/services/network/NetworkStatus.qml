pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.core
import qs.services.system
import "Network.js" as Net

Singleton {
  id: root

  property bool holdOrder: false
  property var rows: []
  property bool scanning: false
  property int activeSignal: -1
  property bool limitedSettled: false

  readonly property bool active: Panels.currentName === "network"
  readonly property bool managed: NetworkLink.managed
  readonly property var devices: NetworkLink.devices
  readonly property var wifiDevice: deviceOf(DeviceType.Wifi)
  readonly property var wiredDevice: deviceOf(DeviceType.Wired)
  readonly property string wifiInterface: wifiDevice ? wifiDevice.name : ""
  readonly property bool hasWifi: wifiDevice !== null
  readonly property bool wifiEnabled: NetworkLink.wifiEnabled
  readonly property bool canToggleWifi: managed && hasWifi
  readonly property var networks: wifiDevice && wifiDevice.networks ? wifiDevice.networks.values.filter(Boolean) : []
  readonly property var connectedNetwork: networks.find(network => network.connected) || null
  readonly property string connectionName: connectedNetwork ? connectedNetwork.name : ""
  readonly property string security: connectedNetwork ? securityKey(connectedNetwork.security) : ""
  readonly property string stateKey: networks.map(network => [network.name, network.connected, network.known, network.stateChanging, network.security].join("\u001f")).sort().join("\u001e")
  readonly property string kind: {
    if (wiredDevice && wiredDevice.connected)
      return "ethernet"
    if (connectedNetwork || (wifiDevice && wifiDevice.connected))
      return "wifi"
    return "disconnected"
  }
  readonly property int signalStrength: kind === "wifi" ? Net.connectedSignal(connectedNetwork ? connectedNetwork.signalStrength : 0, activeSignal) : -1
  readonly property bool needsActiveSignal: kind === "wifi" && !(connectedNetwork && connectedNetwork.signalStrength > 0)
  readonly property bool checksEnabled: NetworkLink.checksEnabled
  readonly property bool nativeLimited: NetworkLink.connectivity === NetworkConnectivity.Limited
  readonly property string connectivity: Net.connectivityState(kind, connectivityKey(NetworkLink.connectivity), checksEnabled, limitedSettled)
  readonly property bool hasPortal: connectivity === "portal"
  readonly property bool restricted: hasPortal || connectivity === "limited"
  readonly property string connectionKey: kind === "wifi" && wifiDevice ? `wifi:${wifiDevice.name}`
    : kind === "ethernet" && wiredDevice ? `ethernet:${wiredDevice.name}` : ""

  signal connectionFailed(string ssid, string reason)

  function deviceOf(type) {
    const matches = devices.filter(device => device && device.type === type)
    return matches.find(device => device.connected) || matches[0] || null
  }

  function securityKey(security) {
    switch (security) {
    case WifiSecurityType.Open: return "open"
    case WifiSecurityType.Owe: return "owe"
    case WifiSecurityType.StaticWep:
    case WifiSecurityType.DynamicWep: return "wep"
    case WifiSecurityType.Leap: return "leap"
    case WifiSecurityType.WpaPsk: return "wpa-psk"
    case WifiSecurityType.WpaEap: return "wpa-eap"
    case WifiSecurityType.Wpa2Psk: return "wpa2-psk"
    case WifiSecurityType.Wpa2Eap: return "wpa2-eap"
    case WifiSecurityType.Sae: return "sae"
    case WifiSecurityType.Wpa3SuiteB192: return "wpa3-eap"
    }
    return "unknown"
  }

  function connectivityKey(value) {
    switch (value) {
    case NetworkConnectivity.Portal: return "portal"
    case NetworkConnectivity.Limited: return "limited"
    case NetworkConnectivity.Full: return "full"
    case NetworkConnectivity.None: return "none"
    }
    return "unknown"
  }

  function failureKey(reason) {
    switch (reason) {
    case ConnectionFailReason.NoSecrets: return "no-secrets"
    case ConnectionFailReason.WifiAuthTimeout: return "auth-timeout"
    case ConnectionFailReason.WifiNetworkLost: return "network-lost"
    case ConnectionFailReason.WifiClientDisconnected: return "client-disconnected"
    case ConnectionFailReason.WifiClientFailed: return "client-failed"
    }
    return "other"
  }

  function rebuildRows() {
    const next = Net.sortRows(networks.map(network => ({
      ssid: network.name || "",
      signal: Math.round((network.signalStrength || 0) * 100),
      connected: !!network.connected,
      known: !!network.known,
      changing: !!network.stateChanging,
      security: securityKey(network.security)
    })), holdOrder ? rows : null)
    if (JSON.stringify(next) !== JSON.stringify(rows))
      rows = next
  }

  function setScanner(enabled) {
    if (wifiDevice && wifiDevice.scannerEnabled !== enabled)
      wifiDevice.scannerEnabled = enabled
  }

  function rescan() {
    if (!wifiDevice)
      return
    scanning = true
    setScanner(false)
    scanStart.restart()
  }

  function stopScanning() {
    scanStart.stop()
    scanDone.stop()
    scanning = false
    setScanner(false)
  }

  function setWifi(enabled) {
    if (canToggleWifi)
      NetworkLink.setWifi(enabled)
  }

  function checkConnectivity() {
    if (checksEnabled && kind !== "disconnected")
      NetworkLink.checkConnectivity()
  }

  onActiveChanged: {
    if (active) {
      checkConnectivity()
      rescan()
    } else {
      stopScanning()
    }
  }
  onWifiDeviceChanged: {
    activeSignal = -1
    if (active)
      setScanner(true)
    rebuildRows()
  }
  onNetworksChanged: rebuildRows()
  onStateKeyChanged: Qt.callLater(rebuildRows)
  onKindChanged: if (kind !== "wifi") activeSignal = -1
  onNativeLimitedChanged: if (!nativeLimited) limitedSettled = false
  onConnectionKeyChanged: Qt.callLater(checkConnectivity)
  Component.onDestruction: if (active) setScanner(false)

  Instantiator {
    model: root.networks

    delegate: Connections {
      required property var modelData

      target: modelData

      function onConnectionFailed(reason) {
        root.connectionFailed(modelData.name || "", root.failureKey(reason))
      }
    }
  }

  Timer {
    id: scanStart
    interval: 100
    onTriggered: {
      root.setScanner(true)
      scanDone.restart()
    }
  }

  Timer {
    id: scanDone
    interval: 1500
    onTriggered: {
      root.rebuildRows()
      root.scanning = false
    }
  }

  Timer {
    interval: 3000
    running: root.nativeLimited
    onTriggered: root.limitedSettled = true
  }

  Timer {
    interval: 10000
    repeat: true
    running: root.restricted && root.checksEnabled
    onTriggered: root.checkConnectivity()
  }

  Timer {
    interval: 5000
    repeat: true
    triggeredOnStart: true
    running: root.needsActiveSignal
    onTriggered: if (!signalReader.running) signalReader.running = true
  }

  Process {
    id: signalReader
    command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL", "device", "wifi", "list", "ifname", root.wifiInterface, "--rescan", "no"]
    stdout: StdioCollector {
      onStreamFinished: root.activeSignal = root.needsActiveSignal ? Net.parseActiveSignal(text) : -1
    }
  }
}

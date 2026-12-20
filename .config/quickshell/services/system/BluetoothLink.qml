pragma Singleton
import Quickshell
import Quickshell.Bluetooth
import qs.core

Singleton {
  readonly property var adapter: Bluetooth.defaultAdapter
  readonly property var devices: Bluetooth.devices ? Bluetooth.devices.values : []

  function setPower(on) {
    Quickshell.execDetached([Paths.script("bluetooth.sh"), "power", on ? "on" : "off"])
  }
}

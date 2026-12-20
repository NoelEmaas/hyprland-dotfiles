import QtQuick
import Quickshell.Services.UPower

QtObject {
  readonly property var device: UPower.displayDevice
  readonly property bool present: !!device && device.isPresent && device.isLaptopBattery !== false
  readonly property real level: {
    const raw = Number(device?.percentage) || 0
    return Math.max(0, Math.min(100, raw <= 1 ? raw * 100 : raw))
  }
  readonly property bool charging: !!device && [UPowerDeviceState.Charging, UPowerDeviceState.FullyCharged].includes(device.state)
}

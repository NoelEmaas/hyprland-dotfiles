pragma Singleton
import Quickshell
import Quickshell.Services.UPower

Singleton {
  readonly property bool fitted: Quickshell.env("BATTERY") === "1"
  readonly property var device: ({ isPresent: fitted, isLaptopBattery: fitted, percentage: 0.71, state: UPowerDeviceState.Discharging,
    changeRate: 8.6, timeToEmpty: 18900, timeToFull: 0, energyCapacity: 57.4 })
  readonly property var cell: ({ isLaptopBattery: true, healthSupported: true, healthPercentage: 94, nativePath: "/sys/class/power_supply/BAT0" })
  readonly property bool onBattery: true
  property int profile: PowerProfile.Balanced
  readonly property bool hasPerformanceProfile: true

  function setProfile(value) {
    profile = value
  }
}

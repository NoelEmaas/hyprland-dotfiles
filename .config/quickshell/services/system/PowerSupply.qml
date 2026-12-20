pragma Singleton
import Quickshell
import Quickshell.Services.UPower

Singleton {
  readonly property var device: UPower.displayDevice
  readonly property var cell: UPower.devices.values.find(each => each.isLaptopBattery) || null
  readonly property bool onBattery: UPower.onBattery
  readonly property int profile: PowerProfiles.profile
  readonly property bool hasPerformanceProfile: PowerProfiles.hasPerformanceProfile

  function setProfile(value) {
    PowerProfiles.profile = value
  }
}

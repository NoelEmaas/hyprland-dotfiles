pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.core
import qs.services.system
import "Power.js" as Power

Singleton {
  id: root

  readonly property bool live: Panels.currentName === "power"
  readonly property var device: PowerSupply.device
  readonly property var cell: PowerSupply.cell
  readonly property bool onBattery: PowerSupply.onBattery
  property var history: []
  property real now: Date.now() / 1000
  property bool rateFresh: true

  readonly property bool present: !!device && device.isLaptopBattery && device.isPresent
  readonly property real level: present ? Power.fraction(device.percentage) : 0
  readonly property int percent: Math.round(level * 100)
  readonly property int deviceState: present ? device.state : 0
  readonly property bool discharging: present && (onBattery || deviceState === UPowerDeviceState.Discharging)
  readonly property bool full: present && !discharging && (deviceState === UPowerDeviceState.FullyCharged || level >= 0.995)
  readonly property bool held: present && Power.held(deviceState, level, onBattery, device.changeRate, device.timeToFull, rateFresh)
  readonly property bool charging: present && !discharging && !full && !held
  readonly property bool low: discharging && level <= 0.15
  readonly property int threshold: {
    const value = parseInt(thresholdFile.text(), 10)
    return value > 0 && value < 100 ? value : 0
  }
  readonly property var status: ({
    held,
    full,
    discharging,
    rateFresh,
    threshold,
    rate: present ? device.changeRate : 0,
    timeToEmpty: present ? device.timeToEmpty : 0,
    timeToFull: present ? device.timeToFull : 0,
    health: cell && cell.healthSupported ? cell.healthPercentage : 0,
    capacity: present ? device.energyCapacity : 0
  })
  readonly property string subtitle: present ? Power.subtitle(status) : ""
  readonly property var usage: Power.usage(history, now)
  readonly property var stats: Power.stats(status, usage.used)
  readonly property string nativeName: cell ? String(cell.nativePath).split("/").pop() : ""

  readonly property string profile: profileName(PowerSupply.profile)
  readonly property var profiles: Power.profiles.filter(each => each.name !== "performance" || PowerSupply.hasPerformanceProfile)

  function profileName(value) {
    return value === PowerProfile.PowerSaver ? "power-saver"
      : value === PowerProfile.Performance ? "performance"
      : "balanced"
  }

  function setProfile(name) {
    PowerSupply.setProfile(name === "power-saver" ? PowerProfile.PowerSaver
      : name === "performance" ? PowerProfile.Performance
      : PowerProfile.Balanced)
  }

  function refresh() {
    now = Date.now() / 1000
    thresholdFile.reload()
    if (present && !historyProc.running)
      historyProc.running = true
  }

  onOnBatteryChanged: {
    rateFresh = false
    rateSettle.restart()
  }
  onLiveChanged: if (live) refresh()
  onPresentChanged: if (present) refresh()

  Timer {
    id: rateSettle
    interval: 45000
    onTriggered: root.rateFresh = true
  }

  Timer {
    interval: 60000
    running: root.live
    repeat: true
    onTriggered: root.refresh()
  }

  FileView {
    id: thresholdFile
    path: root.nativeName !== "" ? `/sys/class/power_supply/${root.nativeName}/charge_control_end_threshold` : ""
    printErrors: false
  }

  Process {
    id: historyProc
    command: [Paths.script("power.sh"), "history", root.nativeName]
    stdout: StdioCollector {
      onStreamFinished: root.history = Power.parseHistory(text)
    }
  }
}

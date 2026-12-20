import QtQuick
import Quickshell
import qs.core
import qs.ui
import "../../ui/Solid.js" as Solid
import qs.services.monitor
import qs.panels.monitor
import ".."

BarButton {
  id: root

  readonly property var screen: QsWindow.window ? QsWindow.window.screen : null
  readonly property string screenName: screen && Displays.displayNamed(screen.name) ? screen.name : Displays.focusedName
  readonly property int level: Displays.brightnessOf(screenName)
  readonly property bool available: level >= 0
  property real wheel: 0

  function scroll(delta) {
    const notch = Math.max(-120, Math.min(120, delta))
    wheel = wheel * notch < 0 ? notch : wheel + notch
    const steps = Math.trunc(wheel / 120)
    wheel -= steps * 120
    if (steps !== 0)
      Displays.setBrightness(root.screenName, level + steps * 5)
  }

  iconBody: available ? Solid.sun(Theme.yellow) : Solid.monitor(Theme.muted)
  iconColor: available ? Theme.yellow : Theme.muted
  valueText: available ? `${level}%` : ""
  valueMinWidth: 32
  gap: 8
  meterValue: available ? level / 100 : -1
  meterColor: Theme.yellow
  panel: panel
  onWheelMoved: delta => {
    if (available)
      scroll(delta)
  }

  MonitorPanel {
    id: panel
    screen: root.screen
    anchorItem: root
  }
}

import QtQuick
import Quickshell
import qs.core
import "../../ui/Icons.js" as Icons
import qs.services.power
import qs.panels.power
import ".."

BarButton {
  id: root

  readonly property bool present: Battery.present

  visible: present
  implicitWidth: present ? tileWidth : 0
  iconPath: Battery.discharging ? Icons.battery : Icons.bolt
  capsuleValue: present ? Battery.level : -1
  capsuleText: present ? `${Battery.percent}%` : ""
  capsuleColor: !Battery.discharging ? Theme.green
    : Battery.level <= 0.15 ? Theme.red
    : Battery.level <= 0.30 ? Theme.yellow
    : Theme.green
  capsuleTextColor: Battery.low ? Theme.red : Theme.text
  capsuleBolt: present && !Battery.discharging
  capsuleMarkPath: Battery.charging ? Icons.bolt : Icons.plug
  capsuleMarkFilled: Battery.charging
  tooltipText: present ? `${Battery.percent}%${Battery.discharging ? "" : Battery.charging ? " · charging" : " · plugged in"}` : ""
  hoverOpens: present
  panel: present ? panel : null

  PowerPanel {
    id: panel
    screen: root.QsWindow.window ? root.QsWindow.window.screen : null
    anchorItem: root
  }
}

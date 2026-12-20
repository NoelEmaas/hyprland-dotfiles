import QtQuick
import Quickshell
import qs.core
import qs.ui
import "../../ui/Solid.js" as Solid
import qs.services.audio
import qs.panels.audio
import ".."

BarButton {
  id: root

  readonly property color hue: Mixer.outputMuted ? Theme.muted : Theme.accent
  property real wheel: 0

  function scroll(delta) {
    const notch = Math.max(-120, Math.min(120, delta))
    wheel = wheel * notch < 0 ? notch : wheel + notch
    const steps = Math.trunc(wheel / 120)
    wheel -= steps * 120
    for (let step = 0; step < Math.abs(steps); step++)
      Quickshell.execDetached([Paths.script("volume.sh"), steps > 0 ? "up" : "down"])
  }

  iconBody: Solid.speaker(hue, !Mixer.hasOutput || Mixer.outputMuted)
  iconColor: hue
  valueText: Mixer.hasOutput ? `${Math.round(Mixer.outputVolume * 100)}%` : ""
  valueColor: Mixer.outputMuted ? Theme.muted : Theme.text
  valueMinWidth: 32
  gap: 8
  meterValue: Mixer.hasOutput ? (Mixer.outputMuted ? 0 : Mixer.outputVolume) : -1
  meterColor: Theme.accent
  panel: panel
  onPressed: button => {
    if (button === Qt.RightButton)
      Mixer.toggleAllMuted()
  }
  onWheelMoved: delta => {
    if (Mixer.hasOutput)
      scroll(delta)
  }

  AudioPanel {
    id: panel
    screen: root.QsWindow.window ? root.QsWindow.window.screen : null
    anchorItem: root
  }
}

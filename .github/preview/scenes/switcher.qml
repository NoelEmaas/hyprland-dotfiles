import QtQuick
import qs.core
import qs.preview
import qs.panels.switcher

Shot {
  backdrop: true
  wallpaper: Stage.wallpaper
  cropToPanel: true
  settle: 2000

  SwitcherPanel {}

  Timer {
    interval: 900
    running: true
    onTriggered: Panels.open("switcher")
  }
}

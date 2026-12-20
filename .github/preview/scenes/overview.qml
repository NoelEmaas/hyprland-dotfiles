import QtQuick
import qs.core
import qs.preview
import qs.panels.overview as Overview
import qs.services.system

Shot {
  id: root

  showBar: true
  backdrop: true
  wallpaper: Stage.wallpaper
  settle: 2000

  Overview.Controller {
    id: controller
    toplevels: []
    workspaces: []
    onWallpaperChanged: wallpaper = root.wallpaperSource
  }

  Item {
    y: Style.size.bar
    width: parent.width
    height: parent.height - Style.size.bar
    clip: true

    Overview.OverviewView {
      anchors.fill: parent
      controller: controller
      devicePixelRatio: Stage.pixelRatio
    }
  }

  Timer {
    interval: 900
    running: true
    onTriggered: {
      controller.toplevels = Compositor.toplevels.values
      controller.workspaces = Compositor.workspaces.values
      controller.open("", { name: "DP-1", width: Compositor.screenWidth, height: Compositor.screenHeight })
      controller.stageIndex = 0
    }
  }
}

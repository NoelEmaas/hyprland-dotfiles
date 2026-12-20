import QtQuick
import qs.preview
import qs.ui
import qs.panels.clipboard

Shot {
  id: shot

  showBar: true

  readonly property double now: Date.now() / 1000
  readonly property var meta: ({
    "https://wiki.hypr.land/Configuring/Variables/": { app: "firefox", at: now - 180 },
    "[[ binary data 286 KiB png 1920x1080 ]]": { app: "firefox", at: now - 1260 },
    "git rebase -i HEAD~3": { app: "foot", at: now - 4300 },
    "#5B8DEF": { app: "dev.zed.Zed", at: now - 9800 },
    "Meet at the north entrance at 6:30, I'll bring the tickets.": { app: "signal", at: now - 90000 },
    "alex.rivera@example.com": { app: "firefox", at: now - 97000 },
    "file:///home/alex/Pictures/Wallpapers/dune.jpg": { app: "org.gnome.Nautilus", at: now - 260000 },
    "sudo pacman -Syu": { app: "foot", at: now - 600000, pinned: true },
    "Ideas for the weekend: finish the shelf, call the bike shop about the brake pads, and try the new ramen place on the corner.": { app: "obsidian", at: now - 380000 }
  })

  settle: 2400

  Controller {
    id: controller
    history.meta: shot.meta
    onRowsChanged: {
      const image = rows.findIndex(row => row.kind === "image")
      if (image >= 0)
        cursor = image
    }
  }

  SheetBody {
    anchors.fill: parent
    contentWidth: 752
    contentHeight: layout.implicitHeight
    devicePixelRatio: Stage.pixelRatio

    ClipboardView {
      id: layout
      controller: controller
    }
  }

  Timer {
    interval: 300
    running: true
    onTriggered: controller.open()
  }
}

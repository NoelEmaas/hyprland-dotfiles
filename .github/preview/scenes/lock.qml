import qs.preview
import qs.services.lock

Shot {
  id: root

  backdrop: true
  wallpaper: Stage.wallpaper
  settle: 2000

  LockView {
    anchors.fill: parent
    lockedAt: Date.now() / 1000 - 1800
    passwordText: "glassharbor"
    background: root.wallpaperSource
  }
}

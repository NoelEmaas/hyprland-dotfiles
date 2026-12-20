pragma Singleton
import Quickshell

Singleton {
  readonly property string data: Quickshell.env("GREETER_DATA") ?? "/usr/local/share/desktop/login"
  readonly property string user: Quickshell.env("GREETER_USER") ?? ""
  readonly property string colors: `${data}/colors.json`
  readonly property string session: `${data}/session`
  readonly property url wallpaper: `file://${data}/assets/wallpaper.jpg`
  readonly property url face: `file://${data}/assets/face.png`
}

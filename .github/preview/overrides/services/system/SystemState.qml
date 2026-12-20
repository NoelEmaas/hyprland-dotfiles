pragma Singleton
import Quickshell

Singleton {
  id: root

  readonly property string userName: Quickshell.env("USER") || "you"
  readonly property string hostName: "nimbus"
  property real uptimeSeconds: 3 * 86400 + 4 * 3600 + 17 * 60
  property bool nightLight: true
  property bool stayAwake: false

  function refresh() {
  }

  function toggleNightLight() {
    nightLight = !nightLight
  }

  function toggleStayAwake() {
    stayAwake = !stayAwake
  }
}

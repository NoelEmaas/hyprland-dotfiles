pragma Singleton
import Quickshell
import Quickshell.Io
import qs.core

Singleton {
  id: root

  readonly property string userName: Quickshell.env("USER") || "you"
  readonly property string hostName: String(hostFile.text() || "").trim()
  property real uptimeSeconds: 0
  property bool nightLight: false
  property bool stayAwake: false

  function refresh() {
    uptimeFile.reload()
    nightStatus.running = true
    idleStatus.running = true
  }

  function toggleNightLight() {
    nightLight = !nightLight
    Quickshell.execDetached([Paths.script("nightlight.sh"), nightLight ? "on" : "off"])
  }

  function toggleStayAwake() {
    stayAwake = !stayAwake
    Quickshell.execDetached([Paths.script("idle.sh"), stayAwake ? "off" : "on"])
  }

  FileView {
    id: hostFile
    path: "/etc/hostname"
    printErrors: false
  }

  FileView {
    id: uptimeFile
    path: "/proc/uptime"
    printErrors: false
    onLoaded: root.uptimeSeconds = parseFloat(String(text()).split(" ")[0]) || 0
  }

  Process {
    id: nightStatus
    command: [Paths.script("nightlight.sh"), "status"]
    stdout: StdioCollector {
      onStreamFinished: root.nightLight = text.trim() === "on"
    }
  }

  Process {
    id: idleStatus
    command: [Paths.script("idle.sh"), "status"]
    stdout: StdioCollector {
      onStreamFinished: root.stayAwake = text.trim() === "off"
    }
  }
}

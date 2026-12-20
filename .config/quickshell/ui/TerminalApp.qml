import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

Item {
  id: root

  property string program: ""
  property bool available: false

  function launch() {
    if (available)
      Quickshell.execDetached([Settings.terminal, "-e", program])
  }

  visible: false

  Process {
    running: root.program !== ""
    command: ["sh", "-c", "command -v \"$1\"", "sh", root.program]
    onExited: code => root.available = code === 0
  }
}

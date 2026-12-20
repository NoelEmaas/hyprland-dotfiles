import QtQuick
import Quickshell.Io
import qs.core
import "Launcher.js" as Launcher

Item {
  id: root

  property string raw: ""

  readonly property var rows: Launcher.themeRows(raw, Theme.values.name || "", Paths.script)

  function refresh() {
    lister.running = true
  }

  Process {
    id: lister
    command: ["sh", "-c", "for file in \"$1\"/themes/*/theme.json; do [ -f \"$file\" ] || continue; echo \"$file\"; jq -c . \"$file\" 2>/dev/null || echo '{}'; done", "sh", Paths.config]
    stdout: StdioCollector {
      onStreamFinished: root.raw = text
    }
  }
}

import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
  id: root

  readonly property string config: Quickshell.env("CONFIG")
  readonly property var tolerated: [/No PanelWindow backend loaded/, /non composite singleton/]
  property var files: []
  property int failures: 0

  function report(file, component) {
    const message = component.errorString()
    if (root.tolerated.some(pattern => pattern.test(message)))
      return
    root.failures++
    console.log("FAIL " + file + "\n" + message)
  }

  function check() {
    for (const file of root.files) {
      const component = Qt.createComponent(Qt.resolvedUrl(file), Component.PreferSynchronous)
      if (component.status === Component.Error)
        report(file, component)
    }
    console.log(`checked ${root.files.length} files, ${root.failures} failed`)
    Qt.exit(root.failures === 0 ? 0 : 1)
  }

  Process {
    running: true
    command: ["find", root.config, "-name", "*.qml", "-not", "-path", "*/qml-check/*", "-printf", "%P\n"]
    stdout: StdioCollector {
      onStreamFinished: {
        root.files = text.split("\n").filter(line => line.length > 0).sort()
        root.check()
      }
    }
  }
}

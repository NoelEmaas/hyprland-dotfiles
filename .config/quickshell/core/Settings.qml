pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var shared: ({})
  property var machine: ({})
  property var overrides: ({})
  property var values: ({})

  readonly property bool animations: values.animations !== false
  readonly property var bar: values.bar || ({ left: [], center: [], right: [] })
  readonly property string terminal: values.terminal || "foot"
  readonly property string browser: values.browser || "xdg-open"

  function parse(text) {
    try {
      const value = JSON.parse(text)
      return value && typeof value === "object" && !Array.isArray(value) ? value : {}
    } catch (error) {
      return {}
    }
  }

  function update() {
    const next = merge(merge(shared, machine), overrides)
    if (JSON.stringify(next) !== JSON.stringify(values))
      values = next
  }

  function merge(base, override) {
    const result = Object.assign({}, base)
    for (const key of Object.keys(override)) {
      const both = result[key] && typeof result[key] === "object" && !Array.isArray(result[key])
        && override[key] && typeof override[key] === "object" && !Array.isArray(override[key])
      result[key] = both ? merge(result[key], override[key]) : override[key]
    }
    return result
  }

  FileView {
    path: Quickshell.shellDir + "/settings.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.shared = root.parse(text())
    onLoadFailed: root.shared = ({})
  }

  onSharedChanged: update()
  onMachineChanged: update()
  onOverridesChanged: update()

  FileView {
    path: Quickshell.shellDir + "/settings.machine.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.machine = root.parse(text())
    onLoadFailed: root.machine = ({})
  }

  FileView {
    path: Quickshell.shellDir + "/settings.local.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.overrides = root.parse(text())
    onLoadFailed: root.overrides = ({})
  }
}

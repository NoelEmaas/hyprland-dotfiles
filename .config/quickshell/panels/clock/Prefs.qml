import QtQuick
import Quickshell.Io
import qs.core

Item {
  id: root

  property var saved: ({})

  readonly property var weekStart: saved.weekStart === undefined ? null : saved.weekStart
  readonly property var birthYear: saved.birthYear || 0
  readonly property var lifeExpectancy: saved.lifeExpectancy || 0

  function save(change) {
    saved = Object.assign({}, saved, change)
    file.setText(JSON.stringify(saved))
  }

  function load(text) {
    try {
      const value = JSON.parse(text)
      saved = value && typeof value === "object" && !Array.isArray(value) ? value : {}
    } catch (error) {
      saved = {}
    }
  }

  FileView {
    id: file
    path: Paths.stateOf("quickshell") + "/clock.json"
    printErrors: false
    onLoaded: root.load(text())
  }
}

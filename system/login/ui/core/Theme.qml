pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  readonly property var values: parse(file.text())

  readonly property bool light: values.mode === "light"
  readonly property string font: /^[\w .-]+$/.test(values.font ?? "") ? values.font : "Inter"
  readonly property string display: Qt.fontFamilies().includes(`${font} Display`) ? `${font} Display` : font

  readonly property color text: pick("text", "#EDEDEF")
  readonly property color muted: pick("muted", "#8E8E96")
  readonly property color hover: pick("hover", "#18181B")
  readonly property color accent: pick("accent", "#5B8DEF")
  readonly property color red: pick("red", "#E5737A")
  readonly property color green: pick("green", "#7FC8A0")
  readonly property color yellow: pick("yellow", "#E6C384")
  readonly property color ink: pick("ink", light ? "#000000" : "#FFFFFF")
  readonly property color veil: light ? "#FFFFFF" : "#000000"
  readonly property color accentText: "#FFFFFF"
  readonly property color sheen: light ? text : "#FFFFFF"

  function pick(key, fallback) {
    const value = values[key]
    return /^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(value ?? "") ? value : fallback
  }

  function tint(amount) {
    return alpha(ink, amount)
  }

  function dim(amount) {
    return alpha(veil, amount)
  }

  function alpha(color, amount) {
    const solid = Qt.color(color)
    return Qt.rgba(solid.r, solid.g, solid.b, amount)
  }

  function parse(text) {
    try {
      return JSON.parse(text) || {}
    } catch (error) {
      return {}
    }
  }

  FileView {
    id: file
    path: Paths.colors
    blockLoading: true
    printErrors: false
  }
}

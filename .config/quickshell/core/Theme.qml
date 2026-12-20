pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property var values: ({})

  readonly property string path: Paths.state + "/theme/current/theme.json"

  readonly property bool light: pick("mode", "dark") === "light"
  readonly property string font: pick("font", "Inter")
  readonly property int fontSize: pick("fontSize", 13)
  readonly property string mono: pick("mono", "JetBrains Mono")

  readonly property color background: pick("background", "#000000")
  readonly property color popup: pick("popup", "#000000")
  readonly property color wallpaper: pick("wallpaper", "#0E0E10")
  readonly property color group: pick("group", "#0E0E10")
  readonly property color hover: pick("hover", "#18181B")
  readonly property color raised: pick("raised", "#1C1C20")
  readonly property color track: pick("track", "#26262B")
  readonly property color inset: pick("inset", "#0A0A0B")
  readonly property color selection: pick("selection", "#283653")

  readonly property color text: pick("text", "#EDEDEF")
  readonly property color muted: pick("muted", "#8E8E96")
  readonly property color faint: pick("faint", "#6E6E76")
  readonly property color onColor: pick("onColor", "#0A0A0B")
  readonly property color onAccent: pick("onAccent", "#FFFFFF")
  readonly property color strong: pick("strong", "#FFFFFF")
  readonly property color secondary: pick("secondary", "#A3A3AB")
  readonly property color heroIcon: pick("heroIcon", "#FFFFFF")
  readonly property color sunken: pick("sunken", "#08080A")
  readonly property color trough: pick("trough", "#101012")

  readonly property color border: pick("border", "#14FFFFFF")
  readonly property color divider: pick("divider", "#0DFFFFFF")
  readonly property color windowBorder: pick("windowBorder", "#12FFFFFF")

  readonly property color accent: pick("accent", "#5B8DEF")
  readonly property color green: pick("green", "#7FC8A0")
  readonly property color yellow: pick("yellow", "#E6C384")
  readonly property color red: pick("red", "#E5737A")
  readonly property color cyan: pick("cyan", "#79C3CF")
  readonly property color magenta: pick("magenta", "#CAB6F0")
  readonly property color orange: pick("orange", "#E89A6B")
  readonly property color blue: pick("blue", "#86A9F0")

  readonly property color ink: pick("ink", "#FFFFFF")
  readonly property real inkScale: pick("inkScale", 1)
  readonly property real shadeScale: pick("shadeScale", 1)
  readonly property color soft: alpha(accent, pick("softAlpha", 0.16))
  readonly property color solidWindowBorder: Qt.tint(wallpaper, windowBorder)

  readonly property color edge: tint(0.075)
  readonly property color well: light ? tint(0.03) : shade(0.32)
  readonly property color box: tint(0.028)
  readonly property color selected: tint(0.055)
  readonly property color heading: tint(0.045)
  readonly property color solidEdge: Qt.tint(Qt.tint(background, box), edge)
  readonly property color menu: light ? white : Qt.tint(background, tint(0.06))

  readonly property color white: "#FFFFFF"
  readonly property color black: "#000000"
  readonly property color artTop: "#6E5BD8"
  readonly property color artBottom: "#A98BEA"
  readonly property color artInk: "#F3EEFF"

  function pick(key, fallback) {
    const value = values[key]
    return value === undefined || value === null || value === "" ? fallback : value
  }

  function tint(amount) {
    return Qt.rgba(ink.r, ink.g, ink.b, Math.min(1, amount * inkScale))
  }

  function shade(amount) {
    return Qt.rgba(0, 0, 0, Math.min(1, amount * shadeScale))
  }

  function alpha(color, amount) {
    const c = Qt.color(color)
    return Qt.rgba(c.r, c.g, c.b, amount)
  }

  function hex(color) {
    const c = Qt.color(color)
    const part = v => Math.round(v * 255).toString(16).padStart(2, "0")
    return "#" + part(c.r) + part(c.g) + part(c.b)
  }

  function load(text) {
    try {
      values = JSON.parse(text) || {}
    } catch (error) {
      values = {}
    }
  }

  FileView {
    id: file
    path: root.path
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.load(text())
    onLoadFailed: root.values = ({})
  }

  IpcHandler {
    target: "theme"

    function reload(): void {
      file.reload()
    }
  }
}

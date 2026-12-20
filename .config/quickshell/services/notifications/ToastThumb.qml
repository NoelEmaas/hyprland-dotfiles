import QtQuick
import QtQuick.Effects
import Quickshell
import qs.core
import "Security.js" as Security
import "IconNames.js" as IconNames

Item {
  id: root

  required property var toast

  readonly property var row: toast.row
  readonly property real slot: 36
  readonly property bool pictured: picture.status === Image.Ready && best !== ""
  readonly property bool lettered: !pictured && !toast.anonymous && toast.sourceName !== "" && !toast.glyphLed
  readonly property string sent: /^image:\/\/qsimage\/[0-9]+\/[0-9]+$/.test(String(row.image || "")) ? String(row.image) : Security.localImageUrl(row.image)
  readonly property var sources: {
    DesktopEntries.applications.values.length
    const wanted = IconNames.candidates(row)
    const themed = wanted.themed.map(iconUrl).find(Boolean) || ""
    const entry = wanted.entries.map(name => DesktopEntries.heuristicLookup(name)).filter(Boolean).map(each => iconUrl(each.icon)).find(Boolean) || ""
    const found = [sent, themed, entry]
    return found.filter((url, index) => url && found.indexOf(url) === index)
  }
  readonly property string sourcesKey: sources.join("\n")
  property int failed: 0
  readonly property string best: sources[failed] || ""
  readonly property bool photo: best !== "" && best === sent
  readonly property bool mono: !photo && IconNames.isSymbolic(best)
  readonly property string headerIcon: toast.reloading || photo ? "" : best

  function iconUrl(icon) {
    const value = String(icon || "")
    if (value.charAt(0) === "/")
      return Security.localImageUrl(value)
    return value ? Quickshell.iconPath(value, true) : ""
  }

  onSourcesKeyChanged: failed = 0

  width: pictured || lettered ? slot : 0
  height: width
  visible: width > 0

  Rectangle {
    anchors.fill: parent
    visible: root.lettered
    radius: 10
    color: Theme.raised
    border.width: 1
    border.color: Theme.tint(0.07)

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: root.toast.sourceName.substring(0, 1).toUpperCase()
      color: root.toast.hue
      font.family: Theme.font
      font.pixelSize: Style.font.subheading
      font.weight: Style.weight.bold
    }
  }

  Image {
    id: picture
    anchors.fill: parent
    visible: root.pictured
    source: root.toast.reloading ? "" : root.best
    fillMode: root.photo ? Image.PreserveAspectCrop : Image.PreserveAspectFit
    sourceSize.width: root.slot * Screen.devicePixelRatio
    sourceSize.height: root.slot * Screen.devicePixelRatio
    asynchronous: true
    cache: !(root.photo && root.best.startsWith("file:"))
    opacity: root.mono ? 0.85 : 1
    layer.enabled: visible && (root.mono || root.photo)
    layer.effect: MultiEffect {
      maskEnabled: root.photo
      maskSource: mask
      brightness: root.mono ? 1.0 : 0.0
      colorization: root.mono ? 1.0 : 0.0
      colorizationColor: Theme.text
    }
    onStatusChanged: {
      if (status === Image.Error && root.failed < root.sources.length)
        root.failed += 1
    }
  }

  Rectangle {
    id: mask
    anchors.fill: parent
    visible: false
    layer.enabled: true
    radius: 10
    color: Theme.black
  }
}

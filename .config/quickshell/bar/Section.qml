import QtQuick
import "widgets"
import qs.core

Row {
  id: root

  property var widgets: []
  property var bar: null

  readonly property var known: ["logo", "workspaces", "app", "divider", "clock", "music", "weather", "notch", "audio", "monitor", "network", "bluetooth", "bell", "power", "profile"]

  function sourceOf(id) {
    return "widgets/" + id.charAt(0).toUpperCase() + id.slice(1) + ".qml"
  }

  spacing: Style.space.md

  Repeater {
    model: root.widgets.filter(id => root.known.includes(id))

    Loader {
      required property string modelData

      anchors.verticalCenter: parent.verticalCenter
      visible: status === Loader.Ready && item.implicitWidth > 0
      source: root.sourceOf(modelData)
      onLoaded: item.bar = Qt.binding(() => root.bar)
    }
  }
}

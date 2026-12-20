import QtQuick
import qs.core
import qs.ui

Row {
  id: root

  property string text: ""
  property string query: ""

  readonly property string needle: query.trim().toLowerCase().replace("/", " / ")
  readonly property int at: needle !== "" ? text.toLowerCase().indexOf(needle) : -1

  Label {
    text: root.at >= 0 ? root.text.slice(0, root.at) : root.text
    font.weight: Style.weight.semibold
    font.pixelSize: Style.font.title
  }

  Label {
    visible: root.at >= 0
    text: root.at >= 0 ? root.text.substr(root.at, root.needle.length) : ""
    font.weight: Style.weight.semibold
    font.pixelSize: Style.font.title
    color: Theme.accent
  }

  Label {
    visible: root.at >= 0
    text: root.at >= 0 ? root.text.slice(root.at + root.needle.length) : ""
    font.weight: Style.weight.semibold
    font.pixelSize: Style.font.title
  }
}

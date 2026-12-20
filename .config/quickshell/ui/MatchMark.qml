import QtQuick
import qs.core

Rectangle {
  id: root

  property Text label: null
  property string query: ""

  readonly property string text: label ? label.text : ""
  readonly property int at: query !== "" ? text.toLowerCase().indexOf(query) : -1

  visible: label !== null && at >= 0 && before.advanceWidth < label.width - 6
  x: label ? label.x + before.advanceWidth - 2 : 0
  y: label ? label.y + (label.height - height) / 2 : 0
  width: label ? Math.max(0, Math.min(match.advanceWidth + 4, label.width - before.advanceWidth + 2)) : 0
  height: label ? label.font.pixelSize + 6 : 0
  radius: 4
  color: Theme.alpha(Theme.accent, 0.24)

  TextMetrics {
    id: before
    font: root.label ? root.label.font : Qt.font({})
    text: root.at > 0 ? root.text.substr(0, root.at) : ""
  }

  TextMetrics {
    id: match
    font: root.label ? root.label.font : Qt.font({})
    text: root.at >= 0 ? root.text.substr(root.at, root.query.length) : ""
  }
}

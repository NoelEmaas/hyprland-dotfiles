import QtQuick

QtObject {
  id: root

  property var lines: []
  property bool running: false
  property int index: 0

  readonly property string current: lines.length > 0 ? lines[index % lines.length] : ""

  readonly property Timer timer: Timer {
    interval: 2800
    repeat: true
    running: root.running
    onTriggered: root.index = (root.index + 1) % Math.max(1, root.lines.length)
  }
}

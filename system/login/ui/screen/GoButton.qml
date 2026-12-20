import QtQuick
import qs.core
import "Icons.js" as Icons

Rectangle {
  id: button

  property bool ready: false
  property bool busy: false

  signal activated()

  width: 34
  height: 34
  radius: height / 2
  color: busy ? "transparent" : (ready ? Theme.accent : Theme.tint(0.08))

  Behavior on color { ColorAnimation { duration: Style.motion.quick } }

  Glyph {
    anchors.centerIn: parent
    visible: !button.busy
    path: Icons.arrow
    size: 16
    stroke: 2
    color: button.ready ? Theme.accentText : Theme.alpha(Theme.text, 0.55)
  }

  Spinner {
    anchors.centerIn: parent
    visible: button.busy
  }

  MouseArea {
    anchors.fill: parent
    enabled: button.ready
    onClicked: button.activated()
  }
}

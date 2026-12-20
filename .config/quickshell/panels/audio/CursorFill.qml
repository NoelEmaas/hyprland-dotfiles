import QtQuick
import qs.core

Rectangle {
  property bool shown: false
  property bool roundTop: true
  property bool roundBottom: true

  anchors.fill: parent
  topLeftRadius: roundTop ? Style.radius.group : 0
  topRightRadius: topLeftRadius
  bottomLeftRadius: roundBottom ? Style.radius.group : 0
  bottomRightRadius: bottomLeftRadius
  color: Theme.tint(0.04)
  visible: shown
}

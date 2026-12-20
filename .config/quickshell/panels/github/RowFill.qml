import QtQuick
import qs.core

Rectangle {
  property bool first: false
  property bool last: false

  anchors.fill: parent
  anchors.margins: 1
  anchors.bottomMargin: last ? 1 : 0
  topLeftRadius: first ? Style.radius.card - 1 : 0
  topRightRadius: topLeftRadius
  bottomLeftRadius: last ? Style.radius.card - 1 : 0
  bottomRightRadius: bottomLeftRadius
  color: Theme.selected
}

import QtQuick
import qs.core
import qs.preview

Item {
  property var screen: null
  property string namespace: ""
  property bool focused: false
  property bool belowBar: false
  property Item maskItem: null

  readonly property real devicePixelRatio: Stage.pixelRatio

  parent: Stage.overlay
  y: belowBar ? Style.size.bar : 0
  width: parent ? parent.width : 0
  height: parent ? parent.height - y : 0
}

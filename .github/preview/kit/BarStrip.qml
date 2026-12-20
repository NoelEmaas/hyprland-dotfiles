import QtQuick
import qs.core
import qs.bar

Item {
  id: root

  function showTooltip(item, text) {}
  function hideTooltip(item) {}

  implicitHeight: shape.height

  BarShape {
    id: shape
    width: parent.width
    height: Style.size.bar + corner + 28
    devicePixelRatio: Stage.pixelRatio
  }

  BarContent {
    width: parent.width
    bar: root
    arrived: 1
  }
}

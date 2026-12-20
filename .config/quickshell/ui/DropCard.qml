import QtQuick
import QtQuick.Effects
import qs.core

Item {
  id: root

  property real contentWidth: 320
  property real contentHeight: 0
  property real anchorX: width / 2
  property real enter: 1
  property real padding: 16
  default property alias content: inner.data

  readonly property real cardWidth: Math.min(contentWidth + padding * 2, width - Style.space.edge * 4)
  readonly property real cardHeight: Math.min(contentHeight + padding * 2, height - Style.space.edge * 4)
  readonly property alias card: card

  signal outsideClicked()

  MouseArea {
    anchors.fill: parent
    onClicked: root.outsideClicked()
  }

  RectangularShadow {
    anchors.fill: card
    anchors.topMargin: 10
    anchors.bottomMargin: -10
    radius: card.radius
    blur: 36
    color: Theme.shade(0.6)
    opacity: root.enter
    scale: card.scale
  }

  Rectangle {
    id: card
    x: Math.max(Style.space.edge * 2, Math.min(root.width - width - Style.space.edge * 2, root.anchorX - width / 2))
    y: Style.space.edge
    width: root.cardWidth
    height: root.cardHeight
    radius: Style.radius.panel
    color: Theme.popup
    border.width: 1
    border.color: Theme.border
    clip: true
    opacity: root.enter
    scale: 0.96 + 0.04 * root.enter
    transformOrigin: Item.Top

    MouseArea {
      anchors.fill: parent
    }

    Item {
      id: inner
      x: root.padding
      y: root.padding
      width: parent.width - root.padding * 2
      height: parent.height - root.padding * 2
    }
  }
}

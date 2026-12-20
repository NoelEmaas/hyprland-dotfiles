import QtQuick
import QtQuick.Effects
import qs.core
import "Tab.js" as Tab

Item {
  id: root

  property int count: 1
  property real slot: 52
  property real gap: 12
  property int picked: 0
  property real bottomPad: 14
  property bool shown: false
  property real restingOpacity: 1
  property real devicePixelRatio: 1
  property color highlightFill: Theme.tint(0.09)
  property color highlightBorder: Theme.tint(0.16)
  default property alias content: overlay.data

  readonly property real padTop: 14
  readonly property real rise: 8
  readonly property real shoulder: 18
  readonly property real fillet: 10
  readonly property int slots: Math.max(1, count)
  readonly property real pitch: slot + gap
  readonly property real bodyHeight: padTop + slot + bottomPad
  readonly property real arcRadius: slot / 2 + padTop
  readonly property real rowWidth: slots * slot + (slots - 1) * gap
  readonly property real rowLeft: Math.round((width - rowWidth) / 2)
  readonly property real tabLeft: rowLeft - padTop
  readonly property real tabRight: rowLeft + rowWidth + padTop
  readonly property real topY: height - bodyHeight
  readonly property real rowY: topY + padTop
  readonly property real arcY: rowY - rise + slot / 2
  readonly property real reach: Math.sqrt(Math.max(0, (arcRadius + fillet) ** 2 - (topY - fillet - arcY) ** 2))
  readonly property real touch: reach * arcRadius / (arcRadius + fillet)
  readonly property real pickX: rowLeft + pick
  readonly property var outline: Tab.outline(root)
  readonly property alias hitArea: hit
  readonly property color plateColor: Theme.light ? Theme.group : Qt.tint(Theme.background, Theme.tint(0.08))

  property real pick: picked * pitch + slot / 2

  signal faded()

  function centerOf(index) {
    return rowLeft + index * pitch + slot / 2
  }

  function liftAt(centerX) {
    return rise * Math.max(0, 1 - Math.abs(centerX - pickX) / pitch)
  }

  height: bodyHeight + rise + 80

  Behavior on pick {
    enabled: root.shown
    NumberAnimation { duration: Style.duration(Style.motion.medium); easing.type: Easing.OutCubic }
  }

  Item {
    id: hit
    x: root.tabLeft - root.shoulder
    y: root.topY - root.rise
    width: root.tabRight - root.tabLeft + root.shoulder * 2
    height: root.height - y

    MouseArea {
      anchors.fill: parent
    }
  }

  Item {
    id: body
    anchors.fill: parent
    opacity: root.shown ? 1 : 0
    onOpacityChanged: if (opacity === 0 && !root.shown) root.faded()

    transform: Translate {
      y: root.shown ? 0 : 18

      Behavior on y {
        NumberAnimation { duration: Style.duration(root.shown ? 200 : 110); easing.type: Easing.OutCubic }
      }
    }

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(root.shown ? 160 : 100); easing.type: Easing.OutCubic }
    }

    TabFill {
      anchors.fill: parent
      points: root.outline
      fill: Theme.background
      layer.enabled: true
      layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Theme.shade(0.75)
        blurMax: 40
        shadowBlur: 1.0
        shadowVerticalOffset: -6
      }
    }

    Repeater {
      readonly property real step: 1.5 / Math.max(1, root.devicePixelRatio)

      model: [[-step, 0], [step, 0], [0, -step]]

      TabFill {
        required property var modelData
        x: modelData[0]
        y: modelData[1]
        width: root.width
        height: root.height
        points: root.outline
        fill: Theme.solidWindowBorder
      }
    }

    TabFill {
      anchors.fill: parent
      points: root.outline
      fill: Theme.background
    }

    Repeater {
      model: root.count

      Rectangle {
        required property int index
        readonly property real centerX: root.centerOf(index)
        x: centerX - width / 2
        y: root.rowY - root.liftAt(centerX)
        width: root.slot
        height: root.slot
        radius: width / 2
        color: root.plateColor
        border.width: 1
        border.color: Theme.tint(0.06)
        opacity: index === root.picked ? 1 : root.restingOpacity

        Behavior on opacity {
          NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
        }
      }
    }

    Rectangle {
      visible: root.count > 0
      x: root.pickX - width / 2
      y: root.rowY - root.rise
      width: root.slot
      height: root.slot
      radius: width / 2
      color: root.highlightFill
      border.width: 1
      border.color: root.highlightBorder

      Behavior on color {
        ColorAnimation { duration: Style.duration(Style.motion.medium) }
      }

      Behavior on border.color {
        ColorAnimation { duration: Style.duration(Style.motion.medium) }
      }
    }

    Item {
      id: overlay
      anchors.fill: parent
    }
  }
}

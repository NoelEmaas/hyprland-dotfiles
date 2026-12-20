import QtQuick
import qs.core
import qs.ui
import "../ui/Icons.js" as Icons

BarItem {
  id: root

  property string iconPath: ""
  property string iconBody: ""
  property real iconSize: 15
  property real iconStroke: 1.8
  property color iconColor: Theme.muted
  property real iconRotation: 0

  property string valueText: ""
  property int valueWeight: Style.weight.medium
  property color valueColor: Theme.text
  property real valueMaxWidth: -1
  property real valueMinWidth: -1
  property real gap: 7

  property real meterValue: -1
  property color meterColor: Theme.accent
  property int meterSegments: 10

  property real capsuleValue: -1
  property color capsuleColor: Theme.green
  property string capsuleText: ""
  property color capsuleTextColor: Theme.text
  property bool capsuleBolt: false
  property string capsuleMarkPath: Icons.bolt
  property bool capsuleMarkFilled: true

  property string tooltipText: ""
  property var panel: null
  property bool hoverOpens: true
  property bool pressable: true

  property real shownMeter: Math.max(0, Math.min(1, meterValue))
  property real shownCapsule: Math.max(0, Math.min(1, capsuleValue))
  property real pressScale: pressable && mouse.pressed ? 0.9 : 1

  readonly property alias hoverOpen: opener
  readonly property bool hovered: mouse.containsMouse
  readonly property bool panelOpen: panel !== null && panel.opened === true
  readonly property bool pinned: panelOpen && !opener.hoverMode
  readonly property bool capsuleMode: capsuleValue >= 0
  readonly property real contentWidth: capsuleMode ? capsule.width : row.implicitWidth
  readonly property real padding: capsuleMode ? (Style.size.tile - capsule.height) / 2 : 10

  signal pressed(int button)
  signal wheelMoved(int delta)

  function mix(from, to, amount) {
    return Qt.rgba(from.r + (to.r - from.r) * amount, from.g + (to.g - from.g) * amount,
      from.b + (to.b - from.b) * amount, from.a + (to.a - from.a) * amount)
  }

  function click(button) {
    if (bar)
      bar.hideTooltip(tile)
    if (button === Qt.LeftButton && panel && !opener.claimPress())
      panel.toggle()
    pressed(button)
  }

  onPanelOpenChanged: if (panelOpen && bar) bar.hideTooltip(tile)

  readonly property alias tileWidth: tile.width

  implicitWidth: tile.width

  Behavior on shownMeter {
    NumberAnimation { duration: Style.duration(Style.motion.slowest); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
  }

  Behavior on shownCapsule {
    NumberAnimation { duration: Style.duration(Style.motion.slowest); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
  }

  Behavior on pressScale {
    NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
  }

  HoverOpen {
    id: opener
    panel: root.panel
    active: root.hoverOpens
    hovered: mouse.containsMouse
  }

  Tile {
    id: tile
    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(Style.size.tile, Math.round(root.contentWidth + root.padding * 2))

    Hover {
      hot: root.hovered || root.panelOpen
      strength: root.pinned ? 0.5 / 0.65 : 0.5
    }

    Row {
      id: row
      visible: !root.capsuleMode
      anchors.centerIn: parent
      spacing: root.gap
      scale: root.pressScale

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.iconPath !== "" || root.iconBody !== ""
        path: root.iconPath
        body: root.iconBody
        size: root.iconSize
        strokeWidth: root.iconStroke
        color: root.iconColor
        transformOrigin: Item.Top
        rotation: root.iconRotation
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.valueText !== ""
        width: {
          const capped = root.valueMaxWidth > 0 ? Math.min(implicitWidth, root.valueMaxWidth) : implicitWidth
          return root.valueMinWidth > 0 ? Math.max(capped, root.valueMinWidth) : capped
        }
        text: root.valueText
        color: root.valueColor
        font.pixelSize: Style.font.label
        font.weight: root.valueWeight
        font.features: { "tnum": 1 }
      }

      Row {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.meterValue >= 0
        spacing: Style.space.xxs

        Repeater {
          model: root.meterSegments

          Rectangle {
            required property int index

            readonly property real lit: Math.max(0, Math.min(1, root.shownMeter * root.meterSegments - index + 0.5))

            width: 3
            height: 12
            radius: 1
            color: root.mix(Theme.tint(0.14), root.meterColor, lit)
          }
        }
      }
    }

    Rectangle {
      id: capsule
      visible: root.capsuleMode
      anchors.centerIn: parent
      width: Math.max(46, capsuleLabel.implicitWidth + 12)
      height: 20
      radius: 4
      color: Theme.raised
      scale: root.pressScale

      Item {
        width: Math.round(parent.width * root.shownCapsule)
        height: parent.height
        clip: true

        Rectangle {
          width: capsule.width
          height: capsule.height
          radius: capsule.radius
          color: root.capsuleColor
          opacity: 0.26

          Behavior on color {
            ColorAnimation { duration: Style.duration(Style.motion.medium) }
          }
        }
      }

      Row {
        id: capsuleLabel
        anchors.centerIn: parent
        spacing: Style.space.xxs

        Icon {
          anchors.verticalCenter: parent.verticalCenter
          visible: root.capsuleBolt
          path: root.capsuleMarkPath
          filled: root.capsuleMarkFilled
          strokeWidth: 2.4
          size: 10
          color: root.capsuleColor
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          text: root.capsuleText
          color: root.capsuleTextColor
          font.pixelSize: Style.font.body
          font.weight: Style.weight.semibold
          font.features: { "tnum": 1 }
        }
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
      cursorShape: root.pressable ? Qt.PointingHandCursor : Qt.ArrowCursor
      onEntered: if (root.bar && root.tooltipText !== "" && !root.panelOpen) root.bar.showTooltip(tile, root.tooltipText)
      onExited: if (root.bar) root.bar.hideTooltip(tile)
      onClicked: event => {
        if (root.pressable)
          root.click(event.button)
      }
      onWheel: event => root.wheelMoved(event.angleDelta.y)
    }
  }
}

import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property var displays: null
  property Controller controller: null

  readonly property alias map: map
  readonly property bool hintShown: hover.hovered || (controller.cursorActive
    && (controller.focusSection === "layout" || (!displays.layoutMovable && controller.focusSection === "mirror")))

  width: parent ? parent.width : 0
  spacing: Style.space.md

  Item {
    width: parent.width
    implicitHeight: Math.max(label.implicitHeight, mirror.visible ? mirror.height : 0)

    SectionLabel {
      id: label
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      text: "Displays"
    }

    MirrorSwitch {
      id: mirror
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      visible: root.displays.mirrorAvailable
      displays: root.displays
      controller: root.controller
    }
  }

  Group {
    width: parent.width

    Item {
      id: row

      readonly property bool hasCursor: root.displays.layoutMovable && root.controller.has("layout", 0)

      width: parent.width
      height: map.implicitHeight + 32
      onHasCursorChanged: if (hasCursor) root.controller.reveal(row)

      LayoutMap {
        id: map
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Style.space.xl
        anchors.rightMargin: Style.space.xl
        anchors.verticalCenter: parent.verticalCenter
        height: implicitHeight
        displays: root.displays
        controller: root.controller
        hasCursor: row.hasCursor
      }

      HoverHandler {
        enabled: root.displays.layoutMovable
        onHoveredChanged: if (hovered) root.controller.point("layout", 0)
      }

      HoverHandler {
        id: hover
      }
    }
  }

  Paragraph {
    width: parent.width
    leftPadding: 2
    rightPadding: 2
    horizontalAlignment: Text.AlignHCenter
    text: root.displays.layoutMovable ? "ctrl+arrows or drag to arrange · r to rotate" : "r or right-click to rotate"
    color: Theme.faint
    font.pixelSize: Style.font.small
    opacity: root.hintShown ? 1 : 0
  }
}

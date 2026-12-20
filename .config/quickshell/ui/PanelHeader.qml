import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property var cursor: null
  property string iconPath: ""
  property bool lit: false
  property bool dimmed: false
  property string title: ""
  property string phrase: ""
  property string subtitle: ""
  property color subtitleColor: Theme.muted
  property bool settingsShown: false
  property bool toggleShown: false
  property bool toggleChecked: false

  readonly property int toggleColumn: settingsShown ? 1 : 0

  signal toggled()
  signal settingsOpened()

  width: parent ? parent.width : 0
  implicitHeight: 32

  Rectangle {
    id: hero
    width: Style.size.tile
    height: Style.size.tile
    radius: Style.radius.tile
    color: root.lit ? Theme.accent : Theme.raised
    opacity: root.dimmed ? 0.5 : 1

    Behavior on color {
      ColorAnimation { duration: Style.duration(Style.motion.fast) }
    }

    Icon {
      anchors.centerIn: parent
      path: root.iconPath
      size: 18
      strokeWidth: 1.75
      color: root.lit ? Theme.onAccent : Theme.heroIcon
    }
  }

  Column {
    anchors.left: hero.right
    anchors.leftMargin: Style.space.xl
    anchors.right: controls.left
    anchors.rightMargin: controls.width > 0 ? 12 : 0
    anchors.verticalCenter: parent.verticalCenter

    Label {
      width: parent.width
      text: root.title
      font.pixelSize: Style.font.subheading
      font.weight: Style.weight.semibold
    }

    Row {
      width: parent.width

      FadeLabel {
        id: phraseLabel
        visible: root.phrase !== ""
        value: root.phrase
        color: root.subtitleColor
      }

      Label {
        width: parent.width - (phraseLabel.visible ? phraseLabel.width : 0)
        text: root.subtitle
        color: root.subtitleColor
        font.pixelSize: Style.font.body
      }
    }
  }

  Row {
    id: controls
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.lg

    GlyphButton {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.settingsShown
      implicitWidth: Style.size.control
      implicitHeight: Style.size.control
      iconSize: 14
      iconPath: Icons.sliders
      hasCursor: root.cursor !== null && root.cursor.on("header", 0)
      onHovered: root.cursor.point("header", 0)
      onClicked: root.settingsOpened()
    }

    Toggle {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.toggleShown
      checked: root.toggleChecked
      hasCursor: root.cursor !== null && root.cursor.on("header", root.toggleColumn)
      onHovered: isHovered => { if (isHovered) root.cursor.point("header", root.toggleColumn) }
      onToggled: root.toggled()
    }
  }
}

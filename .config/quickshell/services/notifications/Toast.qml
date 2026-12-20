import QtQuick
import QtQuick.Effects
import qs.core
import "Store.js" as Store
import "Delivery.js" as Delivery
import "Markup.js" as Markup
import "../../core/Format.js" as Format

Item {
  id: card

  property var row: ({})
  property var place: ({ y: 0, scale: 1, opacity: 1, z: 1, front: true, hidden: false })
  property var scene: null
  property bool expanded: false
  property bool sole: false
  property bool paused: false
  property bool hovered: false
  property bool selected: false
  property double now: Date.now()
  property real baseWidth: 380
  property real minWidth: 160
  property real maxWidth: 560
  property var actions: []
  property real hoverX: -1
  property real hoverY: -1
  property string copiedCode: ""
  property real remaining: Number(row.duration || 0)
  property bool reloading: false
  property real contentOpacity: expanded || place.front ? 1 : 0
  property real drawnWidth: targetWidth
  property real drawnHeight: targetHeight

  readonly property int fade: Style.duration(150)
  readonly property string sourceName: {
    const source = String(row.source || "")
    return !source || source.includes("/") || source.includes(":") ? String(row.app || "") : source
  }
  readonly property bool anonymous: Markup.isAnonymous(row.app)
  readonly property bool showSource: !anonymous && sourceName.length > 0
  readonly property bool failure: row.failure === true || Store.isFailure("", row.appIcon, row.summary)
  readonly property color hue: {
    if (failure)
      return Theme.red
    const hues = [Theme.green, Theme.magenta, Theme.yellow, Theme.cyan, Theme.accent]
    const name = String(row.app || row.source || "?")
    let hash = 0
    for (let index = 0; index < name.length; index++)
      hash = (hash * 31 + name.charCodeAt(index)) % 9973
    return hues[hash % hues.length]
  }
  readonly property bool hasBody: String(row.body || "").length > 0
  readonly property bool redacted: Store.redacted(row)
  readonly property bool glyphLed: Delivery.summaryStartsWithGlyph(row.summary)
  readonly property bool stays: Number(row.duration || 0) <= 0
  readonly property bool bodyOpen: expanded || (hovered && sole)
  readonly property bool ticking: Number(row.duration || 0) > 0 && !paused
  readonly property string arrival: `${row.ts}:${row.duration}`
  readonly property string ageText: ago()
  readonly property var foundCodes: String(row.codes || row.code || "").split(" ").filter(Boolean)
  readonly property var deeds: Delivery.deeds(row, actions)
    .filter(deed => !(deed.kind === "action" && /^\s*(dismiss|close)\s*$/i.test(String(deed.label || ""))))
    .map(deed => deed.kind !== "code" ? deed : Object.assign({}, deed, { label: foundCodes.length > 1 ? `Copy ${deed.value}` : "Copy code" }))

  readonly property real paddingY: hasBody || showSource ? 14 : 11
  readonly property real headerHeight: showSource ? 36 : 0
  readonly property bool hugsText: !hasBody && deeds.length === 0
  readonly property real naturalWidth: Math.ceil(2 + 28 + (thumb.visible ? thumb.width + content.spacing : 0) + words.naturalWidth)
  readonly property real headerNeed: showSource ? Math.ceil(2 + header.needWidth) : 0
  readonly property real targetWidth: hugsText ? Math.min(maxWidth, Math.max(minWidth, naturalWidth, headerNeed)) : baseWidth
  readonly property real textOffset: Math.max(0, (thumb.height - words.restingBlock) / 2)
  readonly property real fixedHeight: 2 + headerHeight + paddingY * 2 + Math.max(thumb.height, textOffset + words.block)
  readonly property real targetHeight: fixedHeight + footer.wanted

  signal expired()
  signal activated()
  signal dismissed()
  signal codeCopied(string code)
  signal actionInvoked(string identifier)
  signal linkOpened()

  function pointerOver(item) {
    if (!hovered)
      return false
    const origin = item.mapToItem(card, 0, 0)
    const localX = hoverX - x
    const localY = hoverY - y
    return localX >= origin.x && localX <= origin.x + item.width && localY >= origin.y && localY <= origin.y + item.height
  }

  function ago() {
    const stamp = Number(row.ts || 0) * 1000
    if (!stamp)
      return ""
    const recent = Format.ago(stamp, now, { minute: "m", round: Math.round, hours: "never" })
    if (recent)
      return recent
    const then = new Date(stamp)
    if (new Date(now).toDateString() === then.toDateString())
      return Format.clock(stamp)
    if (new Date(now - 86400000).toDateString() === then.toDateString())
      return "yesterday"
    return Qt.locale().toString(then, "ddd")
  }

  function doDeed(deed) {
    if (deed.kind === "action") {
      actionInvoked(String(deed.value))
      return
    }
    codeCopied(String(deed.value))
    copiedCode = String(deed.value)
    tick.restart()
  }

  onArrivalChanged: {
    remaining = Number(row.duration || 0)
    thumb.failed = 0
    reloading = true
    Qt.callLater(() => card.reloading = false)
  }

  width: drawnWidth > 0 ? drawnWidth : targetWidth
  height: body.height
  y: scene ? scene.at(row.key, "y") : 0
  z: place.z
  scale: scene ? scene.at(row.key, "scale") : 1
  opacity: place.hidden ? 0 : (scene ? scene.at(row.key, "opacity") : 1)
  transformOrigin: Item.Top
  enabled: !place.hidden && !place.leaving

  Behavior on contentOpacity {
    id: contentFade
    enabled: !(card.scene && card.scene.jumping)

    NumberAnimation {
      duration: contentFade.targetValue > 0 ? card.fade : card.fade / 2
      easing.type: Easing.OutCubic
    }
  }

  Timer {
    id: tick
    interval: 1400
    onTriggered: card.copiedCode = ""
  }

  Timer {
    interval: 500
    repeat: true
    running: card.ticking && card.remaining > 0
    onTriggered: {
      card.remaining -= interval
      if (card.remaining <= 0)
        card.expired()
    }
  }

  RectangularShadow {
    anchors.fill: plate
    radius: plate.radius
    offset: Qt.vector2d(0, 2)
    blur: 8
    color: Theme.shade(0.5)
  }

  RectangularShadow {
    anchors.fill: plate
    radius: plate.radius
    offset: Qt.vector2d(0, 12)
    blur: 30
    color: Theme.shade(0.6)
  }

  Rectangle {
    id: plate
    width: body.width
    height: body.height
    radius: Style.radius.toast
    color: Theme.popup
    border.width: 1
    border.color: card.failure ? Theme.alpha(Theme.red, 0.45) : Theme.border

    Rectangle {
      visible: card.failure
      anchors.fill: parent
      anchors.margins: 1
      radius: parent.radius - 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Theme.alpha(Theme.red, 0.12) }
        GradientStop { position: 0.5; color: Theme.alpha(Theme.red, 0) }
      }
    }

    Rectangle {
      anchors.fill: parent
      anchors.margins: 1
      visible: card.selected
      radius: parent.radius - 1
      color: Theme.tint(0.06)
    }
  }

  Item {
    id: body
    width: parent.width
    height: card.drawnHeight
    clip: true

    Row {
      id: content
      x: 15
      y: 1 + card.headerHeight + card.paddingY
      width: Math.max(1, card.targetWidth - 30)
      spacing: Style.space.xl

      ToastThumb {
        id: thumb
        toast: card
        y: Math.max(0, (words.restingBlock - height) / 2)
        opacity: card.contentOpacity
      }

      ToastText {
        id: words
        toast: card
        y: card.textOffset
        width: content.width - (thumb.visible ? thumb.width + content.spacing : 0)
      }
    }

    ToastHeader {
      id: header
      visible: card.showSource
      toast: card
      iconSource: thumb.headerIcon
      radius: plate.radius - 1
      x: 1
      y: 1
      width: parent.width - 2
      height: card.headerHeight - 1
    }

    Rectangle {
      visible: !card.stays && card.contentOpacity > 0.5
      x: plate.radius / 2
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 1
      height: 2
      radius: 1
      width: Math.max(0, (parent.width - plate.radius) * Math.min(1, card.remaining / Math.max(1, Number(card.row.duration || 1))))
      color: Theme.tint(0.22)

      Behavior on width {
        enabled: card.ticking

        NumberAnimation { duration: Style.duration(500) }
      }
    }

    ToastFooter {
      id: footer
      toast: card
      radius: plate.radius - 1
      x: 1
      width: parent.width - 2
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 1
      height: Math.max(0, card.drawnHeight - card.fixedHeight)
    }

    MouseArea {
      anchors.fill: parent
      z: -1
      acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onClicked: mouse => mouse.button === Qt.LeftButton ? card.activated() : card.dismissed()
    }
  }
}

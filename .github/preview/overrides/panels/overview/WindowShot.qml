import QtQuick
import Quickshell.Widgets
import qs.core
import qs.ui
import qs.services.system
import "mock"

ClippingRectangle {
  id: root

  property var source: null
  property string appId: ""
  property real iconSize: 32

  readonly property var window: Compositor.toplevels.values.find(each => each.wayland.appId === appId)
  readonly property real span: window ? window.lastIpcObject.size[0] : 760
  readonly property string kind: {
    const id = appId.toLowerCase()
    if (/firefox|chrom|zen/.test(id))
      return "browser"
    if (/foot|kitty|alacritty|ghostty/.test(id))
      return "terminal"
    if (/zed|code/.test(id))
      return "editor"
    if (/obsidian/.test(id))
      return "notes"
    if (/slack|signal/.test(id))
      return "chat"
    if (/spotify/.test(id))
      return "music"
    if (/writer/.test(id))
      return "writer"
    return ""
  }
  readonly property var mocks: ({ browser, terminal, editor, notes, chat, music, writer })

  color: Theme.light ? Theme.popup : Theme.background

  AppIcon {
    visible: root.kind === "" && root.iconSize > 0
    anchors.centerIn: parent
    size: root.iconSize
    appId: root.appId
  }

  Loader {
    width: root.span
    height: root.height * root.span / Math.max(1, root.width)
    scale: root.width / root.span
    transformOrigin: Item.TopLeft
    active: root.kind !== ""
    sourceComponent: root.mocks[root.kind] || null
  }

  Component {
    id: browser
    MockBrowser {}
  }

  Component {
    id: terminal
    MockTerminal {}
  }

  Component {
    id: editor
    MockEditor {}
  }

  Component {
    id: notes
    MockNotes {}
  }

  Component {
    id: chat
    MockChat {}
  }

  Component {
    id: music
    MockMusic {}
  }

  Component {
    id: writer
    MockWriter {}
  }
}

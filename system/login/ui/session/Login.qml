import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import qs.core

Scope {
  id: root

  readonly property string user: Paths.user
  readonly property var sessionCommand: [Paths.session]
  readonly property var sessionEnvironment: ["XDG_SESSION_TYPE=wayland", "XDG_SESSION_DESKTOP=Hyprland", "XDG_CURRENT_DESKTOP=Hyprland"]

  property string phase: "password"
  readonly property bool checking: phase === "checking"
  property string pending: ""

  readonly property Password password: Password {
    editable: root.phase === "password"
  }

  readonly property Layouts layouts: Layouts {
    layout: Quickshell.env("GREETER_XKB_LAYOUT") ?? ""
    variant: Quickshell.env("GREETER_XKB_VARIANT") ?? ""
    onIndexChanged: switchLayout.exec(["hyprctl", "switchxkblayout", "all", String(index)])
  }

  function submit() {
    if (phase !== "password") return
    pending = password.take()
    phase = "checking"
    Greetd.createSession(user)
  }

  function dismiss() {
    password.clear()
  }

  function nextLayout() {
    layouts.next()
    password.touch()
  }

  function showPointer() {
    pointerOn.running = true
  }

  function refuse() {
    pending = ""
    password.failed = true
    phase = "password"
  }

  Process {
    id: switchLayout
  }

  Process {
    id: pointerOn
    command: ["hyprctl", "eval", "hl.config({ cursor = { invisible = false } })"]
  }

  Connections {
    target: Greetd

    function onAuthMessage(message, error, responseRequired, echoResponse) {
      if (!responseRequired) return
      if (root.pending === "") {
        Greetd.cancelSession()
        root.refuse()
        return
      }
      Greetd.respond(root.pending)
      root.pending = ""
    }

    function onReadyToLaunch() {
      Greetd.launch(root.sessionCommand, root.sessionEnvironment, true)
    }

    function onAuthFailure(message) {
      root.refuse()
    }

    function onError(error) {
      console.warn("greetd:", error)
      root.refuse()
    }
  }
}

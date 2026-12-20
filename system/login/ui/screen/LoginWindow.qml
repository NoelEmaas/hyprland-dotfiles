import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
  id: window

  required property var login

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
  WlrLayershell.namespace: "greeter"
  color: Theme.veil

  LoginScreen {
    anchors.fill: parent
    login: window.login
  }
}

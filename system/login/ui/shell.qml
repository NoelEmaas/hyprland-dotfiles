import QtQuick
import Quickshell
import qs.session
import qs.screen

ShellRoot {
  Login {
    id: greeter
  }

  Variants {
    model: Quickshell.screens

    LoginWindow {
      required property var modelData
      screen: modelData
      login: greeter
    }
  }
}

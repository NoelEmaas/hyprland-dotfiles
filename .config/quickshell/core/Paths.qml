pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property string home: Quickshell.env("HOME")
  readonly property string config: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
  readonly property string state: Quickshell.env("XDG_STATE_HOME") || home + "/.local/state"
  readonly property string scripts: home + "/scripts"

  function script(name) {
    return scripts + "/" + name
  }

  function stateOf(app) {
    return state + "/" + app
  }
}

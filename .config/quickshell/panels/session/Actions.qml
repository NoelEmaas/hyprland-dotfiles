import QtQuick
import qs.core

QtObject {
  readonly property var hiddenIds: (Settings.values.session && Settings.values.session.hidden) || []
  readonly property var all: [
    { id: "lock", label: "Lock", hue: Theme.accent, path: "M7.5 11 L16.5 11 A2.5 2.5 0 0 1 19 13.5 L19 18.5 A2.5 2.5 0 0 1 16.5 21 L7.5 21 A2.5 2.5 0 0 1 5 18.5 L5 13.5 A2.5 2.5 0 0 1 7.5 11 Z M8 11 L8 8 A4 4 0 0 1 16 8 L16 11", command: ["qs", "ipc", "call", "lock", "lock"] },
    { id: "suspend", label: "Sleep", hue: Theme.magenta, path: "M20 14.5 A8 8 0 1 1 9.5 4 A6.5 6.5 0 0 0 20 14.5 Z", command: ["systemctl", "suspend"] },
    { id: "logout", label: "Log out", hue: Theme.cyan, path: "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9", command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
    { id: "reboot", label: "Restart", hue: Theme.yellow, path: "M20 12 A8 8 0 1 1 17.66 6.34 M20 4 L20 9 L15 9", command: ["systemctl", "reboot"] },
    { id: "shutdown", label: "Shut down", hue: Theme.red, path: "M12 3 L12 11 M6.6 6.6 A8 8 0 1 0 17.4 6.6", command: ["systemctl", "poweroff"] }
  ]
  readonly property var actions: all.filter(action => !hiddenIds.includes(action.id))
}

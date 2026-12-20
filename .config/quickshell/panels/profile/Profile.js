.pragma library
.import "../../ui/Icons.js" as Icons

function upFor(seconds) {
  const minutes = Math.floor(seconds / 60)
  const hours = Math.floor(minutes / 60)
  const days = Math.floor(hours / 24)
  if (days > 0)
    return `up ${days} d ${hours % 24} h`
  if (hours > 0)
    return `up ${hours} h ${minutes % 60} m`
  return `up ${minutes} m`
}

function modeLabel(mode, themeName) {
  return mode === "light" ? "Light" : mode === "dark" ? "Dark" : themeName
}

function toggles() {
  return [
    { key: "silence", icon: Icons.bellOff },
    { key: "night", icon: Icons.moon },
    { key: "awake", icon: Icons.coffee }
  ]
}

function menuItems(lockScript, hiddenIds) {
  const session = [
    { kind: "act", id: "lock", icon: Icons.lock, label: "Lock screen", command: [lockScript] },
    { kind: "act", id: "suspend", icon: Icons.moon, label: "Sleep", command: ["systemctl", "suspend"] },
    { kind: "act", id: "logout", icon: Icons.logout, label: "Log out", command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
    { kind: "act", id: "reboot", icon: Icons.restart, label: "Restart", command: ["systemctl", "reboot"] },
    { kind: "shutdown", id: "shutdown", icon: Icons.power, label: "Shut down…", command: ["systemctl", "poweroff"] }
  ]
  return [
    { kind: "mode", icon: Icons.palette, label: "Appearance" },
    { kind: "opt", key: "dark", icon: Icons.moon, label: "Dark" },
    { kind: "opt", key: "light", icon: Icons.sun, label: "Light" },
    { kind: "nav", id: "keybindings", icon: Icons.keyboard, label: "Keyboard shortcuts" },
    { kind: "sep" },
    ...session.filter(item => !hiddenIds.includes(item.id))
  ]
}

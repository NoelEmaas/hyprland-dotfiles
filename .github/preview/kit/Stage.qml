pragma Singleton
import QtQuick
import Quickshell
import qs.core

Singleton {
  property Item overlay: null
  readonly property string wallpaper: ({ dark: "6-valley.jpg", light: "2-oaks.jpg" })[Theme.values.mode] || ""
  readonly property real pixelRatio: Quickshell.screens.length > 0 ? Quickshell.screens[0].devicePixelRatio : 1
}

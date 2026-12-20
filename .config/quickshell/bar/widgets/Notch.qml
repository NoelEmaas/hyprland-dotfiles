import QtQuick
import qs.core
import ".."

BarItem {
  readonly property real notchWidth: Number((Settings.values.notch || {}).width) || 0

  visible: notchWidth > 0
  implicitWidth: Math.max(0, Math.min(1000, notchWidth) + 4 - 16)
}

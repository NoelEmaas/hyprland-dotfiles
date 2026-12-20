pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property QtObject space: QtObject {
    readonly property int sm: 6
    readonly property int lg: 10
    readonly property int xl: 12
    readonly property int xxl: 14
  }

  readonly property QtObject font: QtObject {
    readonly property int body: 12
    readonly property int text: 13
    readonly property int title: 14
    readonly property int subheading: 15
  }

  readonly property QtObject weight: QtObject {
    readonly property int regular: Font.Normal
    readonly property int medium: Font.Medium
    readonly property int semibold: Font.DemiBold
    readonly property int extrabold: Font.ExtraBold
  }

  readonly property QtObject motion: QtObject {
    readonly property int quick: 140
  }
}

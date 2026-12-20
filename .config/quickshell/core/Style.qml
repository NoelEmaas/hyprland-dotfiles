pragma Singleton
import QtQuick
import Quickshell

Singleton {
  readonly property var easeOut: [0.23, 1.0, 0.32, 1.0, 1.0, 1.0]
  readonly property var easeExit: [0.25, 0.1, 0.25, 1.0, 1.0, 1.0]

  readonly property QtObject font: QtObject {
    readonly property int caption: 10
    readonly property int small: 11
    readonly property int body: 12
    readonly property int text: 13
    readonly property int title: 14
    readonly property int subheading: 15
    readonly property int heading: 16
    readonly property int display: 24
    readonly property int label: Theme.fontSize
  }

  readonly property QtObject weight: QtObject {
    readonly property int light: Font.Light
    readonly property int regular: Font.Normal
    readonly property int medium: Font.Medium
    readonly property int semibold: Font.DemiBold
    readonly property int bold: Font.Bold
    readonly property int extrabold: Font.ExtraBold
    readonly property int black: Font.Black
  }

  readonly property QtObject space: QtObject {
    readonly property int xxs: 2
    readonly property int xs: 4
    readonly property int sm: 6
    readonly property int md: 8
    readonly property int lg: 10
    readonly property int xl: 12
    readonly property int xxl: 14
    readonly property int section: 16
    readonly property int panel: 20
    readonly property int edge: 16
  }

  readonly property QtObject radius: QtObject {
    readonly property int panel: 16
    readonly property int osd: 18
    readonly property int toast: 14
    readonly property int menu: 12
    readonly property int tooltip: 8
    readonly property int card: 12
    readonly property int group: 10
    readonly property int hero: 14
    readonly property int well: 14
    readonly property int cover: 12
    readonly property int window: 12
    readonly property int block: 8
    readonly property int input: 10
    readonly property int tab: 10
    readonly property int row: 11
    readonly property int menuRow: 9
    readonly property int control: 8
    readonly property int bar: 10
    readonly property int tileLarge: 11
    readonly property int tile: 8
    readonly property int tileSmall: 7
    readonly property int tileMini: 6
    readonly property int chip: 6
    readonly property int line: 3
  }

  readonly property QtObject size: QtObject {
    readonly property int bar: 48
    readonly property int row: 44
    readonly property int tileLarge: 36
    readonly property int tile: 32
    readonly property int tileSmall: 28
    readonly property int tileMini: 24
    readonly property int menuRow: 32
    readonly property int tab: 32
    readonly property int control: 28
    readonly property int badge: 24
  }

  readonly property QtObject motion: QtObject {
    readonly property int instant: 90
    readonly property int fast: 120
    readonly property int quick: 140
    readonly property int base: 160
    readonly property int medium: 180
    readonly property int slow: 200
    readonly property int slower: 240
    readonly property int slowest: 280
  }

  function duration(ms) {
    return Settings.animations ? ms : 0
  }
}

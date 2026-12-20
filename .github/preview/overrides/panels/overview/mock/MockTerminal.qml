import QtQuick
import qs.core

Rectangle {
  id: root

  readonly property var colors: Theme.values.terminal || ({})
  readonly property var prompt: [["alex@nimbus", "green"], [" ~/code/fernleaf ", "blue"], ["(main)", "magenta"]]
  readonly property var lines: [
    [...prompt, [" $ git status --short", "foreground"]],
    [[" M ", "red"], ["docs/getting-started.md", "foreground"]],
    [[" M ", "red"], ["src/fernleaf/build.py", "foreground"]],
    [["?? ", "red"], ["docs/images/", "foreground"]],
    [...prompt, [" $ fernleaf serve docs", "foreground"]],
    [["  Built ", "foreground"], ["42 pages", "green"], [" in 0.31s", "foreground"]],
    [["  Serving on ", "foreground"], ["http://localhost:4000/", "cyan"]],
    [["  Watching docs/ for changes", "brightBlack"]],
    [["  14:05:58 ", "brightBlack"], ["rebuilt ", "foreground"], ["getting-started.md", "yellow"], [" in 18 ms", "brightBlack"]],
    [["  14:06:02 ", "brightBlack"], ["rebuilt ", "foreground"], ["getting-started.md", "yellow"], [" in 16 ms", "brightBlack"]],
    [["█", "cursor"]]
  ]

  function tone(name) {
    return colors[name] || Theme.text
  }

  color: colors.background || Theme.background

  Column {
    x: 28
    y: 24
    spacing: 8

    Repeater {
      model: root.lines

      Row {
        id: line

        required property var modelData

        height: 22

        Repeater {
          model: line.modelData

          Text {
            required property var modelData
            text: modelData[0]
            color: root.tone(modelData[1])
            font.family: Theme.mono
            font.pixelSize: 17
            font.preferShaping: false
          }
        }
      }
    }
  }
}

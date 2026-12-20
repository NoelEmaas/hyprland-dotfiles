import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property var colors: Theme.values.terminal || ({})
  readonly property var hues: ({ string: "green", comment: "brightBlack", keyword: "magenta", number: "cyan", type: "yellow", call: "blue" })
  readonly property int cursorLine: 13
  readonly property var files: [
    [0, "src/fernleaf", true],
    [1, "__init__.py", false],
    [1, "build.py", false],
    [1, "markdown.py", false],
    [1, "site.py", false],
    [0, "docs", true],
    [0, "tests", true],
    [0, "fernleaf.toml", false],
    [0, "README.md", false]
  ]
  readonly property var lines: [
    "from pathlib import Path",
    "",
    "from fernleaf import markdown",
    "from fernleaf.site import Site",
    "",
    "",
    "def build(root: Path, out: Path) -> int:",
    "    \"\"\"Render every page under content/ into out/.\"\"\"",
    "    site = Site.load(root / \"fernleaf.toml\")",
    "    pages = sorted((root / \"content\").rglob(\"*.md\"))",
    "    for page in pages:",
    "        html = markdown.render(page.read_text())",
    "        target = out / page.relative_to(root / \"content\")",
    "        target = target.with_suffix(\".html\")",
    "        target.parent.mkdir(parents=True, exist_ok=True)",
    "        target.write_text(site.wrap(html, title=page.stem))",
    "    return len(pages)",
    "",
    "",
    "def clean(out: Path) -> None:",
    "    # drop pages whose source was deleted",
    "    for stale in out.rglob(\"*.html\"):",
    "        stale.unlink()"
  ]

  function tokens(line) {
    const pattern = /("""[^"]*"""|"[^"]*")|(#.*)|\b(from|import|def|return|for|in|None|True)\b|\b(\d+)\b|\b(Path|int|Site)\b|\b(\w+)(?=\()/g
    const roles = ["string", "comment", "keyword", "number", "type", "call"]
    const parts = []
    let last = 0
    let match
    while ((match = pattern.exec(line)) !== null) {
      parts.push([line.slice(last, match.index), ""])
      parts.push([match[0], roles[match.slice(1).findIndex(Boolean)]])
      last = pattern.lastIndex
    }
    parts.push([line.slice(last), ""])
    return parts
  }

  function tone(role) {
    return colors[hues[role]] || Theme.text
  }

  color: Theme.light ? Theme.popup : Theme.background

  Rectangle {
    id: tree
    width: 250
    height: parent.height
    color: Theme.group

    Label {
      x: 22
      y: 20
      text: "FERNLEAF"
      color: Theme.faint
      font.pixelSize: 13
      font.weight: Font.DemiBold
    }

    Column {
      x: 10
      y: 56
      width: parent.width - 20
      spacing: 2

      Repeater {
        model: root.files

        Rectangle {
          required property var modelData
          readonly property bool open: modelData[1] === "build.py"
          width: parent.width
          height: 30
          radius: 7
          color: open ? Theme.selected : "transparent"

          Label {
            x: 12 + parent.modelData[0] * 20
            anchors.verticalCenter: parent.verticalCenter
            text: (parent.modelData[2] ? "›  " : "") + parent.modelData[1]
            color: parent.open ? Theme.text : Theme.muted
            font.pixelSize: 15
          }
        }
      }
    }
  }

  Rectangle {
    id: tabs
    x: tree.width
    width: parent.width - x
    height: 44
    color: Theme.group

    Row {
      height: parent.height

      Repeater {
        model: ["build.py", "site.py", "getting-started.md"]

        Rectangle {
          required property string modelData
          required property int index
          width: label.implicitWidth + 48
          height: parent.height
          color: index === 0 ? root.color : "transparent"

          Label {
            id: label
            anchors.centerIn: parent
            text: parent.modelData
            color: parent.index === 0 ? Theme.text : Theme.muted
            font.pixelSize: 14
          }
        }
      }
    }
  }

  Rectangle {
    x: tree.width
    y: tabs.height + 16 + root.cursorLine * 26
    width: parent.width - x
    height: 26
    color: Theme.tint(0.04)
  }

  Column {
    x: tree.width
    y: tabs.height + 16

    Repeater {
      model: root.lines

      Row {
        id: line

        required property string modelData
        required property int index

        height: 26

        Text {
          width: 64
          rightPadding: 22
          horizontalAlignment: Text.AlignRight
          text: line.index + 1
          color: line.index === root.cursorLine ? Theme.muted : Theme.faint
          font.family: Theme.mono
          font.pixelSize: 15
        }

        Repeater {
          model: root.tokens(line.modelData)

          Text {
            required property var modelData
            text: modelData[0]
            color: root.tone(modelData[1])
            font.family: Theme.mono
            font.pixelSize: 15
          }
        }
      }
    }
  }

  Rectangle {
    y: parent.height - height
    width: parent.width
    height: 30
    color: Theme.group

    Row {
      x: 18
      anchors.verticalCenter: parent.verticalCenter
      spacing: 22

      Repeater {
        model: ["main", "Python 3.12", "Ln 14, Col 9", "UTF-8"]

        Label {
          required property string modelData
          text: modelData
          color: Theme.muted
          font.pixelSize: 13
        }
      }
    }
  }
}

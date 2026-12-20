import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property color page: Theme.light ? Theme.popup : Theme.background
  readonly property var sections: [
    { title: "Start here", links: ["Introduction", "Installation", "Getting started", "Project layout"] },
    { title: "Guides", links: ["Pages and layouts", "Templates", "Images and assets", "Deploying"] },
    { title: "Reference", links: ["Configuration", "Command line", "Template filters"] }
  ]

  color: page

  Rectangle {
    id: toolbar
    width: parent.width
    height: 100
    color: Theme.group

    Row {
      x: 14
      y: 10
      spacing: 6

      Repeater {
        model: ["Getting started · Fernleaf", "Release notes · Fernleaf", "Week-night recipes"]

        Rectangle {
          required property string modelData
          required property int index
          width: 250
          height: 34
          radius: 9
          color: index === 0 ? Theme.raised : "transparent"

          Rectangle {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 4
            color: parent.index === 2 ? Theme.orange : Theme.green
          }

          Label {
            x: 36
            width: parent.width - 48
            anchors.verticalCenter: parent.verticalCenter
            text: parent.modelData
            color: parent.index === 0 ? Theme.text : Theme.muted
            font.pixelSize: 14
          }
        }
      }
    }

    Rectangle {
      x: 14
      y: 54
      width: parent.width - 28
      height: 36
      radius: 18
      color: Theme.light ? Theme.wallpaper : Theme.raised

      Label {
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        text: "fernleaf.dev/docs/getting-started"
        color: Theme.muted
        font.pixelSize: 14
      }
    }
  }

  Item {
    id: header
    y: toolbar.height
    width: parent.width
    height: 68

    Rectangle {
      x: 36
      anchors.verticalCenter: parent.verticalCenter
      width: 30
      height: 30
      radius: 9
      gradient: Gradient {
        GradientStop { position: 0; color: Theme.green }
        GradientStop { position: 1; color: Theme.cyan }
      }

      Rectangle {
        anchors.centerIn: parent
        width: 11
        height: 17
        radius: 6
        rotation: 35
        color: root.page
      }
    }

    Label {
      x: 78
      anchors.verticalCenter: parent.verticalCenter
      text: "Fernleaf"
      font.pixelSize: 21
      font.weight: Font.Bold
    }

    Row {
      x: 230
      anchors.verticalCenter: parent.verticalCenter
      spacing: 30

      Repeater {
        model: ["Docs", "Themes", "Plugins", "Blog"]

        Label {
          required property string modelData
          required property int index
          text: modelData
          color: index === 0 ? Theme.text : Theme.muted
          font.pixelSize: 16
          font.weight: index === 0 ? Font.DemiBold : Font.Normal
        }
      }
    }

    Rectangle {
      x: parent.width - width - 36
      anchors.verticalCenter: parent.verticalCenter
      width: 250
      height: 38
      radius: 10
      color: "transparent"
      border.width: 1
      border.color: Theme.tint(0.12)

      Label {
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        text: "Search the docs"
        color: Theme.faint
        font.pixelSize: 15
      }

      Label {
        x: parent.width - width - 12
        anchors.verticalCenter: parent.verticalCenter
        text: "Ctrl K"
        color: Theme.faint
        font.pixelSize: 13
      }
    }

    Rectangle {
      y: parent.height - 1
      width: parent.width
      height: 1
      color: Theme.tint(0.08)
    }
  }

  Column {
    x: 36
    y: header.y + header.height + 34
    width: 210
    spacing: 30

    Repeater {
      model: root.sections

      Column {
        id: section

        required property var modelData

        spacing: 12

        Label {
          text: section.modelData.title
          color: Theme.faint
          font.pixelSize: 14
          font.weight: Font.DemiBold
        }

        Repeater {
          model: section.modelData.links

          Label {
            required property string modelData
            readonly property bool current: modelData === "Getting started"
            text: modelData
            color: current ? Theme.green : Theme.muted
            font.pixelSize: 16
            font.weight: current ? Font.DemiBold : Font.Normal
          }
        }
      }
    }
  }

  Column {
    id: article
    x: 290
    y: header.y + header.height + 30
    width: parent.width - x - 250
    spacing: 18

    Label {
      text: "Docs  /  Start here"
      color: Theme.faint
      font.pixelSize: 14
    }

    Label {
      text: "Getting started"
      font.pixelSize: 42
      font.weight: Font.Bold
    }

    MockProse {
      text: "Fernleaf turns a folder of Markdown files into a fast, static website. This guide takes you from an empty folder to a published site in about ten minutes."
      color: Theme.secondary
      font.pixelSize: 19
    }

    Label {
      topPadding: 10
      text: "Install"
      font.pixelSize: 27
      font.weight: Font.Bold
    }

    MockProse {
      text: "Fernleaf needs Python 3.11 or newer. Install it with pipx so the command works in every project:"
    }

    MockSnippet {
      lines: ["$ pipx install fernleaf", "$ fernleaf --version", "fernleaf 2.4.1"]
    }

    Label {
      topPadding: 10
      text: "Create a site"
      font.pixelSize: 27
      font.weight: Font.Bold
    }

    MockProse {
      text: "Run fernleaf new with a folder name. It writes a config file, a content folder with a first page and a default theme you can change later."
    }

    MockSnippet {
      lines: ["$ fernleaf new my-site", "$ cd my-site && fernleaf serve"]
    }

    Rectangle {
      width: parent.width
      height: tip.implicitHeight + 32
      radius: 10
      color: Theme.alpha(Theme.green, 0.1)
      border.width: 1
      border.color: Theme.alpha(Theme.green, 0.3)

      MockProse {
        id: tip
        x: 18
        y: 16
        width: parent.width - 36
        text: "Tip: fernleaf serve rebuilds a page as soon as you save it, so keep the browser open next to your editor."
      }
    }

    Label {
      topPadding: 10
      text: "Write a page"
      font.pixelSize: 27
      font.weight: Font.Bold
    }

    MockProse {
      text: "Every file in content/ becomes a page. The first heading is the title, and the front matter at the top sets the layout, the date and the tags."
    }
  }

  Column {
    x: article.x + article.width + 40
    y: article.y + 4
    spacing: 12

    Label {
      text: "On this page"
      color: Theme.faint
      font.pixelSize: 14
      font.weight: Font.DemiBold
    }

    Repeater {
      model: ["Install", "Create a site", "Write a page", "Publish"]

      Label {
        required property string modelData
        required property int index
        text: modelData
        color: index === 0 ? Theme.text : Theme.muted
        font.pixelSize: 15
      }
    }
  }
}

import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  required property var modelData
  property Controller controller: null

  readonly property var components: ({
    row: rowBlock,
    tiles: tilesBlock,
    head: headBlock,
    top: topBlock,
    detail: detailBlock,
    ghost: ghostBlock,
    empty: emptyBlock
  })

  width: parent ? parent.width : 0
  height: modelData.type === "gap" ? modelData.size : loader.item ? loader.item.height : 0

  Loader {
    id: loader
    width: parent.width
    active: root.modelData.type !== "gap"
    sourceComponent: root.components[root.modelData.type] || null
  }

  Component {
    id: rowBlock

    ItemRow {
      controller: root.controller
      block: root.modelData
    }
  }

  Component {
    id: tilesBlock

    TileRow {
      controller: root.controller
      tiles: root.modelData.tiles
    }
  }

  Component {
    id: headBlock

    SectionHead {
      controller: root.controller
      title: root.modelData.title
      more: root.modelData.more
      act: root.modelData.act
    }
  }

  Component {
    id: topBlock

    TopResult {
      controller: root.controller
      block: root.modelData
    }
  }

  Component {
    id: detailBlock

    DetailHead {
      controller: root.controller
      head: root.modelData.head
      context: root.modelData.context
    }
  }

  Component {
    id: ghostBlock

    BlockGhost {
      kind: root.modelData.kind
      count: root.modelData.count
    }
  }

  Component {
    id: emptyBlock

    Item {
      height: 72

      Label {
        anchors.centerIn: parent
        text: root.modelData.text
        color: Theme.faint
      }
    }
  }
}

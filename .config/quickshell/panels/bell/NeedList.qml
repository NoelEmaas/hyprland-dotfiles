import QtQuick
import qs.core

Column {
  id: root

  property Controller controller: null

  visible: controller.needCards.length > 0
  spacing: Style.space.md

  SectionHead {
    width: parent.width
    title: "Needs you"
    count: root.controller.needCount
  }

  Repeater {
    model: root.controller.needCards

    NeedCard {
      required property var modelData

      width: root.width
      card: modelData
      nowTs: root.controller.nowTs
      onActivated: root.controller.activate(modelData.entry.key)
      onDismissed: root.controller.dismiss(modelData.keys)
    }
  }
}

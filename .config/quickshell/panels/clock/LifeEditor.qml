import QtQuick
import qs.core
import qs.ui

Card {
  id: root

  property Controller controller: null

  function begin() {
    born.text = root.controller.birthYear > 0 ? String(root.controller.birthYear) : ""
    expectancy.text = String(root.controller.lifeExpectancy)
    born.selectAndFocus()
  }

  function commit() {
    root.controller.commitLife(born.text, expectancy.text)
  }

  visible: root.controller.editingLife
  height: visible ? 48 : 0
  radius: Style.radius.group
  border.width: 0

  onVisibleChanged: if (visible) Qt.callLater(begin)

  Row {
    anchors.left: parent.left
    anchors.leftMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.lg

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: "Born"
      color: Theme.muted
      font.pixelSize: Style.font.body
    }

    NumberField {
      id: born
      anchors.verticalCenter: parent.verticalCenter
      width: 70
      placeholder: "Year"
      onSubmitted: root.commit()
      onCancelled: root.controller.stopEditingLife()
      onTabbed: expectancy.selectAndFocus()
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      leftPadding: Style.space.sm
      text: "Live to"
      color: Theme.muted
      font.pixelSize: Style.font.body
    }

    NumberField {
      id: expectancy
      anchors.verticalCenter: parent.verticalCenter
      width: 60
      maximumLength: 3
      placeholder: "90"
      onSubmitted: root.commit()
      onCancelled: root.controller.stopEditingLife()
      onTabbed: born.selectAndFocus()
    }
  }
}

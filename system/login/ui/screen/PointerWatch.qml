import QtQuick

MouseArea {
  id: area

  property point last: Qt.point(NaN, NaN)
  property bool moved: false

  signal firstMove()

  acceptedButtons: Qt.NoButton
  hoverEnabled: true
  cursorShape: moved ? Qt.ArrowCursor : Qt.BlankCursor

  onPositionChanged: mouse => {
    if (!isNaN(last.x) && (mouse.x !== last.x || mouse.y !== last.y)) moved = true
    last = Qt.point(mouse.x, mouse.y)
  }
  onMovedChanged: if (moved) firstMove()
}

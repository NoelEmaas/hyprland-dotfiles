import QtQuick

QtObject {
  id: root

  property var stops: []
  property string at: ""
  property int column: 0
  property bool shown: false
  property int lastIndex: 0

  readonly property int index: stops.findIndex(stop => stop.id === at)
  readonly property var current: index >= 0 ? stops[index] : null

  function on(id, wantedColumn) {
    return shown && at === id && column === (wantedColumn || 0)
  }

  function place(id, wantedColumn) {
    at = id
    column = wantedColumn || 0
    lastIndex = Math.max(0, index)
  }

  function point(id, wantedColumn) {
    shown = true
    place(id, wantedColumn)
  }

  function move(delta) {
    if (stops.length === 0)
      return
    if (!shown) {
      shown = true
      if (delta > 0 && current)
        return
    }
    const from = index >= 0 ? index : Math.min(lastIndex, stops.length - 1)
    place(stops[Math.max(0, Math.min(stops.length - 1, from + delta))].id, 0)
  }

  function moveColumn(delta) {
    if (!shown) {
      shown = true
      return
    }
    if (current)
      column = Math.max(0, Math.min(current.columns - 1, column + delta))
  }

  function settle() {
    if (current) {
      lastIndex = index
      column = Math.min(column, current.columns - 1)
    } else if (stops.length > 0) {
      at = stops[Math.min(lastIndex, stops.length - 1)].id
      column = 0
    }
  }

  onStopsChanged: settle()
}

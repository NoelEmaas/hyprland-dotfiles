import QtQuick

QtObject {
  property string layout
  property string variant
  property int index: 0

  readonly property var names: (layout || "us").split(",")
  readonly property var labels: {
    const variants = variant.split(",")
    return names.map((name, position) => {
      const shared = names.some((other, otherPosition) => otherPosition !== position && other === name)
      return (shared && variants[position] ? `${name} ${variants[position]}` : name).toUpperCase()
    })
  }
  readonly property int count: names.length
  readonly property string label: labels[index] ?? ""

  function next() {
    index = (index + 1) % count
  }
}

import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Io
import qs.core
import "Icons.js" as Icons

Item {
  id: root

  property string appId: ""
  property string name: ""
  property string iconName: ""
  property real size: 18
  property color color: Theme.text

  readonly property var candidates: [iconName, appId, appId.toLowerCase()].filter((candidate, index, list) => candidate !== "" && list.indexOf(candidate) === index)
  readonly property string themed: candidates.map(candidate => Quickshell.iconPath(candidate, true)).find(Boolean) || ""
  property int attempt: 0
  property string found: ""
  property int revision: 0
  readonly property string probing: attempt < candidates.length ? `${Paths.state}/theme/icons/${candidates[attempt]}.svg` : ""
  readonly property bool pastel: probing !== "" && found === probing
  readonly property bool searching: probing !== "" && !pastel
  readonly property int pixels: Math.ceil(size * Screen.devicePixelRatio)

  function skip() {
    found = ""
    attempt++
  }

  onCandidatesChanged: attempt = 0

  implicitWidth: size
  implicitHeight: size

  Connections {
    target: Theme

    function onValuesChanged() {
      root.revision++
    }
  }

  FileView {
    path: root.probing
    printErrors: false
    onLoaded: root.found = path
    onLoadFailed: Qt.callLater(() => root.skip())
  }

  Image {
    id: image
    anchors.fill: parent
    visible: status === Image.Ready
    source: root.pastel ? `file://${root.found}?v=${root.revision}` : root.searching ? "" : root.themed
    sourceSize: Qt.size(root.pixels, root.pixels)
    smooth: true
    onStatusChanged: if (status === Image.Error && root.pastel) Qt.callLater(() => root.skip())
  }

  Icon {
    anchors.centerIn: parent
    visible: !image.visible && !root.searching
    path: Icons.forApp(`${root.appId} ${root.name}`)
    color: root.color
    size: Math.round(root.size * 0.9)
    strokeWidth: 1.9
  }
}

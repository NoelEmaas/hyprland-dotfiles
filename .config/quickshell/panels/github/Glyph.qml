import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Github.js" as Github

Item {
  id: root

  property string kind: "pass"
  property real size: 14

  readonly property bool strong: kind === "pass" || kind === "fail"
  readonly property string iconPath: ({ pass: Icons.check, fail: Icons.x, queued: "" })[kind] ?? Icons.skip

  width: size
  height: size

  Spin {
    anchors.fill: parent
    visible: root.kind === "run"
    size: root.size
  }

  Icon {
    anchors.fill: parent
    visible: root.kind !== "run"
    size: root.size
    strokeWidth: root.strong ? 2.6 : 2.2
    color: Theme[Github.stateTone(root.kind)]
    path: root.iconPath
    body: root.kind === "queued" ? `<circle cx="12" cy="12" r="7.5" stroke-dasharray="3 3.3"/>` : ""
  }
}

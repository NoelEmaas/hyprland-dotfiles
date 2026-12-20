import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null
  property var pr: null
  property int index: 0
  property bool here: false

  readonly property bool browsing: controller.mode === "checks"

  function checkY(navIndex) {
    return checks.visible ? checks.rowY(navIndex) : -1
  }

  width: parent ? parent.width : 0

  Readiness {
    controller: root.controller
    pr: root.pr
    index: root.index
  }

  Divider {
    visible: root.browsing
  }

  StatusStrip {
    visible: root.browsing
    pr: root.pr
  }

  Divider {
    visible: checks.visible
  }

  CheckList {
    id: checks
    visible: root.browsing && rows.length > 0
    controller: root.controller
    pr: root.pr
    pullIndex: root.index
    here: root.here
  }

  Loader {
    width: parent.width
    active: root.here && root.controller.mode === "merge"
    visible: active

    sourceComponent: MergeForm {
      controller: root.controller
      pr: root.pr
    }
  }

  Loader {
    width: parent.width
    active: root.here && root.controller.mode === "close"
    visible: active

    sourceComponent: CloseForm {
      controller: root.controller
      pr: root.pr
    }
  }
}

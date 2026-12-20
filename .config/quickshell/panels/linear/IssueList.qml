import QtQuick
import qs.core
import qs.ui

Flickable {
  id: root

  property Controller controller: null
  property real maxHeight: 0

  readonly property var store: controller.store
  readonly property bool onInbox: controller.tab === "inbox"
  readonly property bool waitingForIssues: !onInbox && store.issues.length === 0 && store.loading
  readonly property bool waitingForInbox: onInbox && !store.inboxSeen && store.inbox.length === 0
  readonly property bool empty: !store.loading && controller.nav.length === 0 && !controller.searching && !waitingForInbox

  function itemFor(index) {
    for (let g = 0; g < groups.count; g++) {
      const group = groups.itemAt(g)
      const item = group ? group.itemFor(index) : null
      if (item)
        return item
    }
    if (onInbox)
      return notes.itemAt(index)
    if (controller.current && controller.current.everywhere)
      return everywhere
    return null
  }

  function reveal() {
    const item = itemFor(controller.sel)
    if (!item)
      return
    const position = item.mapToItem(content, 0, 0)
    const top = position.y - (item.headRoom || 0)
    const bottom = position.y + Math.min(item.height, height - 20)
    if (top < contentY)
      contentY = Math.max(0, top)
    else if (bottom > contentY + height)
      contentY = Math.min(Math.max(0, contentHeight - height), bottom - height)
  }

  function scrollToTop() {
    contentY = 0
  }

  visible: store.hasKey !== false && !controller.reading
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? Math.min(content.height, maxHeight) : 0
  contentHeight: content.height
  clip: true
  interactive: contentHeight > height
  boundsBehavior: Flickable.StopAtBounds

  EdgeFade {
    view: root
  }

  EdgeFade {
    view: root
    atBottom: true
  }

  Column {
    id: content
    width: parent.width

    Runner {
      width: parent.width
      busy: root.store.loading && root.store.issues.length > 0
    }

    Box {
      visible: root.waitingForIssues
      height: visible ? issueGhosts.height : 0

      Column {
        id: issueGhosts
        width: parent.width

        Repeater {
          model: [0.55, 0.4, 0.62, 0.34, 0.48]

          IssueGhost {
            required property var modelData
            titleWidth: modelData
          }
        }
      }
    }

    Box {
      visible: root.empty
      height: visible ? 64 : 0

      Label {
        anchors.centerIn: parent
        width: Math.min(implicitWidth, parent.width - 40)
        color: root.store.error ? Theme.red : Theme.faint
        text: root.store.error && root.store.issues.length === 0 ? root.store.error
          : root.onInbox ? "Nothing unread" : "No issues"
      }
    }

    Repeater {
      id: groups
      model: root.controller.groups

      IssueGroup {
        controller: root.controller
      }
    }

    Item {
      width: 1
      height: everywhere.visible ? 10 : 0
    }

    EverywhereRow {
      id: everywhere
      controller: root.controller
    }

    Box {
      visible: root.waitingForInbox
      height: visible ? noteGhosts.height : 0

      Column {
        id: noteGhosts
        width: parent.width

        Repeater {
          model: [0.62, 0.48, 0.56, 0.4]

          NoteGhost {
            required property var modelData
            lineWidth: modelData
          }
        }
      }
    }

    Box {
      visible: root.onInbox && root.store.inbox.length > 0
      height: visible ? noteColumn.implicitHeight : 0

      Column {
        id: noteColumn
        width: parent.width

        Repeater {
          id: notes
          model: root.onInbox ? root.store.inbox : []

          InboxRow {
            controller: root.controller
            count: root.store.inbox.length
          }
        }
      }
    }
  }
}

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
  id: root

  required property var store

  function onOff(value) {
    return ["true", "1", "on", "yes"].includes(String(value || "").toLowerCase())
  }

  function withDeck(call) {
    return store.deck ? call(store.deck) : "none"
  }

  IpcHandler {
    target: "notifications"

    function isDnd(): string {
      return root.store.doNotDisturb ? "on" : "off"
    }

    function toggleDnd(): string {
      root.store.toggleDoNotDisturb()
      return isDnd()
    }

    function setDnd(value: string): string {
      root.store.setDoNotDisturb(root.onOff(value))
      return isDnd()
    }

    function list(): string {
      return JSON.stringify(root.store.entries)
    }

    function count(): int {
      return root.store.count
    }

    function unread(): int {
      return root.store.unreadCount
    }

    function markRead(): void {
      root.store.markRead()
    }

    function dismiss(key: string): void {
      root.store.dismiss(key)
    }

    function clear(): void {
      root.store.clear("")
    }

    function onScreen(): int {
      return root.store.onScreen
    }

    function act(): string {
      return root.withDeck(deck => deck.actOnNewest() ? "ok" : "none")
    }

    function dismissOne(): string {
      return root.withDeck(deck => deck.dismissNewest(true) ? "ok" : "none")
    }

    function dismissAll(): string {
      return root.withDeck(deck => deck.clearAll("dismissed", true) > 0 ? "ok" : "none")
    }

    function dismissBySummary(summary: string): string {
      return root.withDeck(deck => deck.dismissBySummary(summary) ? "ok" : "none")
    }

    function invokeLast(): string {
      return root.withDeck(deck => deck.invokeNewest() ? "ok" : "none")
    }

    function invokeAction(index: int): string {
      return root.withDeck(deck => deck.runDeedOnNewest(index - 1) ? "ok" : "none")
    }

    function keyboard(): string {
      return root.withDeck(deck => deck.toggleKeyboard())
    }

    function showHistory(): string {
      return root.withDeck(deck => {
        deck.replay()
        return "ok"
      })
    }

    function expand(): string {
      return root.withDeck(deck => deck.toggleExpanded())
    }
  }
}

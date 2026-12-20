import Quickshell
import "bar"
import "services/wallpaper"
import "services/notifications"
import "services/lock"
import "services/osd"
import "services/media"
import "panels/launcher"
import "panels/clipboard"
import "panels/overview"
import "panels/switcher"
import "panels/session"
import "panels/linear"
import "panels/github"
import "panels/spotify"
import "panels/localsend"

ShellRoot {
  Wallpaper {}
  NotificationService {}
  LockService {}
  OsdWindow {}
  MediaService {}

  Variants {
    model: Quickshell.screens

    Bar {}
  }

  LauncherPanel {}
  ClipboardPanel {}
  OverviewPanel {}
  SwitcherPanel {}
  SessionPanel {}
  LinearPanel {}
  GithubPanel {}
  SpotifyPanel {}
  LocalSendPanel {}
}

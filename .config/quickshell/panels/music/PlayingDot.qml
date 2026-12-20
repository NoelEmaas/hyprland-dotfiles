import QtQuick
import qs.core

Rectangle {
  property bool playing: false

  width: 6
  height: 6
  radius: 3
  color: playing ? Theme.green : Theme.faint
}

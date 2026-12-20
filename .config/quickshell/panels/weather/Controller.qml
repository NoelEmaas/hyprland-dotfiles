import QtQuick
import qs.services.weather

QtObject {
  id: root

  signal closeRequested()

  function open() {
    WeatherSource.refreshIfOlder(10)
  }

  function close() {
  }
}

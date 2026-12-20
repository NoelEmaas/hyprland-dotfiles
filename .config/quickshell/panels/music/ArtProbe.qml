import QtQuick

Canvas {
  id: root

  property string source: ""
  property bool isIcon: false
  property string loaded: ""

  function check() {
    if (source === "") {
      isIcon = false
      return
    }
    if (!available)
      return
    if (isImageLoaded(source))
      requestPaint()
    else
      loadImage(source)
  }

  width: 16
  height: 16
  opacity: 0
  enabled: false
  renderTarget: Canvas.Image
  renderStrategy: Canvas.Immediate

  onSourceChanged: {
    isIcon = false
    if (loaded !== "" && available)
      unloadImage(loaded)
    loaded = source
    check()
  }
  onAvailableChanged: check()
  onImageLoaded: requestPaint()
  Component.onCompleted: check()

  onPaint: {
    if (source === "" || !isImageLoaded(source))
      return
    const context = getContext("2d")
    if (!context)
      return
    context.clearRect(0, 0, width, height)
    context.drawImage(source, 0, 0, width, height)
    const pixels = context.getImageData(0, 0, width, height).data
    const last = width - 1
    const alpha = (x, y) => pixels[(y * width + x) * 4 + 3]
    isIcon = [[0, 0], [last, 0], [0, last], [last, last]].some(([x, y]) => alpha(x, y) < 200)
  }
}

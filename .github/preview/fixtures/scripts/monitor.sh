#!/bin/bash
set -euo pipefail

state() {
  jq -cn '[
    { name: "DP-1", make: "Lumen", model: "Studio 27 4K", enabled: true, focused: false,
      width: 3840, height: 2160, physicalWidth: 600, physicalHeight: 340, refreshRate: 143.99,
      scale: 1.5, x: 0, y: 0, transform: 0, mirrorOf: "none",
      availableModes: ["3840x2160@143.99Hz", "3840x2160@120.00Hz", "3840x2160@60.00Hz",
        "2560x1440@143.99Hz", "2560x1440@60.00Hz", "1920x1080@143.99Hz", "1920x1080@60.00Hz"],
      brightness: 55 },
    { name: "eDP-1", make: "Apple", model: "Built-in Retina Display", enabled: true, focused: true,
      width: 2560, height: 1664, physicalWidth: 300, physicalHeight: 195, refreshRate: 60,
      scale: 1.28, x: 640, y: 1440, transform: 0, mirrorOf: "none",
      availableModes: ["2560x1664@60.00Hz", "2048x1332@60.00Hz", "1710x1112@60.00Hz"],
      brightness: 72 }
  ]'
}

case "${1:-}" in
  state) state ;;
  *) ;;
esac

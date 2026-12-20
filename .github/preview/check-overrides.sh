#!/bin/bash
# usage: check-overrides.sh  fails when a preview override shadows a shell file that is not one of the seams below
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
shell="$here/../../.config/quickshell"

seams=(
  panels/overview/WindowShot.qml
  services/system/AudioGraph.qml
  services/system/BluetoothLink.qml
  services/system/Compositor.qml
  services/system/NetworkLink.qml
  services/system/PowerSupply.qml
  services/system/SystemState.qml
  ui/OverlayWindow.qml
)

status=0
while IFS= read -r path; do
  [[ -e $shell/$path ]] || continue
  if [[ " ${seams[*]} " != *" $path "* ]]; then
    echo "overrides/$path shadows .config/quickshell/$path; fake its data behind a seam instead" >&2
    status=1
  fi
done < <(cd "$here/overrides" && find . -type f -printf '%P\n' | sort)

for path in "${seams[@]}"; do
  if [[ ! -e $shell/$path || ! -e $here/overrides/$path ]]; then
    echo "seam $path is listed but has no override or no shell original" >&2
    status=1
  fi
done

exit "$status"

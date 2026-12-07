#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${UZDOOM:-$(command -v uzdoom || echo "$root/run/engine")}
cd "$root/run"
files=(Totengraeber.pk3)
[[ -f "Totengraeber-data.pk3" ]] && files+=("Totengraeber-data.pk3")
for f in VSWAP.* GAMEMAPS.* MAPTEMP.* MAPHEAD.*; do
  [[ -f "$f" ]] && files+=("$f")
done
exec "$engine" -iwad Wolf3D-TC.ipk3 -file "${files[@]}" "$@"

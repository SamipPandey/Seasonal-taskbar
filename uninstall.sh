#!/usr/bin/env bash
set -euo pipefail
bar="$HOME/.config/quickshell/caelestia/modules/bar"
sed -i '/SeasonalEffect {/,/}/d' "$bar/BarWrapper.qml"
for f in "$(cd "$(dirname "$0")" && pwd)"/src/*; do rm -f "$bar/$(basename "$f")"; done
echo "🧹 Removed. Restart with: caelestia shell -k; caelestia shell -d"

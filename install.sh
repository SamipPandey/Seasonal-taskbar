#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
shell="$HOME/.config/quickshell/caelestia"

if [ ! -d "$shell" ]; then
    echo "Copying the system shell to $shell"
    mkdir -p "$(dirname "$shell")"
    cp -r /etc/xdg/quickshell/caelestia "$shell"
fi
bar="$shell/modules/bar"
wrapper="$bar/BarWrapper.qml"
[ -f "$wrapper" ] || { echo "BarWrapper.qml not found; your Caelestia version may differ."; exit 1; }

cp "$here"/src/* "$bar/"
if ! grep -q "SeasonalEffect {" "$wrapper"; then
    cp "$wrapper" "$wrapper.before-seasonal"
    last=$(grep -n '^}' "$wrapper" | tail -1 | cut -d: -f1)
    sed -i "$((last - 1))a\\
\\
    SeasonalEffect {\\
        anchors.fill: parent\\
        z: -1\\
    }" "$wrapper"
fi
echo "✅ Installed. Restart with: caelestia shell -k; caelestia shell -d"

#!/usr/bin/env bash
# Preview a scene:  ./scripts/season.sh christmas     Back to the calendar:  ./scripts/season.sh
sed -i "s/property string preview: \"[^\"]*\"/property string preview: \"${1:-}\"/" \
    "$HOME/.config/quickshell/caelestia/modules/bar/SeasonalEffect.qml"
caelestia shell -k
sleep 1
caelestia shell -d

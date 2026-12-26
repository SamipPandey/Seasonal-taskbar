#!/usr/bin/env bash
# Puts every image in screenshots/ into the README gallery
cd "$(dirname "$0")/.."
tmp=$(mktemp)
{
    sed -n '1,/<!-- gallery:start -->/p' README.md
    echo
    echo '<p align="center">'
    shopt -s nullglob nocaseglob
    for f in screenshots/*.{png,jpg,jpeg,gif,webp}; do
        n=$(basename "${f%.*}")
        echo "  <img src=\"${f// /%20}\" alt=\"$n\" title=\"$n\" height=\"600\">"
    done
    echo '</p>'
    echo
    sed -n '/<!-- gallery:end -->/,$p' README.md
} > "$tmp"
cat "$tmp" > README.md
rm "$tmp"
echo "🖼️  Gallery updated"

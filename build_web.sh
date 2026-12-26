#!/bin/sh
# Rebuilds the browser version into docs/ (the folder GitHub Pages serves).
set -e
mkdir -p build docs; touch docs/.gdignore docs/.nojekyll build/.gdignore
godot --headless --path . --export-release Web build/coldfront.html
rm -f docs/*.js docs/*.pck docs/*.wasm docs/index.html
cp build/coldfront.js build/coldfront.pck build/coldfront.audio*.js docs/
split -b 25000000 build/coldfront.wasm build/part_
mv build/part_aa docs/engine1.wasm; mv build/part_ab docs/engine2.wasm
S="{\"coldfront.pck\":$(stat -c%s build/coldfront.pck),\"coldfront.wasm\":$(stat -c%s build/coldfront.wasm)}"
sed "s/__SIZES__/$S/" web_page.html > docs/index.html

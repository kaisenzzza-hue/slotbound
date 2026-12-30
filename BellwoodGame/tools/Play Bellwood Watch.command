#!/bin/zsh
# Keep this launcher and the game pack together when moving the folder.
set -eu
cd -- "${0:A:h}"
for engine in "${GODOT_BIN:-}" "$HOME/Applications/Godot.app/Contents/MacOS/Godot" \
    /Applications/Godot.app/Contents/MacOS/Godot; do
    if [[ -f "$engine" && -x "$engine" ]]; then
        exec "$engine" --main-pack "$PWD/Bellwood Watch.pck" "$@"
    fi
done
print -u2 "Bellwood Watch requires the Godot 4.8 executable. Set GODOT_BIN to its path."
exit 1

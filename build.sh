#!/usr/bin/env bash
# Build data.iwd from src/ and optionally install into an IW4x game folder.
#
#   ./build.sh                      build to dist/arz_rereleased/
#   ./build.sh install [GAME_DIR]   build, then copy into GAME_DIR/mods/arz_rereleased/
#
# GAME_DIR defaults to $ARZ_GAME_DIR. The asset files (images.iwd, mod.ff) are not
# in this repo; install only replaces data.iwd and scripts/, leaving them untouched.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
out="$root/dist/arz_rereleased"

rm -rf "$out"
mkdir -p "$out"

python3 - "$root/src/data" "$out/data.iwd" <<'EOF'
import os, sys, zipfile
src, dst = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    for d, dirs, files in sorted(os.walk(src)):
        dirs.sort()
        for f in sorted(files):
            p = os.path.join(d, f)
            z.write(p, os.path.relpath(p, src))
print("built", dst)
EOF

cp -r "$root/src/scripts" "$out/"

if [[ "${1:-}" == "install" ]]; then
	game="${2:-${ARZ_GAME_DIR:-}}"
	[[ -n "$game" ]] || { echo "usage: $0 install GAME_DIR (or set ARZ_GAME_DIR)" >&2; exit 1; }
	mod="$game/mods/arz_rereleased"
	[[ -f "$mod/mod.ff" ]] || { echo "no ARZ install at $mod (mod.ff missing)" >&2; exit 1; }
	cp "$out/data.iwd" "$mod/data.iwd"
	rm -rf "$mod/scripts"
	cp -r "$out/scripts" "$mod/scripts"
	echo "installed to $mod"
fi

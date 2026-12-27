#!/usr/bin/env bash
# Build the mod from src/ and the release assets.
#
#   ./build.sh                      build to dist/ARZ-Sniper-Warfare-Resurrected/
#   ./build.sh install GAME_DIR     build, then copy into GAME_DIR/mods/ARZ-Sniper-Warfare-Resurrected/
#   ./build.sh release ASSET_DIR    build, add images.iwd + mod.ff from ASSET_DIR, zip to dist/
#
# GAME_DIR defaults to $ARZ_GAME_DIR. images.iwd and mod.ff are too large for git; they
# ship in the release zip. install replaces data.iwd and scripts/
# and patches the installed mod.ff (tools/fix_modff.py).
set -euo pipefail

name="ARZ-Sniper-Warfare-Resurrected"
root="$(cd "$(dirname "$0")" && pwd)"
out="$root/dist/$name"

rm -rf "$root/dist"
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

case "${1:-}" in
install)
	game="${2:-${ARZ_GAME_DIR:-}}"
	[[ -n "$game" ]] || { echo "usage: $0 install GAME_DIR (or set ARZ_GAME_DIR)" >&2; exit 1; }
	mod="$game/mods/$name"
	[[ -f "$mod/mod.ff" ]] || { echo "no install at $mod (mod.ff missing); extract the release zip first" >&2; exit 1; }
	cp "$out/data.iwd" "$mod/data.iwd"
	rm -rf "$mod/scripts"
	cp -r "$out/scripts" "$mod/scripts"
	python3 "$root/tools/fix_modff.py" "$mod/mod.ff"
	echo "installed to $mod"
	;;
release)
	assets="${2:?usage: $0 release ASSET_DIR (folder with images.iwd and mod.ff)}"
	cp "$assets/images.iwd" "$assets/mod.ff" "$out/"
	python3 "$root/tools/fix_modff.py" "$out/mod.ff"
	(cd "$root/dist" && python3 -m zipfile -c "$name.zip" "$name")
	echo "release: $root/dist/$name.zip"
	;;
esac

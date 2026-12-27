#!/usr/bin/env python3
"""Fix materials in ARZ's mod.ff that crash the IW4x x64 client.

usage: tools/fix_modff.py MOD_FF        (edits the file in place; safe to run again)

Four gun materials use a shader that samples a specular map but have no specular map in
their texture table. The renderer searches that table without a bounds check, so it reads
past the end, binds garbage and crashes in d3d9 SetTexture as soon as the material is lit.
The Locus decals are the one seen in crash dumps.

Pointers in a fastfile are offsets, so nothing may move: every fix keeps the size.
"""
import os
import struct
import sys
import zlib

HEADER = 21  # "IWffu100", version, flags, file time
SPECULAR = struct.pack("<I", 0x34ECCCB3) + b"sp\x14\x08"
NORMAL = struct.pack("<I", 0x59D30D0F) + b"np\x14\x05"

# techniqueSet references used elsewhere in the same file, all loaded before these materials
B0C0S0, B0C0N0S0P0, R0C0N0S0P0, R0C0N0S0 = 0x300BB55D, 0x300BB41D, 0x300BBE75, 0x300BB0A5
B0C0N0, R0C0 = 0x300BBD35, 0x300BB725

# name, current technique set, replacement
TECHSETS = [
    ("mc/mtl_bo_gredfield_scope_interior_lens", B0C0N0S0P0, B0C0N0),
    ("mc/mtl_wpn_t7_sniper_locus_mag_alpha", R0C0N0S0P0, R0C0),
    ("mc/lambert1_wz", R0C0N0S0, R0C0),
]

# The decals' shader (blend, colour + specular) never uses the normal map, and no blended
# set without specular is loaded early enough. So its normal map entry becomes the specular
# map that the Locus' handguard uses.
DECALS = "mc/mtl_wpn_t7_sniper_locus_decals"
DECALS_OLD = NORMAL + struct.pack("<I", 0x300BBBDD)
DECALS_NEW = SPECULAR + struct.pack("<I", 0x300BBB5D)


def locate(data, name):
    """Offset of the material's inline name; the 0x60 byte header is right before it."""
    key = name.encode() + b"\0"
    hits, p = [], data.find(key)
    while p >= 0:
        if data[p - 0x60:p - 0x5C] == b"\xff" * 4 and data[p - 12:p - 8] == b"\xff" * 4:
            hits.append(p)
        p = data.find(key, p + 1)
    if len(hits) != 1:
        sys.exit("error: expected one material %s, found %d" % (name, len(hits)))
    return hits[0]


def replace(data, at, old, new, what):
    cur = bytes(data[at:at + len(old)])
    if cur == new:
        return 0
    if cur != old:
        sys.exit("error: %s is not what this tool expects; file left alone" % what)
    data[at:at + len(new)] = new
    print("fixed", what)
    return 1


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    path = sys.argv[1]
    raw = open(path, "rb").read()
    if raw[:8] != b"IWffu100":
        sys.exit("error: %s is not an unsigned fastfile" % path)
    data = bytearray(zlib.decompress(raw[HEADER:]))
    size = len(data)

    n = 0
    for name, old, new in TECHSETS:
        n += replace(data, locate(data, name) - 0x10, struct.pack("<I", old), struct.pack("<I", new), name)
    at = locate(data, DECALS) + len(DECALS) + 1
    n += replace(data, at, DECALS_OLD, DECALS_NEW, DECALS)

    if not n:
        print("mod.ff already fixed")
        return
    assert len(data) == size
    out = raw[:HEADER] + zlib.compress(bytes(data), 9)
    if zlib.decompress(out[HEADER:]) != data:
        sys.exit("error: recompression check failed")
    tmp = path + ".tmp"
    with open(tmp, "wb") as f:
        f.write(out)
    os.replace(tmp, path)


main()

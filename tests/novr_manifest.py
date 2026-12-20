"""Check the packed NoVR manifest without launching Alyx."""
import hashlib
from pathlib import Path
import re
import struct
import zlib

pack = (Path(__file__).resolve().parents[1] / "game/novr/pak01_dir.vpk").read_bytes()
magic, version, tree_size = struct.unpack_from("<III", pack)
assert magic == 0x55AA1234 and version == 2
assert hashlib.md5(memoryview(pack)[:-16]).digest() == pack[-16:]
start = 28 + tree_size
name = b"weapon_manifest\0"
tree = pack[28:start]
assert tree.count(name) == 1
crc, preload, archive, offset, length, end = struct.unpack_from(
    "<IHHIIH", tree, tree.index(name) + len(name)
)
assert (preload, archive, end) == (0, 0x7FFF, 0xFFFF)
manifest = pack[start + offset:start + offset + length]
assert zlib.crc32(manifest) == crc
paths = re.findall(rb'"file"\s+"scripts/weapon_([^"]+)\.txt"', manifest)
for key in b"alyxgun ar2 frag shotgun smg1 pistol bugbait crowbar physcannon heavymg".split():
    assert paths.count(key) == 1, key
print("NoVR manifest and checksums passed")

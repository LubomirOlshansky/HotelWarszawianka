#!/usr/bin/env python3
"""Leave only the skeleton in the 3D padel's four athlete models.

Usage: python3 -I tools/slim_padel3d_rigs.py game/art/padel3d/athletes/*.glb

The players and their rackets are made of blocks in code (game/scripts/padel3d/cube_cast.gd) since
2026-12-25, so the old bodies, their UVs and their cloth pictures are only memory. One triangle stays: the
importer makes a skinned mesh of it, whose skin the blocks take over. The joints stay where they are, so the recorded
moves (game/data/padel3d_motion.json) still fit. A slim model is left alone. The full models are in git
before that date.
"""

import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from split_padel3d_athletes import Subset, read_glb, write_glb


def slim(path: Path) -> tuple[int, int] | None:
    doc, blob = read_glb(path)
    if "images" not in doc:
        return None
    was = path.stat().st_size
    old = Subset(doc, blob)
    part = doc["meshes"][0]["primitives"][0]
    index = [i for (i,) in old.rows(part["indices"])[0]]
    rows = {key: old.rows(part["attributes"][key]) for key in ("POSITION", "NORMAL", "COLOR_0", "JOINTS_0", "WEIGHTS_0")}
    kept = index[:3]
    order = {i: n for n, i in enumerate(dict.fromkeys(kept))}
    skin = doc["skins"][0]
    binds = old.rows(skin["inverseBindMatrices"])[0]
    out = Subset(doc, blob)
    attributes = {}
    for key, (values, component, letter) in rows.items():
        mine = [values[i] for i in order]
        more: dict = {"normalized": True} if key in ("COLOR_0", "WEIGHTS_0") and letter != "f" else {}
        if key == "POSITION":
            more = {"min": [min(r[k] for r in mine) for k in range(3)], "max": [max(r[k] for r in mine) for k in range(3)]}
        attributes[key] = out.add(mine, letter, component, "VEC3" if len(mine[0]) == 3 else "VEC4", 34962, **more)
    part["attributes"] = attributes
    part["indices"] = out.add([(order[i],) for i in kept], "H", 5123, "SCALAR", 34963)
    part["material"] = 0
    skin["inverseBindMatrices"] = out.add(binds, "f", 5126, "MAT4", None)
    doc["materials"] = [{"name": "Athlete"}]
    for gone in ("images", "textures", "samplers", "extensionsUsed", "extensionsRequired"):
        doc.pop(gone, None)
    doc["bufferViews"], doc["accessors"] = out.out["bufferViews"], out.out["accessors"]
    doc["buffers"] = [{"byteLength": len(out.bin) + -len(out.bin) % 4}]
    write_glb(path, doc, bytes(out.bin))
    return was, path.stat().st_size


def main() -> int:
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    for name in sys.argv[1:]:
        try:
            sizes = slim(Path(name))
        except (KeyError, struct.error) as fault:
            print(f"{name}: not an athlete model ({fault})")
            return 1
        print(f"{name}: " + ("already slim" if sizes is None else f"{sizes[0]:,} -> {sizes[1]:,} bytes"))
    return 0


if __name__ == "__main__":
    sys.exit(main())

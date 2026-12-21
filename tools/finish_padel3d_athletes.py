#!/usr/bin/env python3
"""Restore the material IDs and refine the paint on the four legacy RGB padel meshes.

Usage: python3 tools/finish_padel3d_athletes.py INPUT_DIR OUTPUT_DIR

The input is the original four single-surface GLBs from the legacy Blender
round trip. Their vertex runs follow material order, but their vertex paint
lost its alpha channel. Preserve the rig, index buffer, texture and positions.
"""

import sys
from pathlib import Path

from split_padel3d_athletes import Subset, read_glb, write_glb

# Start vertices for skin, hair, shoes, wristband and racket on the source
# meshes. The first gaze-weighted vertex separates the shoes and eyes.
PARTS = {
    "alex": (15538, 2894, 6023, 10482, 12721, 13098),
    "ines": (12535, 2091, 5105, 7697, 9858, 10182),
    "leo": (16103, 2559, 5471, 11522, 13691, 14026),
    "mia": (12097, 2436, 5647, 7393, 9615, 9951),
}


def finish(source: Path, output: Path) -> None:
    doc, blob = read_glb(source)
    model = Subset(doc, blob)
    primitive = doc["meshes"][0]["primitives"][0]
    attr = primitive["attributes"]
    original_paint = doc["accessors"][attr["COLOR_0"]]
    count, skin, hair, shoe, band, racket = PARTS[source.stem]
    if original_paint["type"] != "VEC3" or original_paint["count"] != count:
        raise ValueError(f"{source.name} is not the original RGB mesh")
    paint = model.rows(attr["COLOR_0"])[0]
    points = model.rows(attr["POSITION"])[0]
    normals = model.rows(attr["NORMAL"])[0]
    joint_names = [doc["nodes"][j]["name"] for j in doc["skins"][0]["joints"]]
    joints = model.rows(attr["JOINTS_0"])[0]
    eye = next(i for i in range(shoe, band) if joint_names[joints[i][0]].startswith("gaze"))
    codes = [0] * skin + [1] * (hair - skin) + [2] * (shoe - hair) + [3] * (eye - shoe)
    codes += [4] * (band - eye) + [0] * (racket - band) + [5] * (count - racket)
    indices = [i for (i,) in model.rows(primitive["indices"])[0]]
    if any(len({codes[j] for j in indices[i:i + 3]}) != 1 for i in range(0, len(indices), 3)):
        raise ValueError(f"{source.name}: material boundary crossed a triangle")
    shirt_bottom = {"alex": 1.05, "ines": 0.95, "leo": 1.13, "mia": 0.9}[source.stem]
    rows = []
    for i, (rgb, point, norm, kind) in enumerate(zip(paint, points, normals, codes)):
        y = point[1]
        if i < skin and y > shirt_bottom - 0.07:
            # Keep the hem and waistband darker than the main shirt panels.
            factor = 0.86 + 0.14 * min(1.0, abs(y - shirt_bottom) / 0.058)
        elif shoe <= i < eye and y < 0.055:
            factor = 0.80 + 0.20 * min(1.0, y / 0.04)
        elif band <= i < racket:
            factor = 1.05
        elif i >= racket:
            # Dark carbon edge and lighter faces on the existing painted rim.
            factor = 0.72 + 0.35 * abs(norm[0])
        else:
            factor = 1.0
        rows.append(tuple(round(255 * max(0.0, min(1.0, c * factor))) for c in rgb) + (51 * kind,))
    view = doc["bufferViews"][original_paint["bufferView"]]
    offset = view.get("byteOffset", 0)
    # This export stores paint in its own buffer view. Reuse the space so the
    # GLB need not ship an obsolete second colour channel or duplicate texture.
    if offset % 4 or original_paint.get("byteOffset", 0) or "byteStride" in view:
        raise ValueError(f"{source.name} has an interleaved colour buffer")
    encoded = bytes(value for row in rows for value in row)
    original_length = view["byteLength"]
    saved = original_length - len(encoded)
    view["byteLength"] = len(encoded)
    for other in doc["bufferViews"]:
        if other.get("byteOffset", 0) > offset:
            other["byteOffset"] -= saved
    doc["buffers"][0]["byteLength"] -= saved
    original_paint.update(componentType=5121, normalized=True, type="VEC4")
    original_paint.pop("min", None)
    original_paint.pop("max", None)
    write_glb(output, doc, blob[:offset] + encoded + blob[offset + original_length:])


if __name__ == "__main__":
    source_dir, output_dir = map(Path, sys.argv[1:])
    for name in PARTS:
        filename = name + ".glb"
        finish(source_dir / filename, output_dir / filename)

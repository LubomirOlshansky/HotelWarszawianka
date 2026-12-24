#!/usr/bin/env python3
"""Split F's Costa Padel athletes into one small model per player for the 3D padel mode.

Usage: python3 -I tools/split_padel3d_athletes.py ATHLETES.glb OUT_DIR
       python3 -I tools/split_padel3d_athletes.py --tidy OUT_DIR   (only the last step, on split models)

The source file (F's own art, exported from Athletes.blend) holds four rigged players on a
backdrop. Each output keeps one player's rig, skin, mesh and texture, moved to the origin, so a
match loads only who plays in it. Morph targets (the sculpting source) are dropped.

The six materials of a player (knit, skin, hair, leather, eyes, racket) share one texture, so they
become one surface and one draw call: the vertex colour carries the paint as 8-bit sRGB, its alpha
the material's number times 51. shaders/padel3d_athlete.gdshader reads both.

Blender turns every bone along its length. The outputs get plain joints instead: in the rest pose each
joint's axes are the model's axes, so the motion code can work in body space without offsets.

The last step tidies the players in skirts: the thigh under the skirt is drawn in, so a wide stance does
not push it through the cloth, and the skirt gets a mark of its own (alpha SKIRT), so another person on
the same rig can wear it in another colour than the shirt (padel3d/cast.gd). A model is tidied once.
"""
import json
import struct
import sys
from pathlib import Path


MATERIALS = ["Mesh knit", "Skin", "Hair", "Leather", "Eyes", "Carbon"]


def srgb8(linear: float) -> int:
    value = 12.92 * linear if linear <= 0.0031308 else 1.055 * linear ** (1 / 2.4) - 0.055
    return round(255 * min(max(value, 0.0), 1.0))


def bound_at(m: tuple) -> tuple[float, float, float]:
    """Where a joint sits in the model: the origin of the inverse of its (rigid) bind matrix."""
    size = sum(v * v for v in m[0:3])
    return tuple(-sum(m[4 * k + i] * m[12 + i] for i in range(3)) / size for k in range(3))


def read_glb(path: Path) -> tuple[dict, bytes]:
    raw = path.read_bytes()
    size = struct.unpack("<I", raw[12:16])[0]
    start = 20 + size
    return json.loads(raw[20:start]), raw[start + 8:]


def write_glb(path: Path, doc: dict, blob: bytes) -> None:
    text = json.dumps(doc, separators=(",", ":"), ensure_ascii=False).encode()
    text += b" " * (-len(text) % 4)
    blob += b"\0" * (-len(blob) % 4)
    path.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(blob))
                     + struct.pack("<I4s", len(text), b"JSON") + text
                     + struct.pack("<I4s", len(blob), b"BIN\0") + blob)


class Subset:
    """Copies only what one root node needs, renumbering as it goes."""

    def __init__(self, doc: dict, blob: bytes) -> None:
        self.doc, self.blob, self.bin = doc, blob, bytearray()
        self.maps: dict[str, dict[int, int]] = {}
        self.out: dict = {"asset": doc["asset"], "extensionsUsed": ["EXT_texture_webp"],
                          "extensionsRequired": ["EXT_texture_webp"]}

    def take(self, kind: str, index: int, fix) -> int:
        seen = self.maps.setdefault(kind, {})
        if index not in seen:
            rows = self.out.setdefault(kind, [])
            seen[index] = len(rows)
            rows.append(None)
            item = json.loads(json.dumps(self.doc[kind][index]))
            fix(item)
            rows[seen[index]] = item
        return seen[index]

    def view(self, item: dict) -> None:
        start = item.get("byteOffset", 0)
        self.bin += b"\0" * (-len(self.bin) % 4)
        item["byteOffset"] = len(self.bin)
        item["buffer"] = 0
        self.bin += self.blob[start:start + item["byteLength"]]

    def accessor(self, index: int) -> int:
        def fix(item: dict) -> None:
            item["bufferView"] = self.take("bufferViews", item["bufferView"], self.view)
        return self.take("accessors", index, fix)

    def image(self, item: dict) -> None:
        item["bufferView"] = self.take("bufferViews", item["bufferView"], self.view)

    def texture(self, item: dict) -> None:
        if "sampler" in item:
            item["sampler"] = self.take("samplers", item["sampler"], lambda _s: None)
        web = item["extensions"]["EXT_texture_webp"]
        web["source"] = self.take("images", web["source"], self.image)

    def material(self, item: dict) -> None:
        item.pop("extensions", None)
        item["name"] = "Athlete"
        base = item["pbrMetallicRoughness"].get("baseColorTexture")
        if base:
            base["index"] = self.take("textures", base["index"], self.texture)

    def rows(self, index: int) -> tuple[list, int, str]:
        """All values of an accessor, its glTF component type and its struct letter."""
        acc = self.doc["accessors"][index]
        view = self.doc["bufferViews"][acc["bufferView"]]
        width = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4,
                 "MAT4": 16}[acc["type"]]
        letter = {5126: "f", 5125: "I", 5123: "H", 5121: "B"}[acc["componentType"]]
        fmt = f"<{width}{letter}"
        step = view.get("byteStride", struct.calcsize(fmt))
        start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
        return ([struct.unpack_from(fmt, self.blob, start + k * step) for k in range(acc["count"])],
                acc["componentType"], letter)

    def add(self, rows: list, letter: str, component: int, shape: str, target: int | None,
            **more) -> int:
        self.bin += b"\0" * (-len(self.bin) % 4)
        start = len(self.bin)
        for row in rows:
            self.bin += struct.pack(f"<{len(row)}{letter}", *row)
        views = self.out.setdefault("bufferViews", [])
        views.append({"buffer": 0, "byteOffset": start, "byteLength": len(self.bin) - start})
        if target:
            views[-1]["target"] = target
        accessors = self.out.setdefault("accessors", [])
        accessors.append({"bufferView": len(views) - 1, "componentType": component,
                          "count": len(rows), "type": shape, **more})
        return len(accessors) - 1

    def mesh(self, item: dict) -> None:
        item.pop("weights", None)
        item.pop("extras", None)
        parts = item["primitives"]
        keep = {"POSITION": "VEC3", "NORMAL": "VEC3", "TEXCOORD_0": "VEC2", "JOINTS_0": "VEC4",
                "WEIGHTS_0": "VEC4"}
        joined: dict[str, list] = {name: [] for name in keep}
        kinds: dict[str, tuple[int, str]] = {}
        paint: list = []
        faces: list = []
        for part in parts:
            base = len(paint)
            name = self.doc["materials"][part["material"]]["name"].split(" / ")[-1]
            for key in keep:
                rows, component, letter = self.rows(part["attributes"][key])
                assert kinds.setdefault(key, (component, letter)) == (component, letter), key
                joined[key] += rows
            colours, _component, _letter = self.rows(part["attributes"]["COLOR_1"])
            paint += [tuple(srgb8(c / 65535) for c in row[:3]) + (MATERIALS.index(name) * 51,)
                      for row in colours]
            faces += [(base + row[0],) for row in self.rows(part["indices"])[0]]
        attributes = {}
        for key, shape in keep.items():
            component, letter = kinds[key]
            more: dict = {"normalized": True} if key == "WEIGHTS_0" and letter != "f" else {}
            if key == "POSITION":
                more = {"min": [min(r[k] for r in joined[key]) for k in range(3)],
                        "max": [max(r[k] for r in joined[key]) for k in range(3)]}
            attributes[key] = self.add(joined[key], letter, component, shape, 34962, **more)
        attributes["COLOR_0"] = self.add(paint, "B", 5121, "VEC4", 34962, normalized=True)
        item["primitives"] = [{"attributes": attributes,
                               "indices": self.add(faces, "I", 5125, "SCALAR", 34963),
                               "material": self.take("materials", parts[0]["material"], self.material)}]

    def skin(self, item: dict) -> None:
        places = [bound_at(row) for row in self.rows(item["inverseBindMatrices"])[0]]
        rows = [(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, -x, -y, -z, 1) for x, y, z in places]
        self.bin += b"\0" * (-len(self.bin) % 4)
        item["inverseBindMatrices"] = self.add(rows, "f", 5126, "MAT4", None)
        old = item["joints"]
        item["joints"] = [self.node(j) for j in old]
        place = dict(zip(old, places))
        for joint in old:
            node = self.out["nodes"][self.node(joint)]
            for key in ("rotation", "scale", "matrix"):
                node.pop(key, None)
            above = next((place[j] for j in old if joint in self.doc["nodes"][j].get("children", [])),
                         (0.0, 0.0, 0.0))
            node["translation"] = [a - b for a, b in zip(place[joint], above)]
        if "skeleton" in item:
            item["skeleton"] = self.node(item["skeleton"])

    def node(self, index: int) -> int:
        def fix(item: dict) -> None:
            if "children" in item:
                item["children"] = [self.node(c) for c in item["children"]]
            if "mesh" in item:
                item["mesh"] = self.take("meshes", item["mesh"], self.mesh)
            if "skin" in item:
                item["skin"] = self.take("skins", item["skin"], self.skin)
        return self.take("nodes", index, fix)


SKIRT = 20  # still "knit" to the shader (under half of 51), and told apart from a shirt's 0
DRAWN_IN = 0.55


def tidy(path: Path) -> bool:
    doc, blob = read_glb(path)
    names = [doc["nodes"][j].get("name", "") for j in doc["skins"][0]["joints"]]
    if "tidied" in doc["asset"].get("extras", {}):
        return False
    data = bytearray(blob)
    part = doc["meshes"][0]["primitives"][0]["attributes"]
    look = Subset(doc, blob)
    rows = {key: look.rows(part[key])[0] for key in ("POSITION", "COLOR_0", "JOINTS_0", "WEIGHTS_0")}
    start = {key: doc["bufferViews"][doc["accessors"][part[key]]["bufferView"]].get("byteOffset", 0) for key in rows}
    joint = [bound_at(row) for row in look.rows(doc["skins"][0]["inverseBindMatrices"])[0]]
    main_bone = [names[j[max(range(4), key=w.__getitem__)]] for j, w in zip(rows["JOINTS_0"], rows["WEIGHTS_0"])]
    knit = [c[3] < 25 for c in rows["COLOR_0"]]
    if "cloth1" not in main_bone:
        return False  # shorts: they are the thigh itself
    hem = min(p[1] for p, b, k in zip(rows["POSITION"], main_bone, knit) if k and b.startswith("cloth"))
    waist = min(p[1] for p, b, k in zip(rows["POSITION"], main_bone, knit) if k and b == "jersey")
    # The skirt's coloured hem keeps the trim's own hue; only cloth in the shirt's hue needs the mark.
    for i, (p, bone) in enumerate(zip(rows["POSITION"], main_bone)):
        if knit[i] and p[1] < waist - 0.002 and (bone.startswith("cloth") or bone == "pelvis"):
            data[start["COLOR_0"] + 4 * i + 3] = SKIRT
        elif not knit[i] and bone in ("hip1", "hip-1") and p[1] > hem + 0.01:
            hip, knee = joint[names.index(bone)], joint[names.index(bone.replace("hip", "knee"))]
            along = min(max((hip[1] - p[1]) / (hip[1] - knee[1]), 0.0), 1.0)
            k = DRAWN_IN * min((p[1] - hem - 0.01) / 0.05, 1.0)
            x, z = (hip[a] + (knee[a] - hip[a]) * along for a in (0, 2))
            struct.pack_into("<3f", data, start["POSITION"] + 12 * i, p[0] + (x - p[0]) * k, p[1], p[2] + (z - p[2]) * k)
    doc["asset"].setdefault("extras", {})["tidied"] = 1
    write_glb(path, doc, bytes(data[:doc["buffers"][0]["byteLength"]]))
    return True


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    if sys.argv[1] == "--tidy":
        for path in sorted(Path(sys.argv[2]).glob("*.glb")):
            print(f"{path.name}: {'tidied' if tidy(path) else 'nothing to do'}")
        return 0
    doc, blob = read_glb(Path(sys.argv[1]))
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    for root in doc["scenes"][0]["nodes"]:
        name = doc["nodes"][root].get("name", "")
        if not name.endswith("Rig"):
            continue
        part = Subset(doc, blob)
        new = part.node(root)
        part.out["nodes"][new].pop("translation", None)
        part.out["scenes"] = [{"nodes": [new]}]
        part.out["scene"] = 0
        part.out["buffers"] = [{"byteLength": len(part.bin)}]
        target = out / (name.split(" ")[0].lower() + ".glb")
        write_glb(target, part.out, bytes(part.bin))
        tidy(target)
        print(f"{target.name}: {target.stat().st_size / 1e6:.2f} MB")
    return 0


if __name__ == "__main__":
    sys.exit(main())

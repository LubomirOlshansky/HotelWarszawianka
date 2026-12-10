#!/usr/bin/env python3
"""Write each street block's eave heights and plain fronts into game/data/street_blocks/index.json.

    python3 -I tools/block_eaves.py [--check]

A street block that keeps LoD2's measured roof (index.json `roof`, landmarks `keeps_lod2_roof`)
draws its own walls from its model and LoD2's roof over them. Where the model's walls stand
taller than the measured roof (78 blocks, 2026-11-19: Al. Jerozolimskie by Nowy Świat and
most of Śródmieście's tenements), the roof sat a storey down inside its own walls, an open
box from above (F's teaser shot). map_builder lifts each kept roof plane to the walls it meets
(`_lift_block_roof`); this gives it the walls' height: `eaves`, one number per outline edge
(edge i runs from point i to point i + 1, the last back to the first), the height of the
block's wall tops along that edge in metres over the block's ground (the model's own y,
_build_block's `_g`), or null where no wall of the model runs along it. The height is the
edge's lower quartile of the wall tops, so a cornice line, not the pilasters and towers over it.

`plain` (2026-12-05, F's Plac Zamkowy night shot: Kamienica Johna's fronts "badly overlaid"): the
model's `facade` walls take the building shader's windows (_build_block), but most models also
carry their own windows in front of those walls, so two grids of panes at different spacings stood
over each other. Only one block (30302033) had been listed by hand. Now every `facade` wall plane
with the model's own panes (glass, or a dark pane colour) standing within PANE_NEAR m of it and
inside its extent is listed here, by the ordinal of its triangles among the file's facade
triangles; _build_block draws those as plain plaster in the block's colour. Blocks with none
carry no `plain` key. Those models' windows are frames with no glass (the shader's panes had
filled in behind them, out of step), so each frame box gets a glass pane of its own just in front of
the wall, lit at night like any M_PANE: game/data/street_blocks/panes.json, by block id (a separate
file so index.json, read at every launch, stays small; panes.json is read only when a block is built).

--check: exit 1 when index.json is not what this would write (CI can run it; it reads only
committed files). Standard library only.
"""
import gzip
import json
import math
import struct
import sys
from math import inf as INF
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLOCKS = ROOT / "game" / "data" / "street_blocks"
PANE_NEAR = 0.6  # a pane this far off a facade wall's plane belongs to it (m)
WIN_W = (0.5, 2.6)  # a window's frame box: width (m)
WIN_H = (0.8, 4.2)  # and height (m)
WIN_COVER = 0.15  # the windows' frame boxes cover this much of the wall at least, or it keeps the shader's
PANE_OUT = 0.03  # the pane in front of the wall (m), behind the model's frames
PANE_INSET = 0.05  # the pane inside the frame box (m)
NEAR = 1.5  # a wall vertex this close to a point on the edge counts for it (m)
STEP = 1.0  # samples along each edge (m)


def walls_of(block_id: str, dense: bool = False) -> list:
    """The model's wall vertices (x, y, z), y over the block's ground: triangles whose normal is
    more horizontal than _build_block's 0.3 test."""
    raw = gzip.open(BLOCKS / f"{block_id}.bin").read()
    head = struct.unpack("<I", raw[:4])[0]
    d = json.loads(raw[4:4 + head])
    at = 4 + head
    out = []
    for g in d["groups"]:
        n = g["n"]
        if g["role"] != "roof":
            for t in range(n):
                v = struct.unpack("<9h", raw[at + t * 18:at + t * 18 + 18])
                p = [(v[k] * 0.01 + d["ox"], v[k + 1] * 0.01, v[k + 2] * 0.01 + d["oz"]) for k in (0, 3, 6)]
                u = [p[1][i] - p[0][i] for i in range(3)]
                w = [p[2][i] - p[0][i] for i in range(3)]
                nx = u[1] * w[2] - u[2] * w[1]
                ny = u[2] * w[0] - u[0] * w[2]
                nz = u[0] * w[1] - u[1] * w[0]
                ln = math.sqrt(nx * nx + ny * ny + nz * nz)
                if ln > 1e-9 and abs(ny) / ln < 0.3:
                    out.extend(p)
                    if not dense:
                        continue
                    # index.json `dense_eaves` (set block by block, checked by eye): a big wall
                    # quad has vertices only at its corners, so points along its edges too and
                    # a plain facade's top counts along its whole length (F's teaser 4,
                    # 2026-11-21: the Jerozolimskie tenement's walls stood 2.2 m over its lifted
                    # roof, only its window frames were seen). Not for every block: towers'
                    # tall quads would lift the roofs round them.
                    for a, b in ((p[0], p[1]), (p[1], p[2]), (p[2], p[0])):
                        span = math.dist((a[0], a[2]), (b[0], b[2]))
                        steps = int(span / STEP)
                        for k in range(1, steps + 1):
                            f = k / (steps + 1)
                            out.append(tuple(a[i] + (b[i] - a[i]) * f for i in range(3)))
        at += n * 18 + (n if g["role"] == "glass" else 0)
    return out


def eaves_of(entry: dict) -> list:
    o = entry["outline"]
    pts = [(o[i], o[i + 1]) for i in range(0, len(o) - 1, 2)]
    grid: dict = {}
    for x, y, z in walls_of(entry["id"], bool(entry.get("dense_eaves", False))):
        key = (math.floor(x), math.floor(z))
        grid.setdefault(key, []).append((x, y, z))
    out = []
    for i, (x0, z0) in enumerate(pts):
        x1, z1 = pts[(i + 1) % len(pts)]
        length = math.hypot(x1 - x0, z1 - z0)
        tops = []
        s = min(0.5, length * 0.5)
        while s <= length:
            px = x0 + (x1 - x0) * s / length if length > 0 else x0
            pz = z0 + (z1 - z0) * s / length if length > 0 else z0
            best = None
            for gx in range(math.floor(px - NEAR), math.floor(px + NEAR) + 1):
                for gz in range(math.floor(pz - NEAR), math.floor(pz + NEAR) + 1):
                    for x, y, z in grid.get((gx, gz), ()):
                        if (x - px) ** 2 + (z - pz) ** 2 <= NEAR * NEAR and (best is None or y > best):
                            best = y
            if best is not None:
                tops.append(best)
            s += STEP
        if tops:
            tops.sort()
            out.append(round(tops[(len(tops) - 1) // 4], 1))
        else:
            out.append(None)
    return out


def _tris(block_id: str) -> list:
    """[(role, colour, [(x, y, z) * 3]), ...] in file order, block-local metres."""
    raw = gzip.open(BLOCKS / f"{block_id}.bin").read()
    head = struct.unpack("<I", raw[:4])[0]
    d = json.loads(raw[4:4 + head])
    at = 4 + head
    out = []
    for g in d["groups"]:
        n = g["n"]
        for t in range(n):
            v = struct.unpack("<9h", raw[at + t * 18:at + t * 18 + 18])
            out.append((g["role"], g["color"], [(v[k] * 0.01, v[k + 1] * 0.01, v[k + 2] * 0.01) for k in (0, 3, 6)]))
        at += n * 18 + (n if g["role"] == "glass" else 0)
    return out


def _normal(p: list) -> tuple:
    u = [p[1][i] - p[0][i] for i in range(3)]
    w = [p[2][i] - p[0][i] for i in range(3)]
    n = (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])
    ln = math.sqrt(n[0] * n[0] + n[1] * n[1] + n[2] * n[2])
    if ln < 1e-9:
        return None, 0.0
    return (n[0] / ln, n[1] / ln, n[2] / ln), ln * 0.5


def _walls(tris: list) -> dict:
    """The model's facade walls: every upright facade triangle on one plane (normal and offset) is
    one wall, so both halves of a quad go together. {key: {n, off, out, ids, s, y}}: `n` the plane's
    normal made canonical, `out` the wall's own (outward) normal, `ids` the triangles' ordinals among
    the file's facade triangles, `s` and `y` its extent along the wall and in height."""
    walls: dict = {}
    ordinal = -1
    for role, _colour, p in tris:
        if role != "facade":
            continue
        ordinal += 1
        n, area = _normal(p)
        if n is None or abs(n[1]) >= 0.3 or area < 0.05:
            continue
        h = math.hypot(n[0], n[2])
        nx, nz = n[0] / h, n[2] / h
        out = (nx, nz)
        if nx < -0.01 or (abs(nx) <= 0.01 and nz < 0):
            nx, nz = -nx, -nz
        off = p[0][0] * nx + p[0][2] * nz
        key = (round(math.atan2(nz, nx), 1), round(off * 2.0))
        w = walls.setdefault(key, {"n": (nx, nz), "off": off, "out": out, "ids": [], "s": [INF, -INF], "y": [INF, -INF],
                "tris": []})
        w["ids"].append(ordinal)
        w["tris"].append([(x * -nz + z * nx, y, x * nx + z * nz - w["off"]) for x, y, z in p])
        for x, y, z in p:
            s = x * -nz + z * nx
            w["s"] = [min(w["s"][0], s), max(w["s"][1], s)]
            w["y"] = [min(w["y"][0], y), max(w["y"][1], y)]
    return walls


def _depth(w: dict, s: float, y: float) -> float:
    """How far the wall's own surface stands off its plane (m, along the canonical normal) at (s, y):
    a modelled front is not one flat plane (a 0.4 m step, a slightly skewed bay), and a pane set
    against the plane alone sank behind the parts that stand out. The outermost facade triangle
    over the point, 0 when none covers it."""
    best = None
    for (s0, y0, d0), (s1, y1, d1), (s2, y2, d2) in w["tris"]:
        den = (y1 - y2) * (s0 - s2) + (s2 - s1) * (y0 - y2)
        if abs(den) < 1e-9:
            continue
        a = ((y1 - y2) * (s - s2) + (s2 - s1) * (y - y2)) / den
        b = ((y2 - y0) * (s - s2) + (s0 - s2) * (y - y2)) / den
        c = 1.0 - a - b
        if min(a, b, c) < -0.02:
            continue
        d = a * d0 + b * d1 + c * d2
        best = d if best is None else (max(best, d) if w["sign"] > 0 else min(best, d))
    return best or 0.0


def _windows(tris: list, w: dict) -> list:
    """The model's own windows on wall `w`: its small upright parts (frames, sills, mullions) within
    PANE_NEAR m in front of the plane, joined where they touch; a joined box the size of a window
    (WIN_W wide, WIN_H tall) is one. [[s0, s1, y0, y1, d, k], ...] along the wall, `d` the sum of
    its parts' distances off the plane (along the canonical normal) and `k` their count: the frames
    stand outside the wall, so the sign of d says which side is out (the files' own winding does not:
    a block's tower turned its panes into the wall, 2026-12-05)."""
    nx, nz = w["n"]
    boxes = []
    for role, _colour, p in tris:
        if role in ("facade", "roof"):
            continue
        n, _area = _normal(p)
        if n is None or abs(n[1]) >= 0.9:
            continue
        if max(abs(x * nx + z * nz - w["off"]) for x, _y, z in p) > PANE_NEAR:
            continue
        ss = [x * -nz + z * nx for x, _y, z in p]
        ys = [y for _x, y, _z in p]
        if max(ss) - min(ss) > WIN_W[1] + 0.4 or max(ys) - min(ys) > WIN_H[1] + 0.4:
            continue  # a cornice, a band, a pilaster: not part of one window
        if min(ss) < w["s"][0] - 0.2 or max(ss) > w["s"][1] + 0.2 or max(ys) < w["y"][0] or min(ys) > w["y"][1]:
            continue
        boxes.append([min(ss), max(ss), min(ys), max(ys), sum(x * nx + z * nz - w["off"] for x, _y, z in p) / 3.0, 1])
    joined = True
    while joined:
        joined = False
        out: list = []
        for b in boxes:
            for o in out:
                if b[0] <= o[1] + 0.05 and o[0] <= b[1] + 0.05 and b[2] <= o[3] + 0.05 and o[2] <= b[3] + 0.05:
                    o[0], o[1], o[2], o[3] = min(o[0], b[0]), max(o[1], b[1]), min(o[2], b[2]), max(o[3], b[3])
                    o[4] += b[4]
                    o[5] += b[5]
                    joined = True
                    break
            else:
                out.append(list(b))
        boxes = out
    return sorted((b for b in boxes if WIN_W[0] <= b[1] - b[0] <= WIN_W[1] and WIN_H[0] <= b[3] - b[2] <= WIN_H[1]),
            key=lambda b: (b[2], b[0]))


def _origin(block_id: str) -> tuple:
    raw = gzip.open(BLOCKS / f"{block_id}.bin").read()
    head = struct.unpack("<I", raw[:4])[0]
    d = json.loads(raw[4:4 + head])
    return d["ox"], d["oz"]


def _inside(x: float, z: float, ring: list) -> bool:
    hit = False
    for i in range(len(ring)):
        (x0, z0), (x1, z1) = ring[i], ring[(i + 1) % len(ring)]
        if (z0 > z) != (z1 > z) and x < x0 + (z - z0) * (x1 - x0) / (z1 - z0):
            hit = not hit
    return hit


def fronts_of(block_id: str, outline: list | None = None) -> tuple:
    """(plain, panes): the ordinals of facade triangles on walls that carry the model's own windows
    (at least two), and one glass pane behind each of those windows: [ax, az, bx, bz, y0, y1, nx, nz]
    in the block's own metres (x, z from ox, oz; y over its ground), the pane PANE_OUT m in front of
    the wall facing (nx, nz), inset PANE_INSET inside the window's frame box."""
    tris = _tris(block_id)
    ox0, oz0 = _origin(block_id)
    ring = [(outline[i], outline[i + 1]) for i in range(0, len(outline) - 1, 2)] if outline else []
    plain: list = []
    panes: list = []
    for w in _walls(tris).values():
        wins = _windows(tris, w)
        area = (w["s"][1] - w["s"][0]) * (w["y"][1] - w["y"][0])
        if len(wins) < 2 or sum((b[1] - b[0]) * (b[3] - b[2]) for b in wins) < WIN_COVER * area:
            continue  # a few frames on a big wall (a tower's end): the shader's windows stay
        plain.extend(w["ids"])
        nx, nz = w["n"]
        # Out is the side away from the block's own outline (a point 1.5 m off the wall's middle);
        # neither the files' winding nor the frames' side was reliable (a tower's panes sank into it).
        sign = 1.0 if sum(b[4] for b in wins) >= 0.0 else -1.0
        if ring:
            sm = (w["s"][0] + w["s"][1]) * 0.5
            px = w["off"] * nx - sm * nz + ox0
            pz = w["off"] * nz + sm * nx + oz0
            front = _inside(px + nx * 1.5, pz + nz * 1.5, ring)
            back = _inside(px - nx * 1.5, pz - nz * 1.5, ring)
            if front != back:
                sign = -1.0 if front else 1.0
        w["sign"] = sign
        ox, oz = nx * sign, nz * sign
        for s0, s1, y0, y1, _d, _k in wins:
            base = w["off"] + _depth(w, (s0 + s1) * 0.5, (y0 + y1) * 0.5) + sign * PANE_OUT
            s0 += PANE_INSET
            s1 -= PANE_INSET
            # the point on the plane: off * n + s * t, t = (-nz, nx)
            pa = (base * nx - s0 * nz, base * nz + s0 * nx)
            pb = (base * nx - s1 * nz, base * nz + s1 * nx)
            panes.extend([round(pa[0], 2), round(pa[1], 2), round(pb[0], 2), round(pb[1], 2),
                    round(y0 + PANE_INSET, 2), round(y1 - PANE_INSET, 2), round(ox, 2), round(oz, 2)])
    return sorted(plain), panes


def main() -> int:
    check = "--check" in sys.argv[1:]
    path = BLOCKS / "index.json"
    text = path.read_text()
    blocks = json.loads(text)
    pane_map: dict = {}
    for entry in blocks:
        if entry.get("roof"):
            entry["eaves"] = eaves_of(entry)
        else:
            entry.pop("eaves", None)
        plain, panes = fronts_of(entry["id"], entry.get("outline"))
        if plain:
            entry["plain"] = plain
            pane_map[entry["id"]] = panes
        else:
            entry.pop("plain", None)
    new = json.dumps(blocks, separators=(",", ":"), ensure_ascii=False)
    panes_path = BLOCKS / "panes.json"
    new_panes = json.dumps(pane_map, separators=(",", ":"))
    if check:
        old_panes = panes_path.read_text().rstrip("\n") if panes_path.exists() else ""
        if new != text.rstrip("\n") or new_panes != old_panes:
            print("block_eaves: index.json's eaves or plain fronts, or panes.json, are stale: run python3 -I tools/block_eaves.py")
            return 1
        print("block_eaves: OK")
        return 0
    path.write_text(new + ("\n" if text.endswith("\n") else ""))
    panes_path.write_text(new_panes + "\n")
    print("block_eaves: %d blocks with eaves, %d with plain fronts" % (sum(1 for e in blocks if "eaves" in e),
            sum(1 for e in blocks if "plain" in e)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

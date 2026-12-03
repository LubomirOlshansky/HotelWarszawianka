"""Prove that a graft added new ground to the map without touching the old map.

Usage:
    python3 -I tools/graft_proof.py BASE_DIR MERGED_DIR --spec=SPEC.json [--examples=N] [--quiet]
    python3 -I tools/graft_proof.py --selftest

BASE_DIR and MERGED_DIR each hold centrum.json and, when present, ao.bin, lights.bin and water.bin
(game/map before and after the graft). SPEC.json lists what the graft may change; everything else
must be identical, element by element AND index by index. That is the difference from
tools/diff_map.py, which compares lists as multisets: a swapped pair of graph edges, an element
moved to another index or a new element appended to the end of a list all pass diff_map but break
the lane graph's node/edge indexes, the sector split and every pass that refers to elements by
index. This tool fails on each of them unless the spec allows it.

The rules, per path in centrum.json (a dotted path such as "roads" or "graph.edges"):
  * list: the merged list starts with the base list. Element i of the base must be identical in
    the merged file unless i is in spec["stubs"][path] (an old element the graft replaces in
    place, keeping its index). Elements past the base length are appends: allowed only when the
    path is in spec["append"], and each appended element must lie inside spec["region"] (the new
    corner plus its seam collar). A shorter merged list is a removal and always fails.
    Flat number lists (trees3d, benches, graph.nodes, ...) are compared per record of
    STRIDES[path] numbers; stub indexes are record indexes.
  * dict: every base key must still be there; a new key needs spec["new_keys"]; values recurse.
  * scalar (and anything at a path in spec["changed"]): identical unless listed in "changed".
  * spec["rewrite"]: paths a function recomputes over the whole merged map (graph.scc,
    graph.portals); skipped here and proved by their own checks (check_map_data).
  * spec["band"] (F, 3 Dec 2026: the old map may be adjusted where it meets the corner): in a list
    where some old elements touch the band (map-metre rectangles along the seam), those may change
    or go; every other old element must still be there, unchanged and in the same order (indexes
    may shift, so the spec lists such lists' index users: graph edges' "a"/"b" in
    spec["ignore_fields"]); new elements lie in the region or band, or touch the band (a rebuilt
    seam road may run on into the old map). Lists the band does not touch keep the index rule.
Rasters (ao.bin, lights.bin, water.bin): the 20-byte header (width, height, x0, z0, metres per
pixel) must be identical, and every pixel outside spec["raster_windows"] (map-metre rectangles,
the re-bake windows) byte-identical. lights.bin's trailer of extra lamps is a list of (x, z, yaw)
triples under the same prefix-and-append rule as "lights.extra".

Spec format (JSON):
    {"region": [[x0, z0, x1, z1], ...],            # where appended things may lie
     "append": ["roads", "graph.edges", ...],      # lists that may grow
     "stubs": {"roads": [812, 4410], ...},         # old elements replaced in place (with a reason
     "why": {"roads:812": "Bonifraterska seam edge, junction 31 m past the seam", ...},  # each)
     "changed": ["outside", "road_profiles.stamp"],
     "new_keys": ["corner"],
     "rewrite": ["graph.scc", "graph.portals"],
     "raster_windows": [[x0, z0, x1, z1], ...]}
Every stub needs a "why" line; the tool fails on a stub without one, so the spec stays the
seam's appendix. Exit 0 when the graft is proven, 1 when anything outside the spec changed,
2 on bad usage. --selftest plants the known faults (edge swap, moved old coordinate, unlisted
append, append outside the region, changed protected pixel, removed element, unexplained stub)
into a small synthetic map and fails unless every one is caught and the clean graft passes.
"""
import json
import os
import struct
import sys

# Flat number lists: numbers per record, and whether the first two are x, z (map metres).
STRIDES = {
    "trees": (4, True), "trees3d": (6, True), "trees3d_crown": (1, False), "benches": (3, True), "bins": (3, True),
    "lamps": (2, True), "signals": (3, True), "parked": (4, True), "columns": (3, True),
    "shelters": (3, True), "bikes": (3, True), "palm": (2, True), "tram_halts": (2, True),
    "graph.nodes": (2, True), "graph.scc": (1, False), "graph.poles": (1, False),
    "lights.extra": (3, True), "origin": (2, False), "bounds": (4, False),
}
RASTERS = ("ao.bin", "lights.bin", "water.bin")
HEADER = struct.Struct("<IIfff")


def canon(v):
    return json.dumps(v, sort_keys=True, separators=(",", ":"))


def points(el):
    """The (x, z) points that place an element on the map, or [] when it has none."""
    out = []
    if isinstance(el, dict):
        for k in ("p", "s"):
            v = el.get(k)
            if isinstance(v, list) and v and all(isinstance(n, (int, float)) for n in v):
                out += [(v[i], v[i + 1]) for i in range(0, len(v) - 1, 2)]
        if isinstance(el.get("x"), (int, float)) and isinstance(el.get("z"), (int, float)):
            out.append((el["x"], el["z"]))
        for k in ("c", "door"):
            v = el.get(k)
            if isinstance(v, list) and len(v) >= 2 and all(isinstance(n, (int, float)) for n in v[:2]):
                out.append((v[0], v[1]))
    elif isinstance(el, list) and len(el) >= 2 and all(isinstance(n, (int, float)) for n in el[:2]):
        out.append((el[0], el[1]))
    return out


def inside(pt, rects):
    return any(r[0] <= pt[0] <= r[2] and r[1] <= pt[1] <= r[3] for r in rects)


class Proof:
    def __init__(self, spec, examples=3):
        self.spec = spec
        self.examples = examples
        self.region = [norm_rect(r) for r in spec.get("region", [])]
        self.append = set(spec.get("append", []))
        self.stubs = {k: set(v) for k, v in spec.get("stubs", {}).items()}
        self.changed = set(spec.get("changed", []))
        self.new_keys = set(spec.get("new_keys", []))
        self.rewrite = set(spec.get("rewrite", []))
        self.why = spec.get("why", {})
        self.band = [norm_rect(r) for r in spec.get("band", [])]
        self.ignore = {k: set(v) for k, v in spec.get("ignore_fields", {}).items()}
        # Fields left out of every element (graft_corner: the deck group numbers "dk", which a new
        # deck in the corner renumbers; the bake proves they agree with decks.groups).
        self.ignore_all = set(spec.get("ignore_everywhere", []))
        # "unordered": the merged map is the scratch bake itself (one bake, so its own indexes
        # agree); away from the region and band every list must hold the same elements as the old
        # map, compared as multisets (an index shift alone is no change).
        self.unordered = bool(spec.get("unordered"))
        self.faults = []        # (path, text)
        self.rows = []          # (path, base n, merged n, stubs used, appended, status)

    def fault(self, path, text):
        self.faults.append((path, text))

    def stub_ok(self, path, i):
        if i not in self.stubs.get(path, ()):
            return False
        if f"{path}:{i}" not in self.why:
            self.fault(path, f"stub {i} has no 'why' line in the spec")
        return True

    def walk(self, a, b, path):
        if path in self.rewrite:
            self.rows.append((path, size(a), size(b), 0, 0, "rewritten"))
            return
        if path in self.changed:
            self.rows.append((path, size(a), size(b), 0, 0, "changed" if canon(a) != canon(b) else "same"))
            return
        if isinstance(a, dict) and isinstance(b, dict):
            for k in a:
                sub = f"{path}.{k}" if path else k
                if k not in b:
                    if sub not in self.rewrite:
                        self.fault(sub, "key removed")
                    continue
                self.walk(a[k], b[k], sub)
            for k in b:
                sub = f"{path}.{k}" if path else k
                if k not in a and sub not in self.new_keys and sub not in self.rewrite:
                    self.fault(sub, "new key not listed in spec 'new_keys'")
            return
        if isinstance(a, list) and isinstance(b, list):
            self.walk_list(a, b, path)
            return
        if canon(a) != canon(b):
            self.fault(path, f"value changed: {canon(a)[:80]} -> {canon(b)[:80]}")

    def walk_list(self, a, b, path):
        stride, has_xz = STRIDES.get(path, (0, False))
        if stride:
            if len(a) % stride or len(b) % stride:
                self.fault(path, f"length not a multiple of the record size {stride}")
                return
            ra = [a[i:i + stride] for i in range(0, len(a), stride)]
            rb = [b[i:i + stride] for i in range(0, len(b), stride)]
        else:
            ra, rb = a, b
        if self.unordered and (self.band or self.region):
            self.walk_unordered(ra, rb, path, stride, has_xz)
            return
        if self.band:
            free = [i for i, el in enumerate(ra) if self.touches_band(el, stride, has_xz)]
            if free:
                self.walk_band(ra, rb, path, set(free), stride, has_xz)
                return
        if len(rb) < len(ra):
            self.fault(path, f"{len(ra) - len(rb)} element(s) removed (base {len(ra)}, merged {len(rb)})")
        used = 0
        shown = 0
        for i in range(min(len(ra), len(rb))):
            if ra[i] == rb[i] or canon(ra[i]) == canon(rb[i]):
                continue
            if self.stub_ok(path, i):
                used += 1
                continue
            if shown < self.examples:
                self.fault(path, f"old element {i} changed: {canon(ra[i])[:120]} -> {canon(rb[i])[:120]}")
            shown += 1
        if shown > self.examples:
            self.fault(path, f"... {shown - self.examples} more old element(s) changed")
        extra = rb[len(ra):]
        if extra and path not in self.append:
            self.fault(path, f"{len(extra)} element(s) appended but the path is not in spec 'append'")
        elif extra and self.region:
            out = 0
            for j, el in enumerate(extra):
                pts = [(el[0], el[1])] if stride and has_xz else ([] if stride else points(el))
                if pts and not all(inside(p, self.region) for p in pts):
                    if out < self.examples:
                        self.fault(path, f"appended element {len(ra) + j} lies outside the region: {canon(el)[:120]}")
                    out += 1
            if out > self.examples:
                self.fault(path, f"... {out - self.examples} more appended element(s) outside the region")
        status = "same" if not used and not extra else "grafted"
        if any(p == path for p, _ in self.faults):
            status = "FAIL"
        self.rows.append((path, len(ra), len(rb), used, len(extra), status))

    def el_points(self, el, stride, has_xz):
        return [(el[0], el[1])] if stride and has_xz else ([] if stride else points(el))

    def touches_band(self, el, stride, has_xz):
        return any(inside(p, self.band) for p in self.el_points(el, stride, has_xz))

    def key(self, el, path):
        """The element as compared: fields a rebuilt index list renumbers (graph edges' node
        indexes "a", "b") are left out when the spec says so."""
        drop = self.ignore.get(path, set()) | self.ignore_all
        if drop and isinstance(el, dict):
            el = {k: v for k, v in el.items() if k not in drop}
        return canon(el)

    def walk_band(self, ra, rb, path, free, stride, has_xz):
        """F, 3 Dec 2026: the old map may be adjusted along the seam. Old elements that touch
        spec["band"] may change or go; every other old element must still be there, unchanged and
        in the same order (indexes may shift); every new element must lie in the region or band."""
        kept = [self.key(ra[i], path) for i in range(len(ra)) if i not in free]
        j = 0
        new = []
        for el in rb:
            k = self.key(el, path)
            if j < len(kept) and k == kept[j]:
                j += 1
            else:
                new.append(el)
        if j < len(kept):
            self.fault(path, f"{len(kept) - j} old element(s) away from the seam band changed, moved out of order or "
                             f"went; first: {kept[j][:120]}")
        zone = self.region + self.band
        out = 0
        for el in new:
            pts = self.el_points(el, stride, has_xz)
            # A rebuilt seam element (it touches the band) may run on into the old map; anything
            # else new must lie wholly in the corner or the band.
            if pts and not all(inside(q, zone) for q in pts) and not any(inside(q, self.band) for q in pts):
                if out < self.examples:
                    self.fault(path, f"new element outside the region and band: {canon(el)[:120]}")
                out += 1
        if new and path not in self.append:
            self.fault(path, f"{len(new)} new element(s) but the path is not in spec 'append'")
        status = "FAIL" if any(p == path for p, _ in self.faults) else "seam band"
        self.rows.append((path, len(ra), len(rb), len(free), len(new), status))

    def walk_unordered(self, ra, rb, path, stride, has_xz):
        import collections
        zone = self.region + self.band

        def away(el):
            pts = self.el_points(el, stride, has_xz)
            return not pts or not any(inside(q, zone) for q in pts)

        ka = collections.Counter(self.key(el, path) for el in ra if away(el))
        kb = collections.Counter(self.key(el, path) for el in rb if away(el))
        gone, extra = ka - kb, kb - ka
        if gone or extra:
            self.fault(path, f"away from the corner and band: {sum(gone.values())} old element(s) changed or went, "
                             f"{sum(extra.values())} new; e.g. old {next(iter(gone), '')[:110]} new {next(iter(extra), '')[:110]}")
        status = "FAIL" if gone or extra else ("same" if canon(ra) == canon(rb) else "same away")
        self.rows.append((path, len(ra), len(rb), sum(1 for el in ra if not away(el)), sum(1 for el in rb if not away(el)), status))

    def raster(self, name, pa, pb):
        with open(pa, "rb") as f:
            a = f.read()
        with open(pb, "rb") as f:
            b = f.read()
        if a[:HEADER.size] != b[:HEADER.size]:
            self.fault(name, f"header changed: {HEADER.unpack(a[:HEADER.size])} -> {HEADER.unpack(b[:HEADER.size])}")
            return
        w, h, x0, z0, m = HEADER.unpack(a[:HEADER.size])
        bpp = 4 if name == "water.bin" else 2
        body = HEADER.size + w * h * bpp
        if len(a) < body or len(b) < body:
            self.fault(name, "file shorter than its header says")
            return
        cols = {}   # row -> list of (c0, c1) allowed column ranges
        for r in self.spec.get("raster_windows", []):
            r = norm_rect(r)
            c0, c1 = max(0, int((r[0] - x0) // m)), min(w, int((r[2] - x0) // m) + 1)
            r0, r1 = max(0, int((r[1] - z0) // m)), min(h, int((r[3] - z0) // m) + 1)
            for row in range(r0, r1):
                cols.setdefault(row, []).append((c0, c1))
        bad = 0
        first = None
        # A long-range sample (AO) may round one byte differently far from any change: up to
        # spec["raster_nudge"] such bytes per raster, each off by 1, are reported, not faulted.
        nudge_left = int(self.spec.get("raster_nudge", 0))
        nudged = 0
        for row in range(h):
            s = HEADER.size + row * w * bpp
            ra, rb = a[s:s + w * bpp], b[s:s + w * bpp]
            if ra == rb:
                continue
            allowed = sorted(cols.get(row, []))
            c = 0
            for c0, c1 in allowed + [(w, w)]:
                sa, sb = ra[c * bpp:c0 * bpp], rb[c * bpp:c0 * bpp]
                if sa != sb:
                    diffs = [abs(x - y) for x, y in zip(sa, sb) if x != y]
                    if max(diffs) <= 1 and len(diffs) <= nudge_left:
                        nudge_left -= len(diffs)
                        nudged += len(diffs)
                        c = max(c, c1)
                        continue
                    bad += 1
                    if first is None:
                        k = next(i for i in range(c * bpp, c0 * bpp) if ra[i] != rb[i])
                        first = (row, k // bpp)
                    break
                c = max(c, c1)
        if bad:
            px, py = first[1], first[0]
            self.fault(name, f"{bad} row(s) changed outside the windows; first at pixel ({px}, {py}) = map "
                             f"({x0 + px * m:.1f}, {z0 + py * m:.1f})")
        if name == "lights.bin":
            ta, tb = trailer(a[body:]), trailer(b[body:])
            if ta is None or tb is None:
                self.fault(name, "extra-lamp trailer unreadable")
            else:
                self.walk_list(ta, tb, "lights.extra")
        elif a[body:] != b[body:]:
            self.fault(name, "bytes after the raster changed")
        status = "FAIL" if bad else ("same outside windows" + (f" ({nudged} byte(s) off by 1)" if nudged else ""))
        self.rows.append((name, w * h, w * h, 0, 0, status))


def trailer(t):
    if not t:
        return []
    if len(t) < 4:
        return None
    n = struct.unpack("<I", t[:4])[0]
    if len(t) != 4 + 12 * n:
        return None
    return list(struct.unpack(f"<{3 * n}f", t[4:])) if n else []


def norm_rect(r):
    return (min(r[0], r[2]), min(r[1], r[3]), max(r[0], r[2]), max(r[1], r[3]))


def size(v):
    return len(v) if isinstance(v, (list, dict)) else 1


def prove(base_dir, merged_dir, spec, examples=3, quiet=False, out=print):
    p = Proof(spec, examples)
    with open(os.path.join(base_dir, "centrum.json"), encoding="utf-8") as f:
        a = json.load(f)
    with open(os.path.join(merged_dir, "centrum.json"), encoding="utf-8") as f:
        b = json.load(f)
    p.walk(a, b, "")
    for name in RASTERS:
        pa, pb = os.path.join(base_dir, name), os.path.join(merged_dir, name)
        if os.path.exists(pa) != os.path.exists(pb):
            p.fault(name, "present on one side only")
        elif os.path.exists(pa):
            p.raster(name, pa, pb)
    for path, na, nb, used, extra, status in p.rows:
        if not quiet or status not in ("same", "same outside windows"):
            out("%-26s %9d %9d %6d %8d  %s" % (path[:26], na, nb, used, extra, status))
    for path, text in p.faults:
        out(f"FAULT {path}: {text}")
    out("graft_proof: OK" if not p.faults else f"graft_proof: FAIL ({len(p.faults)} fault(s))")
    return 0 if not p.faults else 1


# ------------------------------------------------------------------ selftest

def _write_map(d, data, raster=None, lamps=None):
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "centrum.json"), "w", encoding="utf-8") as f:
        json.dump(data, f)
    if raster is not None:
        w, h = 8, 6
        with open(os.path.join(d, "lights.bin"), "wb") as f:
            f.write(HEADER.pack(w, h, 0.0, 0.0, 10.0) + bytes(raster))
            ex = lamps or []
            f.write(struct.pack("<I", len(ex) // 3) + struct.pack(f"<{len(ex)}f", *ex))


def selftest():
    import copy
    import tempfile
    base = {
        "outside": [[50.0, 0.0, 80.0, 30.0]],
        "roads": [{"p": [0.0, 10.0, 49.0, 10.0], "k": "primary"}, {"p": [10.0, 0.0, 10.0, 40.0], "k": "residential"}],
        "graph": {"nodes": [0.0, 10.0, 49.0, 10.0, 10.0, 0.0, 10.0, 40.0],
                  "edges": [{"a": 0, "b": 1}, {"a": 1, "b": 0}, {"a": 2, "b": 3}],
                  "scc": [1, 1, 1, 1], "portals": [[0, 1, 30.0]]},
        "benches": [5.0, 5.0, 0.1],
        "stamp": "abc",
    }
    raster = [7] * (8 * 6 * 2)
    spec = {"region": [[45.0, 0.0, 80.0, 30.0]], "append": ["roads", "graph.nodes", "graph.edges", "benches", "lights.extra"],
            "stubs": {"graph.edges": [0]}, "why": {"graph.edges:0": "seam edge replaced whole"},
            "changed": ["outside"], "rewrite": ["graph.scc", "graph.portals"],
            "raster_windows": [[50.0, 0.0, 80.0, 30.0]]}

    def good():
        m = copy.deepcopy(base)
        m["outside"] = []
        m["roads"].append({"p": [49.0, 10.0, 70.0, 10.0], "k": "primary"})
        m["graph"]["nodes"] += [70.0, 10.0]
        m["graph"]["edges"][0] = {"a": 0, "b": 1, "seam": 1}
        m["graph"]["edges"].append({"a": 1, "b": 4})
        m["graph"]["scc"] = [1, 1, 1, 1, 1]
        m["graph"]["portals"] = []
        m["benches"] += [60.0, 20.0, 1.0]
        r = list(raster)
        for row in range(3):
            for col in range(5, 8):
                r[(row * 8 + col) * 2] = 99
        return m, r

    faults = {}

    def plant(name, fn):
        m, r = good()
        lamps = [60.0, 5.0, 0.0]
        sp = copy.deepcopy(spec)
        res = fn(m, r, sp, lamps)
        if isinstance(res, tuple) and len(res) == 4:
            m, r, sp, lamps = res
        faults[name] = (m, r, sp, lamps)

    plant("edge swap", lambda m, r, sp, l: m["graph"]["edges"].__setitem__(slice(1, 3), [m["graph"]["edges"][2], m["graph"]["edges"][1]]))
    plant("moved old coordinate", lambda m, r, sp, l: m["roads"][1]["p"].__setitem__(1, 0.5))
    plant("unlisted append", lambda m, r, sp, l: sp["append"].remove("benches"))
    plant("append outside region", lambda m, r, sp, l: m["roads"].append({"p": [0.0, 20.0, 60.0, 20.0], "k": "service"}))
    plant("changed protected pixel", lambda m, r, sp, l: r.__setitem__(2 * 2, 8))
    plant("removed element", lambda m, r, sp, l: m["roads"].pop(1))
    plant("unexplained stub", lambda m, r, sp, l: sp["why"].clear())
    plant("old record in flat list moved", lambda m, r, sp, l: m["benches"].__setitem__(0, 5.5))
    plant("new key", lambda m, r, sp, l: m.__setitem__("corner", 1))
    plant("old lamp in trailer moved", lambda m, r, sp, l: (m, r, sp, [61.0, 5.0, 0.0]))
    plant("unlisted scalar", lambda m, r, sp, l: m.__setitem__("stamp", "abd"))

    def band_far_change(m, r, sp, l):   # the seam band frees elements near the seam, not the rest
        sp["band"] = [[40.0, 0.0, 50.0, 30.0]]
        m["roads"][1]["p"][1] = 0.5
    plant("change away from the seam band", band_far_change)

    def band_new_outside(m, r, sp, l):
        sp["band"] = [[40.0, 0.0, 50.0, 30.0]]
        m["roads"].append({"p": [0.0, 25.0, 20.0, 25.0], "k": "service"})
    plant("band: new element outside region and band", band_new_outside)

    ok = True
    with tempfile.TemporaryDirectory() as tmp:
        bd = os.path.join(tmp, "base")
        _write_map(bd, base, raster, [60.0, 5.0, 0.0])
        m, r = good()
        gd = os.path.join(tmp, "good")
        _write_map(gd, m, r, [60.0, 5.0, 0.0, 70.0, 20.0, 1.0])
        lines = []
        rc = prove(bd, gd, spec, out=lines.append)
        print(f"  clean graft: {'passes' if rc == 0 else 'FAILS'}")
        if rc != 0:
            ok = False
            print("    " + "\n    ".join(lines))
        # F, 3 Dec: the old map may change in the seam band: road 0 ends at the seam (x 49) and is
        # rebuilt, a new road crosses the band, and old graph edges renumber their nodes.
        m, r = good()
        m["roads"][0] = {"p": [0.0, 10.0, 49.5, 10.0], "k": "primary", "seam": 1}
        m["roads"].insert(1, {"p": [45.0, 12.0, 70.0, 12.0], "k": "service"})
        sp = copy.deepcopy(spec)
        sp["band"] = [[40.0, 0.0, 50.0, 30.0]]
        sp["ignore_fields"] = {"graph.edges": ["a", "b"]}
        bdir = os.path.join(tmp, "band")
        _write_map(bdir, m, r, [60.0, 5.0, 0.0, 70.0, 20.0, 1.0])
        lines = []
        rc = prove(bd, bdir, sp, out=lines.append)
        print(f"  seam band graft: {'passes' if rc == 0 else 'FAILS'}")
        if rc != 0:
            ok = False
            print("    " + "\n    ".join(lines))
        for name, (m, r, sp, lamps) in faults.items():
            d = os.path.join(tmp, name.replace(" ", "_"))
            _write_map(d, m, r, lamps)
            lines = []
            rc = prove(bd, d, sp, out=lines.append)
            caught = rc == 1
            print(f"  {name}: {'caught' if caught else 'MISSED'}" + (f" ({lines[-2][:90]})" if caught and len(lines) > 1 else ""))
            ok &= caught
    print("graft_proof selftest: OK" if ok else "graft_proof selftest: FAIL")
    return 0 if ok else 1


def main(argv):
    if "--selftest" in argv:
        return selftest()
    args = [x for x in argv if not x.startswith("--")]
    opts = dict(x[2:].split("=", 1) if "=" in x else (x[2:], "1") for x in argv if x.startswith("--"))
    if len(args) != 2 or "spec" not in opts:
        print(__doc__)
        return 2
    with open(opts["spec"], encoding="utf-8") as f:
        spec = json.load(f)
    return prove(args[0], args[1], spec, int(opts.get("examples", 3)), "quiet" in opts)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

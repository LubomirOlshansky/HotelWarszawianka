"""The empty ground's look stays a pavement, not the old flat beige (F, 2026-12-03).

A quarter of the map is bare ground (map_builder.gd `_build_ground`, layer -1 in ground.gdshader):
what no road, path, area or surface covers. It used to be one untextured beige (COL["ground"])
that read as brown earth. This check keeps the fix from sliding back:

  G1  ground.gdshader's PAVEMENT equals map_builder.gd COL["pavement"] (to 0.005 a channel), so
      the near ground and the far proxies agree.
  G2  the bare-ground branch is keyed `id < 0` (only layer -1: fills drawn at L_GROUND, layer 0,
      keep their own colours) and sets `base` from PAVEMENT.
  G3  sector_proxies.gd colours the far ground with COL["pavement"], not COL["ground"].
  G4  the rain darkening and the puddles include `id < 0`.
  G5  the map edge's soil cliff (`_build_edges`) is layer 0, not -1, so it keeps its soil colours.
  G6  COL["ground"] is read only by `_build_ground` (layer -1, repainted by the shader); anything
      else drawn in it would stay the old beige next to the grey.

Usage: python3 -I tools/check_ground.py [--selftest]
Prints `check_ground: OK` and exits 0, or `check_ground: FAIL ...` and exits 1.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHADER = os.path.join(ROOT, "game", "shaders", "ground.gdshader")
BUILDER = os.path.join(ROOT, "game", "scripts", "map_builder.gd")
PROXIES = os.path.join(ROOT, "game", "scripts", "sector_proxies.gd")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def check(shader, builder, proxies):
    """The failures (a list of strings) for these three files' texts."""
    bad = []
    m = re.search(r"const vec3 PAVEMENT = vec3\(([\d.]+),\s*([\d.]+),\s*([\d.]+)\);", shader)
    c = re.search(r'"pavement":\s*Color\(([\d.]+),\s*([\d.]+),\s*([\d.]+)\)', builder)
    if not m:
        bad.append("G1 ground.gdshader has no `const vec3 PAVEMENT`")
    if not c:
        bad.append('G1 map_builder.gd COL has no "pavement" Color(r, g, b)')
    if m and c and any(abs(float(a) - float(b)) > 0.005 for a, b in zip(m.groups(), c.groups())):
        bad.append(f"G1 PAVEMENT {m.groups()} differs from COL pavement {c.groups()}")
    branch = re.search(r"\} else if \(id <= 0\) \{\s*if \(id < 0\) \{(.*?)\n\t\t\}", shader, re.S)
    if not branch:
        bad.append("G2 the bare-ground branch `if (id < 0)` inside `id <= 0` is missing")
    elif not re.search(r"base = srgb_to_linear\(mix\(PAVEMENT", branch.group(1)):
        bad.append("G2 the bare-ground branch does not set base from PAVEMENT")
    if 'MapBuilder.COL["ground"]' in proxies or 'MapBuilder.COL["pavement"]' not in proxies:
        bad.append('G3 sector_proxies.gd must colour the far ground with MapBuilder.COL["pavement"]')
    rain = re.search(r"// Rain: wet asphalt.*?\n(.*?)\n(.*?\n){1,8}?.*?city_standing_water\(surf, wetness\)[^\n]*", shader, re.S)
    if not rain or rain.group(0).count("id < 0") < 2:
        bad.append("G4 the rain darkening and the puddles must both include `id < 0`")
    edges = re.search(r"func _build_edges\(.*?\n(?=func |## )", builder, re.S)
    if not edges or "Vector2(-1, -1)" in edges.group(0) or "Vector2(-1, 0)" not in edges.group(0):
        bad.append("G5 _build_edges must draw its cliff as layer 0 (UV Vector2(-1, 0)), not the bare ground's -1")
    for m in re.finditer(r'COL\["ground"\]', builder):
        owner = builder.rfind("\nfunc ", 0, m.start())
        name = builder[owner + 6:builder.find("(", owner)]
        if name != "_build_ground":
            bad.append(f'G6 {name} draws in COL["ground"] (the old beige); use COL["pavement"]')
    return bad


def selftest():
    shader, builder, proxies = read(SHADER), read(BUILDER), read(PROXIES)
    assert check(shader, builder, proxies) == [], "the real files must pass"
    assert check(shader.replace("vec3(0.61, 0.63, 0.67)", "vec3(0.74, 0.71, 0.64)", 1), builder, proxies)
    assert check(shader.replace("if (id < 0) {", "if (id <= 0) {", 1), builder, proxies)
    assert check(shader, builder, proxies.replace('COL["pavement"]', 'COL["ground"]'))
    assert check(shader.replace("id == 19, id < 0", "id == 19, id == 20", 1), builder, proxies)
    assert check(shader, builder.replace("var none := Vector2(-1, 0)", "var none := Vector2(-1, -1)", 1), proxies)
    lid = 'var col: Color = COL["pavement"]  # bare ground'
    assert check(shader, builder.replace(lid, 'var col: Color = COL["ground"]  # bare ground', 1), proxies)
    print("check_ground selftest: OK")


def main():
    if "--selftest" in sys.argv:
        selftest()
    bad = check(read(SHADER), read(BUILDER), read(PROXIES))
    if bad:
        for b in bad:
            print("check_ground: FAIL " + b)
        sys.exit(1)
    print("check_ground: OK")


if __name__ == "__main__":
    main()

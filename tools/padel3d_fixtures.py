"""Packs the 3D padel measurements of Costa Padel 3.0 (F's own game, recorded in a browser into
build/padel3d-ref/) into the committed fixtures the checks replay:
  camera/*.json -> game/tools/fixtures/padel3d_camera.json   (check_padel3d_camera.gd)
  traces/*.json -> game/tools/fixtures/padel3d_traces/*.json (check_padel3d_sim.gd), with the
                   fields no check reads left out

Every frame keeps its time, the player and the ball (the camera's inputs); every EVERY-th frame
also keeps the recorded camera (rotation, position, fov) that the check compares against.

Usage:
    python3 -I tools/padel3d_fixtures.py [REF_DIR]   # default build/padel3d-ref
"""
import json
import pathlib
import sys

NAMES = ["Follow-844", "Follow-1440", "Broadcast-844", "Competitive-844"]
EVERY = 6
OUT = pathlib.Path("game/tools/fixtures/padel3d_camera.json")
TRACES = pathlib.Path("game/tools/fixtures/padel3d_traces")
## trace -> the fields no check reads (the frame-by-frame paths are the bulk).
DROP = {"flights": [], "feeds": ["trace"], "rallies": ["trace"], "serves": ["back", "t0", "vel", "spin"], "baseline": []}


def r(x: float, n: int = 3) -> float:
    v = round(float(x), n)
    return 0.0 if v == 0 else v


def pack(path: pathlib.Path) -> list:
    rows = []
    for i, row in enumerate(json.loads(path.read_text())["log"]):
        p = row["players"][0]
        b = row["ball"]
        out = [int(row["t"]), r(p[0]), r(p[1]), r(b[0]), r(b[1]), r(b[2])]
        if i % EVERY == 0:
            m = row["m"]
            out += [r(m[k], 5) for k in (0, 1, 2, 4, 5, 6, 8, 9, 10)] + [r(m[k]) for k in (12, 13, 14)] + [r(row["fov"])]
        rows.append(out)
    return rows


def main() -> int:
    ref = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "build/padel3d-ref")
    src = ref / "camera"
    data = {"every": EVERY, "rows": "t_ms, player x z, ball x y z [, basis x y z columns, origin, fov]"}
    for name in NAMES:
        data[name] = pack(src / f"{name}.json")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(data, separators=(",", ":")) + "\n")
    print(f"padel3d fixtures: {OUT} {OUT.stat().st_size // 1024} KB")
    TRACES.mkdir(parents=True, exist_ok=True)
    for name, drop in DROP.items():
        data = json.loads((ref / "traces" / f"{name}.json").read_text())
        for sample in data if isinstance(data, list) else []:
            for key in drop:
                sample.pop(key, None)
        out = TRACES / f"{name}.json"
        out.write_text(json.dumps(data, separators=(",", ":")) + "\n")
        print(f"padel3d fixtures: {out} {out.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())

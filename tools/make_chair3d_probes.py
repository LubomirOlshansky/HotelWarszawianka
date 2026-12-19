"""Make tools/fixtures/chair3d/probes.json from the Circle Back reference traces (never committed).

Usage:
  python3 -I tools/make_chair3d_probes.py DIR    # DIR: the unpacked Goldmen-Snacks-Reference-Traces folder

Keeps only the seven short probes (launch-brake, nitro tap/hold, kick early/good, panel centre/miss): their
setup, every input row, the player's s, x, v after each tick and the player's events. That small file lets
game/tools/check_chair3d_sim.gd replay them in CI and on a clean checkout (padel retrospective P19); the
long cups need the full folder (--traces=DIR). The file stays outside res://, so no export ships it.
"""
import csv
import json
import pathlib
import sys

PROBES = ["launch-brake", "nitro-tap", "nitro-hold", "kick-early", "kick-good", "pad-centre", "pad-miss"]


def rows(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    src = pathlib.Path(sys.argv[1])
    manifest = json.loads((src / "manifest.json").read_text())
    out = {"source": manifest["source"], "cases": []}
    for sc in manifest["scenarios"]:
        if sc["id"] not in PROBES:
            continue
        base = src / sc["id"]
        inputs = [{k: v for k, v in r.items()} for r in rows(base / "inputs.csv")]
        states = [{"tick": r["tick"], "s": r["s"], "x": r["x"], "v": r["v"]} for r in rows(base / "state.csv")]
        events = [{"tick": r["tick"], "event": r["event"]} for r in rows(base / "events.csv")]
        out["cases"].append({"id": sc["id"], "options": sc["options"], "initial": sc.get("initial", {}),
                             "result": {"finishSeconds": None}, "inputs": inputs, "states": states, "events": events})
    dest = pathlib.Path(__file__).resolve().parent / "fixtures" / "chair3d" / "probes.json"
    dest.write_text(json.dumps(out, separators=(",", ":")) + "\n")
    print("make_chair3d_probes: %d cases, %d bytes" % (len(out["cases"]), dest.stat().st_size))
    return 0


if __name__ == "__main__":
    sys.exit(main())

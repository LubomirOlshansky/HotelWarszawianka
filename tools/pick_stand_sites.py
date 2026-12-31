"""Chooses the hand-built sites that stand on their pavement instead of the lowest corner of their outline: those
where raising them takes most of the buried glass and doors out of the ground and leaves next to none in the air.

    godot --headless --path game --script res://tools/check_entrances.gd --quit-after 60000 -- --nosave --dump=A.tsv
    (the same with --stand-all --dump=B.tsv; one after the other, each takes about 10 GB)
    python3 -I tools/pick_stand_sites.py A.tsv B.tsv

A.tsv must come from an empty "sites" list. Writes game/data/stand_sites.json; bake the city afterwards.
"""
import collections
import csv
import json
import os
import sys

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "game/data/stand_sites.json")
OWN_RULE = ("sf_", "blk_", "pf_")  # street_fronts.json rows and photo fronts: fronts.gd stands them itself
DEEP = 0.3                         # m of an opening under the pavement (or over it) that a driver notices
LEAST = 3.0                        # m of such openings a site must have


def load(path):
    out = collections.defaultdict(list)
    with open(path, encoding="utf-8") as f:
        for row in csv.reader(f, delimiter="\t"):
            if row[1] != "unmeasured":
                out[row[0].split("/")[0]].append((row[1], float(row[2]), float(row[3]), float(row[4])))
    return out


def tally(rows):
    """[metres-deep x metres-wide of what is wrong, buried width, floating width, all width]."""
    bad = sum(w * min(b, 1.5) for _c, b, _f, w in rows if b > DEEP / 2)
    bad += sum(w * min(f, 1.5) for c, _b, f, w in rows if f > DEEP and c == "floating")
    return (bad, sum(w for _c, b, _f, w in rows if b > DEEP),
            sum(w for c, _b, f, w in rows if f > DEEP and c == "floating"), sum(r[3] for r in rows))


def main():
    low, high = load(sys.argv[1]), load(sys.argv[2])
    keys, before, after = [], 0.0, 0.0
    for key, rows in low.items():
        if key not in high or key.startswith(OWN_RULE):
            continue
        a, b = tally(rows), tally(high[key])
        if a[1] > LEAST and b[0] < 0.5 * a[0] and b[2] <= a[2] + 0.1 * a[3]:
            keys.append(key)
            before += a[1]
            after += b[1]
    with open(OUT, encoding="utf-8") as f:
        about = json.load(f)["_about"]
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump({"_about": about, "sites": sorted(keys)}, f, indent=0)
        f.write("\n")
    print("pick_stand_sites: %d sites, buried openings %.0f m -> %.0f m" % (len(keys), before, after))


if __name__ == "__main__":
    main()

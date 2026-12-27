"""Do two bakes of the prebuilt city hold the same city? Compares two game/tools/city_digest.gd files.

Usage: python3 -I tools/city_compare.py A.txt B.txt [--tolerance 0.002]

Prints how many saved files match, by kind, and the first ones that don't. A file matches when its
kind and every count (vertices, indices, instances, nodes) are equal and every measure (mean and root
mean square of each component) is within the tolerance, absolute or relative to its size.
A file in KNOWN may differ and is named with its reason.
Exit codes: 0 the same city, 1 they differ, 2 usage.
"""
import sys

KNOWN = {
    "sectors/s_2_0/7.res": "The Tides' irregular windows: _td_hash (landmarks/fronts.gd) blows up sin()'s last bit, "
                           "which macOS and Linux round differently, so some windows sit elsewhere",
}

def load(path: str) -> dict:
    out = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            name, kind, counts, measures = line.rstrip("\n").split("\t")
            out[name] = (kind, counts, [float(m) for m in measures.split(",") if m])
    return out


def difference(a: tuple, b: tuple, tolerance: float) -> str:
    """"" when the two match, else what differs."""
    if a[0] != b[0]:
        return "kind %s, %s" % (a[0], b[0])
    if a[1] != b[1] or len(a[2]) != len(b[2]):
        return "counts %s | %s" % (a[1][:80], b[1][:80])
    worst = max((abs(x - y) / max(1.0, abs(x), abs(y)) for x, y in zip(a[2], b[2])), default=0.0)
    # NaN compares false with everything: `not <=` catches it.
    return "" if worst <= tolerance else "measures differ by up to %.6f" % worst


def main() -> int:
    args = sys.argv[1:]
    tolerance = 0.002
    if "--tolerance" in args:
        i = args.index("--tolerance")
        tolerance = float(args[i + 1])
        del args[i:i + 2]
    if len(args) != 2:
        print(__doc__)
        return 2
    a, b = load(args[0]), load(args[1])
    kinds: dict = {}
    problems, known = [], []
    for name in sorted(set(a) | set(b)):
        kind = (a.get(name) or b[name])[0]
        why = "only in one of them" if name not in a or name not in b else difference(a[name], b[name], tolerance)
        row = kinds.setdefault(kind, [0, 0])
        row[0] += 1
        if why and name in KNOWN and name in a and name in b:
            row[1] += 1
            known.append("%s: %s" % (name, KNOWN[name]))
        elif why:
            row[1] += 1
            problems.append("%s (%s): %s" % (name, kind, why))
    for kind, (total, off) in sorted(kinds.items()):
        print("- %s: %d of %d the same" % (kind, total - off, total))
    for k in known:
        print("  - known: " + k)
    for p in problems[:25]:
        print("  - " + p)
    if len(problems) > 25:
        print("  - and %d more" % (len(problems) - 25))
    print("city_compare: %s" % ("DIFFERENT, %d files" % len(problems) if problems or not a else "OK, the same city (%d known differences)" % len(known)))
    return 1 if problems or not a else 0


if __name__ == "__main__":
    sys.exit(main())

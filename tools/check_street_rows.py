#!/usr/bin/env python3
"""Check game/data/street_rows/*.json (docs/design/street-rows.md) without the game.

    python3 -I tools/check_street_rows.py [FILE ...]

Every row stands on a wall of the map, its units fit on it in order without touching, trades and kits are known, and no
word is a real brand (game/data/brand_denylist.json). Prints one line a fault; exit 1 when there is any.
"""
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KITS = {"kamienica", "mdm", "pawilon", "interwar", "blok", "biuro"}
KINDS = {"shop", "door", "gate", "window", "garage", "poster_case"}
MAX_BLANK = 4.0
MAX_LETTERS = 12


def deny_words() -> set[str]:
    out: set[str] = set()

    def walk(v: object) -> None:
        if isinstance(v, str) and 2 < len(v) < 30:
            out.add(v.casefold())
        elif isinstance(v, list):
            for w in v:
                walk(w)
        elif isinstance(v, dict):
            for k, w in v.items():
                if not k.startswith("_"):
                    walk(w)
    walk(json.loads((ROOT / "game/data/brand_denylist.json").read_text()))
    return out


def words(row: dict) -> list[str]:
    out = [s.get("text", "") for s in row.get("signs", []) + row.get("awnings", [])]
    for u in row["units"]:
        out.append(str(u.get("name", "")))
        out.extend(u[field][1] for field in ("band", "neon", "letters") if u.get(field))
    return [w for w in out if w]


def lettering_fault(w: str, deny: set[str]) -> str:
    if w.casefold() in deny:
        return f"real brand: {w}"
    if sum(c.isalpha() for c in w) > MAX_LETTERS:
        return f"over {MAX_LETTERS} letters: {w}"
    return ""


def faults(row: dict, trades: set[str], deny: set[str]) -> list[str]:
    out = []
    length = math.dist(row["a"], row["b"])
    if abs(length - row["len"]) > 0.3:
        out.append(f"len {row['len']} but a to b is {length:.1f}")
    if row.get("kit") not in KITS:
        out.append(f"kit {row.get('kit')}")
    has_shops = any(u["k"] == "shop" for u in row["units"])
    end = 0.0
    for u in row["units"]:
        if u.get("k") not in KINDS:
            out.append(f"unit kind {u.get('k')}")
        left, right = u["at"] - u["w"] / 2, u["at"] + u["w"] / 2
        if u["w"] < 0.9 or left < max(0.249, end + 0.149) or right > length - 0.249:
            out.append(f"{u['k']} at {u['at']} (w {u['w']}) is too narrow or touches its neighbour or the wall's end")
        if has_shops and left - end > MAX_BLANK + 0.001:
            out.append(f"blank stretch {end:.2f} to {left:.2f} exceeds {MAX_BLANK:g} m")
        end = right
        if u["k"] == "shop" and u.get("trade") not in trades:
            out.append(f"trade {u.get('trade')}")
        if u["k"] == "poster_case" and u.get("sure") != "low":
            out.append(f"inferred poster case at {u['at']} needs sure: low")
    if has_shops and length - end > MAX_BLANK + 0.001:
        out.append(f"blank stretch {end:.2f} to {length:.2f} exceeds {MAX_BLANK:g} m")
    if not row["units"]:
        out.append("no units")
    for s in row.get("signs", []) + row.get("awnings", []):
        lo, hi = s.get("over") or s.get("span") or [0.0, 0.0]
        if lo > hi or lo < -0.01 or hi > length + 0.01:
            out.append(f"sign or awning {lo} to {hi} leaves the wall")
    for w in words(row):
        if fault := lettering_fault(w, deny):
            out.append(fault)
    return out


def main() -> int:
    files = [Path(a) for a in sys.argv[1:]] or sorted((ROOT / "game/data/street_rows").glob("*.json"))
    trades = json.loads((ROOT / "game/data/shopfronts.json").read_text())["trades"]
    trade_names = set(trades)
    deny = deny_words()
    bad = rows = 0
    ids: set[str] = set()
    streets: set[str] = set()
    for trade, spec in trades.items():
        names = [w for w in spec["names"] if len(w.replace(" ", "")) <= MAX_LETTERS]
        if not names:
            bad += 1
            print(f"{trade}: no short name for a street-row board")
        for w in names:
            if fault := lettering_fault(w, deny):
                bad += 1
                print(f"{trade}: {fault}")
    for f in files:
        doc = json.loads(f.read_text())
        if doc["walls"]:
            streets.add(doc["street"])
        for row in doc["walls"]:
            rows += 1
            found = faults(row, trade_names, deny)
            if row["id"] in ids:
                found.append("id used twice")
            ids.add(row["id"])
            for m in found:
                bad += 1
                print(f"{f.name} {row['id']}: {m}")
    print(f"check_street_rows: {'OK' if not bad else 'FAIL'} ({rows} walls, {len(streets)} streets, {bad} faults)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

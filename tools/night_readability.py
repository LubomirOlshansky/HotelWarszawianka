#!/usr/bin/env python3
"""Night readability guard (N3, lighting review 2026-12-13): compares night shots before and after
a lighting change so the night never gets darker by accident.

Usage:
    python3 -I tools/night_readability.py BEFORE_DIR AFTER_DIR [--floor=0.06]
    python3 -I tools/night_readability.py DIR            (just print the numbers)

Both folders hold PNG shots with the same names (e.g. tools/shots.sh --set=rondo_rain_night, or a
--grade-sweep set at fixed spots). For each shot it prints the displayed luma (sRGB, Rec. 709
weights) at the 10th percentile ("the darkest tenth": the road between two lamps, the unlit side
streets), the median, and the 95th (the lamps), plus pool:gap = p95 / p10.

It fails (exit 1) when, in any shot, the after's darkest tenth is more than 0.5 points below the
before's, or below --floor=F when given (e.g. 0.06 for a road-only crop; a whole frame with river
water or a ghosted tower holds legitimately black pixels, so there is no floor by default). It reads PNGs with the standard library only (8-bit RGB or RGBA, not interlaced).
"""
import struct
import sys
import zlib
from pathlib import Path


def read_png(path: Path) -> tuple[int, int, int, bytes]:
    """Width, height, channels and the raw unfiltered pixel rows of an 8-bit RGB(A) PNG."""
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path}: not a PNG")
    pos, idat, w, h, ch = 8, b"", 0, 0, 0
    while pos < len(data):
        length, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + length]
        if kind == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
            if depth != 8 or ctype not in (2, 6) or interlace:
                raise ValueError(f"{path}: only 8-bit RGB/RGBA, not interlaced")
            ch = 3 if ctype == 2 else 4
        elif kind == b"IDAT":
            idat += body
        pos += 12 + length
    raw = zlib.decompress(idat)
    stride = w * ch
    out = bytearray(h * stride)
    prev = bytearray(stride)
    for y in range(h):
        f = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for x in range(stride):
            a = line[x - ch] if x >= ch else 0
            b = prev[x]
            c = prev[x - ch] if x >= ch else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c))) & 255
        out[y * stride:(y + 1) * stride] = line
        prev = line
    return w, h, ch, bytes(out)


def stats(path: Path) -> dict[str, float]:
    """p10, p50, p95 of the displayed luma (0..1), every 2nd pixel of every 2nd row."""
    w, h, ch, px = read_png(path)
    hist = [0] * 256
    for y in range(0, h, 2):
        row = y * w * ch
        for x in range(0, w, 2):
            i = row + x * ch
            hist[(px[i] * 2126 + px[i + 1] * 7152 + px[i + 2] * 722) // 10000] += 1
    total = sum(hist)

    def pct(q: float) -> float:
        acc = 0
        for v, n in enumerate(hist):
            acc += n
            if acc >= q * total:
                return v / 255.0
        return 1.0

    p10, p50, p95 = pct(0.10), pct(0.50), pct(0.95)
    return {"p10": p10, "p50": p50, "p95": p95, "pool_gap": p95 / max(p10, 1 / 255)}


def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    floor = 0.0
    for a in sys.argv[1:]:
        if a.startswith("--floor="):
            floor = float(a.split("=", 1)[1])
    if not args or len(args) > 2:
        print(__doc__)
        return 2
    before = Path(args[0])
    after = Path(args[1]) if len(args) == 2 else None
    problems = []
    for shot in sorted(before.glob("*.png")):
        b = stats(shot)
        line = f"{shot.stem:32s} p10 {b['p10']:5.1%}  p50 {b['p50']:5.1%}  p95 {b['p95']:5.1%}  pool:gap {b['pool_gap']:4.1f}"
        if after is not None:
            other = after / shot.name
            if not other.exists():
                problems.append(f"{shot.name}: no after shot")
                continue
            a = stats(other)
            line += f"   ->  p10 {a['p10']:5.1%}  p50 {a['p50']:5.1%}  p95 {a['p95']:5.1%}  pool:gap {a['pool_gap']:4.1f}"
            if a["p10"] < b["p10"] - 0.005:
                problems.append(f"{shot.name}: the darkest tenth got darker ({b['p10']:.1%} -> {a['p10']:.1%})")
            if floor > 0.0 and a["p10"] < floor:
                problems.append(f"{shot.name}: darkest tenth {a['p10']:.1%} under the {floor:.0%} floor")
        print(line)
    for p in problems:
        print("  " + p)
    if after is None:
        return 0
    print("night_readability: " + ("OK" if not problems else "FAIL"))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Draw the leaf cluster used by every tree and bush of the 3D padel venues.

Usage: python3 tools/make_padel3d_leaves.py game/art/padel3d/leaves.png
Pillow is required. Also writes the DDS used in-game, with a custom alpha mip chain.
"""
import sys, math, random, struct
from pathlib import Path
from PIL import Image, ImageDraw
r = random.Random(5); N = 1024; im = Image.new('RGBA', (N, N), (70, 70, 70, 0))
d = ImageDraw.Draw(im)
def leaf(x, y, l, a, g):
    w = l * r.uniform(.34, .46); pts = []
    for k in range(9): t = k / 8; pts.append((t * l, -math.sin(math.pi * t ** .8) * w / 2))
    for k in range(8, -1, -1): t = k / 8; pts.append((t * l, math.sin(math.pi * t ** .8) * w / 2))
    c, s = math.cos(a), math.sin(a); q = [(x + c * u - s * v, y + s * u + c * v) for u, v in pts]
    d.polygon(q, fill=(g, g, g, 255)); d.polygon([*q[:9], (x, y)], fill=(min(255, int(g * 1.14)),) * 3 + (255,))
for i in range(330):
    f = i / 330; a = r.uniform(0, 2 * math.pi); rad = (r.random() ** .6) * N * .40 * (1.0 if r.random() < .8 else 1.12)
    x, y = N / 2 + math.cos(a) * rad, N / 2 + math.sin(a) * rad
    leaf(x, y, r.uniform(62, 105), a + r.uniform(-1.1, 1.1), int(95 + 130 * f * r.uniform(.75, 1)))
base = im.resize((256, 256), Image.Resampling.LANCZOS)
source = Path(sys.argv[1])
base.save(source, optimize=True)

CUTOFFS = (0.38, 0.42, 0.46)


def coverage(alpha, cutoff):
    # Estimate alpha-tested area with the same spatial filter as the leaf shader.
    linear = alpha.resize((512, 512), Image.Resampling.BILINEAR)
    return sum(linear.histogram()[math.ceil(255 * cutoff):]) / (512 * 512)


def preserve_coverage(alpha, target):
    if alpha.width == 1:
        # A constant texel cannot represent a fractional cutout. Use the closest coverage.
        return Image.new("L", (1, 1), 255 if target >= .5 else 0)
    lo, hi = 0.0, 4.0
    best = alpha
    error = abs(coverage(alpha, .42) - target)
    for _ in range(14):
        mid = (lo + hi) * .5
        scaled = alpha.point([min(255, round(value * mid)) for value in range(256)])
        cov = coverage(scaled, .42)
        if abs(cov - target) < error:
            best, error = scaled, abs(cov - target)
        if cov < target:
            lo = mid
        else:
            hi = mid
    return best


levels = [base]
target = coverage(base.getchannel("A"), .42)
print("size  conventional coverage (0.38 / 0.42 / 0.46)  corrected coverage")
for size in (256, 128, 64, 32, 16, 8, 4, 2, 1):
    mip = base.resize((size, size), Image.Resampling.BOX)
    alpha = mip.getchannel("A")
    corrected = preserve_coverage(alpha, target) if size != 256 else alpha
    print(f"{size:4}", *(f"{100 * coverage(alpha, c):5.1f}%" for c in CUTOFFS),
          "      ", *(f"{100 * coverage(corrected, c):5.1f}%" for c in CUTOFFS))
    if size != 256:
        mip.putalpha(corrected)
        levels.append(mip)

# Standard uncompressed 32-bit DDS, little-endian BGRA with the full mip chain.
header = [124, 0x2100F, 256, 256, 256 * 4, 0, len(levels), *([0] * 11),
          32, 0x41, 0, 32, 0x00FF0000, 0x0000FF00, 0x000000FF, 0xFF000000,
          0x401008, 0, 0, 0, 0]
source.with_suffix(".dds").write_bytes(b"DDS " + struct.pack("<31I", *header)
                                      + b"".join(level.tobytes("raw", "BGRA") for level in levels))

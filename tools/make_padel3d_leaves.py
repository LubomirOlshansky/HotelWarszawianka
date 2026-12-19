#!/usr/bin/env python3
"""Draw the leaf cluster used by every tree and bush of the 3D padel venues.

Usage: python3 tools/make_padel3d_leaves.py game/art/padel3d/leaves.png   (needs Pillow; fixed seed)
"""
import sys, math, random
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
box = im.getbbox(); print(box)
im.resize((256, 256), Image.LANCZOS).save(sys.argv[1], optimize=True)

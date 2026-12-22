"""Writes calm.cube: turns bright yellow walls down to a dim amber, softens white glow, and leaves the
red car and the dark blues alone. Used by a cut with "lut": "calm.cube". usage: python3 -I make_lut.py [strength]"""
import os, sys
K = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0; N = 33
def sm(a, b, x):
    t = min(1, max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
out = [f"LUT_3D_SIZE {N}"]
for b in range(N):
    for g in range(N):
        for r in range(N):
            c = [r / (N - 1), g / (N - 1), b / (N - 1)]; R, G, B = c
            lum = .3 * R + .59 * G + .11 * B
            low = lum if lum < .2 else .2 + (lum - .2) * (1 - .6 * K)      # highlights pressed down
            warm = sm(.0, .12, min(R, G) - B) * (1 - sm(.02, .12, G - R)) * (1 - sm(.3, .5, R - G))
            soft = [v * low / lum if lum else 0 for v in c]                # same hue, dimmer
            tint = [low * k for k in (1.15, .97, .74)]                     # every warm wall: one dim amber
            w = .75 * warm
            out.append("%.5f %.5f %.5f" % tuple(min(1, a * (1 - w) + t * w) for a, t in zip(soft, tint)))
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "calm.cube"), "w").write("\n".join(out) + "\n")

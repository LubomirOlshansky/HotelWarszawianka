"""The rink from above, one still frame (F, 2 Jan): python3 -I shots.py > shots.json."""
import json, math
C = (-806.5, -1745.5); HIT = 1.2; TH = 100.0; R = 10.2; FAST = -6.0
def at(r, deg): a = math.radians(deg); return [C[0] + math.cos(a) * r, C[1] + math.sin(a) * r]
pins = []
for k, (dr, dd) in enumerate([(0, 0), (-0.8, -5), (0.8, -5), (-1.5, -10), (0, -10), (1.5, -10), (-0.7, -15), (0.9, -15), (0, -20), (-1.6, -20), (1.6, -20), (0, 5)]):
    x, z = at(R + dr, TH + dd)
    a = math.radians(TH + dd)  # they face the way the boar comes from
    pins.append([x, z, -math.sin(a), math.cos(a), round(-dd / 5 * 0.07, 2)])
a = math.radians(TH)
S = [{"name": "top", "secs": 12, "n": 300, "from": 0, "cam": "game", "way": [[-806, 1, -1760], [-805, 1, -1760]], "floor": [-806, -1745], "focus": [-806, -1745],
    "rink": 1, "warm": 150, "skates": 1, "size": 2.1, "lens": 0, "partners": True, "room": 0.6, "kids": [[3, -2, 0, 1, 0], [4, 2, 0, 1, 0], [5, 0, 0, 1, 0]],
    # the mother goes the wrong way and fast; the three small ones hang on behind one skater
    "ring": [[R, TH + math.degrees(HIT * -FAST / R), FAST, 2.1], [13.2, 83, 5.5, 2.0], [13.2, 73, 5.5, 2.0], [13.2, 63, 5.5, 2.0]],
    "chain": [13.2, 150, 5.5, 10, 0.95], "down_for": 2.2,
    "herd": [{"r": 8.5, "a0": 20, "v": 2.1, "size": 1.6}, {"r": 8.5, "a0": 150, "v": 2.1, "size": 1.7},
             {"r": 11.9, "a0": 230, "v": 3.2, "size": 1.7}, {"r": 11.9, "a0": 100, "v": 3.2, "size": 1.6},
             {"r": 11.9, "a0": 340, "v": 3.2, "size": 1.6}, {"r": 12.9, "a0": 40, "v": 3.9, "size": 1.7},
             {"r": 10.2, "a0": 300, "v": 2.6, "size": 1.6},
             {"r": 6.6, "a0": 270, "v": 0.0, "size": 2.0, "young": True, "spin": 7.0}],
    "boost": 1.4, "burst": 1.0, "pin_size": 1.1, "pins": pins, "hit": HIT, "hit_at": at(R, TH - 6), "push": [math.sin(a), -math.cos(a)]}]
print(json.dumps(S))

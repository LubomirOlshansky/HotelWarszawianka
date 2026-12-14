"""ŚPISZ? / MY NIE — Astra 6.3. Print the entire lighting take as JSON.

Each row is one physical storey, columns read left to right in F's camera.
Percentages are linear. The first six rows carry type, the seventh is spare.
"""
import json
from math import floor

F = (27, 5)
NEIGHBOUR = (26, 4)

# Starting column, then one line per row, from the roof down.
QUESTION = [
    (1,  "...# .##. #... .##. ...# ###."),
    (6,  ".... ###. #..# ###. #... #..."),
    (11, "... ### .#. .#. .#. ###"),
    (15, ".... .### #... .##. ...# ###."),
    (20, "..... ##### ...#. ..#.. .#... #####"),
    (26, ".... ###. ...# .##. .... .#.."),
]
ANSWER = [
    (1,  "..... #...# ##.## #.#.# #...# #...#"),
    (7,  "..... #...# .#.#. ..#.. ..#.. ..#.."),
    (15, "..... #...# ##..# #.#.# #..## #...#"),
    (21, "... ### .#. .#. .#. ###"),
    (25, ".... #### #... ###. #... ####"),
]


def type_mask(glyphs):
    return {(x+j, r) for x, glyph in glyphs for r, row in enumerate(glyph.split())
            for j, pixel in enumerate(row) if pixel == '#'}


Q, R = type_mask(QUESTION), type_mask(ANSWER)


def clip(x):
    return min(1., max(0., x))


def tri(x):
    return clip(1 - abs(x))


def ramp(f, start, end):
    return clip((f-start) / (end-start))


def curve(f, *points):
    for (a, l), (b, h) in zip(points, points[1:]):
        if f <= b:
            return l + (h-l)*ramp(f, a, b)
    return points[-1][1]


def founder(f):
    return curve(f, (0, 92), (14, 84), (59, 35), (74, 35), (75, 100),
                 (89, 86), (149, 86), (164, 94), (209, 94), (210, 100),
                 (269, 100), (284, 80), (285, 80), (297, 92), (299, 92))


def home(f, x, r):
    if (x, r) == NEIGHBOUR and f >= 90:
        return curve(f, (90, 88), (101, 63))
    for j, p in enumerate(((28, 5), (26, 5), (27, 3), (25, 4))):
        if (x, r) == p and f >= 105 + 2*j:
            return 61
    if r == 4 and 17 <= x <= 24 and f >= 120 + (24-x)*2:
        return 54
    if 17 <= x <= 30 and r in (2, 3, 5) and (x+3*r) % 5 < 2:
        if f >= 135 + (7*x+3*r) % 15:
            return 48
    return 0


def window(f, a, x, r):
    if a and (x, r) == F:
        return founder(f)
    if r == 6:
        # Two small islands under the margins. A gutter below the type.
        if 240 <= f < 255:
            if a and 31 <= x <= 31 + (f-240)//5:
                return 26
            if not a and (x == 0 or (x == 29 and f >= 248)):
                return 21
        return 0
    if f < 60:
        if a:
            return 0
        off = [15, 30, 39, 45, 35, 21][r] + (7*x+3*r) % (10 if r == 3 else 5)
        return curve(f, (0, 100), (14, 81), (45, 49), (59, 0)) * (1-ramp(f, off, off+5))
    if f < 150:
        return home(f, x, r) if a else 0
    if f < 195:
        if a:
            v = home(f, x, r)
            if f >= 150 and r == 3 and 28 <= x <= 33 and f >= 150 + x-28:
                v = max(v, 66)
            if f >= 165:
                v = max(v, 78*tri((x - 33*ramp(f, 165, 179))/9))
            return v * (1-.56*ramp(f, 179, 194))
        if f < 180:
            return 62 if r == 3 and x < 7 and f >= 158+x else 0
        return max(27 if r == 3 and x < 7 else 0,
                   82*tri((x - 29*(1-abs(f-187)/7))/9))
    if f < 210:
        # Clear the future letters first. Retain the pinprick.
        stop = 198 if (x, r) in (Q if a else R) else 204+(x+r) % 4
        return window(194, a, x, r) * (1-ramp(f, 194, stop))
    if f < 255:
        if a:
            return 88 if (x, r) in Q else 0
        return 92 if f >= 225 and (x, r) in R else 0
    if f < 270:
        u = (f-255)/14
        return (1-.57*u)*(21+67*tri((r-min(5, .4*(f-255)))/1.55))
    if f < 285:
        d = (abs((x if a else x+39)-27) + 2*(5-r))/51
        return window(269, a, x, r) * clip(7*(1-d-(f-270)/14))
    if not a and r == 5 and x < 6:
        return 32*ramp(f, 285+2*x, 289+2*x)
    return 0


def hotel(f, i):
    if f < 60:
        return curve(f, (0, 100), (29, 76), (59, 0)) * clip(27-i-(f-30))
    if f < 135:
        return 0
    if f < 180:
        return curve(f, (135, 54), (149, 30)) if i == 0 else 0
    if f < 210:
        return curve(f, (180, 39), (195, 64), (209, 28)) * clip(1+(f-180)*1.5-i)
    if f < 225:
        return 14 if i < 6 else 0
    if f < 240:
        return 48 if i < 12 else 0
    if f < 255:
        return 56 if i < (15, 19, 23, 27)[(f-240)*4//15] else 0
    if f < 270:
        return (1-.36*(f-255)/14)*(56+37*tri((i-26*(269-f)/14)/7))
    if f < 285:
        return hotel(269, i) * clip(27-i-2*(f-270))
    return 25*ramp(f, 286+i, 299) if i < 8 else 0


def museum(f):
    lower = curve(f, (0, 100), (29, 76), (59, 0), (149, 0), (150, 28),
                  (179, 39), (195, 65), (209, 42), (210, 14), (224, 14),
                  (225, 26), (254, 26), (255, 82), (269, 48), (284, 0),
                  (285, 0), (299, 24))
    upper = curve(f, (0, 100), (29, 66), (55, 0), (179, 0), (195, 41),
                  (209, 24), (210, 6), (224, 6), (225, 14), (254, 14),
                  (255, 74), (269, 28), (282, 0), (291, 0), (299, 11))
    return [lower, upper]


def lamp(f, j):
    v = curve(f, (0, 100), (14, 62), (29, 36), (59, 10), (164, 10),
              (179, 26), (195, 36), (209, 36), (210, 14), (224, 14),
              (225, 22), (254, 22), (255, 86), (269, 43), (284, 10),
              (285, 10), (299, 28))
    if 15 <= f < 33:
        v += 31*tri((f-17-3*min(j, 8-j))/3)
    if 105 <= f < 165 and (j == 2 or (j in (1, 3) and f >= 120)):
        v += 30 if j == 2 else 22
    if 165 <= f < 195:
        v += 41*tri((f-166-3*j)/5)
    return v


# Stone answers twice. Attack on the beat, then release into the next room.
# At 210 the body stays dark. The hands are the last thing awake.
PALACE = [(100, 45), (83, 38), (65, 26), (48, 8), (8, 8),
          (13, 8), (30, 11), (36, 15), (43, 18), (50, 20),
          (61, 23), (69, 29), (82, 36), (93, 0), (0, 0),
          (96, 48), (76, 38), (100, 57), (45, 9), (9, 30)]


def palace(f):
    attack, end = PALACE[f//15]
    return curve(f % 15, (0, attack), (2, attack), (12, end), (14, end))


def frame(f):
    f %= 300

    def pct(v):
        assert 0 <= v <= 100
        return floor(v+.5)

    def block(a, width):
        return [[pct(window(f, a, x, r)) for x in range(width)] for r in range(7)]

    return dict(f=f, a=block(True, 34), b=block(False, 30),
                hotel=[pct(hotel(f, i)) for i in range(27)],
                warm=225 <= f < 255, msn=list(map(pct, museum(f))),
                lamps=[pct(lamp(f, j)) for j in range(9)], palace=pct(palace(f)))


def validate(take):
    def lit(f, k, rows=7):
        return {(x, r) for r, row in enumerate(take[f][k][:rows])
                for x, v in enumerate(row) if v}

    assert F in Q and frame(300) == take[0]
    assert take[299]['a'] == take[0]['a']
    assert all(d['a'][5][27] >= 35 for d in take)
    assert [d['palace'] for d in take[::15]] == [a for a, _ in PALACE]
    assert all(d['palace'] == 0 for d in take[207:225])
    for f in range(60, 90):
        assert lit(f, 'a') == {F} and not lit(f, 'b')
    assert lit(90, 'a') == {F, NEIGHBOUR} and len(lit(111, 'a')) == 6
    for f in range(90, 165):
        assert lit(f-1, 'a') <= lit(f, 'a')
    for f in range(207, 210):
        assert lit(f, 'a') == {F} and not lit(f, 'b')
    for f in range(210, 255):
        assert lit(f, 'a', 6) == Q
        assert lit(f, 'b', 6) == (R if f >= 225 else set())
    assert all(lit(f, 'a') == {F} for f in range(285, 300))


if __name__ == '__main__':
    frames = [frame(f) for f in range(300)]
    validate(frames)
    print(json.dumps(frames, separators=(',', ':')))

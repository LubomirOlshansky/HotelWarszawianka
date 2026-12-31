"""Generate the summer cast and camera path for Towarowa's Warsaw 20XX reel.

    python3 -I tools/reel_streets/towarowa_2028.py game/data/still_reels/towarowa_2028.json
    python3 -I tools/reel_streets/towarowa_2028.py CAST.json --camera-out shots.json

The cast includes the camera path that still_place.py uses. The optional
camera file is for the separate camera runner used in the draft.
"""

import argparse
import itertools
import json
import math
import random
from pathlib import Path

O = (-2635.5, 470.0)
S = (0.32, 0.9474)
T = (0.9474, -0.32)
G = 12.6  # Ground level used to pose the rooftop action in draft 4.
LOW = G + 84.35
RED = G + 108.65
FACE = 116.2  # heading that looks into the camera
END = 13.0  # the film is half of the rig's loop, and everything repeats after END: the last picture runs into the first
rnd = random.Random(7)


def world_point(s, t):
    """A point on the Towarowa 22 site's grid in landmarks/towarowa.gd."""
    return O[0] + S[0] * s + T[0] * t, O[1] + S[1] * s + T[1] * t


def stretch_opening(t):
    """Double the first second of the original 12 s story to give the wide view more time."""
    return t if t <= 0 else min(2 * t, t + 1.0)


def late(keys):
    return [[round(stretch_opening(k[0]), 3), *k[1:]] for k in keys]


roads, movers, cast = {}, [], []


def ease(u):
    u = max(0.0, min(1.0, u))
    return u * u * (3 - 2 * u)


def way(keys, t):
    """Catmull-Rom through [second, x, z, y]."""
    if t <= keys[0][0]:
        return keys[0][1:]
    for i in range(len(keys) - 1):
        a, b = keys[i], keys[i + 1]
        if t <= b[0]:
            p0 = keys[max(i - 1, 0)]
            p3 = keys[min(i + 2, len(keys) - 1)]
            h = b[0] - a[0]
            u = (t - a[0]) / h
            out = []
            for k in (1, 2, 3):
                ma = (b[k] - p0[k]) / max(b[0] - p0[0], 0.01) * h
                mb = (p3[k] - a[k]) / max(p3[0] - a[0], 0.01) * h
                if i == 0:
                    ma = 0.0
                out.append(
                    (2 * u**3 - 3 * u * u + 1) * a[k]
                    + (u**3 - 2 * u * u + u) * ma
                    + (-2 * u**3 + 3 * u * u) * b[k]
                    + (u**3 - u * u) * mb
                )
            return out
    return keys[-1][1:]


def fly(id, mesh, keys, head0, step=0.1, bank=True, head1=None, **more):
    """A figure in the air: dense linear keys, its nose along its way."""
    ks = []
    head = head0
    t = 0.0
    while t <= END + 0.5:
        p = way(keys, t)
        q = way(keys, t + 0.15)
        r = way(keys, t - 0.15)
        dx, dz = q[0] - r[0], q[1] - r[1]
        v = math.hypot(dx, dz) / 0.3
        if v > 0.8:
            want = math.degrees(math.atan2(dx, -dz))
            d = (want - head + 180) % 360 - 180
            head += d * min(1.0, step * 4.0 * min(v / 4, 1.5))
        if head1 and t > head1[0]:
            head += ((head1[2] - head + 180) % 360 - 180) * min(1.0, (t - head1[0]) / (head1[1] - head1[0]))
        climb = (q[2] - r[2]) / 0.3
        lean = max(-14, min(18, -climb * 1.1 + v * 0.35)) if bank else 0.0  # nose down as it speeds up
        ks.append([round(t, 2), round(p[0], 2), round(p[1], 2), round(head, 1), round(lean, 1), round(p[2], 2)])
        t += step
    cast.append(dict(id=id, mesh=mesh, y=0.0, keys=ks, linear=True, air=True, **more))


def stand(id, mesh, s, t, y, head, **more):
    x, z = world_point(s, t)
    cast.append(dict(id=id, mesh=mesh, y=round(y, 2), keys=[[0, round(x, 2), round(z, 2), head, 0, 0]], **more))


# 1. The TESŁO leaves the garden roof, its charger still on the cable.
PAD = (16.0, 79.0)
x, z = world_point(*PAD)
u0 = LOW + 0.35


def flight_point(s, t, y):
    x, z = world_point(s, t)
    return [round(x, 2), round(z, 2), G + y]


stand("pad", "pad", *PAD, LOW, FACE - 90)
flight = [
    [0.0, x, z, u0 + 0.2],
    [0.25, x, z, u0 + 0.9],
    [1.0, x, z, u0 + 5.6],
    [1.7, x + 0.3, z, u0 + 7.6],
    [2.3, x + 0.4, z, u0 + 10.5],
    [2.8, *flight_point(24, 80, 110)],
    [3.5, *flight_point(50, 80, 131)],
    [4.2, *flight_point(84, 88, 131)],
    [5.0, *flight_point(126, 100, 122)],
    [5.9, *flight_point(172, 70, 84)],
    [6.8, *flight_point(168, 24, 46)],
    [7.6, *flight_point(134, 6, 27)],
    [8.4, *flight_point(104, -3, 23)],
    [9.1, *flight_point(74, -11, 24)],
    [9.9, *flight_point(30, -6, 66)],
    [10.6, *flight_point(8, 44, 106)],
    [11.2, x - 0.5, z - 0.5, u0 + 8.5],
    [11.7, x, z, u0 + 1.6],
    [12.0, x, z, u0 + 0.2],
    [12.6, x, z, u0 + 0.2],
]
flight = late(flight)
fly("teslo", "teslo_fly", flight, 296.0, scale=1.9, head1=(11.9, 12.8, 296.0))
cx, cz = world_point(16.0, 86.3)
lag = lambda t: way(flight, t - 0.28)
ck = []
t = 0.0
while t <= END + 0.5:
    p = lag(t)
    sw = math.sin(t * 3.1) * 0.9
    hang = [p[0] + sw, p[1] + sw * 0.6, p[2] - 5.6]
    k = ease((t - 2.75) / 0.4) * (1 - ease((t - 12.1) / 0.6))
    ck.append(
        [
            round(t, 2),
            round(cx + (hang[0] - cx) * k, 2),
            round(cz + (hang[1] - cz) * k, 2),
            round(FACE + math.sin(t * 2) * 40 * k, 1),
            round(16 * math.sin(t * 3.1 + 1) * k, 1),
            round(LOW + ((max(hang[2], LOW) if t < 4.1 or t > 11.8 else hang[2]) - LOW) * k, 2),
        ]
    )
    t += 0.1
cast.append(
    {"id": "charger", "mesh": "charger", "y": 0.0, "keys": ck, "linear": True, "air": True, "scale": 1.8}
)
cast.append({"id": "cable", "mesh": "rope", "link": ["teslo", "charger"]})
# Its owner, arms up, and two neighbours on deckchairs who have seen worse.
ox, oz = world_point(11.5, 85.0)
px, pz = world_point(13.6, 83.5)
cast.append(
    {
        "id": "owner",
        "mesh": "toaster",
        "y": round(LOW + 0.1, 2),
        "scale": 1.7,
        "paint": "#e8483c",
        "keys": late(
            [
                [0, ox, oz, 60, 0, 0],
                [1.8, ox, oz, 60, 0, 0],
                [2.6, px, pz, 40, -6, 0],
                [2.8, px, pz, 40, 0, 0.5],
                [3.0, px, pz, 40, 0, 0],
                [3.2, px, pz, 40, 0, 0.5],
                [3.4, px, pz, 40, 0, 0],
                [10.8, px, pz, 40, 0, 0],
                [11.7, ox, oz, 60, 0, 0],
                [24, ox, oz, 60, 0, 0],
            ]
        ),
    }
)
for i, (s, t, c) in enumerate([(23.3, 84.5, "#2a62d1"), (23.6, 87.5, "#f2c12e")]):
    stand(f"deck{i}", "deckchair_taken", s, t, LOW, FACE + (-12 if i else 8), scale=1.7, paint=c)

# 2. The boars' queue for the flying taxi.
DRAFT_TAXI_PAD = (98.5, 77.0)
TAXI_PAD = (97.5, 78.0)
stand("rpad", "pad", *TAXI_PAD, RED, FACE - 90, scale=0.95)
stand("stop", "taxi_stop", 94.6, 70.0, RED, FACE, scale=1.05)
QUEUE = [
    ("boar", 97.2, 89.6, 2.2, "sit"),
    ("piglet", 100.9, 91.6, 2.2, "graze"),
    ("boar", 97.0, 94.2, 2.2, "sit"),
    ("piglet", 100.4, 97.2, 2.2, "sit"),
    ("boar", 96.6, 98.8, 2.2, "sit"),
]
for i, (m, s, t, sc, pose) in enumerate(QUEUE):
    stand(f"boar{i}", m, s, t, RED, 251 + (i * 37 % 30) - 15, scale=sc, pose=pose)
for i, (s, t, c) in enumerate([(100.6, 88.4, "#d8332e"), (100.2, 94.6, "#2a62d1")]):
    stand(f"case{i}", "suitcase", s, t, RED, 100 + 30 * i, scale=2.0, paint=c)
draft_landing = flight_point(*DRAFT_TAXI_PAD, 109.1)
p0, p1 = world_point(97.6, 86.4), world_point(98.0, 81.6)
roads["boar"] = {
    "y": "ground",
    "pts": [round(v, 2) for v in (*p0, 0, (p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, 0, *p1, 0)],
}
# The first boar stays through the take and leaves before the next copy enters.
movers.append(
    {
        "id": "first",
        "mesh": "boar",
        "road": "boar",
        "start": 0.0,
        "wait": [5.9, 18.0],
        "speed": [[0, 3.4]],
        "up": round(RED - G, 2),
        "scale": 2.2,
    }
)
P = flight_point(176, 60, 168)
fly(
    "flytaxi",
    "fly_taxi",
    late(
        [
            [-1, *flight_point(176, 110, 172)],
            [0, *P],
            [1.6, *flight_point(152, 24, 156)],
            [3.3, *flight_point(108, 54, 126)],
            [4.1, *draft_landing[:2], draft_landing[2] + 4.5],
            [4.7, *draft_landing],
            [8.3, *draft_landing],
            [9.0, *draft_landing[:2], draft_landing[2] + 6],
            [10.4, *flight_point(140, 130, 150)],
            [12, *P],
            [13, *flight_point(152, 24, 156)],
        ]
    ),
    230.0,
    scale=1.75,
)

# Slide the short landing and lift-off with the pad to clear the garden pine in
# front of the wheel. Preserve the approved flight's heading, height and timing.
taxi_x, taxi_z = world_point(*TAXI_PAD)
for key in cast[-1]["keys"]:
    second = key[0]
    blend = ease((second - 4.3) / 0.8) * (1 - ease((second - 10.0) / 1.0))
    key[1] = round(key[1] + (taxi_x - draft_landing[0]) * blend, 2)
    key[2] = round(key[2] + (taxi_z - draft_landing[1]) * blend, 2)

# 3. A kebab for the eleventh floor.
WIN = (155.6, 90.0)
wy = G + 5 + 3.35 * 17 + 0.3
stand("balcony", "balcony", 154.0, WIN[1], wy, 161.3)
stand("clerk", "toaster", WIN[0] + 0.2, WIN[1], wy, 161.3, scale=1.7, paint="#ff7a2f")
Q = flight_point(250, 130, 60)
d1 = [
    [0, *Q],
    [4.4, *flight_point(190, 112, 54)],
    [5.8, *flight_point(168, 95, 66)],
    [6.4, *flight_point(162.0, 90, (wy - G) + 4.0)],
    [7.3, *flight_point(161.8, 90, (wy - G) + 3.9)],
    [8.3, *flight_point(174, 98, 76)],
    [9.6, *flight_point(204, 70, 84)],
    [12, *Q],
    [13, *Q],
]
fly("drone", "drone", late(d1), 161.0, bank=False, scale=2.0)
kb = [[k[0], k[1], k[2], k[3], k[4], round(k[5] - 0.9, 2)] for k in cast[-1]["keys"]]
HX, HT = 0.9, -0.9  # the raised hand
hand = [round(v, 2) for v in (*world_point(WIN[0] + HX, WIN[1] + HT), wy + 3.4)]


def pass_on(k):  # half a second from the drone to the hand
    u = ease((k[0] - 7.6) / 0.5) if k[0] < 12.95 else 0.0
    return (
        [
            k[0],
            *[round(k[i] + (hand[i - 1] - k[i]) * u, 2) for i in (1, 2)],
            161,
            0,
            round(k[5] + (hand[2] - k[5]) * u, 2),
        ]
        if u
        else k
    )


kb = [pass_on(k) for k in kb]
cast.append(
    {"id": "kebab", "mesh": "kebab_drop", "y": 0.0, "keys": kb, "linear": True, "air": True, "scale": 1.6}
)

# 4. Towarowa stands still, both ways, as ever.
NORTH = [
    (-2514.5, 706.1),
    (-2548.9, 642.9),
    (-2563.9, 614.4),
    (-2600.7, 543.1),
    (-2620.2, 507.5),
    (-2634.2, 480.0),
    (-2645.0, 452.0),
]
SOUTH = [
    (-2682.0, 478.0),
    (-2672.1, 491.3),
    (-2663.9, 505.1),
    (-2645.5, 539.0),
    (-2602.5, 618.4),
    (-2574.5, 671.1),
    (-2547.1, 722.1),
    (-2536.6, 738.5),
]


def cum(p):
    c = [0.0]
    for a, b in itertools.pairwise(p):
        c.append(c[-1] + math.dist(a, b))
    return c


SHOW = [
    "bawarka",
    "golas",
    "kombiak",
    "kompakt",
    "nowa",
    "paszat",
    "suvik",
    "sedanik",
    "miejski",
    "maluch",
    "minik",
    "terenowka",
    "limuzyna",
    "mjata",
    "duzy",
    "kwadrat",
    "mecenas",
    "rauta",
]
SKY = [
    "#f2f3f2",
    "#f2f3f2",
    "#b9c0c6",
    "#23272d",
    "#6b747c",
    "#27508f",
    "#a3272c",
    "#3c5246",
]  # the colours electric cars are sold in
last = [None] * 4


def car(lane):
    while True:
        m = rnd.choice(SHOW)
        if m not in last:
            last[lane] = m
            return m


n = 0


def on(line, c, s, off):
    i = max(j for j in range(len(c) - 1) if c[j] <= s)
    a, b = line[i], line[i + 1]
    L = c[i + 1] - c[i]
    u = (s - c[i]) / L
    dx, dz = (b[0] - a[0]) / L, (b[1] - a[1]) / L
    # the turn is shared between two stretches, so nobody stands across the lane
    if i + 2 < len(line) and u > 0.5:
        k = line[i + 2]
        m = math.dist(b, k)
        w = u - 0.5
        dx, dz = dx * (1 - w) + (k[0] - b[0]) / m * w, dz * (1 - w) + (k[1] - b[1]) / m * w
    m = math.hypot(dx, dz)
    dx, dz = dx / m, dz / m
    return (
        round(a[0] + (b[0] - a[0]) * u - dz * off, 2),
        round(a[1] + (b[1] - a[1]) * u + dx * off, 2),
        round(math.degrees(math.atan2(dx, -dz)), 1),
    )


for line, lanes in ((NORTH, [-3.25, 0.0, 3.25]), (SOUTH, [-4.9, -1.6, 1.6, 4.9])):
    c = cum(line)
    for li, off in enumerate(lanes):
        at = 4.0 + rnd.random() * 4
        while at < c[-1] - 12:
            kind = rnd.random()
            long = 6.4 + rnd.random() * 1.3
            m = {"id": f"jam{n}", "y": "ground"}
            n += 1
            if kind < 0.05:
                m.update(mesh="van", livery=rnd.randint(1, 5), shape=1, paint="#ffffff")
                long += 1.6
            elif kind < 0.10:
                m.update(mesh="taxi")
            elif kind < 0.33:
                m.update(mesh=rnd.choice(["city_sedan", "city_hatch"]), paint=rnd.choice(SKY))
            elif kind < 0.45:
                m.update(mesh="city_suv", paint=rnd.choice(SKY))
            else:
                m.update(mesh="show_" + car(li))
            # the whole lane creeps a metre, front first: a wave that runs back
            w = 7.6 + (c[-1] - at) * 0.009 + li * 0.25
            p = on(line, c, at, off)
            q = on(line, c, at + 1.1, off)
            # Later cars can still be creeping at 10.4 s. Only the cars that
            # arrive before then hold there, and all have time to return before the seam.
            arrive = min(round(w + 1.0, 2), 11.5)
            keys = [[0, *p, 0], [round(w, 2), *p, 0], [arrive, *q, 0]]
            if arrive < 10.4:
                keys.append([10.4, *q, 0])
            m["keys"] = late(keys + [[11.9, *p, 0], [23.8, *p, 0]])
            cast.append(m)
            at += long


# Those who gave up: a picnic on the grass beside the road, arms up when the TESLO passes.
def grass(s, off):
    c = cum(NORTH)
    return on(NORTH, c, s, off)


for i, (s, off, m, col, h) in enumerate(
    [
        (160, 10.0, "deckchair_taken", "#e8483c", 118),
        (163, 10.2, "deckchair_taken", "#2a62d1", 105),
        (156, 9.6, "umbrella", "#f2c12e", 0),
        (168, 9.4, "toaster", "#f4f2ec", 300),
        (171, 10.4, "toaster", "#3a7d44", 285),
        (190, 9.4, "toaster", "#e8762a", 290),
        (140, 9.6, "person", "#7a52b8", 300),
        (142, 10.6, "person", "#f2c12e", 120),
    ]
):
    x, z, _ = grass(s, off)
    cast.append(
        {"id": f"picnic{i}", "mesh": m, "y": "ground", "keys": [[0, x, z, h, 0, 0]], "scale": 1.7, "paint": col}
    )
# The tram goes through, on its own track.
TR = [
    (-2493.5, 780.4),
    (-2521.0, 729.2),
    (-2528.3, 715.8),
    (-2631.8, 524.3),
    (-2665.2, 462.5),
    (-2680.7, 433.8),
    (-2694.4, 407.9),
    (-2718.0, 364.5),
    (-2733.3, 336.0),
]
roads["tram"] = {"y": "ground", "pts": [round(v, 2) for p in TR for v in (p[0], p[1], 0.0)]}
for i in (0, 1):
    movers.append(
        {
            "id": f"tram{i}",
            "mesh": "tram_smile",
            "road": "tram",
            "at": 40.0 + 14.0 * END * i,
            "speed": [[0, 14.0]],
        }
    )

# 5. The lanes in the air: everybody moves up there.
AIR = {
    "a1": ([(-2400, 1000), (-2800, 260), (-3000, -110)], 47.0, 11.0),
    "a2": ([(-3010, -90), (-2816, 268), (-2416, 1008)], 55.0, 12.0),
    "b2": ([world_point(212, 470), world_point(212, 150), world_point(212, -240)], 92.0, 11.0),
    "b3": ([world_point(142, -230), world_point(142, 100), world_point(142, 420)], 106.0, 11.5),
    "b4": ([world_point(60, 420), world_point(60, 150), world_point(60, -300)], 180.0, 12.0),
}
SHIFT = {"b3": 52.0, "b4": 57.0}  # metres along the lane, so that no car crosses the hero in the picture
FLY = ["fly_sedan", "fly_suv", "fly_hatch", "fly_taxi", "fly_suv", "fly_sedan", "fly_van", "fly_hatch"]
for lane_index, (rid, (line, up, v)) in enumerate(AIR.items()):
    roads[rid] = {"y": "ground", "pts": [round(q, 2) for p in line for q in (p[0], p[1], 0.0)]}
    k = 3 * lane_index
    half = v * END
    count = int(half // 44)
    step = half / count
    for i in range(count):  # each lane repeats after END, so what leaves a place is followed by its like
        m = FLY[(k + i) % len(FLY)]
        if rid == "b4" and m in ("fly_taxi", "fly_van"):
            m = "fly_hatch"  # nothing beside the hero may look like it
        at = 6 + step * (i + 0.3 * rnd.random())
        d = {"mesh": m, "air": True, "road": rid, "speed": [[0, v]], "up": round(up, 1), "scale": 2.2}
        if m not in ("fly_taxi", "teslo_fly"):
            d["paint"] = rnd.choice(SKY)
        if rid == "b4" and i == 2:
            continue
        at = (at + SHIFT.get(rid, 0.0)) % half
        for h in (0, 1):
            movers.append(dict(d, id=f"air_{rid}_{i}{'ab'[h]}", at=round(at + half * h, 2)))

spec = {
    "frames": 780,
    "fps": 30,
    "take": [0, END],
    "streets": "towarowa",
    "view": [-2637.23, 11.85, 454.92, 63.76, -35.0, 400.22],
    "clear": [],
    "roads": roads,
    "movers": movers,
    "cast": cast,
}


def camera_point(s, t, y):
    x, z = world_point(s, t)
    return [round(x, 2), round(G + y, 2), round(z, 2)]


# The camera: [second, looked-at point, metres of height in the picture].
WIDE = [[-2637.23, 11.85, 454.92], 400.0]  # F's own frame 9798
cam = [
    [0.0, *WIDE],
    [1.3, *WIDE],
    [2.9, camera_point(17, 80, 90), 74],
    [3.6, camera_point(18, 78, 93), 82],
    [4.45, camera_point(48, 78, 101), 100],
    [5.3, camera_point(99, 88, 109), 62],
    [6.4, camera_point(99, 88, 108), 54],
    [7.5, camera_point(157, 91, 65), 32],
    [8.3, camera_point(157, 91, 65), 34],
    [9.4, camera_point(103, -3, 17), 80],
    [10.6, camera_point(74, -9, 18), 92],
    [12.75, *WIDE],
    [13, *WIDE],
]
spec["cam"] = cam

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("cast", type=Path, help="Output cast JSON")
    parser.add_argument("--camera-out", type=Path, help="Optional standalone camera JSON")
    args = parser.parse_args()
    args.cast.write_text(json.dumps(spec, separators=(",", ":"), ensure_ascii=False), encoding="utf-8")
    if args.camera_out:
        args.camera_out.write_text(json.dumps({"cam": cam, "end": END}) + "\n", encoding="utf-8")
    print(len(movers), "movers", len(cast), "cast")

"""The small scenes under the helicopter reel: writes game/data/still_reels/heli_{pick,heli,land}.json (format: still_reel.gd).
usage: python3 -I heli_scenes.py REPO PATHS.txt   (PATHS.txt: the lane ways, "JSON{name: [x,z,0,...]}")"""
import json, math, random, sys
repo = sys.argv[1]
raw = open(sys.argv[2]).read()
ways = json.loads(raw[raw.index('JSON') + 4:].splitlines()[0])
city = json.load(open(repo + '/game/map/centrum.json'))
rnd = random.Random(5)
PAINT = ["#c8402f", "#e8e4da", "#2f5f9e", "#d9a62e", "#3a3f46", "#7fa07a", "#b8bcc0", "#4c6650", "#cdbb9a", "#f08a2c"]
COAT = ["#2f6fd0", "#e8283c", "#35a85a", "#f2c230", "#8f4fb5", "#f08a2c", "#2a3350", "#e8e4da", "#ff7fa8"]
FR = 2199

def street(names, start, off):
    """A named street's pieces joined into one way from `start` on, `off` m to the right of its line."""
    left = [w['p'] for w in city['roads'] if w.get('name') in names and w['k'] == 'residential' and not w['oneway']]
    left = [[(p[i], p[i + 1]) for i in range(0, len(p), 2)] for p in left]
    out = [start]
    while left:
        best = min(((math.dist(out[-1], q[e]), k, e) for k, q in enumerate(left) for e in (0, -1)))
        if best[0] > 12: break
        q = left.pop(best[1])
        out += (q if best[2] == 0 else q[::-1])[1:]
    return sum(([round(x, 1), round(z, 1), off] for x, z in out), [])

def back(way, off):
    p = [(way[i], way[i + 1]) for i in range(0, len(way), 3)][::-1]
    return sum(([x, z, off] for x, z in p), [])

def dump(s, path):
    """The low-poly people and riders (F, 23 Dec): who moves walks, runs or rides; who stands keeps "person"."""
    for m in s["movers"]:
        if m["mesh"] == "person": m["mesh"] = "runner" if m["id"].startswith("runner") else "walker"   # _modern
        if m["mesh"] == "bike" and m["id"].startswith("club"): m["mesh"] = "roadie"
    json.dump(s, open(path, "w"), separators=(',', ': '))
def base(): return {"frames": FR, "fps": 30, "roads": {}, "movers": [], "cast": []}
def mv(s, id, mesh, road, start, v, **k): s["movers"].append(dict(id=id, mesh=mesh, road=road, start=round(start, 2), speed=[[0, v]], **k))
def man(s, id, x, z, h, paint=None, jump=None, mesh="person", **k):
    """Someone standing; jump = (from, to) seconds in which they hop with joy."""
    keys = [[0, round(x, 2), round(z, 2), h, 0, 0]]
    if jump:
        t, up = jump[0], False
        while t < jump[1]:
            keys.append([round(t, 2), round(x, 2), round(z, 2), h, 0, 0.45 if up else 0]); up = not up; t += 0.22
        keys.append([round(t, 2), round(x, 2), round(z, 2), h, 0, 0])
    c = dict(id=id, mesh=mesh, keys=keys, **k)
    if mesh == "person": c.update(paint=paint or rnd.choice(COAT), shape=round(2 + rnd.random() * .95, 2))
    s["cast"].append(c)
def boars(s, road, start, v=2.2, n=6):
    for i in range(n):
        big = i in (0, 3)
        mv(s, f"boar{i}", "boar" if big else "piglet", road, start + i * .85, v, side=[0, .3, -.3, .2, -.2, .1][i], scale=2.0 if big else 1.5)
def runners(s, road, start, n=8, paint="#f2c230"):
    for i in range(n): mv(s, f"runner{i}", "person", road, start + (i // 2) * .95 + (i % 2) * .3, 3.1, side=.7 if i % 2 else -.7, paint=COAT[i % 5] if i % 3 else paint, shape=.3)
def rel(o, f):
    """Metres ahead and to the right of o, looking along f."""
    n = math.hypot(*f); f = (f[0] / n, f[1] / n); r = (-f[1], f[0])
    return lambda a, b: (o[0] + f[0] * a + r[0] * b, o[1] + f[1] * a + r[1] * b)
def line(pts, off=0): return sum(([round(x, 1), round(z, 1), off] for x, z in pts), [])

# --- the hook on the Wislostrada by the boulevard (F's pick, 23 Dec): 3 to 8 s
s = base()
for l in range(3):
    s["roads"][f"south{l}"] = {"y": "ground", "pts": line([(-23, -1197), (-8, -1180), (4, -1168), (18, -1154), (30, -1144), (41, -1135), (66, -1116), (88, -1099), (108, -1083), (134, -1063), (153, -1046), (178, -1024)], (l - 1) * 3.25)}
    t = -17 + l * 1.1
    k = 0
    while t < 9:
        mesh = "bus" if (l, k) == (2, 6) else rnd.choice(["car", "car", "car", "taxi", "van"])
        mv(s, f"s{l}_{k}", mesh, f"south{l}", t, 13.5 - l * .7, paint="#f2f2ee" if mesh == "taxi" else rnd.choice(PAINT), shape=rnd.choice([0, 0, 2]) if mesh == "car" else 0)
        t += rnd.choice([1.7, 2.3, 3.2]); k += 1
P = rel((90, -1121), (-.747, -.665))   # ahead = the way the queue points, north-west; right = the river
s["roads"]["pave"] = {"y": "ground", "pts": line([(182, -1054), (145, -1087), (-6, -1221)])}
runners(s, "pave", -27, 10)
s["roads"]["lane"] = {"y": "ground", "pts": line([(248, -1016), (190, -1060), (174, -1073), (139, -1104), (60, -1174), (43, -1188), (-6, -1228)], 1.2)}
for i in range(10): mv(s, f"club{i}", "bike", "lane", -26 + (i // 2) * .55, 6.5, side=.55 if i % 2 else -.55, paint="#e8283c" if i % 3 else "#f2c230")
for i, (a, b0) in enumerate([(-9.5, 1.6), (-10.2, -1.6), (-17, 1.6), (-22.5, -1.6), (-29, 1.6)]):
    man(s, f"driver{i}", *P(a, b0), 312, jump=(1 + i * .13, 9) if i in (0, 1, 3) else None)
def boat(id, mesh, a, b0, v, **k):   # along the river, downstream; a = where it is at second 5
    (x, z), (x2, z2) = P(a - v * 5, b0), P(a + v * 9, b0)
    s["cast"].append(dict(id=id, mesh=mesh, linear=True, hide=[14, FR / 30], keys=[[0, x, z, 312, 0, 0], [14, x2, z2, 312, 0, 0]], **k))
boat("szkuta", "szkuta", 72, 64, 1.8, scale=1.1)
boat("speedboat", "speedboat", 78, 75, 7.5, scale=1.3)
for n, d in (("steps_a", 0), ("steps_b", 1)):   # strollers on both walkways of the river steps
    p = [(75, -1203), (5, -1262)] if d == 0 else [(-2, -1252), (68, -1193)]
    s["roads"][n] = {"y": "ground", "pts": line(p)}
    for i in range(6): mv(s, f"{n}{i}", "person", n, -48 + i * 8 + rnd.random() * 4, 1.2 + rnd.random() * .3, paint=rnd.choice(COAT), shape=round(rnd.random() * .95, 2))
x, z = 62, -1152; x2, z2 = 72, -1180
s["cast"].append(dict(id="balloons", mesh="balloons", scale=1.6, linear=True, hide=[13, FR / 30], keys=[[0, x, z, 0, 0, 0], [2.5, x, z, 0, 0, .5], [12, x2, z2, 60, 4, 34]]))
dump(s, repo + '/game/data/still_reels/heli_pick.json')

# --- past the Bristol (15 to 18 s) and round Plac Zamkowy (38 to 43 s)
s = base()
north = street(['Krakowskie Przedmieście'], (-434.0, -464.8), 1.7)
s["roads"]["north"] = {"y": "ground", "pts": north}
s["roads"]["south"] = {"y": "ground", "pts": back(north, 1.7)}
total = sum(math.dist(north[i:i + 2], north[i + 3:i + 5]) for i in range(0, len(north) - 3, 3))
def along(px, pz):
    """Metres from the start of `north` to its point nearest (px, pz)."""
    d, best = 0, (1e9, 0)
    for i in range(0, len(north), 3):
        if i: d += math.dist(north[i - 3:i - 1], north[i:i + 2])
        best = min(best, (math.dist(north[i:i + 2], (px, pz)), d))
    return best[1]
def cross(id, mesh, px, pz, t, v, way, **k):
    """A mover that is by (px, pz) at second t."""
    a = along(px, pz); a = a if way == "north" else total - a
    mv(s, id, mesh, way, t - a / v, v, **k)
for i, (dz, mesh, col) in enumerate([(-860, "taxi", "#f2f2ee"), (-885, "car", "#c8402f"), (-925, "van", "#e8e4da"), (-955, "taxi", "#f2c230"), (-1010, "car", "#2f5f9e")]):
    cross(f"n{i}", mesh, -560 + (dz + 800) * .36, dz, 16.5, 9, "north", paint=col, shape=0)
for i in range(10):
    cross(f"club{i}", "bike", -612, -952 - 3.6 * (i // 2), 16.6, 6.5, "south", side=.6 if i % 2 else -.6, paint="#e8283c" if i % 3 else "#f2c230")
for i, dz in enumerate([-838, -960, -985]):
    cross(f"s{i}", ["taxi", "car", "taxi"][i], -560 + (dz + 800) * .36, dz, 16.5, 9, "south", paint=["#f2f2ee", "#7fa07a", "#f2f2ee"][i], shape=0)
for n, off in (("walk_r", 9.5), ("walk_r2", 12.5), ("walk_l", 7.5)):
    s["roads"][n] = {"y": "ground", "pts": back(north, 7.5) if n == "walk_l" else north[:]}
    if n != "walk_l": s["roads"][n]["pts"] = [off if i % 3 == 2 else v for i, v in enumerate(north)]
    for i in range(16):
        z = -800 - i * 14 - rnd.random() * 8
        a = along(-560 + (z + 800) * .36, z); a = total - a if n == "walk_l" else a
        v = 1.1 + rnd.random() * .4
        mv(s, f"{n}{i}", "person", n, 16.5 - a / v, v, paint=rnd.choice(COAT), shape=round(rnd.random() * .95, 2))
W = rel((-585, -885), (-.34, -.94))
bx, bz = W(26, 13)
man(s, "bride", bx, bz, 250, mesh="bride", scale=1.15)
man(s, "groom", bx + .5, bz + .8, 250, "#1d1e21")
man(s, "photographer", *W(24, 9.4), 70, mesh="photographer")
for i in range(12):
    a = math.radians(-70 + i * 14)
    man(s, f"guest{i}", bx + 3.4 * math.cos(a), bz - 3.4 * math.sin(a), 250 + rnd.randrange(-30, 30), jump=(14 + rnd.random() * .3, 20) if i % 2 else None)
for i, (dx, dz) in enumerate([(0, 0), (1.6, 1.2), (-1.3, 1.5)]):
    s["cast"].append(dict(id=f"balloons{i}", mesh="balloons", scale=1.6, linear=True, hide=[26, FR / 30],
        keys=[[0, bx + 1.5 + dx, bz - 2 + dz, 0, 0, 0], [14.6 + i * .5, bx + 1.5 + dx, bz - 2 + dz, 0, 0, 0], [26, bx - 14 + dx * 5, bz - 10 + dz * 5, 90, 0, 60]]))
# The square: a kite, a dog round its owner, the guard, a guide with her group.
kx, kz = -712, -1406
man(s, "kiter", kx, kz, 20, "#2f6fd0")
s["cast"].append(dict(id="kite", mesh="kite", scale=1.5, linear=True, keys=[[t, kx + 7 + 3.5 * math.sin(t), kz - 6 + 2.5 * math.cos(t * .7), 80, 10, 10 + 2.5 * math.sin(t * 1.3)] for t in [i * 1.0 for i in range(73)]]))
s["cast"].append(dict(id="kite_line", mesh="line", link=["kiter", "kite"]))
dx, dz = -704, -1431
ring = [(dx + 4 * math.cos(math.radians(a)), dz + 4 * math.sin(math.radians(a))) for a in range(0, 361, 20)]
s["roads"]["dog"] = {"y": "ground", "pts": line(ring)}
s["movers"].append(dict(id="dog", mesh="dog", road="dog", laps=12, speed=[[0, 4]], paint="#d9a05a", shape=2, scale=1.4))
man(s, "dog_owner", dx, dz, 90)
s["roads"]["guard"] = {"y": "ground", "pts": line([(-690, -1400), (-694, -1425), (-700, -1445), (-712, -1460), (-722, -1448), (-716, -1420), (-706, -1398)])}
for i in range(8): mv(s, f"guard{i}", "person", "guard", 13 + (i // 2) * .9, 1.5, side=.45 if i % 2 else -.45, paint="#4c5a48", shape=.8)
gx, gz = -712, -1440
man(s, "guide", gx, gz, 0, "#f2c230"); s["cast"].append(dict(id="guide_umbrella", mesh="umbrella", paint="#f2c230", scale=1.3, keys=[[0, gx, gz, 0, 0]]))
dump(s, repo + '/game/data/still_reels/heli_heli.json')

# --- the charger: set down at 22.2 s
s = base()
B = rel((238.35, -798.3), (-.449, -.893))   # ahead = away from the station, over the street; right = up the street
s["roads"]["far"] = {"y": "ground", "pts": line([B(4.6, b) for b in range(60, -61, -10)])}
for i in range(4): mv(s, f"rider{i}", "bike", "far", 9.6 + i * .75, 5.2, side=.25 * (-1) ** i, paint=COAT[i])
mv(s, "late_taxi", "taxi", "far", 18.5, 8.5, paint="#f2f2ee", shape=0)
# The boar family walks down the garden lane (centre line and beds: places branch, 23 Dec): sow, piglets behind her (one stops to root, then runs after them), the tusked one last.
s["roads"]["yard"] = {"y": "ground", "pts": line([(230, -792), (226.5, -797.3), (223, -802.9), (219, -807.8), (214, -814.3), (208.8, -820.6), (201.3, -829.6), (193.8, -838.6), (184.8, -849.6)])}
for id, mesh, behind, side, size, k in [("sow", "boar", 0, 0, 2.0, {}), ("pig1", "piglet", 4.0, .5, 2.1, {}), ("pig2", "piglet", 5.9, -1.3, 1.95, {}),
        ("pig3", "piglet", 6.9, 1.6, 2.1, {"speed": [[0, 1.7], [15.7, 1.7], [16.1, .25], [16.4, .25], [17.5, 3.6], [18, 3.6], [18.8, 1.7]]}), ("pig4", "piglet", 9.2, -.2, 1.9, {}), ("tusker", "boar", 12.6, -.25, 2.15, {"shape": 1})]:
    s["movers"].append(dict(dict(id=id, mesh=mesh, road="yard", start=round(1.5 + behind / 1.7, 2), side=side, scale=size, speed=[[0, 1.7]]), **k))
for n, bs in (("near_a", (45, -45)), ("near_b", (-45, 45))):
    s["roads"][n] = {"y": "ground", "pts": line([B(10.2 + (n == "near_b") * 1.1, b) for b in range(bs[0], bs[1], -10 if bs[0] > 0 else 10)])}
    for i in range(5): mv(s, f"{n}{i}", "person", n, -25 + i * 6 + rnd.random() * 2, 1.3 + rnd.random() * .25, paint=rnd.choice(COAT), shape=round(rnd.random() * .95, 2))
for i, b in enumerate([-6.5, -5.3, -1.0, .2, 4.6]):
    man(s, f"fan{i}", *B(8 + (i % 2) * .4, b), 153, COAT[i * 2 % 9], jump=(22.3 + i * .09, 31))
man(s, "snapper", 203.4, -828.6, 60, mesh="photographer")   # by the lawn, taking the boars' picture
man(s, "watcher", 201.9, -830.5, 50, "#2f6fd0", jump=(21.2, 31))
dump(s, repo + '/game/data/still_reels/heli_land.json')

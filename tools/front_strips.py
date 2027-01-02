"""Straightened photos of a street's fronts, for building real fronts (skill real-fronts).

    python3 -I tools/front_strips.py NAME X,Z X,Z [X,Z ...] [--side=L|R|both] [--since=2021-06-01]

The points are the street's centre line in game metres (+x east, +z south), in the order you
drive it. L and R are left and right of that direction. Writes to refs/fronts/NAME/ (gitignored,
reference only: never in the repo, a PR or a post; open photos, so Codex may see all of it):
  walls.txt          which building of the map stands on which street metre, per side
  L/mNNN.jpg, R/...  up to 24 m of wall on one straight, up to three Mapillary photos (CC BY-SA), each
                     labelled with date, photo id and author; yellow ticks are street metres,
                     red ticks are height in metres
Source photos are cached separately in refs/fronts/.images/.
A strip has one depth plane, so what stands back or forward is stretched. Camera places drift
1 to 10 m and height zero can be 2 m off: fit a wall to the building outlines, not to the ticks.
Needs MAPILLARY_TOKEN, numpy and Pillow.
"""
import argparse
import datetime
import fcntl
import itertools
import json
import math
import os
import re
import sys
import tempfile
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from bake_osm import LAT0, LON0, M_PER_DEG_LAT, M_PER_DEG_LON  # noqa: E402
from safe_rm import safe_rmtree  # noqa: E402

API = "https://graph.mapillary.com/"
PIECE = 24       # street metres per strip
PPM = 34         # pixels per metre of wall
Y0, Y1 = -1.0, 13.0
REACH = 75.0     # a front farther from the line than this is not this street's


def api(path):
    req = urllib.request.Request(API + path, headers={"Authorization": "OAuth " + os.environ["MAPILLARY_TOKEN"]})
    err = None
    for _ in range(3):
        try:
            with urllib.request.urlopen(req, timeout=40) as r:
                return json.load(r)
        except OSError as e:
            err = e
    raise err


def segments(line):
    s = 0.0
    for a, b in zip(line, line[1:]):
        n = math.dist(a, b)
        if n == 0:
            continue
        u = ((b[0] - a[0]) / n, (b[1] - a[1]) / n)
        yield s, a, u, n
        s += n


def straights(line):
    """Consecutive collinear legs are one straight, with exact start and end metres."""
    runs = []
    for s, _, u, n in segments(line):
        if runs and math.dist(runs[-1][2], u) < 1e-9:
            start, _, direction = runs[-1]
            runs[-1] = (start, s + n, direction)
        else:
            runs.append((s, s + n, u))
    return runs


def samples(line, step):
    """(street metre, x, z, unit direction) every `step` metres along the line."""
    out = []
    for s, a, u, n in segments(line):
        k = 0.0
        while k < n:
            out.append((s + k, a[0] + u[0] * k, a[1] + u[1] * k, u))
            k += step
    return out


def photos_near(line, since):
    import numpy as np

    fields = ("id,is_pano,captured_at,computed_geometry,geometry,computed_rotation,"
              "camera_type,camera_parameters,creator,width,height,sequence")

    def box(p):
        _, x, z, _ = p
        q = dict(bbox=f"{LON0 + (x - 30) / M_PER_DEG_LON:.6f},{LAT0 - (z + 30) / M_PER_DEG_LAT:.6f},"
                      f"{LON0 + (x + 30) / M_PER_DEG_LON:.6f},{LAT0 - (z - 30) / M_PER_DEG_LAT:.6f}",
                 limit=500, start_captured_at=since + "T00:00:00Z", fields=fields)
        try:
            return api("images?" + urllib.parse.urlencode(q))["data"]
        except OSError as e:
            print(f"photo list failed near {x:.0f},{z:.0f}: {str(e)[:80]}", file=sys.stderr)
            return []

    found = {}
    with ThreadPoolExecutor(8) as ex:
        for batch in ex.map(box, samples(line, 22)):
            found.update((i["id"], i) for i in batch)
    usable = []
    for i in found.values():
        # Without the solved rotation a photo can't be straightened.
        if "computed_rotation" not in i or (not i.get("is_pano") and not i.get("camera_parameters")):
            continue
        lon, lat = (i.get("computed_geometry") or i["geometry"])["coordinates"]
        i["x"], i["z"] = (lon - LON0) * M_PER_DEG_LON, (LAT0 - lat) * M_PER_DEG_LAT
        i["date"] = datetime.datetime.fromtimestamp(i["captured_at"] / 1000).strftime("%Y-%m-%d")
        v = np.array(i["computed_rotation"], float)
        t = np.linalg.norm(v)
        k = v / t if t else v
        cross = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
        i["R"] = np.eye(3) + math.sin(t) * cross + (1 - math.cos(t)) * cross @ cross
        usable.append(i)
    return usable


def hit(x, z, dx, dz, near):
    """(distance, building index) of the first wall a ray from the centre line meets."""
    best = None
    for i, b in near:
        pts = list(zip(b["p"][::2], b["p"][1::2]))
        for p, q in zip(pts, pts[1:] + pts[:1]):
            ex, ez = q[0] - p[0], q[1] - p[1]
            d = dx * ez - dz * ex
            if abs(d) < 1e-6:
                continue
            t = ((p[0] - x) * ez - (p[1] - z) * ex) / d
            w = ((p[0] - x) * dz - (p[1] - z) * dx) / d
            if t > 3 and 0 <= w <= 1 and (best is None or t < best[0]):
                best = (t, i)
    return best


def walls(line, side, near):
    rows = []
    for s, x, z, u in samples(line, 2):
        n = (u[1], -u[0]) if side == "L" else (-u[1], u[0])
        rows.append((s, x, z, u, n, hit(x, z, n[0], n[1], near)))
    return rows


def wall_list(rows, buildings):
    """Text lines: from which to which street metre each building fronts the line."""
    def front(row):
        h = row[5]
        return h[1] if h and h[0] <= REACH else None

    out = []
    for key, group in itertools.groupby(rows, front):
        run = list(group)
        start, end = run[0][0], run[-1][0]
        if end - start < 6:
            continue
        if key is None:
            out.append(f"{start:4.0f}-{end:4.0f} m  open")
        else:
            b = buildings[key]
            out.append(f"{start:4.0f}-{end:4.0f} m  #{key} at {run[0][5][0]:.0f} m, h={b['h']} {b['kind']} {b['name'][:40]}")
    return out


def project(i, plane, height):
    """Where the world points (plane x,z; height) fall in photo i, as fractions, and which do."""
    import numpy as np

    d = np.stack([plane[..., 0] - i["x"], -(plane[..., 1] - i["z"]), height - 1.8], -1) @ i["R"].T
    if i.get("is_pano"):
        n = np.linalg.norm(d, axis=-1)
        return (np.arctan2(d[..., 0], d[..., 2]) / (2 * np.pi) + .5,
                np.arcsin(d[..., 1] / n) / np.pi + .5, np.ones(n.shape, bool))
    focal, k1, k2 = (list(i["camera_parameters"]) + [0, 0, 0])[:3]
    ok = d[..., 2] > .5
    z = np.where(ok, d[..., 2], 1)
    x, y = d[..., 0] / z, d[..., 1] / z
    if i.get("camera_type") == "fisheye":
        r = np.hypot(x, y) + 1e-9
        th = np.arctan(r)
        q = th / r * (1 + k1 * th ** 2 + k2 * th ** 4)
    else:
        r2 = x * x + y * y
        q = 1 + k1 * r2 + k2 * r2 * r2
        ok = ok & (r2 < 4)
    m = max(i["width"], i["height"])
    px = x * q * focal * m / i["width"] + .5
    py = y * q * focal * m / i["height"] + .5
    return px, py, ok & (px > 0) & (px < 1) & (py > 0) & (py < 1)


def choose(piece, photos):
    """Up to three photos of one wall piece, one per drive: sees most of it, squarest, newest."""
    import numpy as np

    left, right, normal = (np.asarray(piece[k]) for k in ("left", "right", "normal"))
    plane = left[None] + (right - left)[None] * np.linspace(0, 1, 13)[:, None]
    found = []
    for i in photos:
        cam = np.array([i["x"], i["z"]])
        out = -(cam - left) @ normal
        to = (left + right) / 2 - cam
        dist = np.linalg.norm(to)
        if not 5 <= out <= 60 or dist > 75 or to @ normal / dist < .3:
            continue
        seen = np.mean([project(i, plane, np.full(13, y))[2].mean() for y in (.3, 3, 6)])
        if seen < .45:
            continue
        year = float(i["date"][:4]) + float(i["date"][5:7]) / 12
        found.append((seen * 1.6 + to @ normal / dist * 1.4 - dist / 60 + (year - 2021) * .16, i["id"], i))
    picked, drives = [], set()
    for _, _, i in sorted(found, key=lambda t: t[:2], reverse=True):
        if i["sequence"] not in drives:
            drives.add(i["sequence"])
            picked.append(i)
        if len(picked) == 3:
            break
    return picked


def photo_file(cache, i):
    image_id = i["id"]
    if not re.fullmatch(r"[0-9]+", image_id):
        raise ValueError("invalid source photo id")
    path = cache / (image_id + ".jpg")
    if path.is_symlink():
        raise ValueError("linked source photo: " + path.name)
    return path


def fetch(i, cache):
    path = photo_file(cache, i)
    if not path.exists():
        field = "thumb_original_url" if i.get("is_pano") else "thumb_2048_url"
        url = api(f"{i['id']}?fields={field}")[field]
        with urllib.request.urlopen(url, timeout=60) as r:
            data = r.read()
        with tempfile.NamedTemporaryFile(dir=cache, delete=False) as f:
            temp = Path(f.name)
            try:
                f.write(data)
                f.close()
                temp.replace(path)
            finally:
                temp.unlink(missing_ok=True)
    return path


def sample_pixels(image, px, py, ok):
    """Bilinear read of the photo at fractions px,py; black where the photo has nothing."""
    import numpy as np

    h, w = image.shape[:2]
    x = np.clip(np.where(ok, px, 0) * w, 0, w - 1.001)
    y = np.clip(np.where(ok, py, 0) * h, 0, h - 1.001)
    x0, y0 = x.astype(int), y.astype(int)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    top = image[y0, x0] * (1 - fx) + image[y0, x0 + 1] * fx
    low = image[y0 + 1, x0] * (1 - fx) + image[y0 + 1, x0 + 1] * fx
    return np.where(ok[..., None], top * (1 - fy) + low * fy, 0).astype("uint8")


def draw(piece, picked, folder, label, cache):
    import numpy as np
    from PIL import Image, ImageDraw

    left, right = np.asarray(piece["left"]), np.asarray(piece["right"])
    length = np.linalg.norm(right - left)
    w, h = int(length * PPM), int((Y1 - Y0) * PPM)
    across = (np.arange(w) + .5) / w
    height = np.broadcast_to((Y1 - (np.arange(h) + .5) / PPM)[:, None], (h, w))
    plane = np.broadcast_to((left[None] + (right - left)[None] * across[:, None])[None], (h, w, 2))
    sheet = Image.new("RGB", (w, (h + 18) * len(picked)), "white")
    pen = ImageDraw.Draw(sheet)
    for j, i in enumerate(picked):
        with Image.open(photo_file(cache, i)) as source:
            image = np.asarray(source.convert("RGB")).astype(float)
        top = j * (h + 18)
        sheet.paste(Image.fromarray(sample_pixels(image, *project(i, plane, height))), (0, top + 18))
        for m in range(int(length) + 1):
            x, big = int(m * PPM), m % 3 == 0
            pen.line([(x, top + 18 + h - (24 if big else 9)), (x, top + 18 + h)], fill="yellow", width=2)
            if big:
                s = piece["left_m"] + m if piece["forward"] else piece["left_m"] - m
                pen.text((x + 3, top + h - 6), f"{s:.1f}".removesuffix(".0"), fill="yellow")
        for m in range(0, 13, 3):
            y = top + 18 + (Y1 - m) * PPM
            pen.line([(0, y), (14, y)], fill="red", width=2)
            pen.text((16, y - 6), str(m), fill="red")
        who = i.get("creator", {}).get("username")
        pen.text((4, top + 3), f"{label} m{piece['s']:.1f}-{piece['end']:.1f} {i['date']} mly {i['id']} {who}", fill="red")
    metre = f"{piece['s']:07.3f}".rstrip("0").rstrip(".")
    sheet.save(folder / label[-1] / f"m{metre}.jpg", quality=85)


def pieces(rows, line):
    from statistics import median

    for start, stop, u in straights(line):
        for offset in range(0, math.ceil(stop - start), PIECE):
            s = start + offset
            end = min(s + PIECE, stop)
            here = [r for r in rows if s <= r[0] < end and r[5] and r[5][0] < REACH]
            if end - s < 1.0 / PPM or len(here) < min(5, max(1, int((end - s) / 2))):
                continue
            dist = median(r[5][0] for r in here)
            mid = here[len(here) // 2]
            n = mid[4]
            lo, hi = max(start, s - 3), min(stop, end + 3)
            a = (mid[1] + n[0] * dist + u[0] * (lo - mid[0]), mid[2] + n[1] * dist + u[1] * (lo - mid[0]))
            b = (mid[1] + n[0] * dist + u[0] * (hi - mid[0]), mid[2] + n[1] * dist + u[1] * (hi - mid[0]))
            # Left to right as seen from the street.
            forward = n[0] * u[1] - n[1] * u[0] > 0
            yield dict(s=s, end=end, normal=n, left=a if forward else b, right=b if forward else a,
                       left_m=lo if forward else hi, forward=forward)


def survey_paths(name):
    if not name.strip() or name.startswith(".") or "/" in name or "\\" in name:
        raise ValueError("NAME must be a single folder name")
    root = Path(ROOT).resolve()
    fronts = root / "refs" / "fronts"
    out = fronts / name
    cache = fronts / ".images"
    for path in (root / "refs", fronts, out, cache, out / "img", out / "L", out / "R", out / "walls.txt"):
        if path.is_symlink() or not path.resolve().is_relative_to(root):
            raise ValueError(f"linked survey destination: {path.relative_to(root)}")
    if out.exists() and not out.is_dir():
        raise ValueError(f"survey destination is not a directory: {name}")
    return fronts, out, cache


def publish(fronts, out, stage):
    """Publish a complete survey and restore the previous one if the move fails."""
    fd = os.open(fronts, os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX)
        _, out, _ = survey_paths(out.name)
        old = stage / "previous"
        if out.exists():
            out.rename(old)
        try:
            (stage / "survey").rename(out)
        except OSError:
            if old.exists():
                old.rename(out)
            raise
    finally:
        os.close(fd)


def make_survey(out, cache, args, line, photos, buildings, near):
    text = []
    for side in "LR" if args.side == "both" else args.side:
        (out / side).mkdir()
        rows = walls(line, side, near)
        text += [f"== {side}"] + wall_list(rows, buildings)
        jobs = [(p, choose(p, photos)) for p in pieces(rows, line)]
        with ThreadPoolExecutor(8) as ex:
            list(ex.map(lambda i: fetch(i, cache), {i["id"]: i for _, c in jobs for i in c}.values()))
        for piece, picked in jobs:
            if picked:
                draw(piece, picked, out, f"{args.name} {side}", cache)
        print(side, "strips", sum(1 for _, c in jobs if c), "no photo at m", [p["s"] for p, c in jobs if not c])
    (out / "walls.txt").write_text("\n".join(text) + "\n", encoding="utf-8")
    return text


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("name")
    ap.add_argument("--side", choices=["L", "R", "both"], default="both")
    ap.add_argument("--since", default="2021-06-01")
    # argparse takes "-725,765" for an option, so the points are picked out first.
    point = re.compile(r"^-?\d+(\.\d+)?,-?\d+(\.\d+)?$")
    args = ap.parse_args([a for a in sys.argv[1:] if not point.match(a)])
    line = [tuple(float(v) for v in a.split(",")) for a in sys.argv[1:] if point.match(a)]
    if len(line) < 2:
        ap.error("give at least two points")
    try:
        fronts, out, cache = survey_paths(args.name)
    except (OSError, ValueError) as exc:
        ap.error(str(exc))
    with open(os.path.join(ROOT, "game", "map", "centrum.json"), encoding="utf-8") as f:
        buildings = json.load(f)["buildings"]
    xs, zs = [p[0] for p in line], [p[1] for p in line]
    near = [(i, b) for i, b in enumerate(buildings)
            if min(xs) - 90 < b["p"][0] < max(xs) + 90 and min(zs) - 90 < b["p"][1] < max(zs) + 90]
    photos = photos_near(line, args.since)
    print(f"{len(photos)} photos that can be straightened")
    cache.mkdir(parents=True, exist_ok=True)
    stage = Path(tempfile.mkdtemp(prefix=".survey-", dir=fronts))
    published = False
    try:
        survey = stage / "survey"
        survey.mkdir()
        text = make_survey(survey, cache, args, line, photos, buildings, near)
        publish(fronts, out, stage)
        published = True
    finally:
        if published or not (stage / "previous").exists():
            safe_rmtree(stage, fronts)
    print("\n".join(text))
    print("written to", os.path.relpath(out, ROOT))


if __name__ == "__main__":
    main()

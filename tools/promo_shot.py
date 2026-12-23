#!/usr/bin/env python3
"""Reads the shot stamp from a Promo Mode screenshot and prints how to render that frame 1:1.

Usage: python3 -I tools/promo_shot.py SCREENSHOT.png|.jpg [--json]

Promo Mode (game/scripts/promo_mode.gd) draws a thin black and white code in the dimmed band
outside its frame guide (game/scripts/promo_stamp.gd has the layout). Frame a shot on the phone,
close the panel, take a screenshot: the code carries the camera, the frame's view height (the
guide's frame, not the whole screen's), the clock, date and weather. This prints the game flags
and the render size (1080x1920 for 9:16) that give the frame's picture, e.g.

    tools/clip.sh NAME 1080x1920 10 -- <flags>

PNG is read with the standard library; a JPEG needs Pillow (any PNG uses it too when present).
Exit 1 when no stamp is found (a screenshot without a guide, the panel over the code, a crop).
"""
import hashlib
import json
import struct
import sys
import zlib

CELLS, COLS, ROWS, BYTES, PACKED = 110, 108, 4, 54, 39
FIELDS = "<2sBiiiHhIIHIIBB"


class Img:
    """Rows of luminance, 0..255, from a PNG (stdlib) or any format Pillow reads."""

    def __init__(self, path):
        try:
            from PIL import Image
            im = Image.open(path).convert("L")
            self.w, self.h = im.size
            px = im.load()
            self._px = lambda x, y: px[x, y]
        except ImportError:
            self._stdlib_png(path)

    def _stdlib_png(self, path):
        data = open(path, "rb").read()
        if data[:8] != b"\x89PNG\r\n\x1a\n":
            sys.exit("promo_shot: not a PNG, and Pillow is not installed (pip install pillow reads a JPEG)")
        pos, idat, hdr = 8, b"", None
        while pos < len(data):
            n, kind = struct.unpack(">I4s", data[pos:pos + 8])
            body = data[pos + 8:pos + 8 + n]
            if kind == b"IHDR":
                hdr = struct.unpack(">IIBBBBB", body)
            elif kind == b"IDAT":
                idat += body
            pos += 12 + n
        w, h, depth, ctype, _, _, interlace = hdr
        if depth != 8 or interlace or ctype not in (0, 2, 4, 6):
            sys.exit("promo_shot: this PNG kind needs Pillow")
        bpp = {0: 1, 2: 3, 4: 2, 6: 4}[ctype]
        raw = zlib.decompress(idat)
        stride = w * bpp
        rows, prev = [], bytearray(stride)
        for y in range(h):
            f = raw[y * (stride + 1)]
            cur = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
            if f == 1:
                for i in range(bpp, stride):
                    cur[i] = (cur[i] + cur[i - bpp]) & 255
            elif f == 2:
                cur = bytearray((a + b) & 255 for a, b in zip(cur, prev))
            elif f == 3:
                for i in range(stride):
                    left = cur[i - bpp] if i >= bpp else 0
                    cur[i] = (cur[i] + ((left + prev[i]) >> 1)) & 255
            elif f == 4:
                for i in range(stride):
                    a = cur[i - bpp] if i >= bpp else 0
                    b, c = prev[i], (prev[i - bpp] if i >= bpp else 0)
                    pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                    pred = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                    cur[i] = (cur[i] + pred) & 255
            rows.append(cur)
            prev = cur
        self.w, self.h = w, h
        step = bpp

        def px(x, y):
            r = rows[y]
            if ctype in (0, 4):
                return r[x * step]
            return (r[x * step] * 299 + r[x * step + 1] * 587 + r[x * step + 2] * 114) // 1000
        self._px = px

    def lum(self, x, y):
        return self._px(min(max(int(x), 0), self.w - 1), min(max(int(y), 0), self.h - 1))

    def mean(self, x, y, r=1):
        """The average luminance round a point: a JPEG's cell edges bleed."""
        t = [self.lum(x + dx, y + dy) for dx in range(-r, r + 1) for dy in range(-r, r + 1)]
        return sum(t) / len(t)


def find_tops(img):
    """Every candidate for the code's top border row: a row of black across the whole width under a
    white one. An earlier border (a letterbox edge) must not hide the stamp below it (2026-12-12)."""
    cell = img.w / CELLS
    xs = [(i + 0.5) * cell for i in range(CELLS)]
    ys = list(range(0, int(img.h * 0.4))) + list(range(int(img.h * 0.6), img.h))
    for y in ys:
        if y < cell * 0.6:
            continue
        row = [img.lum(x, y + 1) for x in xs]
        if sum(v < 110 for v in row) < CELLS * 0.97:
            continue
        above = [img.lum(x, y - 1) for x in xs]
        if sum(v > 150 for v in above) >= CELLS * 0.9:
            yield y + 1  # a row that is black under a white one


def read(img):
    for top in find_tops(img):
        found = read_at(img, top)
        if found is not None:
            return found
    return None


def read_at(img, top):
    cell = img.w / CELLS
    bits = []
    for r in range(ROWS):
        y = top + (1 + r + 0.5) * cell
        for c in range(COLS):
            bits.append(1 if img.mean((1 + c + 0.5) * cell, y) < 128 else 0)
    data = bytes(sum(bits[i * 8 + k] << (7 - k) for k in range(8)) for i in range(BYTES))
    body, check = data[:PACKED], data[PACKED:PACKED + 4]
    if hashlib.sha256(body).digest()[:4] != check or body[:2] != b"AW":
        return None
    magic, ver, x, y, z, yaw, tilt, frame, screen, ratio, hour, date, weather, flags = struct.unpack(FIELDS, body)
    return {
        "version": ver, "x": x / 100.0, "y": y / 100.0, "z": z / 100.0, "yaw": yaw / 100.0,
        "tilt": tilt / 100.0, "frame_m": frame / 1000.0, "screen_m": screen / 1000.0,
        "ratio": ratio / 10000.0, "hour": None if hour == 0xFFFFFFFF else hour / 1e6,
        "date": date, "rain": bool(weather), "game_clock": bool(flags & 1),
    }


def render_size(ratio):
    """1080 wide for a portrait or square frame, 1080 high for a wide one (the platforms' sizes)."""
    if ratio >= 1.0:
        return round(1080 * ratio / 2) * 2, 1080
    return 1080, round(1080 / ratio / 2) * 2


def flags(s):
    out = ["--cam=%.2f,%.2f,%.2f" % (s["x"], s["y"], s["z"]), "--yaw=%.2f" % s["yaw"],
           "--pitch=%.2f" % -s["tilt"], "--size=%.2f" % s["frame_m"],
           "--camview=0"]    # another saved driving view would override the pitch (2026-12-23, Dworzec Wilenski)
    if s["hour"] is not None:
        # A fixed look (--time=night) has an hour too; the game clock set to it lights the same
        # (time_of_day.gd set_mode), so the render must not fall back to Day (2026-12-12).
        mins = int(round(s["hour"] * 60))
        out += ["--game-clock", "--clock=%02d:%02d" % (mins // 60 % 24, mins % 60)]
        if s["date"]:
            out.append("--date=%d" % s["date"])
    if s["rain"]:
        out.append("--weather=rain")
    return " ".join(out)


def main(argv):
    args = [a for a in argv if not a.startswith("--")]
    if len(args) != 1:
        sys.exit(__doc__)
    s = read(Img(args[0]))
    if s is None:
        sys.exit("promo_shot: no stamp found. Promo Mode draws it in the band outside a frame guide "
                 "(VERTICAL + 9:16 on a phone); close the PROMO panel, which covers it, and send the "
                 "whole uncropped screenshot.")
    w, h = render_size(s["ratio"])
    s["render"] = "%dx%d" % (w, h)
    s["lines"] = h
    s["flags"] = flags(s)
    if "--json" in argv:
        print(json.dumps(s))
        return
    print("shot stamp v%d" % s["version"])
    print("camera   x %.1f  y %.1f  z %.1f   yaw %.1f   tilt %.1f" % (s["x"], s["y"], s["z"], s["yaw"], s["tilt"]))
    print("view     screen %.1f m, frame %.1f m (%.4f wide over high)" % (s["screen_m"], s["frame_m"], s["ratio"]))
    print("render   %s, --lines=%d" % (s["render"], h))
    print("flags    %s --lines=%d" % (s["flags"], h))


if __name__ == "__main__":
    main(sys.argv[1:])

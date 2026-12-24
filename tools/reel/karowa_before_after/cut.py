"""Cuts the four Karowa clips into one 10 s loop. usage: cut.py FRAMES_DIR FONT drift|still OUT.mp4 MUSIC START"""
import math, subprocess, sys
from PIL import Image, ImageDraw, ImageFont, features

B, FONT, mode, out, music, start = sys.argv[1:7]
LIGA = ["-liga"] if features.check("raqm") else None  # without raqm no ligatures are made anyway

def clip(name, i):
    return Image.open(f"{B}/{name}/{i:04d}.png").convert("RGB")

N, BUILD = 300, 20
WIPE_OUT, FIRST_AT, W4_AT, NOW_AT, WIPE_BACK = 75, 97, 140, 205, 280  # first output frame of each part
CW, CH = 180, 104  # one isometric tile of the build-up transition

def tiles():
    out = []
    for r in range(-1, 1920 // (CH // 2) + 2):
        for c in range(-1, 1080 // CW + 2):
            x, y = c * CW + (r % 2) * CW // 2, r * CH // 2
            if -CW // 2 <= x <= 1080 + CW // 2 and -CH <= y <= 1920 + CH:
                out.append((x, y))
    return out
TILES = tiles()
DIAMOND = [(CW / 2, 0), (CW + 1, CH / 2), (CW / 2, CH + 1), (-1, CH / 2)]
MASK = Image.new("L", (CW, CH), 0)
ImageDraw.Draw(MASK).polygon(DIAMOND, fill=255)

def noise(x, y):
    return ((x * 73856093) ^ (y * 19349663)) % 1000 / 1000.0

def build(old, new, k):
    """The new version lands on the old one tile by tile, a wave from the far end of the street to the near."""
    img = old.copy()
    flash = Image.new("RGBA", img.size, (0, 0, 0, 0))
    fd = ImageDraw.Draw(flash)
    for x, y in TILES:  # far tiles first, so nearer ones lie on top
        start = max(0.0, min(1.0, (y / 1920) * 0.85 + (x / 1080) * 0.15)) * 0.62 + noise(x, y) * 0.08
        p = (k / BUILD - start) / 0.28
        if p <= 0:
            continue
        p = min(p, 1.0)
        drop = int(round(70 * (1 - p) ** 3))
        x0, y0 = x - CW // 2, y - CH // 2
        img.paste(new.crop((x0, y0, x0 + CW, y0 + CH)), (x0, y0 - drop), MASK)
        if p < 1:
            a = int(230 * (1 - p))
            fd.line([(x0 + px, y0 - drop + py) for px, py in DIAMOND + DIAMOND[:1]], fill=(255, 214, 72, a), width=4)
    img.paste(flash, (0, 0), flash)
    return img

def fit(size, text):
    font = ImageFont.truetype(FONT, size)
    while font.getbbox(text)[2] > 760:
        size -= 2
        font = ImageFont.truetype(FONT, size)
    return font

def box(d, x, y, text, size, colour, pad):
    """One line of text centred on (x, y) on its own dark plate."""
    font = fit(size, text)
    w = font.getbbox(text)[2] + pad
    d.rounded_rectangle((x - w / 2, y - size * 0.72, x + w / 2, y + size * 0.72), 16, fill=(14, 12, 28, 205))
    d.text((x, y), text, font=font, fill=colour, anchor="mm", features=LIGA)

GOLD, WHITE = (255, 214, 72, 255), (255, 255, 255, 255)

def label(img, big, small, place="", alpha=1.0):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    fb, fs = fit(130, big), fit(50, small)
    w = max(fb.getbbox(big)[2], fs.getbbox(small)[2]) + 70
    d.rounded_rectangle((540 - w / 2, 225, 540 + w / 2, 455), 18, fill=(14, 12, 28, 205))
    if place:
        box(d, 540, 514, place, 58, WHITE, 50)
    d.text((540, 305), big, font=fb, fill=GOLD, anchor="mm", features=LIGA)
    d.text((540, 405), small, font=fs, fill=WHITE, anchor="mm", features=LIGA)
    if alpha < 1.0:
        layer.putalpha(layer.getchannel("A").point(lambda v: int(v * alpha)))
    img.paste(layer, (0, 0), layer)

def ease(p):
    p = max(0.0, min(1.0, p))
    return p * p * (3 - 2 * p)

def drift(img, f):
    """One slow helicopter path, closes on itself so the loop has no jump."""
    if mode != "drift":
        return img
    a = 2 * math.pi * f / N
    z = 1.075 + 0.065 * math.cos(a)
    px, py = 22 * math.sin(a), 30 * math.sin(a)
    return img.transform((1080, 1920), Image.AFFINE,
        (1 / z, 0, 540 + px - 540 / z, 0, 1 / z, 960 + py - 960 / z), resample=Image.BICUBIC)

def old(name, i):
    return clip(name, min(99, i))  # the old versions hold 100 frames and nothing moves in them

def now(f):
    """The moving cast runs on through the loop seam: the last part's frames go on into the split."""
    return clip("now", f - NOW_AT if f >= NOW_AT else f + N - NOW_AT)

def split(f, x):
    """First version left of x, today's right of it, a gold seam and a name under each half."""
    img = now(f)
    left = old("d2", f % N if f < NOW_AT else 0)
    img = drift(img, f)
    left = drift(left, f)
    x = int(round(x))
    if x > 0:
        img.paste(left.crop((0, 0, x, 1920)), (0, 0))
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    if 0 < x < 1080:
        d.rectangle((x - 5, 0, x + 4, 1920), fill=GOLD)
    for cx, text, colour, shown in ((270, "FIRST", WHITE, x >= 400), (810, "NOW", GOLD, x <= 620)):
        if shown:
            box(d, cx, 1500, text, 84, colour, 60)
    img.paste(layer, (0, 0), layer)
    return img

def picture(f):
    if f < FIRST_AT:  # the split, then today's half closes and the first version fills the screen
        p = ease((f - WIPE_OUT) / (FIRST_AT - WIPE_OUT))
        img = split(f, 540 + 540 * p)
        label(img, "8 WEEKS", "of progress", "Karowa Street, Warsaw", 1.0 - ease((f - WIPE_OUT) / 10))
        return img
    if f >= WIPE_BACK:  # back to the split, so the loop closes
        p = ease((f - WIPE_BACK) / (N - WIPE_BACK))
        img = split(f, 540 * p)
        label(img, "NOW", "house by house, car by car", "", 1.0 - ease(p * 2))
        label(img, "8 WEEKS", "of progress", "Karowa Street, Warsaw", ease(p * 2 - 1))
        return img
    if f < W4_AT:
        img, at, big, small = drift(old("d2", f - WIPE_OUT), f), FIRST_AT, "FIRST", "just boxes"
    elif f < NOW_AT:
        img, at, big, small = drift(old("w4", f - W4_AT), f), W4_AT, "4 WEEKS", "the real bridge"
        if f - at < BUILD:
            img = build(drift(old("d2", f - WIPE_OUT), f), img, f - at + 1)
    else:
        img, at, big, small = drift(now(f), f), NOW_AT, "NOW", "house by house, car by car"
        if f - at < BUILD:
            img = build(drift(old("w4", f - W4_AT), f), img, f - at + 1)
    label(img, big, small)
    return img

ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1080x1920",
    "-r", "30", "-i", "-", "-ss", start, "-t", "10", "-i", music, "-map", "0:v", "-map", "1:a",
    "-c:v", "libx264", "-preset", "veryslow", "-crf", "14", "-maxrate", "23M", "-bufsize", "46M", "-pix_fmt", "yuv420p",
    "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", "-t", "10", out], stdin=subprocess.PIPE)
for f in range(N):
    ff.stdin.write(picture(f).tobytes())
ff.stdin.close()
sys.exit(ff.wait())

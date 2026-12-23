"""Cuts the four Karowa clips into one 10 s loop. usage: cut.py FRAMES_DIR FONT drift|still OUT.mp4 MUSIC START"""
import math, subprocess, sys
from PIL import Image, ImageDraw, ImageFont, features

B, FONT, mode, out, music, start = sys.argv[1:7]
LIGA = ["-liga"] if features.check("raqm") else None  # without raqm no ligatures are made anyway

def clip(name, i):
    return Image.open(f"{B}/{name}/{i:04d}.png").convert("RGB")

# (first output frame, clip, first clip frame, big label, small line)
SEG = [(0, "now", 96, "8 WEEKS", "of development"),
       (40, "d2", 0, "FIRST", "just boxes"),
       (122, "w4", 0, "4 WEEKS", "the real bridge"),
       (204, "now", 0, "NOW", "house by house, car by car")]
N, BUILD = 300, 20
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

def seg_at(f):
    return max(i for i, s in enumerate(SEG) if s[0] <= f)

def picture(i, f):
    s = SEG[i]
    return clip(s[1], s[2] + f - s[0])

def fit(size, text):
    font = ImageFont.truetype(FONT, size)
    while font.getbbox(text)[2] > 760:
        size -= 2
        font = ImageFont.truetype(FONT, size)
    return font

def label(img, big, small, place):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    fb, fs = fit(130, big), fit(50, small)
    w = max(fb.getbbox(big)[2], fs.getbbox(small)[2]) + 70
    d.rounded_rectangle((540 - w / 2, 225, 540 + w / 2, 455), 18, fill=(14, 12, 28, 205))
    if place:
        fp = fit(46, place)
        pw = fp.getbbox(place)[2] + 50
        d.rounded_rectangle((540 - pw / 2, 472, 540 + pw / 2, 556), 16, fill=(14, 12, 28, 205))
        d.text((540, 512), place, font=fp, fill=(255, 255, 255, 255), anchor="mm", features=LIGA)
    d.text((540, 305), big, font=fb, fill=(255, 214, 72, 255), anchor="mm", features=LIGA)
    d.text((540, 405), small, font=fs, fill=(255, 255, 255, 255), anchor="mm", features=LIGA)
    img.paste(layer, (0, 0), layer)

ff = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "1080x1920",
    "-r", "30", "-i", "-", "-ss", start, "-t", "10", "-i", music, "-map", "0:v", "-map", "1:a",
    "-c:v", "libx264", "-preset", "veryslow", "-crf", "14", "-maxrate", "23M", "-bufsize", "46M", "-pix_fmt", "yuv420p",
    "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", "-t", "10", out], stdin=subprocess.PIPE)
for f in range(N):
    i = seg_at(f)
    img = picture(i, f)
    k = f - SEG[i][0]
    if i >= 1 and k < BUILD:
        prev = SEG[i - 1]
        last = 159 if prev[1] == "now" else 99
        old = clip(prev[1], min(last, prev[2] + SEG[i][0] - prev[0] + k))
        img = build(old, img, k + 1)
    if mode == "drift":  # one slow helicopter path, closes on itself so the loop has no jump
        a = 2 * math.pi * f / N
        z = 1.075 + 0.065 * math.cos(a)
        px, py = 22 * math.sin(a), 30 * math.sin(a)
        img = img.transform((1080, 1920), Image.AFFINE,
            (1 / z, 0, 540 + px - 540 / z, 0, 1 / z, 960 + py - 960 / z), resample=Image.BICUBIC)
    label(img, SEG[i][3], SEG[i][4], "Karowa Street, Warsaw" if i == 0 else "")
    ff.stdin.write(img.tobytes())
ff.stdin.close()
sys.exit(ff.wait())

"""Cut a boar episode: python3 -I cut.py FRAMES_DIR OUT.mp4 [places|krakA|krakB|krakDay|krakDay2|oldDay|oldDay3|nowords]. Shots, their beats, sounds and words are below (120 BPM, a beat = 15 pictures)."""
import subprocess, sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
SRC, OUT = sys.argv[1:3]; HERE = os.path.dirname(os.path.abspath(__file__)); SND = HERE + "/../sound/"; SR = 48000
CUT = [("01king", 2), ("03chase", 2), ("04clock", 2), ("06streetface", 2), ("08rynek", 2), ("09selfie", 2), ("12land", 5), ("13lens", 3)]
WORDS = [("Warsaw locals", "part 3: the Old Town", 0, 4), ("Nobody rented skates.", "", 14, 20)]
# sound, its seconds, at which beat, loudness of its peak (dB), left/right
FX = [("oink1", 1.0, 2.0, 0.0, -7, 0), ("oink3", 2.9, 4.2, 6.0, -8, -.2), ("oink2", 2.9, 4.4, 10.2, -8, .3), ("ice1", 2.6, 5.0, 13.2, -5, 0), ("oink0", 4.4, 6.0, 17.6, -5, 0)]
if "places" in sys.argv:  # a second and a half of four other episodes
    CUT = [("kuzyn", 3), ("zbawiciela", 3), ("daszynskiego", 3), ("palma", 3)]
    WORDS = [("Zamek Ujazdowski", "the pink cousin", 0, 3), ("Plac Zbawiciela", "table for four", 3, 6), ("Rondo Daszyńskiego", "first day at the office", 6, 9), ("Palma", "winter holiday", 9, 12)]
    FX = [("oink3", 2.9, 4.2, 0.6, -8, 0), ("oink2", 2.9, 4.4, 6.0, -8, 0)]
FROM = {}  # a shot's first picture, where it isn't 0
if "krakA" in sys.argv or "krakB" in sys.argv:  # Krakowskie: skates on from the first shot, or only at the end, on the ice
    CUT = [("b01b", 2), ("b02", 2), ("a04face", 2), ("b07", 2), ("a06behind", 1), ("b05", 2), ("a09tower", 2), ("b10stop", 2), ("b11", 2), ("b12top", 2)]
    CUT += [("b13ride", 4)] if "krakA" in sys.argv else [("b13ride", 2), ("10top", 2), ("13lens", 2)]
    if "krakB" in sys.argv: CUT.remove(("a06behind", 1))  # keeps it at 12 s
    at = lambda n: sum(b for q, b in CUT[:[q for q, _ in CUT].index(n)])
    FROM = {"b11": 13, "b02": 4, "a09tower": 4}
    WORDS = [("Warsaw locals", "part 2: Krakowskie", 0, 4), ("It's only two stops.", "", at("b10stop") + .5, at("b12top")) if "krakA" in sys.argv else ("Two stops to the rink.", "", at("b10stop") + .5, at("b12top"))]
    FX = [("oink1", 1.0, 2.0, 0.0, -7, 0), ("oink3", 2.9, 4.2, at("a04face"), -8, 0), ("oink2", 2.9, 4.4, at("b10stop") + .2, -8, .3)] + ([("oink0", 4.4, 6.0, at("b13ride") + 1.2, -6, 0)] if "krakA" in sys.argv
        else [("ice1", 2.6, 5.0, at("13lens") - .2, -5, 0), ("oink0", 4.4, 6.0, at("13lens") + .4, -5, 0)])
if "krakDay" in sys.argv:  # Krakowskie by day, an ordinary bus, the skates only on the ice
    CUT = [("d01", 2), ("d02", 2), ("d04", 1), ("d05", 2), ("d09", 1), ("d09c", 1), ("d10", 2), ("d11", 2), ("d12", 2), ("d13", 2), ("d14", 1), ("d15", 3), ("d16", 2)]
    at = lambda n: sum(b for q, b in CUT[:[q for q, _ in CUT].index(n)])
    FROM = {"d02": 4, "d09": 3, "d11": 13}
    WORDS = [("Warsaw locals", "part 2: Krakowskie", 0, 4), ("Two stops to the rink.", "", at("d10") + .5, at("d12"))]
    FX = [("oink1", 1.0, 2.0, 0.0, -7, 0), ("oink3", 2.9, 4.2, at("d04"), -8, 0), ("oink2", 2.9, 4.4, at("d10") + .2, -8, .3), ("ice1", 2.6, 5.0, at("d15") + .4, -5, 0), ("oink0", 4.4, 6.0, at("d16") + .3, -5, 0)]
if "krakDay2" in sys.argv:  # F, 27 Dec: the palace for St Anne's, the river view for the second hotel pass, the place's name as the only words, no bus from above
    CUT = [("d01", 2), ("d02c", 2), ("d04", 1), ("d05b", 2), ("d09", 1), ("n05", 2), ("d10", 2), ("d11", 2), ("d13", 2), ("d14", 1), ("d15", 3), ("d16", 2)]
    at = lambda n: sum(b for q, b in CUT[:[q for q, _ in CUT].index(n)])
    FROM = {"d02c": 4, "d09": 3, "n05": 10, "d11": 13}
    WORDS = [("Old City, Warsaw", "", 0, 4)]
    FX = [("oink1", 1.0, 2.0, 0.0, -7, 0), ("oink3", 2.9, 4.2, at("d04"), -8, 0), ("oink2", 2.9, 4.4, at("d10") + .2, -8, .3), ("ice1", 2.6, 5.0, at("d15") + .4, -5, 0), ("oink0", 4.4, 6.0, at("d16") + .3, -5, 0)]
if "oldDay" in sys.argv:  # the Old Town by day, no bus: here and there, then the rink
    CUT = [("f01", 3), ("f02", 2), ("f03", 2), ("f05", 1), ("f04", 2), ("f06", 2), ("f08", 2), ("f07", 2), ("d15", 3), ("d16", 2)]
    at = lambda n: sum(b for q, b in CUT[:[q for q, _ in CUT].index(n)])
    FROM = {"f05": 8}
    WORDS = [("Warsaw locals", "part 3: the Old Town", 0, 4), ("Nobody rented skates.", "", at("d15") + .5, at("d16") + 2)]
    FX = [("oink1", 1.0, 2.0, 0.0, -7, 0), ("oink3", 2.9, 4.2, at("f03"), -8, 0), ("oink2", 2.9, 4.4, at("f08") + .2, -8, .3), ("ice1", 2.6, 5.0, at("d15") + .4, -5, 0), ("oink0", 4.4, 6.0, at("d16") + .3, -5, 0)]
FLASH = []  # beats where the photo is taken: a flash and a click
if "oldDay3" in sys.argv:  # the family photo that the smallest one spoils, everywhere; the rink only at the end
    CUT = [("n01", 3), ("f02", 2), ("n02", 3), ("f05", 1), ("n03", 2), ("n05", 3), ("f07", 1), ("n08", 8)]
    at = lambda n: sum(b for q, b in CUT[:[q for q, _ in CUT].index(n)])
    FROM = {"f05": 8, "f02": 4, "n05": 4, "f07": 10}
    WORDS = [("Warsaw locals", "part 3: the Old Town", 0, 2), ("Family photo, take 4.", "", at("n02"), at("f05")), ("Take 9.", "", at("n03"), at("n05")), ("Take 17.", "", at("n05"), at("f07")),
        ("Take 41.", "low", at("n08") + 1.2, at("n08") + 6), ("Good enough.", "", at("n08") + 6.6, at("n08") + 8)]
    FLASH = [at("f02"), at("f05"), at("n05"), at("f07"), at("n08") + 6.6]
    FX = [("oink1", 1.0, 2.0, 1.4, -6, 0), ("oink3", 2.9, 4.2, at("n02") + 1.6, -8, -.2), ("oink2", 2.9, 4.4, at("n05") + 1.2, -8, .3), ("ice1", 2.6, 5.0, at("n08") + .9, -7, 0), ("oink3", 2.9, 4.2, at("n08") + 3, -8, -.2), ("oink0", 4.4, 6.0, at("n08") + 5.8, -5, 0)]
if "nowords" in sys.argv: WORDS = []
beats = sum(b for _, b in CUT); n = beats * 15; W, H = Image.open(f"{SRC}/{CUT[0][0]}_0000.png").size
def read(f): return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", SND + f + ".mp3", "-ar", str(SR), "-ac", "2", "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2)
off = 4 * SR if "oldDay3" in sys.argv else 0  # the sister reel starts on the first bar
x = read("music1")[off:off + n * SR // 30].copy() * .62; x[-300:] *= np.linspace(1, 0, 300)[:, None]
for f, a, b, at, db, pan in FX:
    s = read(f)[int(a * SR):int(b * SR)].copy(); k = 1500; s[:k // 5] *= np.linspace(0, 1, k // 5)[:, None]; s[-k:] *= np.linspace(1, 0, k)[:, None]
    s *= 10 ** (db / 20) / max(1e-4, np.abs(s).max()) * np.array([1 - max(pan, 0), 1 + min(pan, 0)]); i = int(at * SR / 2); m = min(len(s), len(x) - i)
    x[i:i + m] = x[i:i + m] * (1 - .35 * np.minimum(1, np.abs(s[:m]).max(1, keepdims=True) * 4)) + s[:m]
rng = np.random.default_rng(3)
for b in FLASH:  # a camera's shutter: two short clacks
    for lag, amp in ((0, .5), (.07, .38)):
        i = int((b / 2 - .1 + lag) * SR); m = min(1900, len(x) - i); q = np.arange(m) / SR
        x[i:i + m] += (amp * (rng.normal(size=m) * .45 * np.exp(-q * 260) + np.sin(q * 2 * np.pi * 1900) * np.exp(-q * 190)))[:, None]
x = np.tanh(x * 1.05) * .89; open("/tmp/bs/cut.f32", "wb").write(x.astype(np.float32).tobytes())
def words(a, b):
    low = b == "low"; b = "" if low else b
    im = Image.new("RGBA", (1080, 1920)); sh = Image.new("L", im.size, 0); d = ImageDraw.Draw(im); e = ImageDraw.Draw(sh)
    top = 1330 if b else 1420 if low else 260 if "oldDay3" in sys.argv else 330  # a single line goes in the sky, clear of the boars
    for t, y, z in ((a, top, 84 if b else 74), (b, 1428, 58)):
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if "places" in sys.argv else "/mnt/project-files/karowa-reel/rally/v3/PixelifySans-B.ttf", z if "places" not in sys.argv else z * .8)
        e.text((92, y + 3), t, font=f, fill=235, stroke_width=5, stroke_fill=235, features=["-liga"]); d.text((90, y), t, font=f, fill="white", features=["-liga"])
    base = Image.new("RGBA", im.size, (18, 14, 30, 0)); base.putalpha(sh.filter(ImageFilter.GaussianBlur(2))); base.alpha_composite(im); return base.resize((W, H), Image.LANCZOS)
lay = [(words(a, b), int(p * 15), int(q * 15)) for a, b, p, q in WORDS]
ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", "30", "-i", "-", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "/tmp/bs/cut.f32",
    "-vf", "scale=1080:1920:flags=lanczos:out_color_matrix=bt709:out_range=tv,format=yuv420p", "-c:v", "libx264", "-crf", os.environ.get("CRF", "17"), "-preset", "medium", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", OUT], stdin=subprocess.PIPE)
j = 0
for name, b in CUT:
    for i in range(b * 15):
        im = Image.open(f"{SRC}/{name}_{i + FROM.get(name, 0):04d}.png").convert("RGB")
        for b in FLASH:
            g = {-3: .5, -2: .75, -1: .45}.get(j - round(b * 15), 0)
            if g: im = Image.blend(im, Image.new("RGB", im.size, "white"), g)
        for l, p, q in lay:
            if p <= j < q: im.paste(l, (0, 0), l)
        ff.stdin.write(im.tobytes()); j += 1
ff.stdin.close(); ff.wait(); print(j, "pictures", j / 30, "s")

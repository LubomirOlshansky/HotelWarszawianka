"""Cut a boar episode: python3 -I cut.py FRAMES_DIR OUT.mp4 [places|nowords]. Shots, their beats, sounds and words are below (120 BPM, a beat = 15 pictures)."""
import subprocess, sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
SRC, OUT = sys.argv[1:3]; HERE = os.path.dirname(os.path.abspath(__file__)); SND = HERE + "/../sound/"; SR = 48000
CUT = [("01king", 2), ("03chase", 2), ("04clock", 2), ("06streetface", 2), ("08rynek", 2), ("09selfie", 2), ("12land", 5), ("13lens", 3)]
WORDS = [("Warsaw locals", "part 2: the Old Town", 0, 4), ("Nobody rented skates.", "", 14, 20)]
# sound, its seconds, at which beat, loudness of its peak (dB), left/right
FX = [("oink1", 1.0, 2.0, 0.0, -7, 0), ("oink3", 2.9, 4.2, 6.0, -8, -.2), ("oink2", 2.9, 4.4, 10.2, -8, .3), ("ice1", 2.6, 5.0, 13.2, -5, 0), ("oink0", 4.4, 6.0, 17.6, -5, 0)]
if "places" in sys.argv:  # a second and a half of four other episodes
    CUT = [("kuzyn", 3), ("zbawiciela", 3), ("daszynskiego", 3), ("palma", 3)]
    WORDS = [("Zamek Ujazdowski", "the pink cousin", 0, 3), ("Plac Zbawiciela", "table for four", 3, 6), ("Rondo Daszyńskiego", "first day at the office", 6, 9), ("Palma", "winter holiday", 9, 12)]
    FX = [("oink3", 2.9, 4.2, 0.6, -8, 0), ("oink2", 2.9, 4.4, 6.0, -8, 0)]
if "nowords" in sys.argv: WORDS = []
beats = sum(b for _, b in CUT); n = beats * 15; W, H = Image.open(f"{SRC}/{CUT[0][0]}_0000.png").size
def read(f): return np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", SND + f + ".mp3", "-ar", str(SR), "-ac", "2", "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2)
x = read("music1")[:n * SR // 30].copy() * .62; x[-300:] *= np.linspace(1, 0, 300)[:, None]
for f, a, b, at, db, pan in FX:
    s = read(f)[int(a * SR):int(b * SR)].copy(); k = 1500; s[:k // 5] *= np.linspace(0, 1, k // 5)[:, None]; s[-k:] *= np.linspace(1, 0, k)[:, None]
    s *= 10 ** (db / 20) / max(1e-4, np.abs(s).max()) * np.array([1 - max(pan, 0), 1 + min(pan, 0)]); i = int(at * SR / 2); m = min(len(s), len(x) - i)
    x[i:i + m] = x[i:i + m] * (1 - .35 * np.minimum(1, np.abs(s[:m]).max(1, keepdims=True) * 4)) + s[:m]
x = np.tanh(x * 1.05) * .89; open("/tmp/bs/cut.f32", "wb").write(x.astype(np.float32).tobytes())
def words(a, b):
    im = Image.new("RGBA", (1080, 1920)); sh = Image.new("L", im.size, 0); d = ImageDraw.Draw(im); e = ImageDraw.Draw(sh)
    top = 330 if not b else 1330  # a single line goes in the sky, clear of the boars
    for t, y, z in ((a, top, 84 if b else 74), (b, 1428, 58)):
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if "places" in sys.argv else "/mnt/project-files/karowa-reel/rally/v3/PixelifySans-B.ttf", z if "places" not in sys.argv else z * .8)
        e.text((92, y + 3), t, font=f, fill=235, stroke_width=5, stroke_fill=235, features=["-liga"]); d.text((90, y), t, font=f, fill="white", features=["-liga"])
    base = Image.new("RGBA", im.size, (18, 14, 30, 0)); base.putalpha(sh.filter(ImageFilter.GaussianBlur(2))); base.alpha_composite(im); return base.resize((W, H), Image.LANCZOS)
lay = [(words(a, b), p * 15, q * 15) for a, b, p, q in WORDS]
ff = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", "30", "-i", "-", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "/tmp/bs/cut.f32",
    "-vf", "scale=1080:1920:flags=lanczos:out_color_matrix=bt709:out_range=tv,format=yuv420p", "-c:v", "libx264", "-crf", "17", "-preset", "medium", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-c:a", "aac", "-b:a", "256k", "-movflags", "+faststart", OUT], stdin=subprocess.PIPE)
j = 0
for name, b in CUT:
    for i in range(b * 15):
        im = Image.open(f"{SRC}/{name}_{i:04d}.png").convert("RGB")
        for l, p, q in lay:
            if p <= j < q: im.paste(l, (0, 0), l)
        ff.stdin.write(im.tobytes()); j += 1
ff.stdin.close(); ff.wait(); print(j, "pictures", j / 30, "s")

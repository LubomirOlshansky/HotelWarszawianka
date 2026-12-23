#!/usr/bin/env python3
"""Cuts a directed gameplay reel on the music's beat: stamped mission title, a battery that stays on screen, the
speaker's lines, sound effects and a "mission complete" stamp (F 23 Dec 2026). Needs Pillow and ffmpeg.

python3 -I cut3.py EDIT.json TAKES_DIR REPO CARD_FRAMES_DIR OUT.mp4 [CRF] [STILLS: t,t,t -> only these PNGs beside OUT]

Times in EDIT are beats of the reel's own clock (`beat` seconds each):
{"music","music_at" (s),"music_db","game_db","beat", "card": beats,
 "shots": [[take, start_s, beats, zoom, px cut off the top]], "title": [[beat, words, size, colour], ...], "title_end": beat,
 "battery": {"plug": beat or null}, "done": [beat, end, "MISSION", "COMPLETE"], "face", "who", "lines": [[from, to, words]],
 "sfx": [[beat, "file.wav", dB]]}
Words stay inside Instagram's safe area (x 60-960, y 250-1500).
"""
import json, pathlib, subprocess, sys
from PIL import Image, ImageDraw, ImageFont
edit, takes, repo, card, out = json.load(open(sys.argv[1])), sys.argv[2], pathlib.Path(sys.argv[3]), sys.argv[4], sys.argv[5]
crf = sys.argv[6] if len(sys.argv) > 6 else "18"
W, H, FPS, CX = 1080, 1920, 30, 510
PIX = str(next((repo / "game").rglob("*ixelify*.ttf")))
SFX = repo / "game/audio/sfx"
B = edit["beat"]
GOLD, WHITE, INK, CARD = (255, 206, 58, 255), (255, 255, 255, 255), (24, 14, 38, 255), (22, 16, 34, 235)
RED, GREEN = (255, 66, 60, 255), (70, 226, 120, 255)
COL = {"gold": GOLD, "white": WHITE, "red": RED, "green": GREEN}


def font(size, weight=700):
    f = ImageFont.truetype(PIX, size)
    f.set_variation_by_axes([weight])
    return f


def word(text, size, colour):
    """The words cut out tight, with a thick dark edge and a drop shadow."""
    f, e = font(size), max(8, size // 16)
    x0, y0, x1, y1 = ImageDraw.Draw(Image.new("L", (1, 1))).textbbox((0, 0), text, font=f, stroke_width=e)
    im = Image.new("RGBA", (x1 - x0 + 4, y1 - y0 + e + 4))
    d = ImageDraw.Draw(im)
    for dy, c in ((e, INK), (0, colour)):
        d.text((-x0, -y0 + dy), text, font=f, fill=c, stroke_width=e, stroke_fill=INK)
    return im


def stamp(base, im, cx, cy, age):
    """Lands at once: bigger for four frames, then still."""
    k = [1.55, 1.22, 0.94, 1.03][int(age * FPS)] if 0 <= int(age * FPS) < 4 else 1.0
    if k != 1.0:
        im = im.resize((round(im.width * k), round(im.height * k)), Image.BILINEAR)
    base.alpha_composite(im, (max(0, round(cx - im.width / 2)), max(0, round(cy - im.height / 2))))


def battery(t):
    plug = edit["battery"].get("plug")
    full = plug is not None and t >= plug * B
    c = GREEN if full else RED
    im = Image.new("RGBA", (330, 104))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, 329, 103), 28, fill=CARD, outline=c, width=5)
    d.rounded_rectangle((28, 29, 124, 75), 8, outline=WHITE, width=6)
    d.rectangle((126, 43, 134, 61), fill=WHITE)
    if full or (t / B) % 1.0 < 0.55:  # the empty one blinks on the beat
        d.rectangle((38, 39, 50 if full else 46, 65), fill=c)
        d.text((158, 50), "1 %" if full else "0 %", font=font(72), anchor="lm", fill=c)
    return im


def panel(words):
    x0, x1, pad, face = 60, 960, 26, 150
    f = font(52, 500)
    words = words.replace("fi", "f\u200ci")  # the font joins them into a letter that reads as "ft"
    d = ImageDraw.Draw(Image.new("RGBA", (W, H)))
    rows, row = [], ""
    for w in words.split():
        if d.textlength((row + " " + w).strip(), font=f) > x1 - x0 - face - pad * 3:
            rows.append(row)
            row = w
        else:
            row = (row + " " + w).strip()
    rows.append(row)
    high = max(face, 52 + 60 * len(rows)) + pad * 2
    y0 = 1490 - high
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((x0, y0, x1, 1490), 30, fill=CARD, outline=(255, 206, 58, 110), width=3)
    p = Image.open(repo / f"game/art/portraits/{edit['face']}.png").convert("RGBA").resize((face, face), Image.NEAREST)
    m = Image.new("L", (face * 4, face * 4))
    ImageDraw.Draw(m).ellipse((0, 0, face * 4 - 1, face * 4 - 1), fill=255)
    fy = y0 + (high - face) // 2
    im.paste(p, (x0 + pad, fy), m.resize((face, face)))
    d.ellipse((x0 + pad - 3, fy - 3, x0 + pad + face + 3, fy + face + 3), outline=GOLD, width=6)
    tx, ty = x0 + face + pad * 2, y0 + pad - 4
    d.text((tx, ty), edit["who"].upper(), font=font(40), fill=GOLD)
    for i, r in enumerate(rows):
        d.text((tx, ty + 50 + i * 60), r, font=f, fill=WHITE)
    return im


titles, y = [], 366
for at, words, size, colour in edit["title"]:
    im = word(words, size, COL[colour])
    titles.append((at * B, im, y + im.height / 2))
    y += im.height - 16
done = edit.get("done")
done_im = [word(done[2], 120, GOLD), word(done[3], 172, GREEN)] if done else []
lines = [(a * B, b * B, panel(w)) for a, b, w in edit["lines"]]
play = sum(s[2] for s in edit["shots"]) * B
total = play + edit["card"] * B


def overlay(t):
    im = Image.new("RGBA", (W, H))
    if t >= play - 0.001:
        return im
    for a, b, p in lines:
        if a <= t < b:
            im.alpha_composite(p)
    im.alpha_composite(battery(t), (CX - 165, 252))
    if t < edit["title_end"] * B:
        for at, w, cy in titles:
            if t >= at:
                stamp(im, w, CX, cy, t - at)
    if done and done[0] * B <= t < done[1] * B:
        stamp(im, done_im[0], CX, 440, t - done[0] * B)
        stamp(im, done_im[1], CX, 585, t - done[0] * B)
    return im


# AW_PARTS=DIR writes what the Mac's film script lays over its own takes (overlay.mov, bed.flac, card.mkv) and stops.
import os
if os.environ.get("AW_PARTS"):
    parts = os.environ["AW_PARTS"]
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-pix_fmt", "argb", "-c:v", "qtrle", parts + "/overlay.mov"], stdin=subprocess.PIPE)
    for n in range(round(play * FPS)): p.stdin.write(overlay(n / FPS).tobytes())
    p.stdin.close(); p.wait()
    g = ["-ss", str(edit["music_at"]), "-t", str(total), "-i", str(next((repo / "game/audio").rglob(edit["music"])))]
    h = [f"[0:a]aresample=48000,volume={edit['music_db']}dB,afade=t=out:st={total - 0.35}:d=0.35[mu]"]; mx = "[mu]"
    for i, (at, name, db) in enumerate(edit.get("sfx", [])):
        g += ["-i", str(SFX / name)]
        h.append(f"[{i + 1}:a]aresample=48000,aformat=channel_layouts=stereo,volume={db}dB,adelay={round(at * B * 1000)}:all=1[s{i}]"); mx += f"[s{i}]"
    h.append(f"{mx}amix={mx.count('[')}:normalize=0:duration=first,volume=-6dB[o]")
    subprocess.run(["ffmpeg", "-v", "error", "-y", *g, "-filter_complex", ";".join(h), "-map", "[o]", "-c:a", "flac", "-sample_fmt", "s32", parts + "/bed.flac"], check=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(FPS), "-i", card + "/f_%04d.png", "-frames:v", str(round(total * FPS) - round(play * FPS)), "-c:v", "libx264rgb", "-qp", "0", "-preset", "veryslow", parts + "/card.mkv"], check=True)
    sys.exit(0)
inp, f, va, k, edge = [], [], "", 0, 0.0
for take, at, beats, z, up in edit["shots"]:
    # Whole frames: each cut falls on the frame nearest its beat.
    a, edge = round(edge * FPS), edge + beats * B
    length = (round(edge * FPS) - a) / FPS
    inp += ["-ss", str(at), "-t", f"{length:.4f}", "-i", f"{takes}/{take}/m.avi"]
    f.append(f"[{k}:v]fps={FPS},scale={round(W * z / 2) * 2}:{round(H * z / 2) * 2}:flags=lanczos,crop={W}:{H}:(iw-{W})/2:{up},setsar=1,setpts=PTS-STARTPTS,format=yuv420p[v{k}]")
    f.append(f"[{k}:a]aresample=48000,asetpts=PTS-STARTPTS,afade=t=in:d=0.03,afade=t=out:st={length - 0.03}:d=0.03[a{k}]")
    va += f"[v{k}][a{k}]"
    k += 1
c = edit["card"] * B
inp += ["-framerate", str(FPS), "-t", str(c), "-i", f"{card}/f_%04d.png"]
f.append(f"[{k}:v]fps={FPS},scale={W}:{H},setsar=1,format=yuv420p[v{k}];anullsrc=r=48000:cl=stereo,atrim=0:{c}[a{k}]")
va += f"[v{k}][a{k}]"
k += 1
f.append(f"{va}concat=n={k}:v=1:a=1[b0][ga]")
inp += ["-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-"]
f.append(f"[b0][{k}:v]overlay=0:0:eof_action=pass[vo]")
k += 1
inp += ["-ss", str(edit["music_at"]), "-t", str(total), "-i", str(next((repo / "game/audio").rglob(edit["music"])))]
f.append(f"[{k}:a]aresample=48000,volume={edit['music_db']}dB,afade=t=out:st={total - 0.35}:d=0.35[mu];[ga]volume={edit['game_db']}dB[gg]")
mix = "[mu][gg]"
k += 1
for i, (at, name, db) in enumerate(edit.get("sfx", [])):
    inp += ["-i", str(SFX / name)]
    f.append(f"[{k}:a]aresample=48000,aformat=channel_layouts=stereo,volume={db}dB,adelay={round(at * B * 1000)}:all=1[s{i}]")
    mix += f"[s{i}]"
    k += 1
f.append(f"{mix}amix={mix.count('[')}:normalize=0:duration=first,alimiter=limit=0.89[ao]")
p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", *inp, "-filter_complex", ";".join(f), "-map", "[vo]", "-map", "[ao]",
                      "-t", f"{total:.3f}", "-r", str(FPS), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-preset", "medium", "-crf", crf,
                      "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", out], stdin=subprocess.PIPE)
for n in range(round(play * FPS)):
    p.stdin.write(overlay(n / FPS).tobytes())
p.stdin.close()
sys.exit(p.wait() or print(f"cut3: {out} {total:.2f} s"))

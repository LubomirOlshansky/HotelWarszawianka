"""Puts the words of an edit file onto a finished cut, for a test version.
usage: python3 -I burn_words.py PixelifySans.ttf edit-v3-words.json IN.mp4 OUT.mp4
Runs make_text.py for the strips; the sound is copied. The final version is cut from the masters."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); font, ed, src, dst = sys.argv[1:5]
subprocess.run([sys.executable, "-I", H + "/make_text.py", font, ed], check=True)
T = json.load(open(H + "/text/index.json")); cmd = ["ffmpeg", "-v", "error", "-y", "-i", src]; f = []; last = "0:v"
for i, (p, a, b, y) in enumerate(T, 1):
    cmd += ["-i", f"{H}/text/{p}"]; f.append(f"[{last}][{i}:v]overlay=0:{y}:enable='between(n,{a},{b-1})'[v{i}]"); last = f"v{i}"
cmd += ["-filter_complex", ";".join(f) + f";[{last}]format=yuv420p[o]", "-map", "[o]", "-map", "0:a?", "-c:a", "copy", "-c:v", "libx264", "-preset", "slow", "-crf", "15",
        "-maxrate", "23M", "-bufsize", "46M", "-profile:v", "high", "-color_primaries", "bt709", "-color_trc", "bt709", "-colorspace", "bt709", "-movflags", "+faststart", dst]
subprocess.run(cmd, check=True); print("ok", dst)

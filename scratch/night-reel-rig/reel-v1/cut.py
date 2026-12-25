"""Cuts the reel: clips on the song's beats, text strips and one sound: the game's rain (the file to
post; the song is added in Instagram) or, with --song, the track itself (F's private test only).
usage: python3 -I cut.py CLIPS_DIR SOUND OUT.mp4 [--song] [--text] [--edit=edit-v2.json] [--cloud FRAMES_DIR]
--text lays the strips of make_subs.py (text/, drawn on the computer that cuts) over the picture."""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); ed = next((a[7:] for a in sys.argv if a.startswith("--edit=")), "edit.json")
E = json.load(open(f"{H}/{ed}")); T = json.load(open(H + "/text/index.json")) if E["text"] or "--text" in sys.argv else []
clips, rain, out = sys.argv[1:4]; cloud = sys.argv[sys.argv.index("--cloud") + 1] if "--cloud" in sys.argv else ""; song = "--song" in sys.argv
total = round(E["seconds"] * 30); C = E["cuts"]; cmd = ["ffmpeg", "-y", "-v", "error"]; f = []
for i, c in enumerate(C):
    a = round(c["in"] * 30); n = (round(C[i + 1]["at"] * 30) if i + 1 < len(C) else total) - round(c["at"] * 30)
    if cloud:
        d = f"{cloud}/{c['cloud']}.frames"; cmd += ["-framerate", "30", "-start_number", str(60 + a), "-i", d + "/f%08d.png"]; a = 0
    else:
        cmd += ["-i", f"{clips}/{c['clip']}.mp4"]
    lut = f",lut3d='{H}/{c['lut']}',scale=out_color_matrix=bt709:out_range=tv" if c.get("lut") else ""
    f.append(f"[{i}:v]trim=start_frame={a}:end_frame={a + n},setpts=PTS-STARTPTS{lut},scale=1080:1920,setsar=1,format=yuv420p[v{i}]")
f.append("".join(f"[v{i}]" for i in range(len(C))) + f"concat=n={len(C)}:v=1,fps=30[o0]")
for j, (p, a, b, y) in enumerate(T):
    cmd += ["-i", f"{H}/text/{p}"]
    f.append(f"[o{j}][{len(C) + j}:v]overlay=0:{y}:enable='between(n,{a},{b - 1})'[o{j + 1}]")
cmd += (["-ss", str(E["song_start"])] if song else ["-stream_loop", "-1"]) + ["-i", rain]
f.append(f"[{len(C) + len(T)}:a]volume={1 if song else 0.25},afade=t=in:d=0.02,atrim=0:{total / 30}[a]")
cmd += ["-filter_complex", ";".join(f), "-map", f"[o{len(T)}]", "-map", "[a]", "-frames:v", str(total), "-t", str(total / 30),
        "-c:v", "libx264", "-profile:v", "high", "-preset", "veryfast" if cloud else "slow", "-crf", "20" if cloud else "15", "-maxrate", "23M", "-bufsize", "23M",
        "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
        "-c:a", "aac", "-ar", "48000", "-ac", "2", "-b:a", "192k", "-movflags", "+faststart", out]
subprocess.run(cmd, check=True)

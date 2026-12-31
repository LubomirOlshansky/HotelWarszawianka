#!/usr/bin/env python3
"""Cut pictures into enlarged tiles for the reviewer of visible changes (agent crooked-check).

  python3 -I .claude/skills/screenshot-review/review_tiles.py PICTURE.png [MORE.jpg ...]
  python3 -I .claude/skills/screenshot-review/review_tiles.py CLIP.mp4 [--every=1.0]

A fault at the edge of a phone picture is 30 pixels high and is missed on the whole picture (F found some that two
threads had looked past, 31 Dec 2026). A picture gives six overlapping tiles, three across and two
down, each about 1200 pixels wide. A clip gives one frame every --every seconds (at most 12) and, read at 12 pictures
a second, the share of pictures that repeat the one before (docs/QUALITY-GATES.md has the limit).
Prints the folder of each; the tiles are in the system's temp folder, nothing is written in the repository.
Needs ffmpeg and ffprobe (Linux: apt-get install ffmpeg).
"""
import pathlib
import re
import subprocess
import sys
import tempfile

ACROSS, DOWN, OVERLAP, WIDTH = 3, 2, 0.12, 1200
RATE = 12
CLIPS = (".mp4", ".mov", ".webm", ".gif")


def run(*args: str) -> str:
    done = subprocess.run(args, capture_output=True, text=True)
    if done.returncode:
        sys.exit("review_tiles: " + (done.stderr.strip().splitlines() or ["failed: " + args[0]])[-1])
    return done.stdout + done.stderr


def tiles(picture: pathlib.Path, out: pathlib.Path) -> None:
    size = run("ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", str(picture))
    w, h = (int(n) for n in re.findall(r"\d+", size)[:2])
    tw, th = w / (ACROSS - (ACROSS - 1) * OVERLAP), h / (DOWN - (DOWN - 1) * OVERLAP)
    for row in range(DOWN):
        for col in range(ACROSS):
            x, y = col * tw * (1 - OVERLAP), row * th * (1 - OVERLAP)
            name = f"{('top', 'bottom')[row]}-{('left', 'middle', 'right')[col]}.png"
            run("ffmpeg", "-v", "error", "-y", "-i", str(picture), "-vf",
                f"crop={int(tw)}:{int(th)}:{int(x)}:{int(y)},scale={WIDTH}:-2:flags=lanczos", "-frames:v", "1", str(out / name))


def clip(video: pathlib.Path, out: pathlib.Path, every: float) -> None:
    run("ffmpeg", "-v", "error", "-y", "-i", str(video), "-vf", f"fps=1/{every}", "-frames:v", "12", str(out / "frame-%02d.png"))
    print(f"  {repeats(video):.0f} % of its pictures repeat the one before (read at {RATE} a second)")


def repeats(video: pathlib.Path) -> float:
    """The share (%) of the clip's pictures, at RATE a second, in which nothing moved since the one before."""
    def count(filters: str) -> int:
        out = run("ffmpeg", "-hide_banner", "-i", str(video), "-map", "0:v:0", "-vf", filters, "-fps_mode", "passthrough", "-f", "framemd5", "-")
        return sum(1 for line in out.splitlines() if re.match(r"\s*0,", line))
    whole = count(f"fps={RATE}")
    return 100.0 * (whole - count(f"fps={RATE},mpdecimate=max=0")) / max(1, whole)


def main() -> int:
    every, files = 1.0, []
    for a in sys.argv[1:]:
        if a.startswith("--every="):
            every = float(a.split("=")[1])
        else:
            files.append(pathlib.Path(a))
    if not files or any(str(f).startswith("-") for f in files):
        print(__doc__)
        return 2
    for f in files:
        if not f.is_file():
            sys.exit(f"review_tiles: no file {f}")
        out = pathlib.Path(tempfile.mkdtemp(prefix="review-"))
        print(f"{f.name}: {out}")
        if f.suffix.lower() in CLIPS:
            clip(f, out, every)
        else:
            tiles(f, out)
        for t in sorted(out.iterdir()):
            print("  " + t.name)
    return 0


if __name__ == "__main__":
    sys.exit(main())

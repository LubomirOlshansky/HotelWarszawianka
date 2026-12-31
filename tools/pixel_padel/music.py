"""Writes the pixel padel's tune: a chip loop of 16 bars at 124 beats a minute (31 s), original, in the pub's 8-bit style.

usage: python3 tools/pixel_padel/music.py [OUT.ogg]      (default game/audio/padel_px/deska_theme.ogg)

Four voices: a pulse lead with a soft echo, a second pulse on the off-beats, a triangle bass, noise drums. Eight bars of
the hook, eight of an answer that climbs back into it, so the loop has no seam. Needs numpy and ffmpeg; never run by the
game or CI.
"""

import subprocess
import sys
from pathlib import Path

import numpy as np

RATE, BPM = 32000, 124.0
STEP = 60.0 / BPM / 4.0  # a sixteenth
NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

# One bar a string, sixteen steps: a note and its octave holds until the next one, "." holds, "-" is silence.
LEAD = [
    "A4 . C5 . E5 . . D5 . C5 . A4 . . G4 .", "A4 . . . - . E4 . G4 . A4 . C5 . . .",
    "F4 . A4 . C5 . . D5 . C5 . A4 . . F4 .", "G4 . . . - . D5 . E5 . D5 . B4 . . .",
    "A4 . C5 . E5 . . G5 . E5 . D5 . . C5 .", "D5 . . . - . A4 . C5 . D5 . E5 . . .",
    "F5 . E5 . D5 . C5 . D5 . C5 . B4 . G4 .", "A4 . . . . . - . E5 . - . A5 . - .",
    "C5 . . E5 . . G5 . . . E5 . C5 . . .", "D5 . . F5 . . A5 . . . F5 . D5 . . .",
    "B4 . . D5 . . G5 . . . D5 . B4 . . .", "C5 . B4 . A4 . . . - . A4 . B4 . C5 .",
    "D5 . . C5 . . A4 . . . F4 . A4 . . .", "E5 . . D5 . . B4 . . . G4 . B4 . . .",
    "F5 . E5 . D5 . C5 . B4 . C5 . D5 . E5 .", "G5 . . F5 . . E5 . D5 . C5 . B4 . G4 .",
]  # fmt: skip
CHORDS = ["Am", "Am", "F", "G", "Am", "Dm", "F", "Am", "C", "Dm", "G", "Am", "F", "G", "F", "G"]
TONES = {"Am": ("A", "C", "E"), "F": ("F", "A", "C"), "G": ("G", "B", "D"), "Dm": ("D", "F", "A"), "C": ("C", "E", "G")}


def hz(name, octave):
    return 440.0 * 2.0 ** ((NAMES[name] - 9) / 12.0 + octave - 4)


def pulse(f, n, duty):
    t = np.arange(n) / RATE * f
    # A little rounder than a hard square, or the top of the phone's speaker rings.
    return np.clip((duty - (t % 1.0)) * RATE / f / 3.0, -1, 1) - (2 * duty - 1)


def tri(f, n):
    return np.abs((np.arange(n) / RATE * f % 1.0) * 4 - 2) - 1


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / "game/audio/padel_px/deska_theme.ogg")
    size = int(round(RATE * STEP * 16 * len(LEAD)))
    lead, rest = np.zeros(size), np.zeros(size)
    noise = np.random.default_rng(12).uniform(-1, 1, RATE)

    def put(track, at, wave):
        i = int(at * RATE)
        idx = (i + np.arange(len(wave))) % size  # a tail over the end lands on the start
        track[idx] += wave

    def env(n, fall, attack=0.003):
        t = np.arange(n) / RATE
        return np.minimum(t / attack, 1) * np.exp(-t * fall) * np.minimum((n - np.arange(n)) / 200.0, 1)

    for bar, line in enumerate(LEAD):
        steps, t0 = line.split(), bar * 16 * STEP
        root, third, fifth = TONES[CHORDS[bar]]
        for i, s in enumerate(steps):
            if s in ".-":
                continue
            held = 1
            while i + held < 16 and steps[i + held] == ".":
                held += 1
            n = int(held * STEP * RATE * 0.94)
            put(lead, t0 + i * STEP, pulse(hz(s[0], int(s[1])), n, 0.25 if bar < 8 else 0.5) * env(n, 3.2) * 0.16)
        for i in (2, 6, 10, 14):  # the off-beat stab
            n = int(STEP * 1.4 * RATE)
            for name in (third, fifth):
                put(rest, t0 + i * STEP, pulse(hz(name, 4), n, 0.125) * env(n, 14) * 0.05)
        for i, (name, up) in enumerate([(root, 0), (root, 0), (root, 1), (root, 0), (fifth, 0), (root, 0), (root, 1), (fifth, 0)]):
            n = int(STEP * 1.8 * RATE)
            put(rest, t0 + i * 2 * STEP, tri(hz(name, 2 + up), n) * env(n, 4) * 0.24)
        for i in range(16):
            t = t0 + i * STEP
            if i in (0, 8) or (i == 11 and bar % 2):
                n = int(0.16 * RATE)
                tt = np.arange(n) / RATE
                put(rest, t, np.sin(2 * np.pi * (52 * tt + 3.4 * (1 - np.exp(-tt * 32)))) * env(n, 16) * 0.42)
            if i in (4, 12) or (bar % 8 == 7 and i in (13, 14, 15)):
                n = int(0.12 * RATE)
                put(rest, t, noise[: n] * env(n, 26) * 0.17)
            if i % 2 == 0:
                n = int(0.03 * RATE)
                put(rest, t, np.diff(noise[1000 : 1001 + n]) * env(n, 110) * (0.09 if i % 4 == 2 else 0.05))
    echo = int(STEP * 3 * RATE)
    mix = lead + 0.28 * np.roll(lead, echo) + 0.12 * np.roll(lead, 2 * echo) + rest
    mix = np.tanh(mix * 1.25)
    mix *= 0.7 / np.abs(mix).max()
    out.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(RATE), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", str(out)],
        input=mix.astype(np.float32).tobytes(), check=True)  # fmt: skip
    print("%s: %.1f s, %d KB" % (out.name, size / RATE, out.stat().st_size // 1024))


if __name__ == "__main__":
    main()

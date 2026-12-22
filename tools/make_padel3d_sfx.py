"""Make the 3D padel mode's own sounds (original, synthesised from scratch, standard library only).

Usage: python3 -I tools/make_padel3d_sfx.py game/audio/padel3d [--only=name,...]

Every sound is a few decaying sines (what rings), filtered noise (what scrapes or clicks) and a fast
onset. The pitches, levels and decays were fitted to measurements of F's own padel game. Takes 1 to 3
of a sound differ a little, so a rally never repeats one file; sound3d.gd picks the take, the pitch and
the level by the speed of the ball. 16-bit mono WAVs at 32 kHz; `bed_*` are loops, seamless because
their noise is filtered round the loop.

  hit_flat     a struck ball: serve, drive, volley, smash: a short hollow tock with a bright click
  hit_soft     a brushed ball: lob, slice, drop, bandeja: lower and duller
  floor        the ball on turf over concrete: a low thud with a little sand
  glass        the ball on the back or side glass: a dull low bong that rings on
  fence        the ball on the steel mesh: a knock and a loose rattle
  net          the ball into the net or on the tape
  shoe         a shoe turning on sand: a short scuff
  clap_small / clap_big   the stands after a point, after a game
  ooh          the stands on a near miss
  bed_court / bed_hall    people and air round an open court; the same indoors, with the fans' hum
"""
import array
import math
import os
import random
import sys
import wave

RATE = 32000
TAU = math.tau


def tones(n, parts):
    """Sum of decaying sines from (Hz, level, decay seconds), each with its own start phase."""
    out = [0.0] * n
    for k, (f, amp, dec) in enumerate(parts):
        step, ph, w = math.exp(-1.0 / (dec * RATE)), k * 1.1, TAU * f / RATE
        for i in range(n):
            out[i] += amp * math.sin(w * i + ph)
            amp *= step
    return out


def band(x, lo, hi, loop=False):
    """Two one-pole low-passes less two slower ones: a soft band, `loop` runs it twice round."""
    for f, keep_low in ((hi, True), (hi, True), (lo, False), (lo, False)):
        k, s, y = 1.0 - math.exp(-TAU * f / RATE), 0.0, [0.0] * len(x)
        for turn in range(2 if loop else 1):
            for i, v in enumerate(x):
                s += (v - s) * k
                y[i] = s if keep_low else v - s
        x = y
    return x


def hiss(n, rnd, lo, hi, amp, dec):
    """A burst of band noise of about `amp` (RMS) falling by `dec` seconds."""
    x = band([rnd.uniform(-1, 1) for _ in range(n)], lo, hi)
    rms = math.sqrt(sum(v * v for v in x) / n) or 1.0
    return [v * amp / rms * math.exp(-i / (dec * RATE)) for i, v in enumerate(x)]


def add(*xs):
    return [sum(v) for v in zip(*xs)]


def soft_start(x, seconds):
    n = int(seconds * RATE)
    return [v * (i / n if i < n else 1.0) for i, v in enumerate(x)]


def muffle(x, f=8500):
    """Air and a soft ball: nothing above about 10 kHz."""
    k = 1.0 - math.exp(-TAU * f / RATE)
    for _ in range(3):
        s, y = 0.0, []
        for v in x:
            s += (v - s) * k
            y.append(s)
        x = y
    return x


def hit(rnd, root, bright, dull):
    """The face of the racket is a drum with a foam core: partials near 1, 2, 3, 5 and 7.4."""
    n, j = int(0.16 * RATE), lambda: rnd.uniform(0.97, 1.03)
    ring = tones(n, [(117 * j(), 0.30, 0.026), (root * j(), 0.80, 0.0145 + dull * 0.007),
                     (root * 2.02 * j(), 0.36, 0.019), (root * 2.98 * j(), 0.24, 0.026),
                     (root * 5.07 * j(), 0.15 * bright, 0.020), (root * 7.5 * j(), 0.10 * bright, 0.016)])
    return muffle(soft_start(add(ring, hiss(n, rnd, 2000, 9000, 0.24 * bright, 0.011), hiss(n, rnd, 500, 1800, 0.10, 0.016)), 0.0012))


def floor(rnd):
    n, j = int(0.2 * RATE), lambda: rnd.uniform(0.96, 1.04)
    return soft_start(add(tones(n, [(93 * j(), 0.42, 0.034), (193 * j(), 0.62, 0.015), (320 * j(), 0.34, 0.015), (517 * j(), 0.20, 0.014), (760 * j(), 0.08, 0.012)]),
                          hiss(n, rnd, 1100, 4500, 0.27, 0.014), hiss(n, rnd, 3000, 7000, 0.04, 0.035)), 0.0015)


def glass(rnd):
    n, j = int(0.6 * RATE), lambda: rnd.uniform(0.98, 1.02)
    return soft_start(add(tones(n, [(98 * j(), 0.25, 0.05), (207 * j(), 0.62, 0.075), (385 * j(), 0.50, 0.066), (683 * j(), 0.34, 0.060),
                                    (1120 * j(), 0.10, 0.045), (1664 * j(), 0.06, 0.035), (2890 * j(), 0.04, 0.022)]),
                          hiss(n, rnd, 1500, 6000, 0.10, 0.006)), 0.0010)


def fence(rnd):
    n, j = int(0.55 * RATE), lambda: rnd.uniform(0.96, 1.04)
    x = add(tones(n, [(88 * j(), 0.2, 0.02), (205 * j(), 0.55, 0.017), (404 * j(), 0.34, 0.06)]
                  + [(f * j(), 0.15, rnd.uniform(0.06, 0.12)) for f in (708, 1107, 1904, 2197, 2414, 2642, 3480, 4310)]),
            hiss(n, rnd, 1800, 6000, 0.16, 0.022))
    for k in range(7):  # loose wires ticking against their posts, sparser as it settles
        at = int((0.018 + 0.011 * k + 0.006 * k * k * rnd.uniform(0.7, 1.2)) * RATE)
        tick = tones(500, [(rnd.uniform(2100, 3900), 0.2 * 0.8 ** k, 0.004), (rnd.uniform(4500, 6200), 0.08 * 0.78 ** k, 0.003)])
        for i, v in enumerate(tick):
            if at + i < n:
                x[at + i] += v
    return muffle(soft_start(x, 0.0012))


def net(rnd):
    n = int(0.22 * RATE)
    return soft_start(add(tones(n, [(128, 0.4, 0.03), (236, 0.2, 0.02)]), hiss(n, rnd, 250, 1500, 0.26, 0.028), hiss(n, rnd, 2500, 6000, 0.05, 0.04)), 0.004)


def shoe(rnd):
    n = int(0.13 * RATE)
    x = hiss(n, rnd, 900, 5200, 0.30, 0.2)
    return [v * math.sin(math.pi * i / n) ** 1.5 * (0.75 + 0.25 * math.sin(TAU * 47 * i / RATE)) for i, v in enumerate(x)]


def claps(rnd, seconds, people, rate):
    """Each person claps at their own pace and dies away at their own time."""
    n = int(seconds * RATE)
    out = [0.0] * n
    shots = [hiss(420, rnd, rnd.uniform(500, 1100), rnd.uniform(2200, 5200), 1.0, rnd.uniform(0.0025, 0.005)) for _ in range(14)]
    for _ in range(people):
        t, gap, end = rnd.uniform(0.02, 0.32), 1.0 / (rate * rnd.uniform(0.8, 1.25)), seconds * rnd.uniform(0.45, 0.95)
        level = rnd.uniform(0.25, 1.0) ** 2
        while t < end:
            shot, at = rnd.choice(shots), int(t * RATE)
            g = level * min(1.0, (end - t) / (seconds * 0.45)) * rnd.uniform(0.7, 1.0)
            for i, v in enumerate(shot):
                if at + i < n:
                    out[at + i] += v * g
            t += gap * rnd.uniform(0.9, 1.1)
    return out


def voices(rnd, n, count, glide, vowel, loop=False):
    """A crowd's throat: `count` buzzing voices through two vowel bands."""
    out = [0.0] * n
    for _ in range(count):
        f, ph, amp, drift = rnd.choice((rnd.uniform(105, 165), rnd.uniform(185, 270))), rnd.random(), rnd.uniform(0.4, 1.0), rnd.uniform(0.96, 1.04)
        if loop:
            f = round(f * n / RATE) * RATE / n
        for i in range(n):
            ph += f * (drift * (1.0 + glide * math.sin(math.pi * i / n)) if not loop else 1.0) / RATE
            ph -= ph >= 1.0
            out[i] += amp * (1.0 - 2.0 * ph)
    a, b = band(out, vowel[0] * 0.75, vowel[0] * 1.3, loop), band(out, vowel[1] * 0.8, vowel[1] * 1.25, loop)
    return [x + 0.5 * y for x, y in zip(a, b)]


def ooh(rnd):
    n = int(1.15 * RATE)
    x = add(voices(rnd, n, 26, 0.16, (380, 820)), hiss(n, rnd, 300, 1400, 0.5, 9.0))
    return [v * math.sin(math.pi * min(1.0, i / n) ** 0.6) ** 1.6 for i, v in enumerate(x)]


def bed(rnd, hall):
    """Ten seconds of people talking: noise in the speech bands, each swelling on whole turns of the loop."""
    n = 10 * RATE
    out = [0.0] * n
    plan = [(90, 220, 0.8), (220, 450, 0.9), (450, 900, 0.8), (900, 1800, 0.62), (1800, 3600, 0.42), (3600, 8000, 0.22)]
    if hall:
        plan = [(38, 95, 1.0), (95, 220, 0.85), (220, 450, 0.75), (450, 900, 0.75), (900, 1800, 0.62), (1800, 3600, 0.40), (3600, 8000, 0.20)]
    for lo, hi, level in plan:
        x = band([rnd.uniform(-1, 1) for _ in range(n)], lo, hi, True)
        rms = math.sqrt(sum(v * v for v in x) / n)
        waves = [(rnd.randint(2, 34), rnd.random(), rnd.uniform(0.05, 0.16)) for _ in range(7)]
        for i in range(n):
            out[i] += x[i] * level / rms * (1.0 + sum(a * math.sin(TAU * (k * i / n + p)) for k, p, a in waves))
    talk = voices(rnd, n, 18, 0.0, (520, 1350), True)
    top = max(map(abs, talk))
    turns = [(rnd.randint(9, 40), rnd.random()) for _ in range(5)]
    for i in range(n):
        out[i] += talk[i] / top * 1.5 * max(0.0, sum(math.sin(TAU * (k * i / n + p)) for k, p in turns) / 5)
    return out


PLAN = {
    "hit_flat": (3, 0.86, lambda r: hit(r, 270 * r.uniform(0.96, 1.05), 1.0, 0.0)),
    "hit_soft": (3, 0.86, lambda r: hit(r, 226 * r.uniform(0.95, 1.06), 0.62, 0.7)),
    "floor": (3, 0.8, floor), "glass": (3, 0.8, glass), "fence": (2, 0.8, fence), "net": (2, 0.7, net), "shoe": (3, 0.6, shoe),
    "clap_small": (2, 0.7, lambda r: claps(r, 1.7, 22, 4.6)), "clap_big": (1, 0.7, lambda r: claps(r, 3.4, 60, 5.0)),
    "ooh": (1, 0.6, ooh), "bed_court": (1, 0.5, lambda r: bed(r, False)), "bed_hall": (1, 0.5, lambda r: bed(r, True)),
}


def main():
    folder = sys.argv[1]
    only = next((a[7:].split(",") for a in sys.argv if a.startswith("--only=")), None)
    os.makedirs(folder, exist_ok=True)
    for name, (takes, peak, make) in PLAN.items():
        if only and name not in only:
            continue
        for take in range(1, takes + 1):
            x = make(random.Random(name + str(take)))
            if not name.startswith("bed"):  # end on silence
                tail = min(len(x), int(0.012 * RATE))
                for i in range(tail):
                    x[-1 - i] *= i / tail
            top = max(map(abs, x))
            with wave.open(os.path.join(folder, "%s_%d.wav" % (name, take)), "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(RATE)
                w.writeframes(array.array("h", (int(v / top * peak * 32767) for v in x)).tobytes())
            rms = math.sqrt(sum(v * v for v in x) / len(x)) / top * peak
            print("%-13s take %d  %.2f s  rms %.1f dB" % (name, take, len(x) / RATE, 20 * math.log10(rms)))


main()

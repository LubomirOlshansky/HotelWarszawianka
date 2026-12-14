"""ŚPISZ? / MY NIE — Astra 6.3. Warsaw, five bars, two rooms.

Run with Python, NumPy, SciPy and ffmpeg. Source: music_a.mp3. Frame positions on the
score are times, so e.g. 3.75 really is a sixteenth, at sample 6000.
"""
from pathlib import Path
import subprocess

import numpy as np
from scipy import signal
from scipy.io import wavfile
from scipy.ndimage import maximum_filter1d

SR = 48000
FRAME = 1600
N = 300 * FRAME
TAU = 2 * np.pi


def pitch(note):
    # Scientific pitch spelling, as in Bb2 or C#4.
    step = dict(C=0, D=2, E=4, F=5, G=7, A=9, B=11)[note[0]]
    return 440 * 2 ** ((step - 9 - ('b' in note) + ('#' in note)) / 12 + int(note[-1]) - 4)


def time(seconds):
    return np.arange(round(seconds * SR)) / SR


def edge(t, a, r):
    return (np.sin(np.minimum(1, t / a) * np.pi / 2) *
            np.sin(np.minimum(1, (t[-1] - t) / r) * np.pi / 2)) ** 2


def band(x, lo, hi):
    filt = signal.butter(2, [lo, hi], 'bandpass', fs=SR, output='sos')
    return signal.sosfilt(filt, x)


def ring(x, h):
    """Periodise the complete linear convolution, including the last sample."""
    y = signal.fftconvolve(x, h)
    tail = y[N:]
    y[:len(tail)] += tail
    return y[:N]


class Rooms:
    def __init__(self):
        self.random = np.random.default_rng(63027)
        self.direct = np.zeros((2, N))
        self.send = np.zeros_like(self.direct)

    def grain(self, t, lo, hi):
        x = band(self.random.standard_normal(len(t)), lo, hi)
        return x / np.std(x)

    def play(self, frame, x, gain, pan=0, send=0):
        pos = round(frame * FRAME) % N
        angle = (1 + pan) * np.pi / 4
        y = gain * x[None, :] * np.array([[np.cos(angle)], [np.sin(angle)]])
        k = min(N - pos, len(x))
        for buf, level in ((self.direct, 1), (self.send, send)):
            buf[:, pos:pos+k] += level * y[:, :k]
            buf[:, :len(x)-k] += level * y[:, k:]

    def key(self, frame, note, gain, pan=0, glass=False, length=1, send=.55):
        # A pair of slightly unequal strings sharing a felt damper, or a
        # struck glass with a bending rim. The first mode is common to both.
        t = time(1.75 * length)
        p = TAU * pitch(note) * t
        u = t / length
        if glass:
            bend = .48 * (1 - np.exp(-60*t))
            x = np.sin(p+bend) * np.exp(-3.45*u)
            x += .25 * np.sin(2.712*p+2*bend) * np.exp(-5.5*u)
            x += .135 * np.sin(4.091*p) * np.exp(-11*u)
            x += .07 * np.sin(6.48*p) * np.exp(-28*u)
            x += .068 * self.grain(t, 3100, 8200) * np.exp(-165*t)
            x *= edge(t, .002, .05)
        else:
            x = (.68*np.sin(p) + .32*np.sin(p*1.0017)) * np.exp(-3.3*u)
            x += .36 * np.sin(2.003*p+.3) * np.exp(-7.5*u)
            x += .13 * np.sin(3.011*p+.6) * np.exp(-13*u)
            x += .11 * self.grain(t, 380, 2200) * np.exp(-68*t)
            x *= edge(t, .009, .055)
        # A shared wooden sill. Its pitch stays put as the melody climbs.
        x += .13 * np.sin(TAU*184*t) * np.exp(-34*t) * edge(t, .002, .01)
        self.play(frame, x, gain, pan, send)

    def render(self):
        # Different reflection times from the two street fronts. Keep
        # low notes dry. Feed the opposite wall a little of each room.
        out = self.direct.copy()
        send = self.send
        t = time(1.85)
        for c, wall in enumerate((124.18265, 109.54159)):
            h = self.grain(t, 230, 5200)*np.exp(-4.75*t)*edge(t, .055, .13)
            h *= .29 / np.linalg.norm(h)
            for delay, level in ((.018+.004*c, .23), (.049-.006*c, .17),
                                 (wall/343, .115)):
                h[round(delay*SR)] += level
            out[c] += ring(.84*send[c]+.32*send[1-c], h)
        return out


BEAT = 15 * FRAME


def original():
    raw = subprocess.check_output([
        'ffmpeg', '-v', 'error', '-i', str(Path(__file__).with_name('music_a.mp3')),
        '-ar', str(SR), '-ac', '2', '-f', 'f32le', '-'])
    audio = np.frombuffer(raw, '<f4').reshape(-1, 2).T.astype(float)
    assert audio.shape == (2, N)
    # Measure the leading edge of the bright attack, not the later bass peak.
    # Fold the first 16 strikes into 0.5 ms bins, centered search ± quarter beat.
    high = signal.sosfilt(signal.butter(2, 4000, 'high', fs=SR, output='sos'),
                          audio.mean(axis=0))
    grid = np.roll(high, BEAT//4).reshape(20, -1, 24)[:16, :500]
    rms = np.sqrt(np.mean(grid**2, axis=-1))
    onset = np.diff(rms, axis=1).mean(axis=0)
    phase = (1 + np.argmax(onset))*24 - BEAT//4
    peaks = (np.argmax(rms, axis=1)*24 - BEAT//4)
    print('Source attack offset (samples):', phase, 'peak bins:', peaks)
    assert np.max(np.abs(peaks-phase)) <= 144 and abs(phase) < 96
    return np.roll(audio, -phase, axis=1)


def compose():
    src = original()
    # Make a two-beat opening in the original after its fourth strike.
    # Let the source's own release sound there, then play beats 4..15
    # uninterrupted. Its last second wraps under the very first strike.
    t = np.arange(N)/FRAME
    bed = np.roll(src, 2*BEAT, axis=1)
    bed[:, 2*BEAT:6*BEAT] = 0
    head = src[:, :4*BEAT].copy()
    head *= edge(time(2), .00065, .024)
    bed[:, :4*BEAT] += head
    bed[:, 4*BEAT:6*BEAT] = src[:, 16*BEAT:18*BEAT]*edge(time(1), .008, .055)
    bed[:, 6*BEAT:6*BEAT+40] *= np.sin(np.linspace(0, np.pi/2, 40))**2
    # The street pulls away, then comes close. A short catch before Ś.
    bed *= np.interp(t, [0, 15, 30, 45, 60, 89, 90, 120, 150, 180, 205, 207,
                         209.6, 210, 224, 225, 240, 255, 270, 299],
                     [.99, .94, .82, .61, .53, .41, .42, .65, .84, .91, .94, .08,
                      .08, .75, .75, .96, .92, 1, .98, .99])
    s = Rooms()
    # Two rooms catch pitches already in the recording (440, 392, 294 Hz).
    s.key(75, 'A5', .17, -.05, length=1.35)
    s.key(90, 'G5', .115, -.20, True)
    s.key(150, 'D5', .096, -.21)
    s.key(157.5, 'A5', .078, .43, True)
    s.key(210, 'A5', .163, -.05)
    s.key(225, 'G5', .139, .56, True)
    s.key(225, 'D5', .105, -.55)
    for k, note in enumerate('A5 G5 D5 A4 G4 D4'.split()):
        s.key(255+2.5*k, note, .095, .58*(-1)**k, k % 2 == 0, .42)
    # The dot inhales. Keep its reflection past the file boundary.
    back = Rooms()
    back.key(0, 'A5', 1, length=.57)
    s.play(285, back.direct[0, :BEAT][::-1]*edge(time(.5), .06, .012),
           .14, -.05, .72)
    rooms = s.render()
    print('Added voices vs synth (dB RMS):', 20*np.log10(rooms.std()/bed.std()))
    mix = bed + rooms
    # Stereo-linked crest control, with the same look-ahead across zero.
    crest = maximum_filter1d(abs(mix).max(axis=0), 1441, mode='wrap')
    window = np.hanning(1201)
    env = np.roll(ring(crest, window/window.sum()), -600)
    mix /= np.maximum(1, env/.61)
    mix -= mix.mean(axis=1, keepdims=True)
    # One fixed gain, including oversampled wraparound peaks.
    peak = np.abs(signal.resample_poly(mix, 4, 1, axis=1, padtype='wrap')).max()
    return mix * min(10**(-1.9/20)/peak, 1.3)


def meter(x):
    """K-weighted half-second energies, ungated. 48 kHz BS.1770 stages."""
    b = [[1.53512486, -2.69169619, 1.19839281, 1, -1.69065929, .73248077],
         [1, -2, 1, 1, -1.99004745, .99007225]]
    y = signal.sosfilt(b, np.tile(x, 2), axis=-1)[:, N:]
    power = (y*y).sum(axis=0).reshape(20, -1).mean(axis=1)
    db = -.691 + 10*np.log10(power)
    print('Frame   LU(K)   relative amplitude')
    for i, v in enumerate(db):
        print(f'{15*i:5d} {v:7.2f}   {100*np.sqrt(power[i]/power.max()):4.1f}%')


if __name__ == '__main__':
    mix = compose()
    path = Path(__file__).with_name('music.wav')
    wavfile.write(path, SR, mix.T.astype(np.float32))
    rate, check = wavfile.read(path)
    assert rate == 48000 and check.shape == (480000, 2)
    assert np.isfinite(check).all() and np.max(np.abs(check)) < 1
    print(path.name, rate, check.shape)
    step = np.max(np.abs(check[0]-check[-1]))
    print('Seam step:', step, 'vs 95th percentile:',
          np.percentile(abs(np.diff(check, axis=0)), 95))
    assert step < np.percentile(abs(np.diff(check, axis=0)), 75)
    assert np.max(abs(check.mean(axis=0, dtype=float))) < 1e-7
    meter(check.T)

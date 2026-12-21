"""usage: python3 -I grade.py LOOK in.png out.png [seed]
Night reel grade mock-ups. LOOK: A (2 a.m.), B (cold rain), C (sodium noir), N1 (game proposal)."""
import sys
import numpy as np
from PIL import Image, ImageFilter

LOOKS = {
    # rod: dark-area desaturation to blue-grey; split: shadow / light multipliers;
    # exp: exposure; curve: sRGB in->out points; sat; mist; hal: halation strength; vig; grain
    'N1': dict(rod=0.65, split=((1, 1, 1), (1, 1, 1)), exp=1.0, curve=((0, .02), (1, 1)), sat=1.0, mist=0, hal=0, vig=0, grain=0),
    'A': dict(rod=0.7, split=((0.86, 0.98, 1.12), (1.08, 1.0, 0.86)), exp=0.85,
              curve=((0, .03), (.15, .11), (.4, .36), (.7, .7), (1, .94)), sat=0.82, mist=0.22, hal=0.55, vig=0.35, grain=0.025),
    'B': dict(rod=0.85, split=((0.84, 0.98, 1.14), (1.0, 1.0, 0.97)), exp=0.78,
              curve=((0, .035), (.15, .1), (.4, .33), (.7, .66), (1, .9)), sat=0.62, mist=0.32, hal=0.3, vig=0.4, grain=0.03),
    'C': dict(rod=0.55, split=((0.8, 1.0, 1.1), (1.14, 1.0, 0.78)), exp=0.9,
              curve=((0, .015), (.15, .08), (.4, .36), (.7, .74), (1, 1)), sat=0.9, mist=0.12, hal=0.6, vig=0.35, grain=0.025),
}


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def blur(arr, sigma):
    im = Image.fromarray((np.clip(arr, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(sigma))).astype(float) / 255


def grade(a, L, seed=0):
    p = LOOKS[L]
    W = np.array([0.2126, 0.7152, 0.0722])
    lin = a ** 2.2
    l = lin @ W
    k = 1 - smooth(l, 0.008, 0.06)
    rod = l[..., None] * np.array([0.80, 0.95, 1.25])
    lin = lin * (1 - p['rod'] * k[..., None]) + rod * (p['rod'] * k[..., None])
    t = smooth(lin @ W, 0.01, 0.25)[..., None]
    lin = lin * (np.array(p['split'][0]) * (1 - t) + np.array(p['split'][1]) * t) * p['exp']
    s = np.clip(lin, 0, 1) ** (1 / 2.2)
    xs, ys = zip(*p['curve'])
    s = np.interp(s, xs, ys)
    y = (s @ W)[..., None]
    warm = smooth(s[..., 0] - s[..., 2], 0.1, 0.4)[..., None] * smooth(y, 0.4, 0.8)
    sat = p['sat'] + (1 - p['sat']) * warm  # lamps keep their colour
    s = y + (s - y) * sat
    if p['mist']:
        s = s + (np.maximum(s, blur(s, a.shape[1] / 90)) - s) * p['mist']
    if p['hal']:
        bright = s * smooth(s @ W, 0.55, 0.9)[..., None]
        h = blur(bright, a.shape[1] / 38) * np.array([1.0, 0.6, 0.35])
        s = 1 - (1 - s) * (1 - np.clip(h * p['hal'] * 1.6, 0, 1))
    if p['vig']:
        hh, ww = s.shape[:2]
        yy, xx = np.mgrid[0:hh, 0:ww]
        d = np.hypot((xx / ww - 0.5) * 1.0, (yy / hh - 0.5) * 0.8)
        s = s * (1 - p['vig'] * smooth(d, 0.25, 0.7))[..., None]
    if p['grain']:
        rng = np.random.default_rng(seed)
        n = rng.normal(0, p['grain'], s.shape[:2])[..., None]
        s = s + n * (0.5 + 0.5 * (1 - (s @ W)[..., None]))
    return np.clip(s, 0, 1)


if __name__ == '__main__':
    L, src, dst = sys.argv[1:4]
    a = np.asarray(Image.open(src).convert('RGB')).astype(float) / 255
    out = grade(a, L, int(sys.argv[4]) if len(sys.argv) > 4 else 0)
    Image.fromarray((out * 255 + 0.5).astype(np.uint8)).save(dst)

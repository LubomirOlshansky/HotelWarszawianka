"""grade.py OUTDIR [LOOK]: grades OUTDIR/frames (shots 2..481, film.sh) in look 5 "Quiet autumn" (F's pick of the
looks was "5 or 6"), and writes OUTDIR/mlotek-v13-INSTAGRAM-no-song.mp4: 1080x1920, 60 fps, 8 s, an exact loop.
Needs numpy, Pillow and ffmpeg. No song goes in here."""
import sys, subprocess
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from looks2 import LOOKS, adapt
OUT = sys.argv[1]
LOOK = int(sys.argv[2]) if len(sys.argv) > 2 else 5
FRAMES = [f'{OUT}/frames/shot_{i:04d}.png' for i in [481] + list(range(2, 481))]   # shot 481 is t 0 again


def one(path):
    a = np.asarray(Image.open(path).convert('RGB'))
    assert a.shape == (1920, 1080, 3), (path, a.shape)
    return LOOKS[LOOK - 1][1](adapt(a, 2.2)).tobytes()


if __name__ == '__main__':
    enc = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', '1080x1920', '-framerate', '60', '-i', '-',
        '-vf', 'scale=out_color_matrix=bt709:out_range=tv,format=yuv420p', '-c:v', 'libx264', '-crf', '12', '-preset', 'slow',
        '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', '-movflags', '+faststart',
        f'{OUT}/mlotek-v13-INSTAGRAM-no-song.mp4'], stdin=subprocess.PIPE)
    with ProcessPoolExecutor(8) as ex:
        for raw in ex.map(one, FRAMES, chunksize=2):
            enc.stdin.write(raw)
    enc.stdin.close()
    sys.exit(enc.wait())

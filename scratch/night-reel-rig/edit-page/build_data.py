#!/usr/bin/env python3
"""Build the edit page's data.js (and, in the cloud, stand-in previews) from master.json.

  python3 -I build_data.py --out=DIR [--frames=/tmp/rn/h] [--only=1-22] [--song=song.m4a] [--note=TEXT]
With --frames it draws previews/ and thumbs/ from the cloud takes. Without it, it reads the
lengths of the previews already in DIR (the Mac's real clips). Clips with no preview are left out.
"""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
A = dict(a[2:].split('=', 1) for a in sys.argv[1:] if '=' in a)
H = os.path.dirname(os.path.abspath(__file__)); out = A['out']
D = json.load(open(H + '/master.json'))
for d in ('previews', 'thumbs'): os.makedirs(f'{out}/{d}', exist_ok=True)
name = lambda n: '%02d' % n if isinstance(n, int) else n.lower()

def ff(*a): subprocess.run(['ffmpeg', '-v', 'error', '-y', *a], check=True)

def one(c):
    c['f'] = name(c['n']); mp4 = f"{out}/previews/{c['f']}.mp4"; jpg = f"{out}/thumbs/{c['f']}.jpg"
    if 'frames' in A and not os.path.exists(mp4):
        d = f"{A['frames']}/{c['cloud']}.frames"; fs = sorted(x for x in os.listdir(d) if x[0] == 'f' and x[-4:] in ('.jpg', '.png'))[60:]
        lst = f'/tmp/lst_{c["f"]}.txt'
        open(lst, 'w').write(''.join(f"file '{d}/{x}'\nduration {1/30:.6f}\n" for x in fs))
        ff('-f', 'concat', '-safe', '0', '-i', lst, '-vf', 'scale=360:640:force_original_aspect_ratio=increase,crop=360:640,fps=30', '-an', '-c:v', 'libx264',
           '-pix_fmt', 'yuv420p', '-crf', A.get('crf', '27'), '-g', '8', '-movflags', '+faststart', mp4)
    if not os.path.exists(mp4): return None
    c['seconds'] = round(float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', mp4], capture_output=True, text=True).stdout), 2)
    if not os.path.exists(jpg): ff('-ss', str(c['seconds'] / 2), '-i', mp4, '-frames:v', '1', '-vf', 'scale=270:480', '-q:v', '4', jpg)
    return c

with ThreadPoolExecutor(3) as ex: D['clips'] = [c for c in ex.map(one, D['clips']) if c]
have = {c['n']: c for c in D['clips']}; D['thumbAt'] = {}
for c in D['cuts'] + D['palace']['cuts']:  # the picture of the very moment used, for the cut list
    f = have[c['n']]['f']; jpg = f"{f}-cut.jpg"
    ff('-ss', str(c['in'] + .3), '-i', f"{out}/previews/{f}.mp4", '-frames:v', '1', '-vf', 'scale=270:480', '-q:v', '4', f'{out}/thumbs/{jpg}')
    D['thumbAt'][f"{c['n']}@{c['in']:g}"] = jpg
for c in D['clips']: c.pop('cloud', None)
D['song'] = A.get('song', ''); D['note'] = A.get('note', '')
D['open'] = json.load(open(H + '/open.json'))
open(out + '/data.js', 'w').write('window.REEL=' + json.dumps(D, ensure_ascii=False) + ';\n')
print(len(D['clips']), 'clips')

#!/bin/bash
# take.sh NAME CAMX,CAMZ [SIZE]
CLK=21:30 CAM=$2 /tmp/drive/run2.sh /tmp/drive/q/drive.json $1 ${3:-540x960} /tmp/drive/q/$1 --film-street=wola
python3 -I - $1 <<'PY'
import sys,glob
from PIL import Image
n=sys.argv[1]; fs=sorted(glob.glob(f'/tmp/drive/q/{n}/*.png'))[60:]
s=Image.new('RGB',(270*4,480))
for i in range(4): s.paste(Image.open(fs[i*(len(fs)-1)//3]).convert('RGB').resize((270,480)),(270*i,0))
s.save(f'/tmp/drive/q/{n}.jpg',quality=85)
PY

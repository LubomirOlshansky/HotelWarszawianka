"""cut_chase.py OUT.mp4: cut the quiet chase draft from /tmp/drive/q takes, cuts on the beat (91 BPM).
The beat is a placeholder of our own; the reel is posted without a song."""
import glob, math, sys, wave, array, subprocess, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
Q='/tmp/drive/q'; W,H=540,960; FPS=30; BEAT=60/91
font=ImageFont.truetype('/tmp/drive/font/package/files/damion-latin-400-normal.woff2',112)
glow=Image.new('RGBA',(W,H))
def put(im,col,dx=0,dy=0):
    d=ImageDraw.Draw(im)
    for s,y in (('Warsaw',170),('Drive',268)):
        d.text(((W-d.textlength(s,font=font))/2+dx,y+dy),s,font=font,fill=col)
put(glow,(255,40,140,200)); title=glow.filter(ImageFilter.GaussianBlur(9))
put(title,(0,0,0,170),2,3); put(title,(255,62,150,255))
os.makedirs(f'{Q}/cut',exist_ok=True)
for f in glob.glob(f'{Q}/cut/*.jpg'): os.remove(f)
n=0; beats=0
for take,nb in (('t1',4),('t2',4),('t3',4),('t4',4),('t5',4),('t6',5)):
    fs=sorted(glob.glob(f'{Q}/{take}/*.png'))[60:]
    beats+=nb; end=round(beats*BEAT*FPS)
    assert end-n<=len(fs), (take,end-n,len(fs))
    for i in range(end-n):
        im=Image.open(fs[i]).convert('RGBA')
        if take=='t1': im.alpha_composite(title)
        im.convert('RGB').save(f'{Q}/cut/{n:05d}.jpg',quality=95); n+=1
T=n/FPS; R=44100
a=[0.0]*int(T*R)
def add(t,sig):
    s=int(t*R)
    for k,v in enumerate(sig):
        if s+k<len(a): a[s+k]+=v
def kick():
    ph=0; out=[]
    for k in range(int(.25*R)):
        t=k/R; ph+=2*math.pi*(45+90*math.exp(-t*30))/R; out.append(.5*math.sin(ph)*math.exp(-t*14))
    return out
def bass(f,d):
    out=[]; y=0
    for k in range(int(d*R)):
        t=k/R; saw=2*((f*t)%1)-1+2*((f*1.006*t)%1)-1
        y+=0.07*(saw-y); out.append(.16*y*min(1,t*80)*min(1,(d-t)*40))
    return out
K=kick(); roots=[55,55,43.65,49]
for i in range(beats):
    t=i*BEAT; r=roots[(i//4)%4]
    add(t,K); add(t,bass(r,BEAT/2*.9)); add(t+BEAT/2,bass(r*2,BEAT/2*.8))
with wave.open(f'{Q}/beat.wav','wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
    w.writeframes(array.array('h',[int(max(-1,min(1,v))*30000) for v in a]).tobytes())
subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','30','-i',f'{Q}/cut/%05d.jpg','-i',f'{Q}/beat.wav',
 '-af','loudnorm=I=-15:TP=-1.5','-vf','format=yuv420p','-c:v','libx264','-crf','17','-c:a','aac','-ar','48000','-b:a','192k',
 '-shortest',sys.argv[1]],check=True)
print(n,T)

import glob, shutil, subprocess, wave, math, array, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter
W,H=720,1280
pink=ImageFont.truetype('font/package/files/damion-latin-400-normal.woff2',150)
pink_s=ImageFont.truetype('font/package/files/damion-latin-400-normal.woff2',96)
sub=ImageFont.truetype('/home/user/hotelwarszawianka/game/fonts/ui/IBMPlexSans-SemiBold.ttf',42)
def seq(pat): return sorted(glob.glob(pat))
street=lambda d,a,n:[f'{d}/f{ i:08d}.png'.replace(' ','') for i in range(a,a+n)]
def text(im,s,font,y,fill,glow=None):
    d=ImageDraw.Draw(im); w=d.textlength(s,font=font); x=(W-w)/2
    if glow:
        g=Image.new('RGBA',(W,H)); ImageDraw.Draw(g).text((x,y),s,font=font,fill=glow)
        im.alpha_composite(g.filter(ImageFilter.GaussianBlur(12)))
        d=ImageDraw.Draw(im)
    d.text((x+2,y+3),s,font=font,fill=(0,0,0,170)); d.text((x,y),s,font=font,fill=fill)
PINK=(255,62,150,255); GLOW=(255,40,140,190)
def title(im,i):
    text(im,'Warsaw',pink,250,PINK,GLOW); text(im,'Drive',pink,385,PINK,GLOW)
def call(im,i): text(im,'„Masz pięć minut.”',sub,1040,(255,255,255,255))
def drive(im,i): pass
def cargo(im,i):
    if i>=18: text(im,'„Ma być cały.”',sub,1000,(255,255,255,255))
    if i>=40: text(im,'Around Warsaw',pink_s,230,PINK,GLOW)
shots=[(street('hero',62,78),title),
 (seq('s_phone/*.png'),call),
 (seq('s_windscreen/*.png'),drive),
 (street('bridge',62,81),drive),
 (seq('s_arm/*.png'),drive),
 (seq('s_kebab/*.png'),cargo)]
n=0; marks=[]
for files,ov in shots:
    marks.append(n/30)
    for i,f in enumerate(files):
        im=Image.open(f).convert('RGBA')
        if im.size!=(W,H): im=im.resize((W,H),Image.LANCZOS)
        ov(im,i); im.convert('RGB').save(f'cut/f/{n:05d}.jpg',quality=94); n+=1
T=n/30; R=44100; random.seed(3)
a=[0.0]*int(T*R)
def add(t,sig):
    s=int(t*R)
    for k,v in enumerate(sig):
        if 0<=s+k<len(a): a[s+k]+=v
beat=60/91
def kick(): 
    ph=0; out=[]
    for k in range(int(.25*R)):
        t=k/R; ph+=2*math.pi*(45+90*math.exp(-t*30))/R; out.append(.55*math.sin(ph)*math.exp(-t*14))
    return out
def bass(f,d):
    out=[]; y=0
    for k in range(int(d*R)):
        t=k/R; saw=2*((f*t)%1)-1+2*((f*1.006*t)%1)-1
        y+=0.07*(saw-y); out.append(.16*y*min(1,t*80)*min(1,(d-t)*40))
    return out
def pad(fs,d):
    return [.022*sum(math.sin(2*math.pi*f*k/R)+.4*math.sin(2*math.pi*f*2.003*k/R) for f in fs)*min(1,k/R/.6)*min(1,(d-k/R)/.6) for k in range(int(d*R))]
K=kick(); roots=[55,55,43.65,49]
t=0;i=0
while t<T:
    add(t,K); r=roots[(i//4)%4]
    add(t,bass(r,beat/2*.9)); add(t+beat/2,bass(r*2,beat/2*.8))
    if i%4==0: add(t,pad([r*4,r*4*1.1892,r*6],min(beat*4,T-t)))
    t+=beat;i+=1
# engine at the start, a click as the belt holds
add(0,[.10*(((62+40*min(1,k/R/.8))*k/R)%1-.5)*math.exp(-k/R*1.4)*min(1,k/R*20) for k in range(int(1.6*R))])
click=[.5*random.uniform(-1,1)*math.exp(-k/R*180) for k in range(int(.05*R))]
add(marks[5]+0.35,click); add(marks[5]+0.43,click)
with wave.open('cut/music.wav','wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
    w.writeframes(array.array('h',[int(max(-1,min(1,v))*30000) for v in a]).tobytes())
ring=int(marks[1]*1000)
subprocess.run(['ffmpeg','-y','-loglevel','error','-framerate','30','-i','cut/f/%05d.jpg','-i','cut/music.wav','-i','/home/user/hotelwarszawianka/game/audio/ui/ring.wav',
 '-filter_complex',f"[2:a]adelay={ring}|{ring},atrim=0:{marks[2]},volume=0.8[r];[1:a][r]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-15:TP=-1.5[a];[0:v]colorbalance=bs=0.06:gs=0.02:rh=0.04:bh=0.03,eq=contrast=1.05:saturation=1.08,format=yuv420p[v]",
 '-map','[v]','-map','[a]','-c:v','libx264','-crf','17','-c:a','aac','-ar','48000','-b:a','192k','-t',f'{T}','cut/drive.mp4'],check=True)
print(T,marks)

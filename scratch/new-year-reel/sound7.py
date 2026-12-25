import sys,subprocess
import json,numpy as np,wave
SR=48000;N=10*SR;out=np.zeros((N+SR*3,2));rng=np.random.default_rng(3)
def lp(x,f):
    X=np.fft.rfft(x);fr=np.fft.rfftfreq(len(x),1/SR);return np.fft.irfft(X/(1+(fr/f)**4)**.5,len(x))
def add(t,x,pan=0,g=1):
    i=int(t*SR)
    if i<0: x=x[-i:]; i=0
    n=min(len(x),len(out)-i)
    if n>0:
        out[i:i+n,0]+=x[:n]*g*(1-pan*.6); out[i:i+n,1]+=x[:n]*g*(1+pan*.6)
def boom(r):
    n=int(1.8*SR);t=np.arange(n)/SR
    body=lp(rng.standard_normal(n),170)*np.exp(-t*3.2)*9+np.sin(2*np.pi*(38*t+18*(1-np.exp(-t*14))/14*3))*np.exp(-t*7)*.9
    crack=lp(rng.standard_normal(n),2600)*np.exp(-t*38)*.8
    return (body+crack)*(r/70)
def crackle():
    n=int(2.4*SR);x=np.zeros(n)
    for _ in range(170):
        i=int(rng.uniform(.35,2.2)*SR);m=min(n-i,500);x[i:i+m]+=rng.standard_normal(m)*np.exp(-np.arange(m)/60)*rng.uniform(.1,.5)
    return x-lp(x,900)
def bell(f):
    n=3*SR;t=np.arange(n)/SR;return sum(a*np.sin(2*np.pi*f*k*t)*np.exp(-t*d) for k,a,d in [(1,.5,1.2),(2.0,.35,1.8),(2.76,.3,2.6),(5.4,.15,5)])
def tick():
    n=2000;return rng.standard_normal(n)*np.exp(-np.arange(n)/90)
for t in (1.0,1.5): add(t,tick(),0,.6)
add(2.0,bell(220),0,.36)
def cork():
    n=int(.5*SR);t=np.arange(n)/SR
    return np.sin(2*np.pi*(420*t+900*t*t))*np.exp(-t*30)*1.4+lp(rng.standard_normal(n),3000)*np.exp(-t*60)*1.2
add(3.5,cork(),.2,1.0)
n=int(1.1*SR);t=np.arange(n)/SR;fz=rng.standard_normal(n);add(3.55,(fz-lp(fz,2500))*np.exp(-t*3.2)*.35,.3,.8)
T=[];o=0
for e in json.load(open("edit7.json")): T.append((e["name"],o,0,e["len"])); o+=e["len"]
for k,o,a,l in T[1:]:
    for q in json.load(open(f"e_{k}.json"))["shells"]:
        q["t"]-=a
        if -.05<q["t"]<l-.05:
            p=rng.uniform(-.7,.7); add(o+q["t"]+.02,boom(q["r"]),p,.42)
            if q["kind"] in("brocade","willow","strobe","palm"): add(o+q["t"],crackle(),p,.28)
n=int(2.0*SR);t=np.arange(n)/SR  # the ride up with the rocket: a whistle over rushing air
air=rng.standard_normal(n);air=(lp(air,3500)-lp(air,500))*np.clip(t/1.7,0,1)**1.5*np.exp(-np.clip(t-1.9,0,9)*30)
def hoof():
    m=int(.09*SR);u=np.arange(m)/SR
    return lp(rng.standard_normal(m),900)*np.exp(-u*55)*2.2+np.sin(2*np.pi*150*u)*np.exp(-u*60)*.5
for b in range(7):
    for k in range(5):
        for j in (0,.055,.12): add(.05+k/2.9+b*.047+j,hoof(),rng.uniform(-.5,.5),.09)
def whoosh(l,peak):
    n=int(l*SR);u=np.arange(n)/SR;w=rng.standard_normal(n);e=np.where(u<peak,(u/peak)**3,np.exp(-(u-peak)*9))
    return (lp(w,2200)-lp(w,250))*e
for c in (1.5,3.0,4.5,6.0,7.5): add(c-.42,whoosh(.95,.42),0,.22)
add(.4,whoosh(1.75,1.6),0,.32)
add(0,boom(60),0,.5)
fx=out[:N]
def load(p,ss=0): return np.frombuffer(subprocess.run(["ffmpeg","-v","error","-ss",str(ss),"-i",p,"-ar",str(SR),"-ac","2","-f","f32le","-"],capture_output=True,check=True).stdout,np.float32).reshape(-1,2).astype(float)
def lufs(a):
    r=subprocess.run(["ffmpeg","-hide_banner","-f","f32le","-ar",str(SR),"-ac","2","-i","-","-af","ebur128","-f","null","-"],input=a.astype(np.float32).tobytes(),capture_output=True).stderr.decode()
    return float(r.split("Integrated loudness:")[1].split("I:")[1].split("LUFS")[0])
db=lambda v:10**(v/20)
song=load("mus/a.mp3",22.0)[:N].copy()  # the song's own rise into its drop at 24.0, lifted so that the start is heard
cr=load("mus/crowd.mp3"); c=np.zeros((N,2)); s0=int(1.9*SR); m=min(len(cr),N-s0); c[s0:s0+m]=cr[:m]
tt=np.arange(N)/SR; env=np.interp(tt,[0,1.95,2.05,2.9,3.1,4.4,4.6,5.9,6.2,7.4,7.7,10],[0,0,1.1,.8,.5,.5,1.3,1.3,.5,.5,1.0,1.1])[:,None]
song*=np.interp(tt,[0,1.0,1.9,1.99,2.0],[2.6,2.6,3.2,3.2,1])[:,None]
x=song*db(-14-lufs(song))+fx*db(-20-lufs(fx))+c*env*db(-23-lufs(c))
x*=db(-13.5-lufs(x)); lim=db(-1.2);k=.7*lim;a=np.abs(x); x=np.where(a>k,np.sign(x)*(k+(lim-k)*np.tanh((a-k)/(lim-k))),x)
f=int(.012*SR);x[-f:]*=np.linspace(1,0,f)[:,None]
print("loudness",lufs(x),"over knee %.2f%%"%(100*(a>k).mean()))
w=wave.open("snd7.wav","wb");w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes((x*32767).astype("<i2").tobytes());w.close()

import json,numpy as np,wave
SR=48000;N=int(12.5*SR);out=np.zeros((N+SR*3,2));rng=np.random.default_rng(3)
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
add(.02,tick(),0,.35);add(.5,tick(),0,.5);add(.5,bell(220),0,.32)
T={"clock":(0,2.5),"car":(2.5,3),"hotel":(5.5,3),"above":(8.5,4)}
for k,(o,l) in T.items():
    for s in json.load(open(f"d_{k}.json"))["shells"]:
        if -.6<s["t"]<l:
            p=rng.uniform(-.7,.7); add(o+s["t"]+.03,boom(s["r"]),p,.42)
            if s["kind"] in("brocade","willow","strobe"): add(o+s["t"],crackle(),p,.28)
crowd=lp(rng.standard_normal(len(out)),900);crowd-=lp(crowd,300)
out+= (crowd*.05*np.clip((np.arange(len(out))/SR-.7)*2,0,1))[:,None]
out=out[:N]; out=np.tanh(out*.9)*.85
f=int(.02*SR); out[-f:]*=np.linspace(1,0,f)[:,None]
w=wave.open("snd.wav","wb");w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes((out*32767).astype("<i2").tobytes());w.close()

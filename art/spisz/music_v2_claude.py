import numpy as np, subprocess
from scipy.signal import butter, sosfilt, fftconvolve
SR=48000; T=10.0; N=int(SR*T)
rng=np.random.default_rng(7)
def tt(n): return np.arange(n)/SR
def place(buf,sig,t0,g=1.0,pan=0.0):
    i=int(t0*SR); n=min(len(sig),N-i)
    if n<=0 or i<0: return
    l=g*(1-max(pan,0)); r=g*(1+min(pan,0))
    buf[0,i:i+n]+=sig[:n]*l; buf[1,i:i+n]+=sig[:n]*r
def hp(x,f): return sosfilt(butter(2,f,'hp',fs=SR,output='sos'),x)
def lp(x,f): return sosfilt(butter(2,f,'lp',fs=SR,output='sos'),x)
def kick(g=1.0,dur=0.4):
    t=tt(int(SR*dur)); f=45+120*np.exp(-t*38)
    ph=2*np.pi*np.cumsum(f)/SR
    s=np.sin(ph)*np.exp(-t*9)+0.25*np.sin(2*np.pi*60*t)*np.exp(-t*14)
    s+=0.35*np.exp(-t*300)*rng.standard_normal(len(t))*0.3
    return np.tanh(1.6*s)*g
def bell(freq,dur=1.6,idx=2.2,ratio=3.5,dec=3.2):
    t=tt(int(SR*dur))
    m=np.sin(2*np.pi*freq*ratio*t)*idx*np.exp(-t*dec*1.6)
    s=np.sin(2*np.pi*freq*t+m)*np.exp(-t*dec)
    s+=0.3*np.sin(2*np.pi*freq*2*t)*np.exp(-t*dec*1.8)
    a=np.minimum(t/0.002,1); return s*a
def bass(freq,dur):
    t=tt(int(SR*dur)); 
    saw=2*((t*freq)%1)-1
    s=lp(saw,420)*0.6+np.sin(2*np.pi*freq*t)*0.8
    env=np.minimum(t/0.01,1)*np.minimum((dur-t)/0.03,1)
    return np.tanh(1.3*s)*env
def hat(g=1.0,dur=0.06):
    t=tt(int(SR*dur)); return hp(rng.standard_normal(len(t)),7000)*np.exp(-t*70)*g
def ohat(g=1.0,dur=0.25):
    t=tt(int(SR*dur)); return hp(rng.standard_normal(len(t)),6000)*np.exp(-t*14)*g
def riser(t0,t1,g=1.0,rev=False):
    d=t1-t0; n=int(SR*d); t=tt(n)
    nz=rng.standard_normal(n)
    out=np.zeros(n); k=8
    seg=n//k
    for i in range(k):
        fc=400*(2**(i*0.55)); sl=slice(i*seg,(i+1)*seg if i<k-1 else n)
        out[sl]=hp(nz,min(fc,12000))[sl]
    env=(t/d)**2.2
    return out*env*g
NOTES=dict(D5=587.33,F5=698.46,A5=880.0,Bb5=932.33,D6=1174.66,F6=1396.91,A6=1760.0,G5=783.99,C6=1046.5)
dry=np.zeros((2,N)); wet=np.zeros((2,N)); bs=np.zeros((2,N)); drums=np.zeros((2,N)); fx=np.zeros((2,N))
BEAT=0.5
clack_f=None
def trim(f):
    raw=subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar',str(SR),'-f','f32le','-'],capture_output=True).stdout
    x=np.frombuffer(raw,dtype=np.float32).copy(); i=np.argmax(np.abs(x)>0.05*np.abs(x).max()); return x[max(i-int(0.004*SR),0):]
clack=trim('clack.mp3'); tick=trim('tick.mp3')
def chord(t0,g=1.0,notes=('D5','F5','A5','D6')):
    for i,n in enumerate(notes): place(wet,bell(NOTES[n],1.3,2.4,3.5,3.2),t0,0.34*g,(-0.35,0.35,-0.15,0.15,0.0)[i%5])
def impact(t0,g=1.0):
    place(drums,kick(1.3*g,0.6),t0)
    t=tt(int(SR*0.9)); boom=np.sin(2*np.pi*(38+30*np.exp(-t*6))*t)*np.exp(-t*3.2)
    place(drums,np.tanh(boom*1.8),t0,0.9*g)
    chord(t0,1.3*g,('D5','F5','A5','D6','A6'))
    place(fx,hp(rng.standard_normal(int(SR*0.5)),3000)*np.exp(-tt(int(SR*0.5))*7),t0,0.5*g)
def heart(t0,g=1.0):
    place(drums,kick(0.5*g,0.35)*0.8,t0); place(drums,kick(0.35*g,0.3)*0.6,t0+0.22)
def sweep_down(t0,t1,g=1.0):
    d=t1-t0; n=int(SR*d); nz=rng.standard_normal(n); out=np.zeros(n); k=10; seg=n//k
    for i in range(k):
        fc=9000*(0.62**i); sl=slice(i*seg,(i+1)*seg if i<k-1 else n); out[sl]=lp(nz,max(fc,200))[sl]
    t=tt(n); return out*np.exp(-t/d*2.2)*g

def felt(freq,dur=1.6):
    t=tt(int(SR*dur)); s=np.sin(2*np.pi*freq*t)+0.35*np.sin(2*np.pi*freq*2*t)*np.exp(-t*6)+0.12*np.sin(2*np.pi*freq*3*t)*np.exp(-t*9)
    return lp(s*np.minimum(t/0.012,1)*np.exp(-t*2.6),2600)
def glass(freq,dur=1.6): return bell(freq,dur,1.6,7.0,2.4)
def air(t0,t1,g):
    n=int(SR*(t1-t0)); t=tt(n); x=lp(hp(rng.standard_normal(n),900),3500); env=np.sin(np.pi*t/(t1-t0))
    return x*env*g
# f0-14 IMPACT (energy 85), glass accent f8
impact(0.0,0.85)
place(wet,glass(NOTES['A6'],0.7),8/30,0.22,0.5)
# f15 kick + short bass answer
place(drums,kick(0.95,0.38),0.5); place(bs,bass(73.42,0.3),0.5,0.7)
for k in range(2): place(drums,hat(0.45),0.125+k*0.25)
# f30-59 filter descends, bass withdraws
place(fx,sweep_down(1.0,2.0,1.0),1.0,0.5)
t=tt(int(SR*1.2)); place(bs,np.sin(2*np.pi*36.71*t)*np.exp(-t*3.0),1.0,0.45)
# f60-74 almost silence, faint air (energy 10)
place(fx,air(1.8,2.6,0.06),1.8)
# f75 A5 felt pluck (the first window), f90 F5 glass (the neighbour answers)
place(drums,kick(0.35,0.3)*0.7,2.5); place(wet,felt(NOTES['A5'],1.8),2.5,0.42,-0.1)
place(wet,glass(NOTES['F5'],1.8),3.0,0.30,0.25)
# f105 D5 muted kick, f120 F5 light tick, f135 A5 bass enters, f150 D6 opening chord (energy 45 -> 75)
place(drums,lp(kick(0.7,0.34),900),3.5); place(wet,felt(NOTES['D5'],1.2),3.5,0.34,-0.2)
place(drums,hat(0.35,0.04),4.0); place(drums,kick(0.6,0.34),4.0); place(wet,glass(NOTES['F5'],1.0),4.0,0.24,0.3)
place(drums,kick(0.8,0.36),4.5); place(wet,felt(NOTES['A5'],1.0),4.5,0.34,-0.3); place(bs,bass(73.42,0.48),4.5,0.6)
place(drums,kick(0.9,0.36),5.0); chord(5.0,0.85,('D5','F5','A5','D6')); place(bs,bass(58.27,0.48),5.0,0.65)
# f165 four on the floor, f180 hats open + riser, f195 peak + tiny intake
for b in range(3): place(drums,kick(1.0,0.38),5.5+b*BEAT)
for k in range(6): place(drums,hat(0.45),5.5+k*0.25+0.125)
for k in range(2): place(drums,ohat(0.5),6.0+k*0.5+0.25)
place(bs,bass(73.42,0.48),5.5,0.7); place(bs,bass(58.27,0.48),6.0,0.7); place(bs,bass(49.0,0.4),6.5,0.7)
arp=['D5','F5','A5','D6','F6','D6','A5','F5']
for k in range(11): place(wet,bell(NOTES[arp[k%8]],0.45,1.8,3.5,6.5),5.5+k*0.125,0.13+0.006*k,(-0.5 if k%2 else 0.5))
r=riser(5.75,6.9,1.0); place(fx,r,5.75,0.5)
# f210 SPISZ? question: suspended chord (D G A) + felt voice, no resolution
for i,n in enumerate(('D5','G5','A5','D6')): place(wet,bell(NOTES[n],1.0,2.2,3.5,3.0),7.0,0.36,(-0.3,0.3,-0.1,0.1)[i])
place(wet,felt(NOTES['A5'],0.9),7.0,0.4,-0.2); place(drums,kick(1.05,0.45),7.0); place(bs,bass(73.42,0.45),7.0,0.7)
# f225 MY NIE answer: resolving wide chord + glass voice, deepest bass
for i,n in enumerate(('D5','F5','A5','D6','F6','A6')): place(wet,bell(NOTES[n],1.2,2.4,3.5,2.8),7.5,0.36,(-0.7,0.7,-0.4,0.4,-0.15,0.15)[i])
place(wet,glass(NOTES['F6'],1.0),7.5,0.3,0.3); place(drums,kick(1.25,0.55),7.5)
t=tt(int(SR*0.5)); place(bs,np.tanh(1.6*np.sin(2*np.pi*36.71*t))*np.minimum((0.5-t)/0.03,1),7.5,0.9)
# f240 level meter: kick each beat, climbing bass
for b in range(2): place(drums,kick(1.1,0.38),8.0+b*0.5)
place(bs,bass(49.0,0.24),8.0,0.75); place(bs,bass(55.0,0.24),8.25,0.75)
for k in range(8): place(drums,hat(0.5),8.0+k*0.0625*1)
place(fx,riser(8.0,8.5,1.0),8.0,0.45)
# f255 DROP (energy 100): dense 16ths, open hats
impact(8.5,1.05)
place(drums,kick(1.15,0.38),9.0)
for k in range(8): place(drums,hat(0.6),8.5+k*0.0625+0.03)
place(drums,ohat(0.6),8.75)
place(bs,bass(73.42,0.5),8.5,0.9)
arp2=['D5','A5','D6','F6','A6','F6','D6','A5']
for k in range(8): place(wet,bell(NOTES[arp2[k%8]],0.45,2.0,3.5,6.5),8.5+k*0.0625,0.17,(-0.6 if k%2 else 0.6))
# f270 bass cuts, long chord tail (energy 15)
chord(9.0,0.6,('D5','A5','D6','F6'))
# f285 rising breath into the impact
place(fx,riser(9.5,10.0,1.0),9.5,0.45); place(fx,air(9.4,10.0,0.05),9.4)
place(drums,kick(0.3,0.25)*0.6,9.5)
# sidechain
kt=[0.0,0.5,3.5,4.0,4.5,5.0,5.5,6.0,6.5,7.0,7.5,8.0,8.5,9.0]
duck=np.ones(N)
for t0 in kt:
    i=int(t0*SR); n=min(int(0.22*SR),N-i); e=1-0.55*np.exp(-np.arange(n)/(0.07*SR)); duck[i:i+n]=np.minimum(duck[i:i+n],e)
ir_n=int(SR*1.6); tI=tt(ir_n)
ir=lp(np.stack([rng.standard_normal(ir_n)*np.exp(-tI*3.4),rng.standard_normal(ir_n)*np.exp(-tI*3.4)]),7500)
rv=np.stack([fftconvolve(wet[c],ir[c])[:N] for c in range(2)])*0.045
# loop: let the reverb tail of the last second wrap onto the start
tail=np.stack([fftconvolve(wet[c],ir[c])[N:N+int(SR*1.6)] for c in range(2)])*0.045
m=min(tail.shape[1],N); rv[:,:m]+=tail[:,:m]
mix=drums*0.9+(wet*0.9+rv)*duck+bs*duck+fx
mix=np.tanh(mix*0.9); mix=mix/np.abs(mix).max()*0.95
import wave
out=(mix.T*32767).astype(np.int16)
w=wave.open('light_loop_raw.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(out.tobytes()); w.close()
print('ok')

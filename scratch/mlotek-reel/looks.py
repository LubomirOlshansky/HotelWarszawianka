"""Eight dark looks for the Młotek reel, on finished frames. The first is the night drive reel's own grade."""
import numpy as np, copy, fastgrade as fg
from fastgrade import sm, qblur, W
BASE=copy.deepcopy(fg.P)
def drive(a,**k):
    fg.P.clear(); fg.P.update(copy.deepcopy(BASE)); fg.P.update(k); return fg.grade(a)
def tone(a,exp=.6,sat=.6,sh=(1,1,1),hi=(1,1,1),lift=0.,gam=1.,keep=0.,vig=.45,grain=.03,mist=.2,hal=.25,white=.9,tint=None):
    lin=np.power(a.astype(np.float32)/255,2.2)*exp; y=(lin@W)[...,None]; t=sm(y,.01,.22)
    warm=sm(lin[...,0:1]-lin[...,2:3],.04,.2)*sm(y,.05,.3)
    head=sm(np.minimum(lin[...,0:1],lin[...,2:3])-lin[...,1:2],.02,.12)
    s_=sat+(1-sat)*np.maximum(warm,head)*keep
    lin=y+(lin-y)*s_
    if tint is not None: lin=lin*(1-tint[1])+y*np.array(tint[0],np.float32)*tint[1]
    lin=lin*(np.array(sh,np.float32)*(1-t)+np.array(hi,np.float32)*t)
    s=np.power(np.clip(lin,0,1),gam/2.2)*(white-lift)+lift
    h,w=s.shape[:2]; s=s+(np.maximum(s,qblur(s,w/90))-s)*mist
    b=s*sm(s@W,.5,.85)[...,None]; s=1-(1-s)*(1-np.clip(qblur(b,w/38)*np.array([1,.62,.38],np.float32)*hal*1.6,0,1))
    yy,xx=np.mgrid[0:h,0:w]; d=np.hypot(xx/w-.5,(yy/h-.5)*.8); s=s*(1-vig*sm(d,.22,.7))[...,None]
    s=s+np.random.default_rng(1).normal(0,grain,(h,w))[...,None]*(.4+.6*(1-(s@W)[...,None]))
    return (np.clip(s,0,1)*255+.5).astype(np.uint8)
LOOKS=[
 ('1 Night drive reel',lambda a:drive(a)),
 ('2 Night drive, darker',lambda a:drive(a,exp=.5,vig=.55,sat=.55)),
 ('3 Ink',lambda a:tone(a,exp=.42,sat=.35,gam=1.3,keep=1,sh=(.85,.95,1.12),vig=.6,mist=.12,hal=.35)),
 ('4 Silver',lambda a:tone(a,exp=.6,sat=.08,gam=1.12,keep=.75,vig=.5)),
 ('5 Old street lamps',lambda a:tone(a,exp=.52,sat=.55,gam=1.1,tint=((1.45,.88,.42),.5),sh=(1.05,1,.88),vig=.55,hal=.4)),
 ('6 Steel blue',lambda a:tone(a,exp=.52,sat=.45,gam=1.1,keep=.8,sh=(.68,.95,1.35),hi=(.96,1,1.04),vig=.5)),
 ('7 Faded film',lambda a:tone(a,exp=.55,sat=.5,keep=.4,lift=.06,white=.78,sh=(1.02,.98,1.02),hi=(1.05,1,.9),vig=.4,grain=.045,mist=.35)),
 ('8 Black and white',lambda a:tone(a,exp=.6,sat=0,gam=1.2,vig=.55,grain=.05)),
]
def adapt(a,g=2.6):
    """The eye gets used to the dark: a picture with the city out is lifted, a lit one is left alone."""
    m=float(((a.astype(np.float32)/255)@W).mean()); k=1+(g-1)*(1-float(sm(np.float32(m),.09,.2)))
    return (np.clip(np.power(np.clip(np.power(a.astype(np.float32)/255,2.2)*k,0,1),1/2.2),0,1)*255+.5).astype(np.uint8)

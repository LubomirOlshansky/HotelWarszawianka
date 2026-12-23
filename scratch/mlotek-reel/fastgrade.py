"""Fast look-B grade (same math as night-grade/grade.py B): float32, blurs at quarter size, vignette once."""
import numpy as np
from PIL import Image, ImageFilter
P=dict(rod=0.85, split=((0.84,0.98,1.14),(1.0,1.0,0.97)), exp=0.78, curve=((0,.035),(.15,.1),(.4,.33),(.7,.66),(1,.9)), sat=0.62, mist=0.32, hal=0.3, vig=0.4, grain=0.03)
W=np.array([0.2126,0.7152,0.0722],np.float32)
_V={}
def sm(x,a,b):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def qblur(s,sigma):
    h,w=s.shape[:2]
    im=Image.fromarray((np.clip(s,0,1)*255).astype(np.uint8)).resize((w//4,h//4),Image.BILINEAR).filter(ImageFilter.GaussianBlur(sigma/4)).resize((w,h),Image.BILINEAR)
    return np.asarray(im).astype(np.float32)/255
def grade(a8,seed=0):
    p=P; a=a8.astype(np.float32)/255
    lin=a*a*np.sqrt(np.sqrt(a))*np.power(a,-0.05,where=a>0,out=np.ones_like(a)) if False else np.power(a,2.2,dtype=np.float32)
    l=lin@W; k=(1-sm(l,0.008,0.06))[...,None]*p['rod']
    lin=lin*(1-k)+l[...,None]*np.array([0.80,0.95,1.25],np.float32)*k
    t=sm(lin@W,0.01,0.25)[...,None]
    lin=lin*(np.array(p['split'][0],np.float32)*(1-t)+np.array(p['split'][1],np.float32)*t)*p['exp']
    s=np.power(np.clip(lin,0,1),1/2.2,dtype=np.float32)
    xs,ys=zip(*p['curve']); s=np.interp(s,xs,ys).astype(np.float32)
    y=(s@W)[...,None]
    warm=sm(s[...,0]-s[...,2],0.1,0.4)[...,None]*sm(y,0.4,0.8)
    sat=p['sat']+(1-p['sat'])*warm; s=y+(s-y)*sat
    hh,ww=s.shape[:2]
    s=s+(np.maximum(s,qblur(s,ww/90))-s)*p['mist']
    bright=s*sm(s@W,0.55,0.9)[...,None]
    hl=qblur(bright,ww/38)*np.array([1.0,0.6,0.35],np.float32)
    s=1-(1-s)*(1-np.clip(hl*p['hal']*1.6,0,1))
    if (hh,ww) not in _V:
        yy,xx=np.mgrid[0:hh,0:ww]; d=np.hypot((xx/ww-0.5),(yy/hh-0.5)*0.8); _V[(hh,ww)]=(1-p['vig']*sm(d,0.25,0.7))[...,None].astype(np.float32)
    s=s*_V[(hh,ww)]
    n=np.random.default_rng(seed).normal(0,p['grain'],(hh,ww)).astype(np.float32)[...,None]
    s=s+n*(0.5+0.5*(1-(s@W)[...,None]))
    return (np.clip(s,0,1)*255+0.5).astype(np.uint8)

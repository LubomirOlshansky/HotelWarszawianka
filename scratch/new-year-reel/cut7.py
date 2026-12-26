"""cut7.py PREFIX SND OUT [crf]: joins the takes into 30 pictures a second, with the blur a real
shutter gives: each picture is smeared along the camera's own quick moves (a mean of sub-frames
was tried: it drew every snowflake four times). A take filmed at 30 is enough: SUB=30.
The takes are PREFIX_NAME/f%08d.png; the camera's first key falls 2.02 s into each take."""
import json,subprocess,sys,numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
pre,snd,out=sys.argv[1:4]; crf=sys.argv[4] if len(sys.argv)>4 else "18"
FPS=int(__import__("os").environ.get("SUB","120")); S=FPS//30
E=json.load(open("edit7.json")); T={k["name"]:k["cam"] for k in json.load(open("v7_takes.json"))}
def val(c,k,t,d):
    tr=c.get("track",{})
    if k not in tr: return float(c.get(k,d))
    x=min(max((t-tr["from"])*tr["rate"],0),len(tr[k])-1.001); i=int(x); return tr[k][i]+(tr[k][i+1]-tr[k][i])*(x-i)
def smear(a,px,axis):
    n=int(round(abs(px)))|1
    if n<3: return a
    a=np.moveaxis(a,axis,0); p=np.pad(a,((n//2+1,n//2),)+((0,0),)*(a.ndim-1),mode="edge"); c=np.cumsum(p,0,dtype=np.float64)
    return np.moveaxis(((c[n:]-c[:-n])/n).astype(np.float32),0,axis)
def pic(job):
    name,k=job; c=T[name]; u=k/30; i=round(2.0*FPS+.75*S)+k*S
    a=(np.asarray(Image.open(f"{pre}_{name}/f{i:08d}.png").convert("RGB"),np.float32)/255)**2.2
    f=a.shape[0]/2/np.tan(np.radians(val(c,"fov",u,60)/2)); r=np.pi/180/30*0.85
    d=lambda q:(val(c,q,u+.004,0)-val(c,q,u-.004,0))/.008
    a=smear(a,(d("pitch")+np.degrees(d("rise")/300))*r*f,0); a=smear(a,d("pan")*r*f,1)
    return (np.clip(a**(1/2.2),0,1)*255+.5).astype(np.uint8)
jobs=[(e["name"],k) for e in E for k in range(round(e["len"]*30))]
if __name__=="__main__":
    h,w=pic(jobs[0]).shape[:2]
    p=subprocess.Popen(["ffmpeg","-v","error","-y","-f","rawvideo","-pix_fmt","rgb24","-s",f"{w}x{h}","-r","30","-i","-","-i",snd,"-vf","scale=1080:1920:flags=lanczos:out_color_matrix=bt709:out_range=tv,format=yuv420p","-c:v","libx264","-crf",crf,"-preset","slow","-colorspace","bt709","-color_primaries","bt709","-color_trc","bt709","-color_range","tv","-c:a","aac","-b:a","256k","-t","10","-movflags","+faststart",out],stdin=subprocess.PIPE)
    with ProcessPoolExecutor(4) as x:
        for a in x.map(pic,jobs,chunksize=4): p.stdin.write(a.tobytes())
    p.stdin.close(); p.wait(); print(len(jobs),"pictures")

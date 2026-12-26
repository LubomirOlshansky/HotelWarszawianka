"""Street View of the Wola drive, both sides, every STEP m (refs/wola_night/, never committed)."""
import subprocess, math, sys
LINES = {
 "prosta": ([(-1800,95),(-1983,160.7),(-2148,232),(-2365,298),(-2548,360),(-2640,395)], 42),
 "jp2n": ([(-1752,55),(-1790,-80),(-1850,-260)], 45),
 "dasz": ([(-2735,335),(-2650,372),(-2650,440),(-2730,460)], 60),
 "onz": ([(-1712,112),(-1735,62),(-1795,85),(-1770,136)], 50),
}
def spots(pts, step):
    out=[]; carry=0.0
    for a,b in zip(pts,pts[1:]):
        L=math.dist(a,b); d=carry
        while d<L:
            t=d/L; out.append((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,math.degrees(math.atan2(b[0]-a[0],-(b[1]-a[1])))%360)); d+=step
        carry=d-L
    return out
for name in sys.argv[1:]:
    pts,step=LINES[name]
    for i,(x,z,h) in enumerate(spots(pts,step)):
        hs=",".join(str(round((h+o)%360)) for o in (-90,90))
        r=subprocess.run(["python3","-I","tools/streetview_fetch.py",f"{x:.1f}",f"{z:.1f}",f"--slug=wola_night/{name}_{i:02d}",f"--headings={hs}","--pitch=8","--fov=95","--radius=25"],capture_output=True,text=True)
        print(name,i,round(x),round(z),hs,(r.stdout+r.stderr).strip().replace("\n"," | ")[-220:])

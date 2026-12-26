"""Version 7: the 10-second edit. The takes of shots5.py, cut to 3 beats each, with camera moves that run at full
speed through every cut, in the same direction on both sides of it. Writes v7_takes.json, e_*.json, edit7.json."""
import json,subprocess,sys
subprocess.run([sys.executable,"shots5.py"],check=True)
old={k["name"]:k for k in json.load(open("v5_takes.json"))}
RATE,FROM=120,-0.1
W=0.30   # seconds a move takes on each side of a cut
def cube(x): return max(0.0,x)**3
def rows(L,**f):
    n=int((L+0.4)*RATE)
    return dict({"from":FROM,"rate":RATE},**{k:[round(g(FROM+i/RATE),4) for i in range(n)] for k,g in f.items()})
def lin(a,b,L): return lambda t:a+(b-a)*t/L
def into(A): return lambda t:A*cube((W-t)/W)
def out(A,L): return lambda t:A*cube((t-(L-W))/W)
def add(*fs): return lambda t:sum(f(t) for f in fs)
takes=[];edit=[]
def cut(name,L,shift=0.0,blur=None,**f):
    k=old[name]; k["len"]=L; k["cam"].pop("to",None); k["cam"]["track"]=rows(L,**f); takes.append(k)
    d=json.load(open(f"d_{name}.json"))
    for part in ("shells","fans","words"):
        for q in d.get(part,[]): q["t"]=round(q["t"]-shift,3)
        d[part]=[q for q in d.get(part,[]) if q["t"]>-1.9]
    [q.update(gain=2.1) for q in d.get("words",[])]; json.dump(d,open(f"e_{name}.json","w")); edit.append(dict(name=name,len=L)); return k
# 0.0 the boars; the lens flies up off the tree into the sky
k=cut("chase",1.5,yaw=lin(-13,-11.5,1.5),back=lin(10.4,9.0,1.5),pitch=add(lin(-5.5,-4.5,1.5),out(30,1.5))); k["speed"]=19
k["boars"][1].update(back=3.4,to=2.9,side=-0.15); k["boars"][2].update(side=0.05)  # two overlapped (Astra)
for b in k["boars"]: b["back"]-=0.3
# 1.5 and up the tower to the clock; midnight half a second later, on the drop; then down
k=cut("clock",1.5,shift=0.5,pitch=add(lin(28.6,27.2,1.5),into(-20),out(-24,1.5)),fov=lambda t:24+26*(lambda x:x*x*(3-2*x))(min(1,max(0,(t-0.25)/1.1)))); k["midnight"]=0.42
# 3.0 down out of the fireworks to the bottle, which pops on the beat; then a swing to the right
k=cut("mirror",1.5,shift=-0.1,yaw=lin(52,57,1.5),back=lin(3.3,3.05,1.5),pitch=add(lin(17,16,1.5),into(30)),pan=out(-42,1.5)); k["pop"]=2.5
# 4.5 the swing lands on the party; then a swing to the left
Y=old["party"]["cam"]["yaw"]
k=cut("party",1.5,shift=0.4,rise=lin(0,0.45,1.5),pitch=lin(22.0,21.0,1.5),pan=add(into(42),out(42,1.5)))
# 6.0 the swing lands on the car, which drives up to the lens; then up into the sky
k=cut("front",1.5,shift=0.4,yaw=lin(-153,-156,1.5),back=lambda t:max(3.7,13.5-8.4*t),side=lin(-1.6,-0.2,1.5),fov=lin(52,64,1.5),pitch=add(lin(11,12.5,1.5),out(32,1.5)),pan=into(-38)); k["start"]=106
# 7.5 up over the Palace, 2027 on the bar at 8.0
k=cut("finale",2.5,shift=0.95,rise=add(lin(243,268,2.5),into(-75)),dolly=lin(150,330,2.5),pitch=add(lin(-5,0.5,2.5),into(-14)),fov=lin(63,60,2.5))
json.dump(takes,open("v7_takes.json","w")); json.dump(edit,open("edit7.json","w"))

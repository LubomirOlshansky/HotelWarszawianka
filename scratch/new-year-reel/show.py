# test show: a finale moment round the Palace. python3 show.py HOLD > file
import json,sys,random
random.seed(5)
P=(-1214,247)
sh=[]
def s(t,dx,h,dz,kind,r,a,b=None,**k):
    d=dict(t=t,at=[P[0]+dx,h,P[1]+dz],kind=kind,r=r,a=a,b=b or a)
    d["from"]=[P[0]+dx*0.75+random.uniform(-12,12),P[1]+dz*0.75+random.uniform(-12,12),16]
    d.update(k); sh.append(d)
s(2.0,-95,285,60,"willow",95,"#ffd890","#ff9a3c")
s(3.1,120,300,-40,"peony",72,"#ff3b4e","#ff7a3c",heart="#ffffff")
s(3.4,-150,235,-70,"chrys",70,"#58b6ff","#b9e2ff")
s(3.6,20,345,30,"brocade",92,"#ffe2a0","#ffb44a")
s(3.75,165,215,90,"peony",55,"#b05cff","#ff6bd0")
s(3.0,60,180,170,"palm",60,"#ffd27a","#ff8a30")
json.dump({"hold":float(sys.argv[1]),"gain":1.0,"light":2.5,"shells":sh,"fans":[]},open(f"show{sys.argv[1]}.json","w"))

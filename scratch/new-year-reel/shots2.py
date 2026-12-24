# version 2's takes and shows. python3 shots2.py [wear]
line0=[[-1250,613],[-1229,605],[-1126,570]]
import sys
exec(open('/tmp/ny/draft.py').read().split("takes=[]")[0])
WEAR=sys.argv[1] if len(sys.argv)>1 else "tree"
takes=json.load(open('/tmp/ny/draft_takes.json')); takes=[t for t in takes if t["name"]!="car"]
for t in takes:
    if t["name"]=="above": t["windows"].update(low=0.0,high=1.0)
N=[[-780,642],[-787,561],[-796,520],[-800,476],[-825,422],[-862,366],[-890,294],[-923,202],[-948,132],[-991,14],[-1034,-104],[-1060,-176]]
def at(d,N=N):
    for a,b in zip(N,N[1:]):
        l=math.dist(a,b)
        if d<l: return a[0]+(b[0]-a[0])*d/l,a[1]+(b[1]-a[1])*d/l
        d-=l
S=[[-852,495],[-836,513],[-822,536],[-810,563],[-803,579],[-794,603],[-780,642],[-769,675],[-763,691],[-740,752],[-734,768]]
def car(name,start,speed,ln,cam,items,N=N):
    takes.append(dict(name=name,car="tt",wear=WEAR,clear=6.5,line=N,speed=speed,start=start,len=ln,cam=dict(mode="chase",**cam)))
    x=at(start+speed*1.0,N); y=math.degrees(math.atan2(-(P[0]-x[0]),-(P[1]-x[1])))
    show(name,P,y,items)
SKY=[(-1.2,-70,330,60,"willow",115,G,O),(-0.4,60,240,30,"chrys",70,B,"#cfe6ff"),(0.0,75,375,40,"peony",95,R,O,W),(0.5,-120,270,20,"chrys",80,B,"#cfe6ff"),(1.0,110,290,60,"palm",90,G,O),(1.5,-15,410,60,"brocade",105,G,O),(2.0,100,370,20,"peony",85,V,Pk,W),(2.5,-100,330,20,"chrys",90,"#ff9d5c",R)]
car("side",330,12,2.8,dict(yaw=66,back=7.0,up=0.75,pitch=15,fov=64,to=dict(yaw=80,back=6.2)),SKY)
car("mirror",345,10,2.6,dict(yaw=36,back=4.6,up=2.7,pitch=3,fov=70,to=dict(yaw=52,back=4.0,up=2.3)),SKY)
BIG=[(-1.0,-60,330,-60,"willow",140,G,O),(-0.3,110,300,-80,"chrys",105,B,"#cfe6ff"),(0.0,20,400,-60,"peony",125,R,O,W),(0.5,-150,270,-60,"brocade",110,G,O),(1.0,150,370,-60,"palm",120,G,O),(1.5,-30,300,-80,"peony",120,V,Pk,W),(2.0,60,420,-40,"chrys",120,"#ff9d5c",R)]
car("front",102,13,2.4,dict(yaw=-152,back=6.4,up=0.42,side=-1.3,pitch=17,fov=64,to=dict(yaw=-162,back=5.0,up=0.75)),BIG,S)
# the party on Plac Defilad
C=(-1085,192); Y=aim([*C,1.5],P,190)[0]; f=dirof(Y); r=(-f[1],f[0]); C=(C[0]+f[0]*5+r[0]*7,C[1]+f[1]*5+r[1]*7); Y=aim([*C,1.5],P,190)[0]+3; f=dirof(Y); r=(-f[1],f[0])
def pt(d,s): return [round(C[0]+f[0]*d+r[0]*s,2),round(C[1]+f[1]*d+r[1]*s,2)]
def who(w,d,s,td,ts,**k): a=[w,*pt(d,s),*pt(td,ts)]; return a+([k] if k else [])
people=[
 who("sparkler",3.4,-0.85,1.5,0.6),
 who("cheerer",4.2,1.0,1.0,0.2),
 who("jumper",5.6,-0.1,2,0.3),
 who("toaster",5.2,1.75,5.0,0.4),
 who("embracer",6.4,-1.75,6.6,-1.4),
 who("cheerer",6.75,-1.37,30,-4,top=["coat","#d0a13a"],hat=["party","#d84a6a"],hair="long",act="sparkle",stick=True),
 who("filmer",7.6,0.95,30,6),
 who("jumper",8.6,2.3,2,1,top=["coat","#7a4a86"],hat=["beanie","#e0b23c"]),
 who("sparkler",9.0,-2.6,5,0,top=["coat","#3f7f86"],hair_colour="#1b1c20"),
 who("toaster",9.6,0.2,8,2.4,top=["jacket","#8a5a3c"],hat=["party","#4f9fd0"],act="cheer"),
 who("dancer",11.2,-1.2,6,-1,top=["coat","#c25a4a"]),
 who("cheerer",12.0,1.6,30,2,top=["coat","#40566f"],hat=["beanie","#a83232"]),
 who("jumper",13.0,3.4,40,3,top=["hoodie","#7c8a6a"],hat=["party","#e0b23c"]),
 who("sparkler",13.5,-3.6,40,-3,top=["coat","#8a3b5f"]),
 who("cheerer",15,0.3,40,0,top=["coat","#b08a5e"]),
 who("hailer",16,-2.0,40,0),
]
mid=pt(6,0)
party=dict(people=people,lights=[[*pt(1.0,-2.6),2.8,11,2.2,"#ffc98a"],[*pt(9,3.0),3.2,10,1.6,"#9fc4ff"]],clear=[[*pt(9,0),14]],paper=[*mid,7,7,420])
SQ=[(-1.6,-90,285,40,"willow",85,G,O),(-0.5,85,275,40,"peony",65,R,O,W),(0,10,350,60,"chrys",75,B,"#cfe6ff"),(0.5,-85,240,30,"peony",55,V,Pk),(1.0,90,260,30,"palm",65,G,O),(1.5,-40,380,60,"brocade",85,G,O),(2.0,70,340,0,"peony",70,R,O,W),(2.5,-90,300,0,"chrys",70,"#ff9d5c",R)]
takes.append(dict(name="party",line=line0,speed=0,start=0,len=2.8,party=party,cam=dict(mode="side",stand=[*C,1.15],yaw=Y,pitch=19,fov=70,to=dict(rise=0.5,pitch=23))))
show("party",P,Y,SQ)
takes.append(dict(name="rocket",line=line0,speed=0,start=0,len=1.7,party=party,cam=dict(mode="side",stand=[*C,1.6],rise=0,yaw=Y,pitch=38,fov=78,to=dict(rise=300,pitch=-34))))
show("rocket",P,Y,[(-0.9,-60,300,40,"willow",90,G,O),(0.4,85,275,40,"peony",65,R,O,W),(0.8,-70,240,60,"chrys",75,B,"#cfe6ff"),(1.1,60,200,80,"peony",60,V,Pk),(1.3,-20,260,-20,"brocade",95,G,O),(1.6,0,310,-40,"peony",95,W,G)])
d=json.load(open("/tmp/ny/d_above.json")); d["light"]=17; json.dump(d,open("/tmp/ny/d_above2.json","w"))
json.dump(takes,open("/tmp/ny/v2_takes.json","w"),indent=1)

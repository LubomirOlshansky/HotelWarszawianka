# version 5, with the Maluch: takes on the bars. python3 shots3.py [wear]
src=open('/tmp/ny/shots2.py').read()
exec(src[:src.index('# the party on Plac Defilad')].replace('SKY)','SKY)#').split('SKY=[')[0])
random.seed(8)
takes=[]
SNOW=7000
def T(**k):
    k.setdefault("party",{}); k["party"]["snow"]=k["party"].get("snow",SNOW); k["bare_trees"]=True; k["lit"]=1.0; k.setdefault("windows",{"from":99,"beat":1,"low":0.7,"high":0.7}); takes.append(k)
def tweak(n,**k):
    f=f"/tmp/ny/d_{n}.json"; d=json.load(open(f)); d.update(k); json.dump(d,open(f,"w"))
# 0-2 clock
s0=[-1130.68,212.48,135]
T(name="clock",line=line0,speed=0,start=0,len=2.0,midnight=1.0,party=dict(snow=2500),cam=dict(mode="side",stand=s0,yaw=112.5,pitch=28.6,fov=20,to=dict(fov=50,pitch=27.0)))
show("clock",P,112.5,[(1.0,0,300,130,"brocade",80,G,O),(1.45,-46,318,70,"peony",34,R,O,W),(1.6,48,330,80,"peony",34,B,"#cfe6ff"),(1.95,-20,345,150,"willow",60,G,O)],
  fans=[dict(t=1.0,at=[P[0]+0.94*20+sx*0.34,190,P[1]-0.34*20+sx*0.94],yaw=112.5,n=5,speed=52,wide=30,a=G,b=O) for sx in(-24,24)]+[dict(t=t0,at=[P[0]-30+sx*0.34,175,P[1]+10+sx*0.94],yaw=112.5,n=1,speed=95,wide=0,a=G,b=O) for t0,sx in((-0.25,-19),(0.1,21),(0.45,-15))])
def car(name,start,speed,ln,cam,items,N=N):
    T(name=name,car="maluch",wear="tree",clear=6.5,line=N,speed=speed,start=start,len=ln,cam=dict(mode="chase",**cam))
    x=at(start+speed*1.0,N); y=math.degrees(math.atan2(-(P[0]-x[0]),-(P[1]-x[1]))); show(name,P,y,items)
# 0-4 one take, as in F's reference: the flyover on Chalubinskiego by Centralna, from low behind on the left, boars after the car
C8=[[-1315,1174],[-1339,1113],[-1365,1046],[-1387,981],[-1394,958],[-1416.4,895.5],[-1497,690.4],[-1578,485]]
car("chase",330,15,4.0,dict(yaw=-13,back=10.4,up=1.8,side=-0.35,pitch=-5.5,fov=56,to=dict(yaw=-12,back=9.4)),[],C8)
takes[-1]["boars"]=[dict(back=3.6,to=3.1,side=-1.2,size=0.72,hat=True),dict(back=4.4,to=3.5,side=0.55,size=0.70,hat=True),dict(back=5.3,to=4.9,side=-0.35,size=0.76,hat=True),dict(back=4.7,to=4.0,side=-2.75,size=0.76,hat=True),dict(back=6.2,to=5.5,side=0.75,size=0.70),dict(back=5.0,to=4.5,side=-1.55,size=0.72,young=True,hat=True),dict(back=6.6,to=5.9,side=-1.35,size=0.72,young=True)]
takes[-1]["dance"]=0.6
# 4-6 the cork flies at the sky
car("mirror",352,10,2.0,dict(yaw=52,back=3.3,up=1.40,side=0.30,pitch=17,fov=66,to=dict(yaw=58,back=3.0,up=1.45,side=0.30)),
 [(-0.5,40,340,60,"willow",120,G,O),(0.62,20,330,30,"brocade",115,G,O),(0.66,160,300,40,"peony",90,R,O,W),(1.0,260,300,60,"chrys",95,B,"#cfe6ff"),(1.25,-60,370,40,"peony",100,V,Pk,W),(1.5,330,280,40,"palm",90,G,O),(1.6,90,400,30,"chrys",95,"#ff9d5c",R)])
takes[-1]["pop"]=2.25; takes[-1]["looks"]=-1; takes[-1]["dance"]=0.6
# 8-10 the car drives up to the lens
S=[[-852,495],[-836,513],[-822,536],[-810,563],[-803,579],[-794,603],[-780,642],[-769,675],[-763,691],[-740,752],[-734,768]]
car("front",100,14,2.0,dict(yaw=-153,back=15,up=0.75,side=-1.6,pitch=11,fov=52,to=dict(yaw=-156,back=4.3,up=0.80,side=-0.20,pitch=12.5,fov=64)),
 [(-1.0,-60,330,-60,"willow",140,G,O),(-0.3,110,300,-80,"chrys",105,B,"#cfe6ff"),(0.0,20,400,-60,"peony",125,R,O,W),(0.5,-130,290,-60,"brocade",110,G,O),(1.0,140,370,-60,"palm",110,G,O),(1.5,-30,320,-80,"peony",120,V,Pk,W)],S)
takes[-1]["boars"]=[dict(back=1.0,to=0.2,side=-2.3,size=0.85,hat=True),dict(back=2.0,to=0.9,side=2.2,size=0.85,hat=True),dict(back=3.6,to=2.6,side=-3.2,size=0.9),dict(back=4.0,to=2.9,side=3.3,size=0.9,hat=True),dict(back=0.4,to=-0.5,side=3.0,size=0.9,young=True,hat=True),dict(back=5.0,to=3.8,side=-2.2,size=0.85,hat=True),dict(back=2.4,to=1.3,side=-4.0,size=0.9,young=True)]
# 4-6 the party
C=(-1085,192); Y=aim([*C,1.5],P,190)[0]; f=dirof(Y); r=(-f[1],f[0]); C=(C[0]+f[0]*2+r[0]*7,C[1]+f[1]*2+r[1]*7); Y=aim([*C,1.5],P,190)[0]+1.5; f=dirof(Y); r=(-f[1],f[0])
def pt(d,s): return [round(C[0]+f[0]*d+r[0]*s,2),round(C[1]+f[1]*d+r[1]*s,2)]
def who(w,d,s,td,ts,**k): a=[w,*pt(d,s),*pt(td,ts)]; return a+([k] if k else [])
tops=["#a83232","#2f6f8f","#c9a26a","#2d3a55","#4d6a56","#7a4a86","#d0a13a","#3f7f86","#8a3b5f","#b08a5e","#c25a4a","#40566f","#7c8a6a","#e0d8c6"]
hats=[["beanie","#efe6d2"],["party","#e0b23c"],["beanie","#8a3b3f"],["party","#4f9fd0"],["beanie","#e0b23c"],["party","#d84a6a"],None,None]
hairs=[("short","#4a3326"),("long","#b98a4e"),("bob","#8a4425"),("long","#1b1c20"),("pony","#4a3326")]
people=[
 who("cheerer",3.3,-0.95,40,-2,top=["coat","#a83232"]),
 who("sparkler",3.7,0.95,40,4,top=["coat","#c9a26a"]),
 who("embracer",5.0,0.1,5.15,-0.45,top=["coat","#2d3a55"]),
 who("toaster",5.15,-0.5,5.0,0.5,top=["coat","#b7a988"],hair="long",hair_colour="#8a4425",size=0.95),
 who("jumper",5.4,1.9,2.5,1.0),
 who("jumper",6.0,-1.9,3,-1.0,top=["jacket","#7a4a86"],hat=["party","#4f9fd0"]),
]
n=0
for row,(d,k) in enumerate([(7.6,5),(9.4,6),(11.4,8),(13.8,9),(16.6,10)]):
    for j in range(k):
        half=d*0.42; s=(j+0.5)/k*2*half-half+random.uniform(-.25,.25); dd=d+random.uniform(-.6,.6)
        w=["cheerer","jumper","sparkler","jumper","cheerer","toaster","jumper","dancer"][(n*3+row)%8]
        h=hats[(n*5+row)%8]; c=dict(top=[["coat","jacket","coat"][n%3],tops[(n*5+3)%14]],hair=hairs[n%5][0],hair_colour=hairs[n%5][1],skin=["#e3b48f","#d9a57f","#b97f58"][n%3],size=random.uniform(.93,1.06))
        if h: c["hat"]=h
        if w!="dancer" and random.random()<.0: pass
        td,ts=(40,s*2.0) if random.random()<.72 else (3,random.uniform(-1,1))
        people.append(who(w,dd,s,td,ts,**c)); n+=1
near=len(people)
for _ in range(95):
    d=random.uniform(20,95); s_=random.uniform(-.5,.5)*d; w=random.choice(["cheerer","jumper","sparkler","sparkler","dancer","toaster"])
    c=dict(top=[random.choice(["coat","jacket"]),random.choice(tops)],size=random.uniform(.93,1.06)); people.append(who(w,d,s_,300,s_*1.5,**c))
wide=[[*pt(30,-6),4,22,2.2,"#ffc98a"],[*pt(45,10),4,24,2.2,"#ffb878"],[*pt(65,-12),4,26,2.2,"#ffc98a"],[*pt(85,14),4,26,2.0,"#9fc4ff"]]
party=dict(people=people,clear=[[*pt(10,0),16]],paper=[*pt(5,0),7,7,1300],lights=[[*pt(0.6,-2.2),2.8,11,2.0,"#ffc98a"],[*pt(9,3.5),3.2,11,1.6,"#ffb878"],[*pt(12,-3.5),3.2,11,1.4,"#9fc4ff"]])
cam=dict(mode="side",stand=[*C,1.75],yaw=Y,pitch=23.5,fov=78,to=dict(rise=0.45,pitch=22.5))
# The Maluch stands in the middle of the party and dances.
CAR=(8.3,0.35)
people=[p for p in people if (p[1]-pt(*CAR)[0])**2+(p[2]-pt(*CAR)[1])**2>2.55**2 and not (p is people[2] or p is people[3])]
party["people"]=people
a_=pt(CAR[0]+30,CAR[1]+14); b_=pt(CAR[0]-10,CAR[1]-4.667); LP=[[a_[0]+(b_[0]-a_[0])*i/8,a_[1]+(b_[1]-a_[1])*i/8] for i in range(9)]
T(name="party",car="maluch",wear="tree",dance=1.0,clear=0,line=LP,speed=0,start=round(math.hypot(30,14),2),len=2.0,party=party,cam=cam)
show("party",P,Y,[(-1.4,-105,285,10,"willow",80,G,O),(-0.4,95,270,0,"peony",70,R,O,W),(0.0,-95,250,0,"chrys",72,B,"#cfe6ff"),(0.5,105,300,0,"brocade",80,G,O),(1.0,-110,320,0,"peony",75,V,Pk,W),(1.5,90,240,0,"chrys",65,"#ff9d5c",R)])
# 10-12 up with the rocket
crowd=dict(party,snow=3000); crowd["lights"]=party["lights"]+wide
T(name="rocket",line=line0,speed=0,start=0,len=2.0,party=crowd,cam=dict(mode="side",stand=[*C,1.75],rise=0,yaw=Y,pitch=30,fov=78,to=dict(rise=270,pitch=-22)))
show("rocket",P,Y,[(-0.9,-70,300,40,"willow",90,G,O),(0.5,85,275,40,"peony",65,R,O,W),(0.95,-75,230,60,"chrys",75,B,"#cfe6ff"),(1.25,70,215,80,"peony",60,V,Pk),(1.5,-30,290,20,"brocade",95,G,O),(1.86,0,300,-50,"peony",110,"#ffb84d",R)],light=8); tweak("rocket",gain=0.6)
# 12-16 the finale: back and up from the Palace while the sky writes the year
F=[]
def pair(t,sd0,h,de,kind,rad,a,b,*x): sd=sd0*0.74; F.append((t,-sd,h,de,kind,rad,a,b,*x)); F.append((t+0.03,sd,h,de,kind,rad,a,b,*x))
F+=[(-0.9,-105,300,40,"willow",85,G,O),(0.0,100,310,60,"peony",70,R,O,W)]
pair(0.0,150,215,40,"chrys",52,B,"#cfe6ff")
pair(0.5,70,300,120,"palm",55,G,O)
pair(1.0,130,280,0,"peony",62,R,O,W); F.append((0.9,0,375,180,"peony",70,R,O,W))
pair(1.5,175,225,80,"chrys",55,V,Pk)
pair(2.0,125,215,-40,"peony",55,G,O); pair(2.25,200,300,120,"peony",60,B,"#cfe6ff")
pair(2.5,95,190,30,"peony",48,Pk,V,W); pair(2.75,165,260,0,"chrys",62,R,O)
pair(3.0,140,240,60,"palm",70,G,O); pair(3.25,210,240,40,"peony",60,W,G); pair(3.5,150,190,0,"chrys",55,R,O); pair(3.75,110,250,100,"chrys",60,B,"#cfe6ff")
F+=[(2.6,-45,440,90,"brocade",80,G,O),(2.9,70,455,90,"chrys",75,B,"#cfe6ff"),(3.2,-95,430,60,"peony",70,V,Pk,W),(3.45,20,465,120,"willow",95,G,O)]
d0=dirof(Y); word=dict(t=1.15,at=[P[0]+d0[0]*30,330,P[1]+d0[1]*30],words="2027",wide=196,bold=0.24,last=9.5,yaw=Y,a="#ffd070",b="#ffc050",gain=2.6)
fans=[dict(t=t0,at=[P[0]-d0[0]*95+r[0]*sd,20,P[1]-d0[1]*95+r[1]*sd],yaw=Y,n=5,speed=78,wide=22,a=G,b=O) for t0 in(1.0,2.0,3.0) for sd in(-95,95)]
T(name="finale",line=line0,speed=0,start=0,len=4.0,party=crowd,windows=dict([("from",0.0),("beat",0.5),("low",0.55),("high",0.85)]),
  cam=dict(mode="side",stand=[*C,1.75],rise=235,dolly=95,yaw=Y,pitch=-7,fov=64,to=dict(rise=268,dolly=330,pitch=0.5,fov=60)))
show("finale",P,Y,F,fans,light=9); tweak("finale",words=[word],gain=0.62)
for k_ in takes:
    if k_["name"] in ("front","party"): k_["looks"]=-1
json.dump(takes,open("/tmp/ny/v5_takes.json","w"),indent=1)

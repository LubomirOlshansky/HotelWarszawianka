import json
exec(open('/tmp/ny/props.py').read().split("# A over the hotel")[0])
n=(0.94,-0.34)
def dia(dt,sx,sy,h,kind,rad,a,b,*x): return (dt,sx,h,(sy-0.918*(h-16))/0.397,kind,rad,a,b,*x)
def show(name,o,yaw,items,fans=[],light=30,ortho=False):
    global sh; sh=[]
    # items: t, side, h, depth, kind, r, a, b, heart
    put(0,o,dirof(yaw),[(-i[0],)+tuple(i[1:]) for i in items])
    json.dump(dict(lead=2.0,gain=1.0,light=light,shells=sh,fans=fans),open(f"/tmp/ny/d_{name}.json","w"))
takes=[]
line0=[[-1250,613],[-1229,605],[-1126,570]]
# 1 the clock: 2.6 s
s=[-1214+n[0]*78+10,247+n[1]*78-8,135] if 'n' in globals() else [-1130.7,212.5,135]
y,p=aim(s,P,188)
takes.append(dict(name="clock",line=line0,speed=0,start=0,len=3.0,midnight=0.5,cam=dict(mode="side",stand=s,yaw=y,pitch=p+6.0,fov=17,to=dict(fov=48,pitch=p+4))))
show("clock",P,y,[(1.0,0,300,130,"brocade",70,G,O),(1.5,-62,265,90,"peony",52,R,O,W),(1.75,62,275,110,"chrys",55,B,"#cfe6ff"),(2.0,-30,345,150,"willow",70,G,O),(2.25,45,335,120,"peony",45,V,Pk)])
# 2 the car: 3 s
N=[[-780,642],[-787,561],[-796,520],[-800,476],[-825,422],[-862,366],[-890,294],[-923,202],[-948,132],[-991,14]]
takes.append(dict(name="car",line=N,speed=15,start=238,len=3.5,cam=dict(mode="chase",yaw=33,back=10.5,up=1.5,pitch=17,fov=62,to=dict(yaw=45,back=9.0))))
show("car",P,80,[(-1.2,-70,330,60,"willow",115,G,O),(0.0,75,375,40,"peony",95,R,O,W),(0.5,-120,270,20,"chrys",80,B,"#cfe6ff"),(1.0,120,300,60,"palm",90,G,O),(1.5,-15,420,60,"brocade",105,G,O),(2.0,100,390,20,"peony",85,V,Pk,W),(2.5,-100,350,20,"chrys",90,"#ff9d5c",R),(2.75,40,300,90,"strobe",70,W,W)])
# 3 over the hotel: 3 s
y=64.4
takes.append(dict(name="hotel",line=line0,speed=0,start=0,len=3.5,cam=dict(mode="side",stand=[-560,560,110],rise=-34,yaw=y,pitch=5.5,fov=41,to=dict(rise=6,pitch=2.5))))
show("hotel",P,y,[(-1.0,-75,340,30,"willow",80,G,O),(-0.3,60,300,60,"peony",55,V,Pk),(0.0,10,370,60,"chrys",70,B,"#cfe6ff"),(0.5,90,330,20,"peony",60,R,O,W),(1.0,-60,290,80,"brocade",65,G,O),(1.5,60,390,40,"willow",80,G,O),(1.75,-110,380,20,"peony",50,Pk,V),(2.0,-10,320,90,"peony",60,W,B),(2.25,115,275,20,"palm",55,G,O),(2.5,-55,420,40,"chrys",70,R,O),(2.75,30,300,100,"brocade",60,G,O)])
# 4 the windows frame: 4 s
F=(-1203.54,95.76)
takes.append(dict(name="above",line=line0,speed=0,start=0,len=4.2,windows=dict([("from",0.0),("beat",0.5),("low",0.18),("high",0.8)]),cam=dict(mode="fixed",at=list(F),y=16.1,yaw=48.27,pitch=-23.38,size=622.7,free_pitch=True)))
show("above",F,48.27,[dia(-0.8,30,190,240,"willow",75,G,O),dia(0,-105,215,300,"peony",58,R,O,W),dia(.5,110,80,200,"chrys",58,B,"#cfe6ff"),dia(1.0,10,40,190,"peony",45,V,Pk),dia(1.5,100,240,230,"brocade",60,G,O),dia(2.0,-20,250,260,"peony",55,W,B),dia(2.25,95,-95,150,"peony",40,Pk,V),dia(2.5,-100,120,260,"willow",70,G,O),dia(2.75,120,170,220,"palm",55,G,O),dia(3.0,20,130,230,"brocade",75,G,O),dia(3.0,-90,260,300,"chrys",60,R,O),dia(3.25,100,20,180,"strobe",50,W,W)] if 'dia' in globals() else [])
json.dump(takes,open("/tmp/ny/draft_takes.json","w"))

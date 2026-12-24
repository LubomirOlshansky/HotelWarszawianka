import json,math,random
random.seed(11)
P=(-1214,247)
sh=[];sw=[]
def aim(s,t,h): # yaw,pitch to (x,z,height) ; s[2] over ground ~14
    dx,dz=t[0]-s[0],t[1]-s[1]; return round(math.degrees(math.atan2(-dx,-dz)),1), round(math.degrees(math.atan2(h-(s[2]+14),math.hypot(dx,dz))),1)
def put(T,o,d,items):
    # items: dt before hold, side, height, depth, kind, r, a, b, extra
    r=(-d[1],d[0])
    for dt,si,h,de,kind,rad,a,b,*x in items:
        q=[o[0]+r[0]*si+d[0]*de,o[1]+r[1]*si+d[1]*de]
        e=dict(t=T-dt,at=[q[0],h,q[1]],kind=kind,r=rad,a=a,b=b)
        e["from"]=[q[0]+random.uniform(-15,15),q[1]+random.uniform(-15,15),16]
        if x:e["heart"]=x[0]
        sh.append(e)
def cam(T,stand,yaw,pitch,fov,d=10,**k): sw.append(dict(mode="side",hold=T,stand=stand,yaw=yaw,pitch=pitch,fov=fov,d=d,**k))
def dirof(y): y=math.radians(y); return (-math.sin(y),-math.cos(y))
G,O,R,B,V,W,Pk="#ffd890","#ff9a3c","#ff3040","#4fa8ff","#a558ff","#ffffff","#ff5fc0"
# A over the hotel
y=64.4; cam(100,[-560,560,110],y,3,40)
put(100,P,dirof(y),[(1.7,-70,350,30,"willow",80,G,O),(0.55,70,318,60,"peony",58,R,O,W),(0.9,-10,300,120,"chrys",60,B,"#cfe6ff"),(0.35,118,265,20,"peony",42,V,Pk),(1.2,15,395,60,"brocade",60,G,O),(-0.5,-110,290,0,"peony",50,W,W)])
# B the car on Jerozolimskie, the camera beside it
y=17.5; cam(200,[-1112,582,1.5],14,21,78,d=150)
put(200,P,dirof(y),[(1.6,-80,300,40,"willow",95,G,O),(0.6,95,310,40,"peony",70,R,O,W),(0.9,20,385,60,"chrys",75,B,"#cfe6ff"),(0.4,-140,215,20,"peony",48,V,Pk),(1.0,150,220,30,"palm",60,G,O),(-0.4,-30,400,0,"peony",60,W,W)])
# C the square
y=114.5; cam(300,[-1062,180,1.7],y,30,80)
put(300,P,dirof(y),[(1.6,-90,285,40,"willow",85,G,O),(0.6,85,275,40,"peony",65,R,O,W),(0.8,10,365,60,"chrys",70,B,"#cfe6ff"),(1.1,-150,190,30,"palm",55,G,O),(-0.4,120,200,0,"peony",60,W,W),(0.35,-60,400,60,"peony",50,V,Pk)])
# D the windows reel's frame
F=(-1203.54,95.76); d=dirof(48.27)
def dia(dt,sx,sy,h,kind,rad,a,b,*x): return (dt,sx,h,(sy-0.918*(h-16))/0.397,kind,rad,a,b,*x)
sw.append(dict(mode="fixed",hold=400,at=list(F),y=16.1,yaw=48.27,pitch=-23.38,size=622.7,free_pitch=True,d=10))
put(400,F,d,[dia(1.4,40,185,240,"willow",75,G,O),dia(0.6,-105,215,300,"peony",58,R,O,W),dia(0.9,115,75,200,"chrys",58,B,"#cfe6ff"),dia(0.4,20,30,190,"peony",45,V,Pk),dia(1.0,105,240,230,"brocade",55,G,O),dia(0.5,95,-105,150,"peony",36,W,W)])
# E the clock
n=(0.94,-0.34); s=[-1214+n[0]*78+10,247+n[1]*78-8,135]
y,p=aim(s,P,196); cam(500,s,y,p,46)
put(500,P,dirof(y),[(1.4,-55,275,90,"willow",70,G,O),(0.6,60,268,120,"peony",50,R,O,W),(0.8,0,330,150,"chrys",60,B,"#cfe6ff")])
json.dump(dict(hold=100,gain=1.0,light=10,shells=sh),open("/tmp/ny/props.json","w"))
line=[[-1250,613],[-1229,605],[-1126,570],[-1046,542],[-1036,539]]
json.dump([dict(name="props",line=line,speed=0,start=0,len=60,each=5,sweep=sw)],open("/tmp/ny/takes2.json","w"))

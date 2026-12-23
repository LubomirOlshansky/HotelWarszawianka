import sys,json,math;sys.path.insert(0,'/tmp/rn')
from path import *
E=[]
def add(n,place,L,start,speed,ln,cam,why,q=''):
    L=[list(p) for p in L]
    E.append(dict(name=n,place=place,angle='X',wt='v2',line=L,speed=speed,start=start,len=ln,cam=dict(dict(size=80,lead=0),**cam),why=why))
    p,_=at(L,start+speed*ln/2);open(f'/tmp/rn/{n}.at','w').write(f'{p[0]:.0f},{p[1]:.0f}')
S=lambda L,dist,right,h:[*at(L,dist,right)[0],h]

C=lambda back,up,pitch,yaw,fov,**k:dict(dict(mode='chase',back=back,up=up,pitch=pitch,yaw=yaw,fov=fov),**k)
PW=route([(1544,-350),(870,-129)])
add('y01','Most Poniatowskiego, between the towers',PW,535,15,4.5,C(16,2,4,0,42),'low behind the car, the lit towers grow and pass on both sides')
J=route([(-1000,480),(-1650,740)])
add('y02','Dworzec Centralny',J,298,14,4.5,C(24,3,8,-82,60),'profile, the lit hall slides in behind the car')
add('y03','Aleje Jerozolimskie, Palace of Culture',J,236,12,4.5,C(24,3,8,-120,60),'the whole Palace over a small car')
P=route([(-580,165),(-654,52),(-716,-183),(-731,-236)],1.8)
add('y04','Hotel Warszawa, Plac Powstancow',P,238,10,4.5,C(11,1.4,16,30,56,to=dict(yaw=52)),'low, camera drifts round the rear, the tower turns over the car')
K=route([(-434,-465),(-530,-752),(-657,-1064),(-717,-1333)],1.8)
add('y05','Krakowskie Przedmiescie',K,165,11,4.5,C(46,6,-2,0,18),'long lens, the street lamps stack into a row of lights')
Z=route([(-731,-236),(-764,-514)],1.8)
add('y06','Mazowiecka',Z,150,10,4.5,C(13,1.3,4,202,42,to=dict(yaw=158)),'low front, headlights sweep past the lens, club neons behind')
R=route([(-51,-1231),(-225,-1095),(-278,-1061),(-293,-974),(-280,-950),(-283,-907)],1.6)+route([(-335,-899),(-356,-916),(-417,-960),(-577,-867)],1.6)
add('y07','Karowa, the bend from above',R,392,13,4.5,dict(fov=40,stand=[-310,-950,190],pitch=-89.5,yaw=45,mode='fixed',at=[-310,-950],to=dict(yaw=25)),'top-down, the road draws a ribbon')
T=[(193,1588),(288,1548),(350,1523),(502,1462),(689,1386),(865,1315)]
add('y08','Trasa Lazienkowska',T,190,18,4.5,C(60,26,-18,0,34,to=dict(up=32,pitch=-20)),'high behind, two rows of lamps run to the horizon')
O=route([(-829,1535),(-813,1557),(-791,1542),(-809,1522),(-829,1535)])
add('y09','Plac Politechniki',O+O[1:],6,9,4.5,C(12,1.2,8,180,54),'camera drives in front, headlights glare on the wet road')
U=route([(-300,1100),(-450,560)],1.8)
add('y10','Krucza, camera on the car',U,232,12,4.5,C(3.4,.75,3,-4,62,side=1.55),'camera by the rear wheel, looking ahead')
json.dump(E,open('/tmp/rn/ten.json','w'),ensure_ascii=False,indent=1)

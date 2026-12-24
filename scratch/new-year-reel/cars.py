import json
exec(open('/tmp/ny/props.py').read().split("json.dump(dict(hold")[0])
base=sw[:]
A,B_,C,D,E=base
L=json.load(open('/tmp/ny/takes2.json'))[0]["line"]
def tr(d,yaw,back,up,pitch,fov): return dict(mode="follow",hold=200,yaw=yaw,back=back,up=up,pitch=pitch,fov=fov,d=d)
s1=[D,dict(A,light=0),dict(A,light=40),tr(60,17,9,1.4,22,80),tr(100,17,9,1.4,22,80),tr(150,17,9,1.4,22,80),tr(190,17,9,1.4,22,80),tr(120,40,9,2.0,20,80)]
N=[[-780,642],[-787,561],[-796,520],[-800,476],[-825,422],[-862,366],[-890,294],[-923,202],[-948,132],[-991,14]]
def ch(d,yaw,back,up,pitch,fov,side=0): return dict(mode="chase",hold=300,yaw=yaw,back=back,up=up,pitch=pitch,fov=fov,d=d,side=side)
s2=[ch(20,30,9,1.6,16,80),ch(20,30,9,1.6,16,80),ch(75,35,9,1.6,16,80),ch(120,30,9,1.6,18,80),ch(170,20,9,1.6,18,80),ch(230,25,9,1.6,20,80),ch(290,35,9,1.6,20,80),ch(350,50,9,1.6,20,80)]
json.dump(dict(hold=100,gain=1.0,light=10,shells=sh),open("/tmp/ny/props.json","w"))
json.dump([dict(name="s1",line=L,speed=0,start=0,len=60,each=5,sweep=s1),dict(name="s2",line=N,speed=0,start=0,len=60,each=5,sweep=s2)],open("/tmp/ny/takes3.json","w"))

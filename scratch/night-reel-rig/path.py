"""route(points): the car's line through the road graph near the given points, kept to the right lane."""
import json,math,heapq
d=json.load(open('/home/user/wt_v2/game/map/centrum.json'))
N={};RD=[]
def add(a,b,w,r): N.setdefault(a,[]).append((b,w,r))
for i,r in enumerate(d['roads']):
    if r['k'] in('service','footway') : continue
    p=[(round(a,1),round(b,1)) for a,b in zip(r['p'][::2],r['p'][1::2])]
    for a,b in zip(p,p[1:]):
        w=math.dist(a,b)
        add(a,b,w,r)
        N.setdefault(b,[])
        if not r['oneway']: add(b,a,w,r)
def near(q): return min(N,key=lambda n:math.dist(n,q))
def leg(a,b):
    D={a:0};P={};H=[(0,a)]
    while H:
        c,n=heapq.heappop(H)
        if n==b: break
        if c>D[n]: continue
        for m,w,r in N[n]:
            if c+w<D.get(m,1e9): D[m]=c+w;P[m]=(n,r);heapq.heappush(H,(c+w,m))
    out=[];n=b
    while n!=a: q,r=P[n];out.append((n,r));n=q
    return out[::-1]
def route(pts,k=None):
    ns=[near(p) for p in pts];L=[(ns[0],None)]
    for a,b in zip(ns,ns[1:]): L+=leg(a,b)
    q=[L[0][0]];R=[L[1][1]]
    for n,r in L[1:]:
        if math.dist(n,q[-1])>3: q.append(n);R.append(r)
    out=[]
    for i,p in enumerate(q):
        a=q[max(i-1,0)];b=q[min(i+1,len(q)-1)];l=math.dist(a,b) or 1;v=((b[0]-a[0])/l,(b[1]-a[1])/l);r=R[i]
        o=k if k is not None else (r['w']/4 if not r['oneway'] else (0 if r['lanes']!=2 else r['w']/4))
        out.append([round(p[0]-v[1]*o,2),round(p[1]+v[0]*o,2)])
    return out
def length(L): return sum(math.dist(a,b) for a,b in zip(L,L[1:]))
def at(L,dist,right=0):
    s=0
    for a,b in zip(L,L[1:]):
        l=math.dist(a,b)
        if s+l>=dist or b is L[-1]:
            u=(dist-s)/l;v=((b[0]-a[0])/l,(b[1]-a[1])/l)
            return [round(a[0]+(b[0]-a[0])*u-v[1]*right,1),round(a[1]+(b[1]-a[1])*u+v[0]*right,1)],v
        s+=l

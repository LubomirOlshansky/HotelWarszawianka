"""Chain front cards (living-city phase 2, the BIEDRONIX pilot, F 2026-12-12).

For every store of one chain in the commerce cut, find its host map building, pick the host's
wall that faces a street, decide standalone (own low building) or built-in, and write one card row
per store (spot, a/b on the outline, n, fit, card: address, host, photos, what the photos showed).

Usage (repo root; needs data/work/commerce/commerce.json and refs/shops/bied/index.json from the
photo survey):
    python3 -I tools/front_chain_cards.py
writes build/fronts/biedronix_cards.json; the rows go into game/data/front_study.json (variant
"biedronix"), then front_slots.py --study-slots, front_walls.gd, front_slots.py --drawn.
Pilot code: the OBS notes are the 12 Dec photo survey; generalise before a second chain.
"""
import json,sys,math
sys.path.insert(0, "tools"); import bake_osm, bake_street_pois as P
c={e['id']:e for e in json.load(open('data/work/commerce/commerce.json'))['elements']}
d=json.load(open('game/map/centrum.json'))
idx=json.load(open('refs/shops/bied/index.json'))
import os
rings=[([(b['p'][k],b['p'][k+1]) for k in range(0,len(b['p']),2)],i) for i,b in enumerate(d['buildings'])]
def area(r): return abs(sum(r[i][0]*r[(i+1)%len(r)][1]-r[(i+1)%len(r)][0]*r[i][1] for i in range(len(r))))/2
segs=[]
for r in d['roads']:
    p=r['p']; pts=list(zip(p[0::2],p[1::2]))
    for a,b in zip(pts,pts[1:]): segs.append((a,b,r.get('name',''),r.get('k','')))
def sd(p,a,b):
    ax,az=a; bx,bz=b; dx,dz=bx-ax,bz-az; L=dx*dx+dz*dz or 1e-9
    t=max(0,min(1,((p[0]-ax)*dx+(p[1]-az)*dz)/L)); return math.hypot(p[0]-ax-dx*t,p[1]-az-dz*t)
def road_near(p,name=None):
    best=(1e9,'')
    for a,b,nm,k in segs:
        if abs(a[0]-p[0])>80 or abs(a[1]-p[1])>80: continue
        if k in ('footway','path','service','cycleway','steps','pedestrian'): continue
        dd=sd(p,a,b)
        if dd<best[0]: best=(dd,nm)
    return best
photos={k:[f for f in sorted(os.listdir('refs/shops/bied')) if f.startswith(k+'_')] for k in idx}
OBS={ # what the photos showed (looked at 12 Dec), by OSM id
 '1806708737':'built-in, older style: logo + lettering on a red-yellow panel over the entrance, glass shopfront in a 1970s block',
 '2548265062':'built-in, older style: big logo over a yellow band, posters in the glass',
 '3561370585':'built-in in a curved office block: small logo sign over the door, the whole glass covered in green fruit-and-veg foil',
 '9922747957':'built-in, new style: white lettering on a dark band over a black-framed glass front',
 '8422188661':'built-in at the foot of a tower block: small sign over the door',
 '8608090108':'built-in on a corner of a tenement block (Pereca)',
 '11230942670':'built-in in a new block, glass ground floor with planters in front',
 '4036101689':'built-in (Solec 24), a small sign on the block ground floor',
}
out=[]
for k in idx:
    e=c[int(k)]; t=e['tags']; x,z=bake_osm.project(e['lat'],e['lon'])
    host=None
    for r,i in rings:
        if abs(r[0][0]-x)<300 and abs(r[0][1]-z)<300 and P.point_in_poly(x,z,r): host=(r,i); break
    if host is None:
        out.append({'osm':k,'skip':'no map building under the node'}); continue
    r,i=host; b=d['buildings'][i]; ar=area(r)
    standalone = b['h']<=8.0 and ar<=4500 and b['kind'] in ('yes','commercial','retail','supermarket')
    best=None
    if k in ('2548265062','302722319'): standalone=False   # Grzybowska 32 photo: built in; Jer. 56C: an office block's arcade   # Grzybowska 32: the photo shows it built into the block
    for j in range(len(r)):
        a,bb=r[j],r[(j+1)%len(r)]; L=math.dist(a,bb)
        if L<4: continue
        mx,mz=(a[0]+bb[0])/2,(a[1]+bb[1])/2; nx,nz=(bb[1]-a[1])/L,-(bb[0]-a[0])/L
        if P.point_in_poly(mx+nx*0.5,mz+nz*0.5,r): nx,nz=-nx,-nz
        rd,rn=road_near((mx+nx*6,mz+nz*6))
        if rd>30: continue
        score=sd((x,z),a,bb) + (0 if (t.get('addr:street') and t.get('addr:street') in rn) else 8) + rd*0.3 - (min(L,20)*0.3 if standalone else 0)
        if best is None or score<best[0]: best=(score,a,bb,(nx,nz),L,rn,rd)
    if best is None:
        out.append({'osm':k,'skip':'no wall of its building faces a road within 30 m'}); continue
    _,a,bb,n,L,rn,rd=best
    ux,uz=(bb[0]-a[0])/L,(bb[1]-a[1])/L
    s=(x-a[0])*ux+(z-a[1])*uz
    w=min(L-0.6, 30.0) if standalone else min(L-0.6, 12.0)
    s=max(w/2+0.3,min(L-w/2-0.3,s if not standalone else L/2))
    A=[round(a[0]+ux*(s-w/2),2),round(a[1]+uz*(s-w/2),2)]; B=[round(a[0]+ux*(s+w/2),2),round(a[1]+uz*(s+w/2),2)]
    fit={'chain':'biedronix','pavilion':standalone,'h':b['h'],'room':2.0,'parking':round(rd+6-3,1)}
    if k=='3561370585': fit['foil']=True
    out.append({'spot':'BX_'+k,'style':'biedronix','a':A,'b':B,'n':[round(n[0],3),round(n[1],3)],
        'fit':fit,'v':['biedronix'],
        'card':{'osm':'node/'+k,'address':f"{t.get('addr:street','?')} {t.get('addr:housenumber','')}".strip(),
          'host':f"map building {i} ({b['kind']}, {b['h']} m, {round(ar)} m2)",'faces':f"{rn} ({round(rd)} m)",
          'type':'standalone (own low building)' if standalone else 'built into a ground floor',
          'photos':photos[k] and [p.split('_',1)[1] for p in photos[k]] or [],
          'real':OBS.get(k,'no usable street photo: standard front from the map' if not photos[k] else 'photo shows the street but not the shop clearly: standard front')}})
for o in out: print(o.get('spot') or o.get('osm'), o.get('skip',''), o.get('card',{}).get('type',''), o.get('card',{}).get('faces',''), o.get('a'),o.get('b'))
json.dump(out,open('build/fronts/biedronix_cards.json','w'),ensure_ascii=False,indent=1)

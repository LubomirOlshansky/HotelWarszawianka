"""Cameras for looks at the Wola drive: sides (same spot and heading as photos.py) and film-like ones along the lanes."""
import json, math, sys
sys.argv=[sys.argv[0]]+sys.argv[1:]
exec(open(__file__.replace("cams.py","photos.py")).read().split("for name in sys.argv")[0])
sides=[]
for name,(pts,step) in LINES.items():
    for i,(x,z,h) in enumerate(spots(pts,step)):
        for s,o in (("L",-90),("R",90)):
            a=math.radians(h+o)
            sides.append(dict(name=f"{name}_{i:02d}{s}",eye=[round(x,1),2.4,round(z,1)],look=[round(x+math.sin(a)*30,1),6.6,round(z-math.cos(a)*30,1)],fov=80))
def film(name,x,z,tx,tz,up=1.7,look=4.0,fov=62): return dict(name=name,eye=[x,up,z],look=[tx,look,tz],fov=fov)
f=[film("f1_prosta_w_from_onz",-1800,92,-1900,132),
   film("f2_prosta_w_mid",-2040,186,-2130,224),
   film("f3_zelazna_norblin",-2130,224,-2215,246),
   film("f4_norblin_w",-2200,247,-2290,275),
   film("f5_norblin_back_e",-2330,287,-2240,258),
   film("f6_to_daszynskiego",-2440,322,-2560,366),
   film("f7_dasz_in",-2590,376,-2700,405),
   film("f8_dasz_ring",-2660,372,-2735,440),
   film("f9_dasz_back_e",-2735,395,-2620,430),
   film("f10_prosta_e_offices",-2570,398,-2450,350),
   film("f11_prosta_e_shops",-2420,334,-2300,296),
   film("f12_onz_in",-1840,140,-1740,95),
   film("f13_onz_ring",-1720,110,-1790,70),
   film("f14_jp2_n",-1755,40,-1790,-80),
   film("f15_jp2_s_back",-1830,-190,-1790,-60)]
json.dump(sides,open("scratch/wola-night/sides.json","w"));json.dump(f,open("scratch/wola-night/film.json","w"),indent=0)
print(len(sides),len(f))

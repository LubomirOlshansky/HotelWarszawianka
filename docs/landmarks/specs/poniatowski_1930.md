# Pomnik księcia Józefa Poniatowskiego, 1923–1939

Runtime landmark `poniatowski_1930` in `game/scripts/landmarks/plac.gd`. The sources
below are named original tiles on the existing contact sheets in `refs/saski_reel/sheets/`.
The contact sheets provide the period views in this workspace.

## 1. Identity

Thorvaldsen's equestrian bronze of the prince in Roman dress. The horse walks toward the
square, with a raised foreleg, a curved upright neck and a falling tail. The rider sits
upright, with a wreath, a cloak and reins in his left hand. His right hand extends forward
with the sword angled down toward the square. A tall rectangular granite block and wide
low step support the dark silhouette.

## 2. Massing

3D check: refs/saski_reel/3dtiles_ground/plac_ground_top.png 2026-12-03 (today the place is paved square and the statue comes from the period photos)

The palace frame starts at `GROB` = (-865.75, -768.70). Local u follows `GROB_AXIS`
(-0.2425, -0.970) along the colonnade. Local v follows (0.970, -0.2425), pointing toward
the square. The center is on the perpendicular through the middle arch at u = 0,
v = 31.12, or world (-835.56, -776.25). The modeled square-facing cornice reaches
v = 4.12, so the center is 27.0 m farther east in the palace frame. The square-side
arcade piers end at `GROB_ROW + 0.65` = 3.63 m. The center is about 31.1 m from the Tomb.

| Volume | Map | 3D view and period evidence | Verdict |
| --- | --- | --- | --- |
| Plinth and granite shaft | Paved square | `polona_05_1939.jpg` locates it on the gallery centerline. `polona_04_1934.jpg` and `polona_29_1939.jpg` give the block-to-step proportions, scaled to the brief's 4.50 m height. | fixed: restore a 6.00 × 3.00 m stepped pedestal |
| Horse and rider | Paved square | `polona_28_1939.jpg` and `polona_29_1939.jpg` give the profile, t0320–t0322 give the opposite quarter. Bronze about 4.5 m from hoof to wreath and about 5.1 m from tail to nose. | fixed: restore a walking horse and an upright rider facing +v |
| Perimeter | Paved square | `polona_29_1939.jpg` and `The_Saxon_Palace_Warsaw_1.jpg` show spaced low blocks beside the steps. | fixed: add low stone posts around the plinth |

## 3. Facade and sculpt

The 6.00 × 3.00 m lower step is about 0.22 m high. A second step is 5.70 × 2.80 m
and reaches 0.38 m. The granite shaft is 4.96 × 2.28 m, with a restrained coping
approximately 5.16 × 2.48 m across its top 0.15 m. Dimensions are along v then u.
The three-foot stance with one raised forehoof, sloping croup, and arched neck matter more
at 150 m than the smaller cast details. Use tapered, faceted prisms for the body, neck,
muzzle, limbs, rider and cloak. Read the split between the upper arm, forearm and sword
in `polona_39_1930.jpg`, and the walk in `polona_28_1939.jpg` and `polona_29_1939.jpg`.

## 4. Roof and crown

The coping is flat. The highest point is the prince's head and narrow bronze wreath,
about 9 m above the square. The outlines of the wreath and lowered horse muzzle are
read from the profile tiles `polona_28_1939.jpg` and `polona_29_1939.jpg`.

## 5. Colour and material

Use pale warm-grey granite (`#b5aaa0`) for the shaft and slightly lighter granite
(`#c2b7ab`) for the dressed edges. Use dark `PLAC_BRONZE` (`#4a4f46`) for horse, rider
and sword, with small shade variations for mane and wreath. Daylight contrast follows
`polona_28_1939.jpg`. Use the shared `M_STONE` surface for the whole landmark.

## 6. Ground

Ground the base at the local terrain height. Low stone blocks about 0.34 m wide
and 0.46 m high mark an approximate 8.4 × 5.2 m perimeter with open gaps. The period
daylight profile shows short posts with no clearly visible continuous iron fence.
The base is solid at the step. Surrounding paving comes from the existing era set.

## 7. Night and hours

Night check: refs/saski_reel/sheets/photos_polona_nac.jpg 2026-12-03, tile polona_30_1939.jpg. The horse and pedestal are largely silhouetted against the illuminated palace.

Family: floodlit stone

Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | The dark stone and bronze take scene lighting. The period photo shows the palace lit behind them. |

By day and in rain: Low sun separates the bronze silhouette from the brighter
coping. Wet paving can pick up the sky and surrounding palace without lighting the statue.

## 8. Detail level and budget

L3. Budget: 2500 triangles for the pedestal, posts and bronze together in the
shared landmark mesh. Review the lit, flat, silhouette and night rings, the top
view, and runtime views at 170 m and 40 m.

## 9. Parts table

Heights for the sculpture are relative to the coping at 4.50 m.

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| plinth | Two rectangular steps | 6.00 × 3.00 m and 5.70 × 2.80 m, 0.38 m combined height | Ground at the centerline | Granite, M_STONE | Wide low step |
| shaft | Rectangular box and kit_ledge_ring coping | Shaft 4.96 × 2.28 m, coping 5.16 × 2.48 × 0.15 m | h = 0.38–4.50 m | Granite, M_STONE | Tall granite block |
| posts | Short square boxes | 0.34 × 0.34 × 0.46 m | 8.4 × 5.2 m perimeter, spaced around the step | Granite, M_STONE | Period boundary |
| barrel | Tapered octagonal sections | About 2.9 × 1.2 × 1.4 m | Above the hooves, along v | PLAC_BRONZE, M_STONE | Broad equestrian profile |
| neck and head | Tapered sections with mane, muzzle and ears | Neck about 1.35 m high, head about 1.0 m long | Square end of the barrel, ears at h ≈ 3.65 m | PLAC_BRONZE, M_STONE | Arched neck and lowered muzzle |
| legs and tail | Jointed tapered sections and hoof blocks | Hooves about 0.35 m long, lifted hoof about 0.5 m up, tail drops about 1.7 m | Three feet at the base, right forehoof lifted | PLAC_BRONZE, M_STONE | Walking stride |
| rider | Tapered torso, cloak and legs | Seated torso to shoulder about 1.1 m, cloak drops about 1.4 m | Seated around v = -0.4 m | PLAC_BRONZE, M_STONE | Roman pose and drapery |
| arms and sword | Jointed tapered sections and a flattened blade | Blade projects about 1.2 m beyond the hand | Right hand forward of the shoulder, left at reins | PLAC_BRONZE, M_STONE | Sword gesture |
| head and wreath | Faceted tapered head, raised laurel band | About 0.46 m wide, top at h ≈ 4.50 m | Above shoulders near v = -0.4 m | PLAC_BRONZE, M_STONE | Prince's silhouette |

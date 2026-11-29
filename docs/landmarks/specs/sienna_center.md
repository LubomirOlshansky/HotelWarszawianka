# Sienna Center

## 1. Identity

The 1998 offices at Sienna 73/75 and Żelazna 28/30 have three blocks around a
triangular open court. Pale granite, repeated square panes and deep vertical
glass slots distinguish the street fronts. The windows on the highest occupied
floor sit behind the roof terrace. [Profen project notes](https://profen.pl/en/realizacje/sienna-center/)

## 2. Massing

3D check: refs/sienna_feniks/3dtiles/sienna_feniks_top.png 2026-11-29

Map query `python3 -I tools/massing_parts.py -2095,320,-1975,472 --heights`.
Use the named OSM outline with vertex mean (-2013.7, 420.3). Its world bounds
are 81.1 × 74.6 m. The eleven mapped points describe six principal edges after
the nearly straight stretches on the north and south are joined.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Sienna Center street walls | h 27.4 m (LoD2), 11 corners, 89 × 67 m along the long edge, 3854 m² | Ground and seven window levels to the first terrace, chamfers at both ends of the Sienna frontage | match for shell plan and nominal street height |
| Open court | Named outline fills the centre, LoD2 has a triangular hole | Angular open court with a rounded-off southwest angle, wing faces continue down to grade | fixed: cut the court through all roofs and line it with walls |
| Sienna driveway | Included in the north wing outline | The street photo shows paving continuing under the tall glazed recess | fixed: open the passage below 4.65 m from the north street to the court |
| Setback and crown | LoD2 roof bands near 28, 32 and 34 m | One set-back office belt and a further inset enclosure around the court | fixed: step from 28.1 m to 31.4 m and 33.7 m |
| Roof equipment | Minor LoD2 roof shapes, no separate named parts | Flat light-grey roof with silver ventilation banks and small lift housings | fixed: add compact housings and equipment along the three wings |
| Feniks at (-2050, 376) | h 34.0 m (LoD2), 120 corners, 65 × 53 m, 1601 m² | Pale L and glazed face across Sienna | not ours: separate Feniks site north of Sienna |
| Apartment slab at (-2046, 349) | h 43.9 m (LoD2), 35 × 21 m, 640 m² | Flat-roof slab just inside Feniks's L | not ours: separate apartment building |
| Apartments at (-1996, 322) | h 60.4 m (LoD2), 70 × 38 m, 1323 m² | Tower and attached lower wing beyond the Sienna street row | not ours: residential tower and its own podium |
| Sienna street row at (-2005, 365) | h 34.0 m (LoD2), 33 × 7 m, 217 m² | Narrow return west of the pitched-roof row | not ours: adjoining street row across Sienna |
| Sienna street row at (-1983, 364) | h 24.1 m (LoD2), 27 × 16 m, 403 m² | Low pitched-roof row across Sienna | not ours: adjoining street row across Sienna |
| Part at (-2020, 470) and tower to its south | 4.3 m outbuilding at the query edge, taller OSM parts beyond it | Open gap and a separate tall white building on the tip facing Złota | not ours: separate southern plot and its low parts |

## 3. Facade

Street View and Mapillary in `refs/sienna_feniks/photos/SOURCES.md` show square
punched windows and dark aluminium against the stone. On the principal faces,
the lower five office rows stop at the full-height recessed slots. The two
upper rows bridge the slots. Use weighted rhythms, read from the kit front's
start, with negative widths indicating the glazed slots. The small windows in
the court can use plain panes. The office belt at the first setback reads as a
continuous line of glazing from the helicopter.

| Face | Lower street rhythm |
| --- | --- |
| Twarda | `[1,1,1,1,1,1,1,-1.35,1,1,1]` |
| South wing | `[1,1,1,1,-1.2,1,1,1,1,1]` |
| Żelazna | `[1,1,1,-1.25,1,1,1,-1.25,1,1,1]` |
| Northwest chamfer | `[1,1,1]` |
| Sienna | `[1,1,1,1,1,1,1,-1.3,1,1,1,1,1,1]` |
| Northeast chamfer | `[1,1,1]` |

## 4. Roof

Use the shared 3D Tiles top view. Broad grey terraces follow each street edge.
The narrower court-side crown and ventilation banks follow the three wings.
Keep the courtyard open to the sky and carry the inward-facing wall to the top.

## 5. Colour

Use pale warm-grey granite (#c5c3b9), a darker taupe reveal and base accent
(#777366), and charcoal aluminium frames (#38454d). Blue-grey office glass (#7697ac)
and slate roof finish the palette in existing shared materials.

## 6. Ground and night

Tall base glazing between granite piers, with shallow metal canopies at the
Twarda and Żelazna entrances. The entrance transoms glow in the pavilion
material. Groups of office panes light by floor and office section.
Collision boxes follow the solid walls around the courtyard and driveway.

## 7. Detail level and budget

L2, triangle budget 3000. The prebuild estimate was 2918 triangles, rounded
to the L2 ceiling. The site emits one mesh in the shared building material.

```sh
python3 -I tools/facade_budget.py casement:341 panes:156 ribbon:6:7 curtain:5:13 shopfront:7 canopy:3 --base=200 --budget=3000
```

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | Six-edge ring, inset slots and soffits | 81 × 75 × 28.1 m | Named footprint | Warm-grey granite | Chamfered three-wing profile |
| court | Open hole, paved cap and `kit_panes` | About 48 × 39 m | Inside the street walls | Granite and blue-grey glass | Triangular courtyard |
| driveway | Open passage with two jamb walls and soffit | About 5.6 m wide, 4.65 m head | Below the Sienna entrance slot | Taupe granite | Drive-through into the court |
| street | `kit_rhythm`, `kit_casement`, `kit_curtain` | Seven street rows and five slots | All street edges | Charcoal frame and blue-grey glass | Punched granite and vertical glazing |
| base | `kit_shopfront`, `kit_canopy` | Ground storey | Street edges and glazed entry slots | Taupe, charcoal and glass | Entrances and shops |
| roof | Two setbacks, `kit_ribbon`, flat roofs and plant boxes | 28.1 to 33.7 m before plant | Around the open court | Light grey and silver | Office belt and rooftop rim |

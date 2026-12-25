# The metro stations' open wells (2026-11-26)

F (2026-11-26, after Rondo Dmowskiego's wells): "can we make the others we have on the map",
"sink them and adapt them to the real stairs that are there". Every flight that OSM tags as going
down under the street (`steps` with `down`, 44 flights) is now one of 37 wells, map_builder.gd
SUNKEN `mw_<station>_<n>`, one landmarks site per station (`mw_cen`, `mw_onz`, `mw_dasz`,
`mw_ratusz`, `mw_nsu`, `mw_poli`, `mw_cnk`; landmarks/centre.gd METRO_WELLS_BOXES). What reads from the game's
camera is the hole, its rim and its roof.

## 1. Identity

Seven metro stations' open stair wells, each looking like its own station in the photos (M1
granite parapets, M2 coloured glass canopies). References in refs/metro_wells (gitignored):
Street View, one still per entrance (2015-2026, `sv/g00..g36`), and Google 3D Tiles views
(2026-11-26) of Rondo Daszyńskiego, Nowy Świat-Uniwersytet, Politechnika, Rondo ONZ, Centrum
Nauki Kopernik and Ratusz Arsenał.

| Station | Wells | Look (from the photos) | Ring from |
| --- | --- | --- | --- |
| Metro Centrum north, Marszałkowska | 4 | M1: 1.1 m grey granite parapet, pink marble inside (`parapet`, `tile` #c2a294) | the mapped balustrade U round each |
| Rondo ONZ | 11 | M2: dark granite, sea-green folded glass (`canopy_glass`, `roof` #5f9b98); the west well under Prosta open with a glass balustrade (`glass`) | OSM's roof parts (inset 0.4 m) or the mapped precast U |
| Rondo Daszyńskiego | 6 | M2: red folded glass canopies (`roof` #a3203a) | the flights, 9 m from the mouth (3D Tiles: ~8-9 m canopies), 3.4-4 m wide |
| Ratusz Arsenał | 7 | M1: grey granite parapet, green handrails; the two by the Plac Bankowy tram stop glass with a steel cap (`glass`) | mapped balustrades or the flights |
| Nowy Świat-Uniwersytet | 3 | M2: violet glass canopies (`roof` #4a3f86) | the flights, 3.6 m wide |
| Politechnika | 4 + 2 barrels | M1: rough stone parapet (`tile` #a89f8f); the escalators under grey glass barrels (the Patelnia's `_glass_barrel`, POLI_BARRELS) | the mapped stone walls or the flights |
| Centrum Nauki Kopernik | 2 | M2: dark granite, glass balustrade (`glass`) | the flights / the mapped walls |

**2026-12-24 (F: Rondo Daszyńskiego and Rondo ONZ for reels).** The M2 canopies are no flat wedges: from
their mouths the wide ones are an M of folded glass, two sharp peaks with a valley over a steel spine that
carries the yellow disc with the red M; the narrow ones are one leaning crystal. Every M2 lift is a glass
box in its station's colour. Rondo ONZ's island got its lawns' hedges and flower strips, the chevron beds,
the paving and the metro's white ventilation cube, and the two giant wall adverts that look at it
(invented brands). Photos: refs/dasz_st, refs/onz_st (Mapillary 2022 to 2026).

## 2. Massing

3D check: refs/onz_area/3dtiles/onz_area_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Rondo ONZ's shelters | roof parts, h 4.0 m | folded glass, two peaks to about 5 m, falling to the far end | fixed: folded shelters in place of flat wedges |
| Rondo Daszyńskiego's shelters | roof parts | the same in red | fixed: the same |
| lifts | small boxes 3 to 5 m across | glass boxes about 3.5 m tall | fixed: added in the station's colour |
| ventilation cube on the island | a brown hut, 4 x 4 m | a white cube about 4 m tall with a dark top | fixed: white cube |
| M1 wells | stairs only | open wells with parapets | match |

Each well is a rectangle or a mapped U sunk into the pavement: the floor runs from street level
at the mouth (`a`) down to the foot (`b`, 1.2 m short of the far end); `drop` = the flights'
steps x 0.165 m, at most 0.55 x the run and 5 m, at least 2.6 m. Rings come from the mapped walls
or balustrades, OSM roof parts inset 0.4 m (ONZ), or the flight's own width (3.4-4 m).

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| mouth, ONZ | the pavement | 0 | refs/onz_st/street/map_1408529587770294.jpg, refs/onz_st/street/map_1460280654492811.jpg | yes | two glass peaks, the spine and the yellow disc |
| long side, ONZ | the carriageway | 90 | refs/onz_st/street/map_149199087806561.jpg, refs/onz_st/street/map_163026042999751.jpg | yes | a concrete cheek and the leaning glass over it |
| Daszyńskiego | ul. Prosta | 270 | refs/dasz_st/street/map_2240093659848843.jpg, refs/dasz_st/street/map_899765539307868.jpg | yes | the same shelters and a lift box in red glass |

Inside: treads, retaining faces (granite, pink marble at Centrum, rough stone at Politechnika:
`tile`), the passage's dark mouth in the far wall. Rim: coping, then the parapet (M1, 1.1 m) or
a 0.85 m glass pane with a steel cap (`glass`), handrails down each side and down the middle of a
flight over 3 m wide (steel on M2, green at Ratusz).

## 4. Roof

M2 canopies (`canopy_glass`, M2_FOLD): two peaks 5.3 m over the street at the mouth, 3.3 m at the far
end, the valley 3.7 to 2.35 m, the glass coming down to 0.95 m concrete cheeks; a well under 3.2 m wide
has one peak of 4.5 m (M2_FOLD_SLIM). Colour from `roof` (ONZ sea green #5f9b98, Daszyńskiego red
#a3203a, Nowy Świat violet #4a3f86). Politechnika's
escalators under the Patelnia's grey glass barrels. M1 wells are open.

## 5. Colour and material

Granite #33373b (M2), glass #9db5b9, steel #b9bec2, the existing SUNK_* parapet greys for M1,
`tile` colours inside (#c2a294 Centrum, #a89f8f Politechnika). Vertex colours, no new materials.

## 6. Ground

The street pavement runs to the rim; walkers go in and out (`walk`). Cars: every dropping edge
collides, and the mouth has a 1.2 m car collider drawn by the handrail posts (no car goes down);
closest kerb clearance 0.3-0.4 m (Daszyńskiego, ONZ).

## 7. Night and hours

Night check: refs/proximo/street/map_380712524145705.jpg 2022-08-04

Family: neon and letters

Profile: `glass_lantern`

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the round M disc over every M2 mouth | yellow | all night | _m2_disc (M_LAMP) |

The dusk photo shows the red glass glowing faintly from the stairs and the lit yellow disc.

By day and in rain: the folds take the low sun on one side and go dark on the other; wet paving mirrors the red or green glass.

## 8. Detail level and budget

L3 (exception: 11 wells, seven lifts and the island in one site), triangle budget 9700 per site (the largest, mw_onz). Measured
per site: mw_cen 1622, mw_onz 9438, mw_dasz 4150, mw_ratusz 3048, mw_nsu 1470, mw_poli 2353,
mw_cnk 824 (check_mesh_quality BUDGET). No new draw calls.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| floor | stepped treads | well length x width, drop 2.6-5 m | inside the ring, mouth to foot | granite | the stairs going down |
| walls | retaining faces | ring perimeter x drop | ring edges that drop | granite / tile | the hole read from above |
| rim | coping + parapet or glass | 0.3-1.1 m high | on the ring | granite / glass, steel cap | station look (M1 or M2) |
| rails | posts + bars | 0.9 m high | mouth edges ±0.25 m, sides, middle over 3 m | steel / green / SUNK_RAIL | handrails, draws the mouth collider |
| canopy | folded glass + frame | 5.3 m to 3.3 m over the street | over M2 wells | glass in `roof` colour, steel | ONZ teal, Daszyńskiego red, NŚU violet |
| mouth | dark quad | passage width x 2.4 m | far wall at the foot | dark | the way into the station |
| barrels | half cylinders | 3 x 10 m | Politechnika (POLI_BARRELS) | grey glass | escalator covers like the Patelnia |

## Left out


- flight 931 at Ratusz (Andersa): 16 steps on a 2.4 m way in an irregular wall, unclear.
- flight 2091 by Dworzec Wodny: the boulevards' stair, not a station's.
- Politechnika's south escalator barrels: not in OSM.

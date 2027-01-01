# Most Poniatowskiego

Al. Jerozolimskie over the Wisła, between Wybrzeże Kościuszkowskie (Powiśle) and Wał Miedzeszyński
(Praga). The four pavilion seats in game x,z are NW (927.25, -149.94), SW (936.14, -124.17),
NE (1415.48, -315.26), SE (1425.85, -285.21). The shaft is at the landward end of each seat.
The bridge runs east-northeast. Street View 075 and 237 pin the west and east approaches.

## 1. Identity

The bridge opened in 1914, with architecture by Stefan Szyller and engineering by Mieczysław
Marszewski and Wacław Paszkowski. The four gate groups are the river towers of the site
`poniatowski` in `game/scripts/landmarks/river.gd`. `_build_poniatowski` in
`game/scripts/map_builder.gd` owns the eight river spans. The concrete Powiśle viaduct
(`_pv_*`) and its separate gate by Warszawa Powiśle (`powisle_towers`) have their own geometry.

- Four cream-white shafts with a belt cornice, three arched belfry openings per face and scrolled
  crowns with corner balls. Their flat-roofed arcaded wings run towards the river.
- Dark granite under the wings and low, round-ended stair drums on the south side.
- Blue-grey arches, pink-red fascia and iron roundels. Plate ribs and thin posts mark the four central
  spans. The four outer piers carry armorial pedestals at both deck edges.

## 2. Massing

3D check: refs/pon_west/3dtiles/pon_west_top.png 2026-12-26 and refs/pon_east/3dtiles/pon_east_top.png 2026-12-26.
Read west h000, h180 and h315 and east h000, h045, h135, h180 and h315 alongside the two GUGiK
`ortho_towers_*.jpg` views. The map outlines and OSM 4 m tags come from `tools/massing_parts.py`.
Heights below are relative to the local deck walk and are modelling dimensions.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| NW pavilion | OSM 927, -150, 14 × 4 m | Three arch bays and a short corner bay with a flat roof behind the crest | fixed. Seat retained, wing meets the narrower shaft |
| NW shaft and stair | OSM 923, -155, 11 × 11 m combined | Thin square shaft, step to the bell stage, corner balls. Round-nosed stair enclosure under the tree shadow | fixed. 5.72 m body to +14.87 m, 5.20 m bell stage to +18.45 m, balls to +19.93 m. U-shaped stair, 2.95 m nose radius |
| SW pavilion | OSM 935, -124, 14 × 4 m | Flat roof, arch group behind the short end bay, coursed plinth | fixed. Three glazed bays over the plinth and outer stair |
| SW shaft and stair | OSM 936, -118, 11 × 11 m combined | Slim shaft, horizontal stage breaks. The round end of the stair beside it is below the walk | fixed. Same shaft section, U-shaped stair with a 3.04 m nose radius and open treads |
| NE pavilion | OSM 1416, -315, 15 × 5 m | Three open arches on the deck side against one end bay and a slim flat roof | fixed. Three arches, flat crown and gabled river end |
| NE shaft and stair | OSM 1416, -321, 11 × 11 m combined | Thin shaft, projecting cornice, stepped bell stage. Stair enclosure with curved nose and arched door in h162 | fixed. Same shaft as NW, with a 2.98 m nose radius and an arched door |
| SE pavilion | OSM 1426, -285, 15 × 5 m | Three outer arches, corner bay and horizontal crest above a deep base | fixed. Leaded arches, blind corner, scroll gable and stone base |
| SE shaft and stair | OSM 1430, -279, 10 × 11 m combined | Flat-topped bell stage and low round stair end, with a straight flight beside it | fixed. Same shaft and drum sections as SW |
| River deck and steel | Eight spans, abutments at s 6 and 509.5 m | Straight deck over low grey arches and red edge girders | match. Four planes at ±4.6 and ±12.4 m. Plate ribs on spans 3–6, N webs on 1–2 and 7–8. Existing clearance envelope |
| Seven piers and eight parapet pedestals | Centres s 64, 109.9, 183.9, 259.8, 335.7, 411.6, 467 m | Rounded cutwaters beneath the steel, armorial blocks over the outer piers | fixed. Piers 3–5 stop at their rounded caps. Piers 1, 2, 6 and 7 carry bell-footed pilasters and cartouches |
| Ramps over Wybrzeże and Wał Miedzeszyński | Adjacent mapped road structures | Run perpendicular and diagonal to the bridge by the stair enclosures | not ours. Existing map roads and their structures |

## 3. Facade

Yaw is measured from the subject towards the camera, with 0 from south, 90 from east and 270 from west.
For rows with photos at both ends, use the closer bank as the shot centre.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West approach and deck fronts | west, towards the walks | 270 | refs/pon_sv/streetview/E_Y52FhQj1Rm9rdt8Z08gw_h075.jpg refs/pon_sv/streetview/zHqqgNaVXBJwYKNCAmSVRg_h116.jpg refs/poniatowski/1.jpg | yes | NW approach has an iron-latticed portal, small arch and oculus. Both tower crowns have a belt cornice, three belfry openings per visible face and balls. Three open arcade bays and a short end bay |
| West north outer face | north-northwest | 180 | refs/pon_sv/streetview/5Cn8_el9Y0GUzUZ1RxL6oQ_h209.jpg refs/poniatowski/11.jpg | yes | Three dressed arches with two inter-bay divisions and one short square end bay above horizontal granite courses. Shallow crest before the taller belfry |
| West south outer face and stair | south-southeast | 0 | refs/pon_sv/streetview/k6vOQyuLcLFOO_u4gju63Q_h313.jpg refs/poniatowski/1.jpg | yes | Three arches and a square end bay over a coursed base, stepped crest. The flyover hides the stair door and the column capitals |
| East approach and deck fronts | east, towards the walks | 90 | refs/pon_sv/streetview/cZek9mFalwhnszceIh6UoA_h237.jpg refs/pon_sv/streetview/Ppb9rdo_uVVoWMGXeK_1tg_h272.jpg refs/poniatowski/14.jpg | yes | Uncolumned shafts with small vertically spaced openings, oculi, bracket lanterns and three belfry slits. Photo 14 shows three open arches and a narrow end bay |
| East north outer face | north-northwest | 180 | refs/pon_sv/streetview/thEOJ1mtaXFTqBlMgOaBXg_h162.jpg | yes | Three arched bays and the corner bay over a grey dressed base. Flat roof behind the crest, round stair nose and arched door. Trees cover the stair return |
| East south outer face and stair | south-southeast | 0 | refs/pon_sv/streetview/8_BeBgy7OXS4uzFPpXMK7g_h360.jpg refs/poniatowski/24.jpg refs/poniatowski/25.jpg refs/poniatowski/27.jpg | yes | Two engaged columns with flared capitals divide three diamond-lattice arches from the lower courses to the springing. One blind arch is in the square corner bay. A red-brown arched leaf opens into the low stair drum |
| River ends of the pavilions | east at west bank, west at east bank | 90 | refs/poniatowski/3.jpg refs/poniatowski/11.jpg | yes | Narrow arched entrance, taller scroll profile and end balls above the cornice |
| River-facing shaft faces | east at west bank, west at east bank | 90 | refs/poniatowski/11.jpg refs/poniatowski/25.jpg | yes | Small dark shaft opening above the wing roof, oculus under the belt cornice. The oblique views show selected faces clearly |
| Both steel elevations | north-northwest and south-southeast | 0 | refs/poniatowski/22.jpg refs/poniatowski/13.jpg refs/poniatowski/29.jpg refs/poniatowski/6.jpg refs/poniatowski/9.jpg refs/poniatowski/26.jpg | yes | Deep plate ribs and slender verticals on the central spans, diagonal webs towards the ends and cross bracing beneath. Rounded granite piers, pink-red fascia, roundelled iron and armorial reliefs over the outer piers |
| Concealed stair returns and shaft-wing junctions | inside the groups and behind trees | 180 | none (the available street views look past the flyover or the trees and do not resolve these junctions) | no | Kept without additional facade detail |

The rhythm on the pavilion runs from the free end to the shaft as `kit_rhythm(..., [0.82, 1, 1, 1])`.
The outer end bay has a blind arch, the walk end bay a narrow opening. The three arches on the outer
side have high sills, shallow reveals, flared column capitals and diamond glazing. On the walk
side, three open arches reach down to the pavement and reveal the shaded hall behind them. The riverward shaft faces have an oculus under the belt and a dark 0.9 × 1.6 m rectangular opening above the wing. The other exterior shafts have a small arch and oculus,
with a lower slit on the faces where 237, 272 and 25 show one. Three arched openings run across each
face of the inset bell stage. The shaft north of the west approach has the documented lattice portal.

## 4. Roof

Flat weathered grey roof surfaces are recessed behind masonry crests. The tall belfry stages stand
above moulded cornices with a 0.52 m upper projection, with corner balls and two scrolled merlons a side. The three-bay wings have
lower crests and a higher scroll gable with balls at their river ends. The round-ended stair enclosures sit below the walk with their treads and side terrace exposed.

## 5. Colour and material

Cream-white upper stone `#ebe8df`, shaded trim `#cbc4b2`, grey granite `#85827d`, warm dark glass
`#3a3329`, black iron and red-brown drum doors `#6e3b2c`. The spans use blue-grey steel `#758690`,
grey granite `#797a78`, pink-red fascia `#b74c57` and dark iron `#1f1f22`. Cartouches are stone with
shallow tonal relief. All vertices go into the existing landmark or map walls surface.

## 6. Ground

Deck and walk elevations, tower seats, pavilion and shaft collider envelopes and pier colliders
stay at their baked positions. The four stair colliders follow the measured U-shaped enclosures
in `check_roads.py` C10 and keep their respective height spans. The arches retain the original lowest steel level. The deck's street lamps and
tram-wire poles belong to the separate placement pass.

## 7. Night and hours

Night check: no night photo (the supplied 33 view is dusk over the deck and 34 shows the separate viaduct approach. The 2026-11-21 Praga tower photo described in the old builder was unavailable), family default
Family: floodlit stone
Profile: public_dark

The shafts take a warm cream wash, with a softer wash on the wings and belfries. Warm amber glass
and bracket lanterns distinguish the upper arches and stair windows from the dark oculi.
The existing deck lighting supplies the ground level. No sign appears in the supplied tower views.

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| edges | Four iron brackets on the walk-facing shafts, with 0.52 m lit heads, and four north stair lanterns | warm wax `#ffe090` | dusk to dawn | `kit_bracket_lantern` and existing `M_LAMP` glass |
| crown | Three arched openings a face on each belfry | amber `#ad692d` | dusk to dawn | `kit_night_pane` |
| lobby | Three leaded arches on each pavilion's outer face | warm gold over brown glass | dusk to dawn | `kit_arch_glass` with warm `M_PAVILION + 0.75` |
| stairwells | The main small shaft arches on exposed faces | dim amber `#885528` | dusk to dawn | `kit_night_pane` |
| flood | Shaft faces, belfries and wings | warm cream, softer on the upper and low wings | dusk to dawn | `FLOODLIT_SITES`, `kit_flood(FLOOD_WARM)` and `kit_flood(FLOOD_CREAM)`, with `kit_flood_wall` through the belt and bell stage |

By day and in rain: low sun picks up the west-facing mouldings and parapet profiles. The leaded
glass has a subdued sky reflection, and the wet walk catches the shaft and bracket lamp light.

## 8. Detail level and budget

L2 exception for four modelled tower groups, open arcades and two pairs of stairs in one site.
The tower groups measure 10,658 triangles, down from 10,898 in the first refit and up from 4,574 originally. The triangle budget is 12,790
(`check_mesh_quality.gd`), the measured count plus 20% rounded up.
The spans measure 53,716 triangles, down from 58,486 in the first refit and up from 47,408 originally (+13.3%), including the piers, deck parapets
and cartouches. See the [refit report](../poniatowski.md).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | square walls, small arches, oculi, cut portal | body 5.72 m square to +14.87 m | Landward end of each seat | warm-lit stone, dark glass and iron | Tall shaft and approach entry |
| belfry | three shallow arched reveals a side, moulded cornices | 5.20 m square to +18.45 m | Above each shaft | cream stone, amber inserts | The top's three-opening rhythm |
| crown | scrolled merlons and finial balls above a flat roof | to +19.93 m | Above the belfries | cream stone and grey roof | Broken roofline |
| pavilion | three arched bays, one short bay, scrolled end gable | Seat width, pavilion cap +5.75 m | Riverward of each shaft | cream stone, warm pavilion glass, iron | Open walk arcade and diamond lattice on the outer face |
| plinth | Coursed ashlar and arched lower doorways | Ground to deck | Under every pavilion and shaft | grey granite | Deep stone base |
| bracket | wall ties, curled iron bracket, glass, hood | 1.45 m reach | Each walk-facing shaft | iron and `M_LAMP` | Warm hanging lantern |
| drum | rounded plan, flared coping, door and finial | nose radii 2.95–3.04 m, landings −4.09 m | Outside all four pavilion seats | cream stone, grey landing, red-brown leaf | Broad stair silhouette |
| stairs | open flights and side terraces | From the upper terrace down to the round landing | Outside both pairs | granite treads and stone cheeks | Sheltered stair access |
| pier | rounded cutwaters, flared foot and rounded cap | 9 × 24 m straight body, cutwaters to ±16.5 m | Seven existing pier centres | cool grey granite | Masonry support |
| rib | plate ribs on spans 3–6, N webs on 1–2 and 7–8, transverse ties | Four planes, 12 panels per span | Under the deck | blue-grey steel | Low steel arches |
| parapet | fascia plates and iron panels with roundels | fascia −1.35 to +0.50 m, rail +1.20 m | Both span edges | pink-red fascia and iron | Long colour line and railing rhythm |
| pedestal | masonry pilaster, corbels, shoulder scrolls, relief, turret cap and ball | 4.5 m pilaster foot, 3.06 m armorial block, cap to +2.31 m | Both edges above piers 1, 2, 6 and 7 | grey granite relief | Stone interruptions along the railing |

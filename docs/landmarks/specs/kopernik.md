# Centrum Nauki Kopernik

Site key `kopernik` in `game/scripts/landmarks/powisle.gd`. Refit dated 2026-11-29 from the mapped
plan, GUGiK LoD2 roof levels and the supplied 3D Tiles orbit. The tiles are local references.

## 1. Identity

The Copernicus Science Centre and its planetarium sit above the Wisłostrada tunnel in Powiśle.
A long, dusty-rose panel wall turns into a broad wing toward the Vistula. Tall glass slits
and slanted bays follow the street, with a wide recessed entrance near its west end. Seen from
above, the L is a roof garden with six concrete skylight craters. The detached rust-red
planetarium is almost level with the garden rim, with its white dome visible inside the open crown.

## 2. Massing

3D check: refs/kopernik/3dtiles/kopernik_top.png 2026-11-29

Map inventory from `python3 -I tools/massing_parts.py 247,-955,395,-777 --heights`, supplemented by
the two named landmark outlines in `centrum.json`. Model heights are relative to the high street
edge unless specified. The 18 m LoD2 band measures from the part's lowest ground, on the river side.
The tile views give proportions and relative levels. Small height offsets are visual estimates.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main L | Part 322, −858, 90 × 130 m, OSM 7.6 m, dominant LoD2 band 18 m | Continuous roof, a 130 m street run and a 100 m return, h045 and top | Fixed to one L-shaped deck 13 m above the street, with a 0.55 m pale rim |
| Overlooking river corner | Part 350, −925, 50 × 17 m, OSM 7.6 m with 3.3 m underside | Upper cladding above recessed lower glass, roof continuous with the crossbar, h180 and h225 | Match the upper edge and set the lower glass back under the wing |
| Entrance hall | Within the main part, no separate tall hall in the map | Double-height glass at the west end of the street run, h045 and h090 | Fixed as a recessed 26 m opening under the upper panel fascia |
| Dark overhang and rust kiosk | West part 261, −897, OSM 4.3 m, LoD2 bands 11 and 13 m sampling the edge | Small faceted rust pavilion beside the shadowed wing edge, h090 to h180 | Fixed as a low pavilion and a shallow projecting gallery on the crossbar front |
| Planetarium | Named outline 347..391 X, −903..−866 Z, parts 363, −884 and 377, −891 at 7.6 m, part 366, −872 has a 3.3 m underside | Roughly square faceted drum in the L's notch, top rim around the white dome, h225 and h270 | Fixed to a roughly 35 × 31 m drum, rim about 0.8 m above the garden deck, dome crest about 3.5 m above the rim |
| Planetarium link and base | Low parts 347, −886 and 379, −870, OSM 4.3 m | Narrow covered connector and recessed glazed foot under the drum, top and h270 | Fixed to a low connector in the notch and a dark lower plinth |
| Garden levels and roof heads | LoD2 resolves the main flat band and general perimeter | Pale edge and six raised rims, a low transverse teal strip and small glazed heads, top and h135 | Fixed with a flat garden deck, 1.0–1.4 m crater rims and 2–3 m roof heads |
| Steel gallery at the southeast end | Narrow part 361, −794, tagged 14 m, sampled LoD2 band 4 m | Exposed frame and horizontal galleries in front of end glazing, h000 and h315 | Match the end frame against the full-height wall, with two lower gallery decks |
| River terraces | Upper boulevard, paths and steps in the base map | Short parallel terraces beside the planetarium and a paved river frontage, h225 to h315 | Fixed with shallow treads on the centre's garden edge |
| Adjacent structures and plaza | Part 292, −781 and small lift 386, −813 near the block; Syrenka and road portal mapped independently | Surrounding street blocks, transit and plaza elements are separate from the centre | Not ours. The opposite buildings, Wisłostrada portal, metro entrances and Syrenka plaza stay with their owners |

## 3. Facade, base to top

The street grouping is read west to southeast from h045 and h090. Relative widths for
`kit_rhythm` are `[3, 4, 26, 4, 7, 4, 5, 7, 3, 5, 4, 6, 3, 4, 6, 4, 3, 5, 4, 6, 4, 4, 5, 4]`.
The third group is the entrance hall. Short and tall slits alternate with the broader two- and
three-storey groups on its southeast side. The west return has a dark two-storey gallery ribbon.
The river face gets recessed lower glass beneath the upper panels. The court side has irregular
upright and slanted bays with a low link to the drum. The southeast end has long glass bands,
two exposed galleries and sloping stairs. Repeating minor bars in the orbit are represented by
the nearest readable group.

Split the opaque runs into 1–4 m panel strips of six tones, using flat quads. Frame the upright
slits and multi-storey bays, and carry frame, shade and transoms through the slanted bays.
Use `kit_curtain` for the large glazed fields, `kit_ribbon` for the gallery and base,
`kit_flat` to group the lights within tall bays, and `kit_shade` below fascia and overhangs.

## 4. Roof

Use the pale deck as a continuous path surface. Stagger groups of irregular flat planted
patches 2.5 cm above it, leaving connected gaps around beds, craters and roof heads.
The crossbar has four craters in an offset run from the street toward the Vistula,
including the blue-glazed crater. Two dark wells sit on the long wing. Each has an irregular
five-sided sloping base, a pale rim and an inset well. The teal strip is transverse near the
elbow. Small glass heads sit at the west edge and by the southeast gallery. A pale coping
marks the continuous L-shaped garden rim.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Main panels | Muted dusty rose, red-brown and grey-taupe in six tones | M_STONE |
| Frames and shade | Pale warm grey, charcoal reveals | M_STONE |
| Vision glass and doors | Smoky grey-blue, warm lit entrance | Shared lit pane modes, M_PAVILION |
| Deck, rim and crater rims | Pale warm grey, darker paved gallery decks | M_STONE |
| Beds | Olive, yellow-green, sage, straw and wine | M_STONE |
| Crater floors, teal strip and roof heads | Soot blue, one blue glass floor, teal strip | M_STONE, M_PAVILION |
| Planetarium | Rust-red facets, charcoal inner wall and off-white dome | M_STONE, M_PAVILION |

The model uses one mesh through the existing landmark batch with the shared building material.

## 6. Ground and night

The low west pavilion follows the mapped wing. Terrace treads follow the grade along the
planetarium side. The map supplies the boulevard paving, river stairs and portal. Collision,
picking and placement keep the two named site outlines and existing card. The landmark emitter
continues to register heights for the roof grid, roof walkers and the helicopter pickup.
The metro entrances and Syrenka plaza use their existing builders. At night the hall doors
stay lit and the other glass lights in bay or floor groups.

## 7. Detail level and budget

L3, triangle budget 3200, set before building. The counted plan is 2868 triangles plus 332
(11.6%) for triangulating the irregular beds and fitting the mapped junctions. The 1850 base
allowance includes flat panel strips, the hulls and frames, terraces, roughly 50–60 roof beds,
six three-band rims and the faceted drum and dome. This gives the roof and planetarium over
a third of the budget, with no separate draw call.

```sh
python3 -I tools/facade_budget.py casement_dressed:46 curtain:1:34 curtain:1:12 curtain:1:61 curtain:1:26 ribbon:1:20 ribbon:1:18 ribbon:1:13 ribbon:1:6 ribbon:3:5 shade:10 --base=1850 --budget=3200
```

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| panels | flat wall strips and framed bays | 1–4 m strips, up to 13 m tall | all faces of the L | M_STONE, shared panes | street silhouette and varied rhythm |
| hall | glazed recess below panel fascia | 26 m wide, double height | city front near west corner | shared panes, M_PAVILION | main doors and night light |
| gallery | glazed end behind posts and decks | 49 m across, two decks | southeast end | M_STONE, shared panes | steel gallery and stairs |
| canopy | thin overhang and small faceted kiosk | h 4–8 m at the outer edge | west tip and crossbar | M_STONE, shared panes | shadowed approach |
| beds | flush irregular patches | 2.5 cm above paths | both arms of the roof | M_STONE | continuous roof garden |
| craters | faceted rims around dark wells | 12–17 m across, 1.0–1.4 m high | four across the crossbar, two on the long wing | M_STONE | skylights with one blue glass floor |
| roof_glass | transverse strip and two stair heads | 30 m strip, 2–3 m high heads | elbow and edges | M_STONE, M_PAVILION | teal skylight and access |
| drum | chamfered shell, open ring and dome | 35 × 31 m, about level with the deck | river notch | M_STONE, M_PAVILION | white dome inside rust-red crown |
| terrace | shallow stepped bands | low treads beside the drum | river lawn edge | M_STONE | tiers above the boulevard |

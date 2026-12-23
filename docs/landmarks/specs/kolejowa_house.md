# The white post office wing by Nocny Targ and the shed beside it (site `nocny`)

## 1. Identity

**Address and place.** The west wing of the old railway post office, a white three-storey office block between
ul. Kolejowa and the cobbled yard lane behind Stacja Muzeum, Wola. OSM building 3978 in `centrum.json`
(unnamed, 337 m2, 27 x 13 m), centre about game (-2607, 841). Its long front faces south-south-east to the
lane; its back looks north-north-west over a low shed and a car park to Kolejowa, about 50 m away.
**The address is probably ul. Towarowa 5, not Kolejowa:** OpenStreetMap puts the post office "Towarowa 5"
(node 1931113412) in the wing joined to it, 20 m east. No number plate is readable in any photo. The place is
proven: `Jpi-vxItcrB7vofacXwYVw_h341.jpg` (2026-04) was taken in front of it.

Judged first, in this order:
1. The **low shed** wrapped round the block's west and north sides: today it is missing.
2. The **white block** standing 6 to 7 m above that shed.
3. The clean gap between the shed and the night market's canopy.

**Decision: fix (a), and for the shed, not for the white block.** The brief's premise does not hold.
- **The white block is not missing. The game already draws it.** Its OSM centre (-2607.0, 840.8) is inside the
  `nocny` zone, but `_find_stacja_muzeum` already keeps every outline over 5 m tall, and this one is 10.9 m.
  What draws it is a LoD2 run (`lod2.bin` vertices 459444 to 459948) that it shares with the longer wing
  east of it. That run's box centre (-2563.2, 817.8) is outside the zone, so `replaces()` is false.
- The baked city agrees: `game/map/sectors/s_-6_1/7.res` holds the block's roof corners at 25.0 m and its
  rooftop boxes. A second model here would stand inside the first.
- **What the zone does swallow is the shed**, OSM building 8212 (845 m2). Its LoD2 run (vertices 404511 to
  404784) has its box centre (-2622.6, 837.9) in the zone, its 4.3 m tag is under the 5 m rule, and no model
  draws it: the market's canopy starts at u 62 and the shed fills u 29 to 78. Its roof's own
  corners, (-2644.0, 845.3) and (-2633.8, 850.4), are absent from the baked meshes. So there is a hole at the white block's foot on two sides.
- The photos of 2021 and 2026 show the shed standing. It is a plain plastered box, so the map's own LoD2 mass is right for it.

## 2. Massing

3D check: refs/kolejowa/photos/ortho.jpg 2026-12-22, no 3D view: Google answers 404 for every fine tile here, so both the pack's renders (2026-12-20) and a new set (2026-12-22) are only a blur. The shapes come from GUGiK's LoD2 (`game/map/lod2.bin`), the orthophoto and the street photos, which agree.

**Heights** are absolute; the game's ground is about 12.8 at the block and 12.5 to 12.9 round the shed.

**Footprint of the white block** (`build/kolejowa/footprint.txt`, for reference, nothing is built on it):
(-2616.2, 852.0) (-2621.6, 840.4) (-2598.1, 829.6) (-2592.0, 840.9) (-2596.5, 843.0) (-2615.8, 851.9).

**Footprint of the shed** (read it at run time with `_outline_at`):
(-2604.0, 815.7) (-2600.5, 823.9) (-2598.1, 829.6) (-2621.6, 840.4) (-2616.2, 852.0) (-2615.8, 851.9)
(-2615.7, 852.3) (-2615.1, 853.6) (-2629.1, 860.1) (-2629.2, 860.0) (-2638.0, 842.0) (-2644.1, 845.3) (-2647.3, 839.2).

In the market's frame (`NT_O`, `NT_A`, `NT_B`) the shed covers u 29 to 71.5 beside the block, and a strip u 71.5 to
78.4 at v 51.6 to 58.4. The canopy covers u 62 to 226, v 31 to 59, so the two overlap from u 62 to 78.4.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -2607, 843 (white block) | h 10.9 m tag, LoD2 roof 25.0 (12.2 m over the ground), 6 corners, 27 x 13 m, 337 m2; kept, drawn today | orthophoto: flat grey roof with a dozen vents and chimneys; photos: three storeys on a raised cellar | match: no change |
| part at -2621, 844 (shed) | h 4.3 m tag, LoD2 roof 17.3 to 18.5 (about 4.5 to 5.7 m), 13 corners, 49 x 28 m, 845 m2; hidden by the zone | orthophoto: low, almost flat felt roof round the block's west and north sides | fixed: its LoD2 mass comes back through `keep` |
| wing at -2533, 804 | h 10.9 m tag, LoD2 roof about 26, 14 corners, 1838 m2; the same run as the white block | longer post office wing, a little taller | not ours: outside the zone, drawn by the city |
| part at -2639, 856 | h 4.3 m tag, LoD2 about 6 to 7 m, 7 corners, 432 m2; hidden | next warehouse west, with a deep concrete canopy on the lane | not ours: the market's north canopy stands for it (`stacja_muzeum.md`) |
| parts at -2668, 854 and -2699, 881 | h 4.3 m tags, LoD2; hidden | the warehouse range going on west | not ours: the market's north canopy stands for them |
| part at -2604, 879 | h 4.3 m tag, LoD2 about 8 m, 93 x 19 m, 1694 m2; hidden | long low range across the lane | not ours: the market's south canopy stands for it |
| market's north canopy, east end | not mapped; model, u 62 to 226, ridge 18.4 | the shed stands where its first 16 m are | fixed: the canopy starts at u 80 |

**Why the canopy must move:** its ridge (about 18.4) would come through the shed's roof (about 17.8) near
v 52, and its lit edge tubes would hang in front of the shed's south wall. 80 is 62 plus three 6 m bays, so
the posts, tubes, stalls and strings that stay keep their places.
This leaves an open strip about 8.5 m wide (u 71.5 to 80, v 31 to 51.6) where the next real warehouse begins:
a passage from the lane into the market's yard. The market loses 18 m of 164 m.

## 3. Facade, base to top

**Nothing on either front is modelled in this job.** Both keep the city's own LoD2 walls. The facts below are
for judging the result and for a later street-fronts pass.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | the cobbled yard lane | 0 | refs/kolejowa/streetview/Jpi-vxItcrB7vofacXwYVw_h341.jpg, refs/kolejowa/photos/streetview/RSNNzUG5clFvvQhf3V3MHw_h315.jpg, refs/kolejowa/photos/mapillary_526926355226259.jpg | yes | white block: ten windows on each upper floor, ten taller ones in five pairs on the ground floor, a grey-brown cellar band with small openings, two drainpipes; the shed left of it: cream-yellow flaking plaster, three tall barred windows |
| west | the shed's roof, then the market | 90 | refs/kolejowa/photos/mapillary_939805466815952.jpg | no | plain pale wall rising above the shed, two windows on the top floor near the middle, one drainpipe |
| north | the car park and ul. Kolejowa | 180 | refs/kolejowa/streetview/dHmfIeNKTLh5LLF1TA6OMw_h147.jpg | yes | two rows of about twelve windows above the shed; the shed's long wall with a row of about twenty tall windows and climbing plants |
| east | the joined post office wing | 270 | none (party wall: the taller wing covers it) | no | nothing to see: the wall stands against the next wing |

`fWuf0VzqzE1GDdtEOrYWDg_h277.jpg` looks along the next wing and its entrance, with this block far behind.
`koyC875qqY2Yvl4Keel2Rw_h030.jpg` shows the block's west end and the shed, with the next warehouse's canopy in front.

**White block, south front** (26.2 m, measured along it from the west corner; scaled from one photo, good to about 0.3 m):

| Row | Window centres | Sill to head, over the ground | Size |
| --- | --- | --- | --- |
| second floor | 1.5, then every 2.63 m, ten in all | 9.8 to 11.3 | 1.1 x 1.5 m |
| first floor | the same ten | 6.2 to 7.7 | 1.1 x 1.5 m |
| ground floor | 2.0, 3.9, 7.3, 9.1, 12.5, 14.3, 17.7, 20.0, 23.0, 24.7 | 1.9 to 3.9 | 1.3 x 2.0 m |

White frames with one mullion; the ground floor's also have a transom, and the four east ones have white grilles.
The cellar band is about 1.0 m tall. The barrel-roofed porch on the lane belongs to the next wing.

## 4. Roof

- White block: flat grey felt at 25.0, thin brown metal edge, about twelve vents and chimneys. LoD2 has two boxes for them. No change.
- Shed: almost flat felt, 17.3 to 18.5, highest beside the block. Five small rooftop boxes are in its LoD2 run and come back with it.
- Market canopy: pitches, ridges and eaves as they are; only its east end moves from u 62 to u 80.

## 5. Colour and material

| Part | Real colour | In the game after this job |
| --- | --- | --- |
| White block walls | white plaster, about #e9e6de | unchanged: the city's own house colour |
| White block cellar band | grey-brown, about #7d6a6a | not drawn |
| Shed walls | cream-yellow plaster, about #cdbb93, grey render below | the city's own house colour for its LoD2 run |
| Roofs | grey felt, about #6f7276 | LoD2's roof colours from the aerial photo |
| Market canopy | `NT_RUST`, `NT_RUST_UNDER` | unchanged |

Colours are read by eye from sunlit photos. No new constant, material, light or draw call. **Do not add a skin
to correct the white:** the block shares its run with the 1838 m2 wing, so a skin would repaint both, which is a separate decision.

## 6. Ground

The shed's walls start at 11.8, about 1 m under the ground, so nothing floats. Its LoD2 walls bring their own car
collision. No mapped road, path, tree, lamp or parked car lies inside its outline. The stall row's collision
follows `NT_NORTH.x` by itself. The cobbles, the kerb, the graffiti and the plants are not in this job.

## 7. Night and hours

Night check: no night photo (none of this block or shed in refs/kolejowa; the pack is daytime only), family default
Family: residential grid
Profile: office_rows (post office rooms; for the record only, no kit front is built, so there is no `kit_night` call)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | block and shed | no light element | not lit | none seen in any photo; the city's own window lights stay, and the market keeps its tubes from u 80 on |

By day and in rain: the south front takes the midday sun and the shed's roof lies in the block's shadow on the north side; on a wet night the market's tubes reflect in the court, as today.

## 8. Detail level and budget

L1, triangle budget 100: the shed's LoD2 run is 91 triangles, back in the city's wall mesh. There is no new modelled
geometry. The market's model gets smaller, so `BUDGET["nocny"]` stays 7000.

**Files and functions to change:**
1. `game/scripts/landmarks/wola.gd`
   - By the `NT_*` constants: add `NT_SHED_AT := Vector2(-2622.6, 837.9)` with a comment: the post office's
     shed, under the 5 m keep rule but not drawn by the market (checked: only this outline holds the point).
   - `_find_stacja_muzeum()`: after the loop that fills `keep`, add `keep.append(_outline_at(NT_SHED_AT))`.
     `_add_site` ignores an empty ring. Leave the zone and the 5 m rule as they are: lowering the rule would bring back every
     warehouse under the canopies.
   - `NT_NORTH`: `Vector2(62.0, 226.0)` to `Vector2(80.0, 226.0)`, and say why in its comment. Change nothing
     else in `_nt_north`. The colour order of its tubes and stalls starts again from the new end; that is accepted.
2. `game/tools/check_sites.gd`: extend it with one guard. **Not replaced:** (-2622.6, 837.9) the shed's run,
   (-2563.2, 817.8) the white block's run, (-2607.0, 840.8) its outline. **Still replaced by `nocny`:**
   (-2643.1, 856.0), (-2669.3, 854.7), (-2687.8, 879.5) and (-2592.2, 875.3).
3. `tools/bake_sectors.py`: **no edit**. Sectors -6_1 and -5_1 already list both runs, and `site_parts` holds the
   shed's outline, so `_outline_at` finds it there too. Run it, then `bake_city.gd` with a renderer and
   `check_map_data.py`, because the baked meshes lack the shed today.
4. `game/tools/check_solids.gd`: only if its totals move on the fresh bake; record the new count and why.
5. `docs/changes/`: one change note. Leave `stacja_muzeum.md` alone: this file replaces its "u 62..226" for the
   north canopy.

**No edit** to `check_mesh_quality.gd` or `landmarks.gd`, and no new builder function.

Shots: `tools/turntable.sh nocny`, `tools/closeups.sh nocny`, and a city before/after from the lane at about (-2629, 873)
looking north-east (beside `mapillary_939805466815952.jpg`) and from Kolejowa at about (-2634, 798), also with `--prebuilt`.
Take the "before" first: it must show the white block standing and the shed missing. **If the white block is missing
there, stop and report:** this spec's first finding would then be wrong. Look for: no canopy, tube or stall
coming through the shed, and no gap at the block's foot.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shed | the city's LoD2 run, kept | 49 x 28 m, roof 17.3 to 18.5 | OSM 8212, centre (-2622.6, 837.9) | the city's building material | 1 low shed |
| white_block | the city's LoD2 run, unchanged | 27 x 13 m, roof 25.0 | OSM 3978, centre (-2607, 841) | the city's building material | 2 white block |
| canopy_end | the market's north canopy, shortened | starts at u 80, was 62 | NT frame, v 31..59 | NT_RUST, unchanged | 3 clean gap |

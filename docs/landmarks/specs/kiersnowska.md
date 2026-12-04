# Kamienica Zofii Kiersnowskiej

## 1. Identity

Edward Lilpop's tenement at Bracka 18 has a long off-white eclectic front, projecting bays with curved pediments, dark iron balconies and a single deep court. The side and back ranges are lower and plainer. The late nineteenth-century front was extended upward early in the twentieth century and rebuilt after wartime damage. [Warsaw heritage register](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=183), [Fundacja Warszawa 1939](https://www.warszawa1939.pl/obiekt/bracka-18)

## 2. Massing

Keep the named outline near (−450, 240), with the Bracka facade running from (−494.1, 238.0) to (−446.8, 268.0). Open the court inside the mapped perimeter and retain its asymmetric edges. The front has a tall shop base and five upper storeys. Six typical flat storeys × 3.2 m would give 19.2 m, matching the low back wings. The tall nineteenth-century front is about 27 m high at the eaves, consistent with the GUGiK eave and the street-photo floor proportions. Use two tiers of court walls where the rear roof meets the higher front ranges.

3D check: refs/kiersnowska/3dtiles/kiersnowska_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -503,195,-401,275 --heights`. The local capture was regenerated on 2026-12-03.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Bracka front range | Named 17-point outline, 80 × 61 m overall, 2589 m², tagged 17.5 m. GUGiK 28 m band over 816 m² | Tall pale front about 56 m long, narrowing to a point at the northwest. Six high levels under a shallow slate roof. Irregular set-ins facing the court | fixed: front above low rear phase, 26.7 m eaves and shallow roof rise |
| Southern return | In the same outline, joined to the front. Upper LoD2 bands around −441, 255 | Pale tall court wall and grey-blue roof, extending east to the seam above the lower rear wing and adjoining Bracka 16 | fixed: retain the high return and stop at its own party wall |
| Northwest return | In the same outline with a kink at −475, 236 | Short high court wing folds into the lower north range along the back of the palace grounds. Roof is patched dark grey | fixed: include its kink and the step to the rear range |
| Northern and eastern rear wings | Same outline, LoD2 around 20 m over 726 m² | Low slate-grey roofs link in an L around the far side of the open court. About six low levels, with a small projection and a higher service patch near the rear corner | fixed: about 19.3 m eaves and a gentle rise to 20.5 m |
| Courtyard and inner projections | The mapped shell fills the court. LoD2 leaves the void open | Open irregular court widening toward the low rear. Two larger projecting axes on the high wall face the court | fixed: open the void and retain the projecting court walls |
| Raised parts on front and south roofs | LoD2 32 m band over 166 m² | A few zinc and pale-grey stepped roof blocks rise behind the front, with a larger party-wall shoulder to the south. Short vents sit around them | fixed: group the three main roof projections and model the largest stacks |
| Part at −412, 274 | 1276 m², h 17.5 m, LoD2 7–25 m | Bracka 16, with longer straight bays and a warm brown roof wrapping its own court | not ours: keep the adjacent Orbis building and its court |
| Part at −497, 261 | 83 m², h 17.5 m, OSM only | Block fragments across Bracka around the construction at the time of the capture | not ours: preserve the other side of Bracka |
| Part at −479, 270 | 10 m², h 14.2 m, OSM only | Separate small mapped piece near the opposite construction frontage, partly occluded in oblique shots | not ours: across Bracka from the tenement |
| Pałac Brzozowskich at −454, 200 | 668 m², h 14 m, LoD2 17–19 m | Silver-grey roof with a small green patch beyond the north wall | not ours: the adjacent palace and its roof |
| Part at −486, 211 | 73 m², h 3.6 m, OSM only | Low detached structure within the neighbouring block, softened by trees in the views | not ours: outside the northwest boundary |
| Rear range beyond northeast seam | Separate LoD2 run centred at −428.53, 208.22 | Narrow dark roof continues north beyond Bracka 18's back wall | not ours: keep the distinct run north of the rear range |

## 3. Facade

Read 14 upper axes on Bracka from the raised `kiersnowska_h032.png`, the earlier oblique views and the frontage survey. From the northwest use `kit_rhythm` `[0.8, 1, 1, 1.5, 1, 0.85, 1, 1.35, 1, 0.9, 1.55, 1, 1, 0.8]`. The wide projecting bays break up the narrower sash runs. The two outer ones get shallow oriels through the three middle rows and the central bay gets a broader balcony. Use a hooded first row, taller principal sash and smaller top windows, with the top windows arched in the projecting axes. The Mapillary street views show pale sashes, darker shop frames, shallow trim bands, and both solid stone and open iron balcony fronts.

The 5.2 m base carries nine glazed shop bays and the round-headed gateway toward the southeast. Set the gateway between the last groups of shop glazing. A dark plinth, horizontal rustication and the two cornice lines keep the tall window rows tied to the base and the eaves. The court uses simple pane rows with a reserved stair bay on the taller inner wall. The exposed east rear wing uses `[1, 1, 1, -0.75, 1, 1, 1, 1]`; party walls against Bracka 16 and the palace retain their blind spans.

## 4. Roof

`refs/kiersnowska/3dtiles/kiersnowska_top.png` shows shallow pitched, warm dark-grey roofing above Bracka, blue-grey zinc along the south return and dull grey lower wings. Large roof blocks on the high ranges sit back from the Bracka eave. The visible roofs remain below the slender pale stack tops. The old central helmet is absent in the present view.

## 5. Colour and material

Wall pale plaster `#dfddd6`, accent weathered stone `#9c9388`, frame painted ivory `#f7f5ee` and rail charcoal `#444449`. Roof slate `#5a565c`, south zinc `#6d737d` and low-wing membrane `#66666a`. Use M_STONE on shells and roofs and M_PANE on openings.

## 6. Ground

The street base follows the Bracka curb and the courtyard stays open to the sky. The principal gateway, recessed shops and shallow terrace read under the tall front. Keep terraces and furnishings in the street layer. The dark gateway recess follows the shell wall collision.

## 7. Night and hours

Night check: no night photo (the address and illumination searches returned daylight facade photographs and unrelated buildings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | five landing panes in the Bracka range's court-side circulation bay | weak amber `#d4aa76` | dusk to dawn | kit_lesenes frame and kit_crown_band (M_PAVILION) panes |
| lobby | glazed overlight above the Bracka gate | muted cream `#d7b58e` | dusk to dawn | kit_crown_band (M_PAVILION) |

By day and in rain: The long southwest face catches the low sun and the slate stays cool in the court. Wet pavement below the gateway picks up a small warm reflection, with the flats lit in uneven groups.

Most shop panes dim late at night. Two display bays stay lit.

## 8. Detail level and budget

L2 triangle budget 2750. The pre-build estimate was 2480. The dressed street and court plan allows 2592 including the interrupted stone joints, shell and roof. The final mesh measures 2467 triangles.

```sh
python3 -I tools/facade_budget.py tenement_window:64 oriel:2:3 balcony_run:15 shopfront:9 gateway:1 panes:145 lesenes:1:1 joints:1:66 shade:12 --base=390 --budget=2750
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | pointed prism, shallow slate slopes | 56 m frontage, wall to 26.7 m | southwest on Bracka | M_STONE pale plaster and slate | Tall ornate range and taper at its northwest end |
| rear | lower L-shaped prism and shallow roof | eaves 19.3 m, ridge about 20.5 m | northeast and east sides of court | M_STONE plaster and grey membrane | Distinct rear step |
| court | open polygon with irregular walls | about 35 × 25 m at its widest | inside the perimeter | M_STONE shaded plaster | Unroofed court and projecting inner axes |
| roof_blocks | setback pitched caps and stacks | main projections to about 32 m | behind front eave and along the south return | M_STONE slate and grey zinc | Uneven roof silhouette |
| street_bays | kit_tenement_window, kit_balcony_run, kit_shade | 14 axes across five upper rows | Bracka | M_STONE, M_PANE | Grouped projecting bays and wrought iron |
| grade | kit_gateway and kit_shopfront | 5.2 m tall base | Bracka | M_STONE and M_PANE | Entrance and shops under the tall facade |
| night | kit_lesenes and kit_crown_band (M_PAVILION) | stair panes and gate overlight | court and Bracka gate | M_STONE and M_PAVILION | Warm spots below flats |

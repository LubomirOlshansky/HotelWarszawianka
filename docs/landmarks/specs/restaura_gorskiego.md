# Restaura Górskiego

## 1. Identity

PRC Architekci's apartment building at Górskiego 6 fills a small block.
Two pale street wings frame a landscaped public court. Recessed shops
and slender arcade bays support their broad fronts. The flat setback
penthouse and staggered balconies identify the building from the sides.
[Architect's description and project photography](https://architektura.muratorplus.pl/prezentacje/realizacje/budynek-mieszkaniowy-restaura-w-srodmiesciu-warszawy-aa-FVpc-bHzC-HC95.html)

## 2. Massing

Take the Górskiego edge from (−566.4, 11.1) along (0.9435, −0.3313).
The throat is about 11.5 m wide for 14.2 m, opening to an approximately
18 m wide court. The back of the court lies about 29.5 m from the
street. Simplify the small inner corners that represent bay blocks.
The west and east street ends retain the recession of the arcade.

3D check: refs/restaura_gorskiego/3dtiles/restaura_gorskiego_top.png 2026-12-01

Map survey uses `python3 -I tools/massing_parts.py -592,-60,-509,25 --heights`.
The reference manifest records the capture on 2026-12-03.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West Górskiego wing | West part of the named 29-corner, 51 × 43 m, 1716 m² outline, h 27.4 m | Pale, mostly blind outer shoulder and four grouped bays above the ground arcade. Seven levels below the recessed eighth, about 7 × 3.2 m before parapet | fixed: 22.7 m cornice with a recessed base and flat 26.1 m upper roof |
| East wing along Baczyńskiego | East part of the same outline | Matching street end. Longer eastern face of narrow bays and staggered balconies, under a continuous setback | fixed: same cornice height, with the slight taper of the mapped flank retained |
| North crossbar and northwest terraces | LoD2 has a 22 m band over 180 m² and a broad 26 m band over 1338 m² | High back of the U with a lower stepped corner at the northwest end. Three small terraces rise toward the continuous upper deck | fixed: steps at 13.3, 16.5 and 19.7 m below the 22.7 m cornice |
| Setback floor and rooftop plant | The named LoD2 run spans all three sides | One set-back floor, roughly 3.2 m high, surrounding the courtyard with a flat brown-green roof. Silver service clusters around the long runs and north bar | fixed: 26.1 m deck with light roof rim and low grouped plant |
| Open court and throat | Open notch facing Górskiego, splayed inside the street wings | Clear passage into a planted court, with a low raised bed and stepped green strips at the street end | match: keep the court and approach open, with low landscape levels at its foot |
| Rezydencja Warecka | Separate 8-corner outline, 30 × 23 m, 661 m², h 27.4 m. LoD2 5 and 8 m podium bands, upper areas at 26 and 29 m | Taller pale apartment block beyond the northwest lane, above lower terraces | not ours: separate north-west property |
| Part at −560, −60 | 6 × 3 m, 18 m², h 4.3 m, OSM tag only | Small low element in the north block's grounds | not ours: outside the named residence |
| Hotel Warszawa area, Dom Chłopa and pitched east block | Outside the survey box | Taller backdrop north, long low grey roof to the west and red pitches across Baczyńskiego | not ours: surrounding city fabric |

The LoD2 run midpoint and OSM vertex mean both fall in the open court.
Claim those old draw centres through the site zone while preserving
the courtyard geometry.

## 3. Facade

On the two Górskiego ends use a separate `kit_rhythm` per wing, west to
east `[-1.35, 1, 1, 1, 1]` and `[1, 1, 1, 1, -1.35]`. Give the
outer blind shoulder its full width. The five clearly exposed window
rows on the ends sit above a second low row and tall arcade base.
On Baczyńskiego count 14 openings in the main upper row, from
Górskiego toward the back:
`[1.65, 0.8, 1, 0.8, 1, 0.85, 1, 0.85, 1, 0.85, 1, 0.85, 1, 0.85]`.
Put small iron balconies in the alternating staggered stacks and use
wide recessed bays at the street corner. The west side reads as
12 field openings and a blind corner break from Górskiego toward the
terraces `[1.45, 0.8, 1, 0.8, 1, 0.8, 1, 0.8, 1, 0.8, 1, 0.8, -0.65]`.
Use lean `kit_casements`, `kit_french_balcony` and short
`kit_balcony_run` accents. Use a lighter window grid on the inner
walls and the sheltered rear. The sheltered ground floor on Górskiego
takes squared `kit_arcade` openings and individual `kit_shopfront` glass.
The Mapillary photos and source log in `refs/restaura_gorskiego/photos/`
show the ground recess and stone shoulders from the pavement.

## 4. Roof

`refs/restaura_gorskiego/3dtiles/restaura_gorskiego_top.png` shows one
flat U of muted olive-brown roof, pale rim and long grey bands of
service equipment concentrated away from the southern tips. Group
the equipment in three runs with larger heads at the crossbar. The
west street terrace has a warmer brown fascia and the stepped
northwest decks are dark grey. Keep the opening to Górskiego clear.

## 5. Colour and material

Use light sandstone wall `#d8d1c3`, burnt brown terrace edges and iron
accent `#8a6354`, and dark wood window frames `#4f4540`. Use an
olive-brown membrane `#676254`, silver-grey rooftop service covers
and light warm roof edges. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Follow Górskiego with recessed arcade walls behind the upper
silhouette. Keep the pedestrian mouth open. The approach steps up
gently toward the larger landscaped bed, with clear paving alongside.
Place the two low lobby lights just inside the court. Put colliders
at the recessed walls and the court's solid boundaries.

## 7. Night and hours

Night check: no night photo (address and illumination searches yielded mostly daylight or interiors, and the Urbanity evening image could not be retrieved), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | entrance glazing on the two sides of the court mouth | warm cream | dusk to dawn | kit_lobby |
| stairwells | court-facing stair stacks above the entrances | warm white | dusk to dawn | kit_lesenes frames with segmented kit_crown_band glazing |

By day and in rain: Low sun warms the pale Górskiego shoulders and grazes the staggered balconies. Wet paving in the mouth of the court catches the lobby glow.

## 8. Detail level and budget

L2 triangle budget 3000, from a pre-build estimate of 2706 for three
street elevations, the open court and the stepped roof. Use top and
orbit pairings first and the four-side closeups at driving zoom for
day, dusk and night review.

```sh
python3 -I tools/facade_budget.py casement:224 casement_dressed:20 panes:100 french_balcony:14 balcony_run:4 arcade:2:4 shopfront:8 shade:16 stair_strip:2:7 --base=390 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | U-shaped stone prism | 51 × 43 m plan, 22.7 m cornice | Górskiego and the two side lanes | M_STONE sandstone | Two wings around an open-to-street court |
| northwest | stepped terrace bands | 13.3, 16.5 and 19.7 m | northwest corner | M_STONE grey deck | Cascading end of the west flank |
| penthouse | continuous set-back U roof | 26.1 m high, 2–3 m setbacks | upper wing ends and outer sides | M_STONE olive-brown deck | Flat recessed eighth level |
| plant | grouped narrow boxes | up to 1.7 m high | three main roof runs | M_STONE silver-grey | Roof service clusters between the terraces |
| windows | kit_casements and kit_french_balcony | seven levels below the setback | Górskiego and two side fronts | M_STONE and M_PANE | Alternating shallow projecting rails |
| shops | kit_arcade, kit_shopfront and kit_lobby | two runs of four bays | Górskiego and courtyard entrances | M_STONE and M_PAVILION | Shaded ground passage and warm entrance glass |
| court | open paving and raised green bed | 11.5 m mouth, about 18 m wide inside | between both wings | M_STONE stone and olive | Public approach from Górskiego |
| stair | kit_lesenes and kit_crown_band | six glazed landings on each side | inside the court | M_STONE and M_PAVILION | Warm stair light above the lobbies |

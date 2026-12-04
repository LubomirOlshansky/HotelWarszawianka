# Polskie Towarzystwo Higieniczne

## 1. Identity

Jan Fryderyk Heurich's building at Karowa 31 follows the bend above the Markiewicz Viaduct with a cream curved front, a two-storey order below an attic band, and a red tiled roof. The later extension at 31A continues the street line with tall glazed bays. [National Heritage Institute](https://zabytek.pl/pl/obiekty/g-272178), [2003 extension announcement](https://archiwum.rp.pl/artykul/417592-Urosnie-brakujace-skrzydlo.html)

## 2. Massing

Use the named historic body and the attached, separately mapped downhill wing at (−381, −928). Keep the two curved walls of the main body, including the shorter bow on the courtyard side. The crest rises above the bow and drops either side to the straight west range and east junction. The uphill grade exposes three window registers and a partial base. The courtyard view shows four levels. At 3.7 m per institutional level this gives about 14.8 m to the eave. Use 14.7 m above the lowest historic grade, a 3.4 m rise at the west gable and up to 5.6 m above the central bend. The newer wedge shares the roof line at the joint and follows the pavement downhill.

3D check: refs/pth_higieniczne/3dtiles/pth_higieniczne_top.png 2026-12-01

The local render log records the supplied capture on 2026-12-04. Map survey used `python3 -I tools/massing_parts.py -480,-1003,-345,-875 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Karowa 31 west range at −405, −936 | Named 44-corner shell, 41 × 28 m, 703 m², tagged 10.9 m. LoD2 band near 17 m over 431 m² | Three main registers over a partly exposed basement, straight barred base, red dual-pitch roof and blank west gable | fixed: set the main eave to 14.7 m and the west ridge to 18.1 m |
| Karowa 31 rounded range | Same outline, LoD2 band near 19 m over 250 m² | Long convex street eave curves around the bend. A short convex rear bow faces a clear court. The higher tiled ridge over the bend slopes towards both eaves | fixed: keep both curves and bring the central crest to 20.3 m |
| Karowa 31A at −381, −928 | Separate 21-corner OSM office, 33 × 21 m, 359 m², tagged 14.2 m | Attached wedge down the bend with two tall glazed tiers over a base and a glazed attic band. Mostly red roof with a blue-grey triangular end by the viaduct | fixed: include the attached extension, with its tapered end and contrasting roof panel |
| Rear plant and link | Inside the 31/31A outlines, no coherent separate LoD2 roof for the east wing | Small grey plant area sits on the court side of the roof seam, just behind the red street slope. A shallow rear recess opens below it | fixed: keep the open recess and one low grey rooftop mass |
| Part at −428, −924 | 4.3 m, 13 × 8 m, 76 m², OSM only | Low terrace or stair edge by the blank uphill gable, partly hidden by tree cover | not ours: mapped separately outside the historic roof and retained with the court edge |
| Karowa 18A at −465, −953 | 30.7 m tag, LoD2 bands at 26–32 m | Tall ochre block with deep projecting bays on the far side of the road | not ours: existing karowa18a model |
| Karowa 14/16 at −418, −993 | 27.4 m tag, LoD2 bands at 25–31 m | Pale taller residential frontage with grey flat roof across Karowa | not ours: opposite side of the street |
| Wydział Socjologii at −449, −979 | 17.5 m tag, LoD2 bands at 28 and 31 m | Pale tall slab with repetitive window rows above the pavement | not ours: Karowa 18 and its existing photo front |
| Part at −427, −1001 | 7.6 m OSM tag, small overlaps with the main opposite LoD2 roof | Rear part hidden behind the taller street face | not ours: opposite block |
| Part at −448, −998 | 7.6 m tag, LoD2 about 8 m | Low element behind the opposite street range | not ours: opposite block |
| Part at −467, −986 | 7.6 m tag, LoD2 about 9 m | Short extension behind the west end of the opposite block | not ours: opposite block |
| Part at −442, −987 | 4.3 m tag, sparse LoD2 intersection | Internal part in the university block | not ours: university grounds |
| Part at −475, −963 | 4.3 m tag, LoD2 about 5 m | Low service volume behind the ochre street frontage | not ours: across Karowa |
| Kalwaria at −403, −890 | 7.6 m tag, LoD2 9–10 m | Small pale range in the walled convent garden below the historic building | not ours: convent grounds |
| Part at −427, −898 | 7.6 m tag, LoD2 6–7 m | Long low roof by the garden court | not ours: convent range |
| Part at −432, −883 | 7.6 m tag, LoD2 8–10 m | Short red-roofed return on the south block | not ours: convent range |
| Part at −448, −895 | 7.6 m tag, LoD2 about 7 m | Narrow pitched wing beside the garden wall | not ours: convent grounds |
| Part at −406, −904 | 4.3 m tag, 13 m², OSM only | Small garden item, screened in the orbits | not ours: inside the convent grounds |
| Part at −425, −893 | 4.3 m tag, LoD2 1–4 m | Low element beside the long garden roof | not ours: convent grounds |

Keep the courtyard walls and trees legible as context. The large red convent roofs south of the site, the Bristol roofs uphill and the viaduct stay in their own city models.

## 3. Facade

Follow the bays along Karowa from the uphill end. The straight historic stretch reads as six narrow pairs with a blind margin, `[1, 1, 1, 1, 1, 1, -0.55]`. The rounded order has ten modules apportioned to the wall facets as `[1], [1], [1, 1], [1.25, 1.25], [1], [1], [1, 1, -0.5]`. Use a slender attached order around the bend, flat heads on the two tall sash rows and small arches in the attic. The heavy divide and its shade follow the curve. The brick-brown base is exposed downhill and has small mullioned basement grilles where the grade permits. Put the historic doorway below the widened pair.

The newer wing has nine visible narrow glazed slots grouped by wall facet as `[1.15], [1, 1, 1], [1, 1, 1, 1], [0.8]`. Use two tall tiers of `kit_casements` and a slim attic ribbon in dark reddish metal. A stronger blank plinth at the downhill end runs under the tall wall piers. Use plain sash panes in smaller runs on the inner bow and rear wings. The 2026 Mapillary panoramas and `pth_higieniczne_face236.png` show where the two street rhythms meet.

## 4. Roof

In the top view, the red roof follows the long street curve, rises to a kink above the inner bow and comes down to the stepped approach of the east extension. Keep the street pitch a muted brown-red and the court pitch a warmer clay. The west end has a gable with a visible triangular wall. The extension has red slopes with a blue-grey roof panel over the narrow end and a small grey flat plant area near the rear junction. Allow eight grouped stacks and small vents in the detail pass.

## 5. Colour and material

Wall is warm cream `#d8cfbf`, the accent is red-brown plinth stone `#82675b`, and window frames are pale grey `#f1eee6`. The newer wing uses slightly cooler stone, brown-grey metal `#75625c` and blue-grey glazing `#607780`. Street-side tile is `#825451`, courtyard tile `#a66b55`, and the end roof panel is `#687c88`. Use M_STONE for solid massing and M_PANE or M_PAVILION for glazing.

## 6. Ground

Keep the ground and sill lines level while Karowa descends toward the viaduct. Use car collision along the outer walls and leave the rear court open. Put recessed entrances against the street face. Commercial identification, if used, reads as a small fictional venue plaque.

## 7. Night and hours

Night check: no night photo (name and address searches found daytime exterior photos and venue imagery that does not show the whole elevation after dark), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | two-storey order along the historic bend | restrained warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | recessed Karowa 31 doorway | amber-white | dusk to dawn | kit_lobby |

By day and in rain: Low sun catches the curve and pale raised order while the newer strip reflects the street sky. Wet paving picks up the warm entrance closest to the bend. Keep the warm door brighter than the wall wash and the wash brighter than the pavement.

## 8. Detail level and budget

L2 triangle budget 2550. The detailed facade plan estimates 2422, including the attached order, signed shell and ground and eave bands. The massing turntable checks the outer curve, inner bow and seam. The detail pass takes closeups at day, dusk, evening and dead of night.

```sh
python3 -I tools/facade_budget.py tenement_window:48 casement_dressed:18 ribbon:4:3 chimney:8 panes:36 casement:15 gateway:2 shade:16 lesenes:1:6 --base=880 --budget=2550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic | gabled west range and curved wedge | 41 × 28 m envelope, eave 14.7 m | named ring at the bend | M_STONE warm cream | Convex street sweep and courtyard bow |
| historic roof | faceted tile pitches | west ridge 18.1 m, central crest 20.3 m | historic range | M_STONE terracotta | Climbing ridge with open court behind |
| extension | tapered wedge under pitched roof | 33 × 21 m envelope | downhill at the shared seam | M_STONE cool cream and clay | Narrows towards the viaduct |
| annex roof | triangular end and low plant block | last 6 m at the narrow end, plant area 4.9 × 3.9 m | downhill end and rear seam | M_STONE blue-grey and grey | Cool break against the red roof |
| street bays | kit_tenement_window, kit_column, kit_lesenes and kit_casements | six straight and ten curved historic axes, nine newer axes | Karowa | M_PANE and M_STONE | Tall order with attic windows and a distinct later wing |
| entrance | kit_gateway and kit_lobby | one historic doorway, one later doorway | street base | M_STONE and M_PAVILION | Recess and warm entry light |

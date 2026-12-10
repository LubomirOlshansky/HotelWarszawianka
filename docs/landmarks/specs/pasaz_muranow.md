# Pasaż Muranów

## 1. Identity

This is the low two-storey retail gallery on aleja Jana Pawła II 41A,
43A and 45A. The continuous upper glazing sits on a recessed run of
shops. A tall glass corner marks the Nowolipki end. The tan apartment
blocks stand across the service gap behind the gallery. [Pasaż Muranów operator](https://pasaz-muranow.pl/)

## 2. Massing

3D check: refs/pasaz_muranow/3dtiles/pasaz_muranow_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -2340,-1210,-2175,-985 --heights`.
The capture manifest in `3dtiles/SOURCES.md` dates the supplied images December 4.
The retail runs southeast along `(0.467, 0.884)` for about 167 m, in two
mapped footprints. At the north head it turns west. Retain the roof
break at the join, service space behind the retail wall, and the upper
floor projection over the avenue walkway. Kino Muranów is on Andersa.
The south replacement zone uses the OSM ring directly so the existing
streamed index can locate both halves before a sector rebuild.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North retail run | Named 35-corner 1549 m² outline, 88 × 34 m including end turn, tag 10.9 m, essentially OSM only | Two storeys; low grey terrace roof and street-side glazing strip, with a service gap behind | fixed: ~7.0 m gallery slab with recessed shops and space behind it |
| Nowolipki corner head | North turn of named part | Raised glazed end with a wider sandy grey lid and shade under the lower level | fixed: taller 9.3 m head above the first 11 m of the gallery |
| South retail run | −2215, −1045, 14 corners, 1045 m², 79 × 16 m, tag 7.6 m, OSM only | Two floors continuing toward Nowolipie, dark grey flat roof and an offset across the roof joint | match: two-storey mass at 7.0 m and a small break at the join |
| Rear housing, north | −2275, −1106, 1202 m², tag 17.5 m, LoD2 roofs 18 and 19 m | Five visible flat rows plus the partly concealed base, grey flat roof, stepped fingers at the Nowolipki end | not ours: separate Nowolipki 19 apartment building behind the service gap |
| Rear housing, south | −2216, −1017, 762 m², tag 17.5 m, LoD2 18 m | Pale residential continuation with a flat grey roof and quieter court elevation | not ours: separate Nowolipie 16 apartment building |
| −2300, −1178 | 1218 m², tag 27.4 m, LoD2 29–31 m | Much taller pale street corner across Nowolipki | not ours: north of the crossing |
| −2250, −998 | 248 m², tag 10.9 m, LoD2 ground band in box | Courtyard point block toward Nowolipie | not ours: Nowolipie 18B |
| −2275, −1013 | 246 m², tag 10.9 m, LoD2 13 m | Separate court point block west of the gallery | not ours: Nowolipie 18A |
| −2298, −1058 | 261 m², tag 10.9 m, LoD2 ground band in box | Second courtyard point block further north | not ours: west courtyard |
| −2298, −1085 | 248 m², tag 10.9 m, LoD2 14–16 m | Red hipped cap and pale walls behind Nowolipki 19 | not ours: Nowolipki 19A |
| −2182, −1160 | 829 m², tag 7.6 m, LoD2 5–8 m | Low opposite-side retail along the avenue | not ours: across the tram tracks |
| Piekarnia Warszawska | −2326, −1155, 49 m², tag 4.3 m, LoD2 6 m | Small ground-level outbuilding beside Nowolipki | not ours: outside the commercial gallery |
| −2204, −992 | 17 m², tag 4.3 m, OSM only | Small low end structure beyond the residential elbow | not ours: at the housing end |
| −2226, −991 | 932 m², tag 4.3 m, LoD2 5 m | Low wing turning west beyond the retail strip | not ours: separate Nowolipie-side outline past the residential elbow |
| −2327, −1104 | 21 m², tag 3.0 m, OSM only | Small free-standing courtyard volume | not ours: western court edge |
| −2277, −1091 | 17 m², tag 2.5 m, OSM only | Small volume in court near the housing | not ours: west of the residential slab |
| −2303, −1102 | 22 m², tag 2.5 m, LoD2 4 m | Courtyard service box | not ours: service row at west edge |
| −2304, −1105 | 21 m², tag 2.5 m, LoD2 ground only | Low adjacent courtyard service footprint | not ours: service row at west edge |
| −2306, −1108 | 20 m², tag 2.5 m, LoD2 4 m | Courtyard service box | not ours: service row at west edge |
| −2307, −1111 | 21 m², tag 2.5 m, LoD2 ground only | Low adjacent courtyard service footprint | not ours: service row at west edge |
| −2310, −1115 | 35 m², tag 2.5 m, LoD2 ground only | Wider last footprint in the court service row | not ours: service row at west edge |

## 3. Facade

Use two retail levels. The upper street front alternates broad panes
and narrow piers, with a heavier blind break around the roof joint.
From Nowolipki toward Nowolipie use `kit_rhythm`
`[2,1,1,1.5,1,1,1,1.5,1,1,1,1.5,1,1,-0.6,1,1,1.5,1,1,1,1]`
and `[1.5,1,1,1,1.5,1,1,1,1.5,1,1,1,1.5,1,1,1,1.5,1,1,1]`
on the two long runs. Use groups `[2,2,1,-0.7,1.5,2]` on the Nowolipki
head and `[1,1.5,-1,1]` on the short south return. The longer south
sequence is provisional where the face view cuts off the end. See the
street photos in `refs/pasaz_muranow/photos/` and `face242` for the joint.

Recess the shop doors below the upper slab. Use `kit_shopfront` in warm
shadows at the pavement and `kit_ribbon` with narrow steel mullions along
the upper gallery. The north head has taller `kit_curtain` glazing and a pale pier
at its corner. Use simple panes and sparse vents on the alley side.

## 4. Roof

`pasaz_muranow_top.png` shows flat, silvery grey roof decks, a paler slab
on the corner head, and a dark break between the long decks. The narrow
strip by the avenue has a blue-grey edge. From the north, several small
vent clusters punctuate the roof, fewer on the south continuation.

## 5. Colour and material

Wall `#b5a498` is warm grey stone, accent `#796860` is darker rose-brown
at the head and plinth, and frames `#343d43` are near-black grey. Use
M_STONE for stone and membrane `#6e7074`, M_PANE for upper glass, and
M_PAVILION for selected door lights. Keep lettering colours restrained.

## 6. Ground

Keep the avenue sidewalk clear beneath the gallery lip. Use separate
collision rings for the recessed shops, leave the rear service strip
clear, and put neutral Polish shop words under the lip. Use `PASAŻ` for
the entrance's place lettering.

## 7. Night and hours

Night check: refs/pasaz_muranow/night/pasaz_muranow_night_1.jpg 2020-01-18

Family: screens and shop glass, neon and letters

Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | retail fascias below the first-floor windows | neutral white, a few muted red accents | dusk to closing | shared M_LAMP signage |
| lobby | glazed units at the north corner and alternate lower bays | cool-white shop light, warmer at doors | dusk to closing | kit_lobby with closing profile |
| edges | short broken lines at upper shop headers facing the avenue | low-intensity ice blue | dusk to closing | kit_crown_band with M_LAMP |

By day and in rain: Early light brightens the avenue mullions. Wet pavement picks up cool shop light under the arcade, with yellow reflections from the street lamps beyond.

## 8. Detail level and budget

L2 triangle budget 1250. The estimate is 1114 for the full gallery,
including 260 for massing and unpriced light strips and lettering. Check
the two roof runs from above first, then the shopfronts at driving zoom
in day, dusk, night and late night.

```sh
python3 -I tools/facade_budget.py casement:20 panes:50 curtain:3:20 shopfront:34 lesenes:1:37 shade:26 canopy:3 --base=260 --budget=1250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| run | two slab envelopes and a raised end | 167 m overall, 7.0 m decks and 9.3 m end | avenue side | M_STONE stone and grey roofs | Low uninterrupted silhouette with one stepped end |
| base | recessed slab and kit_shopfront | two runs with 34 display bays | below the avenue overhang | M_PANE and M_STONE | Sheltered shopping pavement |
| head | tall kit_curtain | taller two-floor grouping | Nowolipki corner | M_PANE and M_STONE | Glass corner at the street junction |
| upper | kit_rhythm, kit_ribbon and kit_lesenes | one continuous upper storey per run | avenue wall | M_PANE and M_STONE | Rhythm of wide panes and stone uprights |
| light | kit_lobby, lit fascia and kit_crown_band | selected bay widths | under the lip and upper fascia | M_PAVILION and M_LAMP | Shops glowing after dark |

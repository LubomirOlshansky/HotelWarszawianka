# Helvetia at Kopernika 36/40

## 1. Identity

The former Helvetia project became an insurance office before the war. Its
recognisable present-day features are the bent cream front, the recessed
top storey beneath shallow slate, the tall end wall above the slope and
the lower, darker rear connection on Sewerynów. The original eleven-level
tower lost its upper storeys in the war. This model follows the rebuilt
outline. [National Heritage Institute study](https://ochronazabytkow.nid.pl/wp-content/uploads/2019/08/OZ_2-2016_01_Poplawska-Bukalo_Poplawski.pdf#page=1),
[Modern photographer's building history](https://www.whitemad.pl/drapacz-chmur-z-ul-kopernika-drugi-najwyzszy-budynek-przedwojennej-stolicy/)

## 2. Massing

3D check: refs/helvetia/3dtiles/helvetia_top.png 2026-12-01

The date is the lane's reference label. The local images were captured on 5
December. Survey: `python3 -I tools/massing_parts.py -315,-528,-186,-420 --heights`.
Use the unnamed 35-corner office at (−237, −468) as the replacement zone.
Fit the shell to the V of the south frontage and the lower spine on the
east. Keep the rear light well open and retain the theatre-side boundary.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Office at −237, −468 | h 17.5 m, 35 corners, 59 × 78 m, 2640 m². LoD2 bands 19, 21 and 24 m | Broad V of four full levels on the south (4 × 3.7 m plus exposed grade at the end), a short setback floor, and a fork around open rear space | fixed: split street body from lower rear range and carve out the open rear well |
| Kopernika and southern returns | Southwest arm and angled southeast arm of the same outline | White street body bends twice around the foreground square. The flanking roof planes continue across both turns | fixed: keep the street eave at 17.0 m and the principal shallow roof at 21.6 m |
| Setback floor and roof service boxes | Higher patches in the 24 m band | Pale recessed upper row tracks the V. Small raised grey roof cores toward the middle and east, with open sky above | fixed: set back 1.3 m, retain two small cores to about 24.5 m |
| Sewerynów tail and rear fork | East portion of the same outline, lower 19 and 21 m bands | Lower narrow stripe with a patchwork flat deck, and a short raised arm that reaches back from the V | fixed: narrow the east spine and keep deck and arm below the main crest |
| Service outline at −236, −496 | h 10.9 m, 436 m², LoD2 bands 14–22 m | Flat theatre-side roofs with skylights north of the dark break at the back of Helvetia | not ours: the roofs visually continue the theatre-side service strip |
| Outbuilding at −232, −488 | h 4.3 m, 43 m², LoD2 about 3 m | Low piece beside the back passage with much of it in shade | not ours: theatre-side passage outside the office zone |
| Part at −221, −459 | h 4.3 m, 60 m², OSM only | Low footprint in the inner court area. The top and orbit views read as open space here | fixed: omit the mapped shell inside the replacement zone and retain the void |
| Teatr Polski at −285, −499 | h 24.1 m, 2737 m², LoD2 bands to 29 m | Large green roofs, stage house and separate forecourt | not ours: existing theatre |
| Dom Generalny at −198, −518 | h 24.1 m, 600 m², LoD2 23–28 m | Separate taller street block opposite the east range | not ours: across Sewerynów |
| Part at −192, −491 | h 24.1 m, 387 m², LoD2 roof bands 22 and 28 m | Attached row on the far side of Sewerynów with taller roofs | not ours: across the street |

## 3. Facade

The V-facing front in orbit 012 has a long grouped northwest run, short
bridging bays at the bend and a second long run. Read from the west corner:
`[1, 1, 1, 1.15, 1, 1, 1, 1, 1.1, 1, 1, 1]`,
then `[1, 1, 1.2, 1.2, 1]`, then
`[1, 1, 1, 1, 1.1, 1, 1, 1, 1, 1, 1]`. Use the broad glazed middle
group on the lowest upper row. Put the short attic windows behind the
cornice and use shallow side reveals in shadow. The west end has three
punched groups and a blind banner margin `[-1.3, 1, 1, 1]`. Sewerynów's
lower tail reads as two runs of four `[1.2, 1, 1, 0.8, -0.7, 0.8, 1, 1,
1.2]`. Use `kit_casements` and plain `kit_panes` where street visibility falls
off around the rear. Keep the dark continuous shop plinth with selective
glazed openings where the driving street can see it.

## 4. Roof

The top view shows a shallow grey folded roof along the bend, with the
cornice visible outside the attic. Keep the dark dividing lines where the
rear roofs meet at lower levels. Give the two main service cores neutral grey
caps and the east roof a small box. The old tower and the theatre's rooflights
belong to other scopes.

## 5. Colour and material

Use pale stone `#ded9cc`, a charcoal-brown ground accent `#665b50`, and dark
bronze-grey frames `#535754`. Roof covering is `#666d75`; service caps are
`#777c80`. The recess is slightly warmer than the roof. Use M_STONE, M_PANE
and M_PAVILION.

## 6. Ground

The approach turns around the paved square. The southwest basement appears
where the terrain drops. Keep the pavement clear, with collision at the
solid perimeter and no collision across the open forecourt or rear well.
Use a generic plaque if the entrance needs lettering.

## 7. Night and hours

Night check: refs/helvetia/night/helvetia_night_1.jpg 2026-07-07

Family: office tower

Profile: office_rows

The blue-hour view shows a few lit office panes at the west end, with most
of the wall dark. The bright theatre and amber streetlamps are outside this
site. The entrance light is a restrained default because the door is distant.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed door near the southern bend | subdued warm white | dusk through evening | kit_lobby |

By day and in rain: The V-facing pale stone warms in low sun. A few warm
interiors and lower glass catch on wet pavement by the curb.

## 8. Detail level and budget

L2 triangle budget 2650. Pre-build plan 2308 with 570 reserved for the
irregular shell and roof.

```sh
python3 -I tools/facade_budget.py casement_dressed:108 casement:40 panes:38 shopfront:10 shade:13 --base=570 --budget=2650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street body | bent prism with a rear opening | 78 m envelope, eave 17.0 m | southwest and south returns | M_STONE cream | Broad postwar V |
| attic and roof | set-back short tier and shallow pitches | rim to 21.6 m | V roof | M_STONE grey | Horizontal step under a low folded roof |
| rear range | narrow lower prism with short link | 12 m wide, deck about 18.5 m | Sewerynów and rear fork | M_STONE cream and grey | Opens the court towards the theatre side |
| plant | squat roof volumes | two raised cores and one small east box | roof steps | M_STONE grey | Roof silhouette remains low |
| street doors and windows | kit_rhythm, kit_casements, kit_shopfront and kit_lobby | three upper rows and short attic | streets and the bend | M_PANE and M_PAVILION | Broad middle and dark plinth |

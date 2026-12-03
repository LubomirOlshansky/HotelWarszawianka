# Desa Unicum

## 1. Identity

Art House at Piękna 1A, on the corner of Johna Lennona and the edge of
Park Ujazdowski, is the 2017 auction pavilion designed by Paweł W. Graliński.
Its shape is a long wedge with a white concrete rim, a planted roof that
approaches park grade at the narrow end, a dark recessed gallery under
the rim, and a bridge across the open court at the broad Piękna end.
[DESA Unicum headquarters](https://desa.pl/en/about-desa-unicum/art_house/)
[Warsaw Architectural Prize catalogue](https://www.nagroda-architektoniczna.pl/content-dir/uploads/2019/05/nagroda-architektoniczna-prezydenta-m-st_--warszawy-edycja-04.pdf#page=11)

## 2. Massing

Use the named `Desa Unicum` outline in `centrum.json` as the replacement
zone. The frame starts at its northwest corner (135.1, 1118.5). The local
u-axis runs east-northeast along the Piękna edge at (0.96476, −0.26312),
and v runs into the site. The 5.6 m jogs in the mapped north end mark the
approach. The roof starts behind the jogs, is about 22 m wide there, and
tapers over 50 m to a 9 m wide chamfered end.

3D check: refs/desa_unicum/3dtiles/desa_unicum_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py 105,1055,252,1200 --heights`.
Heights are estimates referenced to the Piękna approach. The slope of
the existing park terrain largely accounts for the disappearing wall.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Desa Unicum at 152, 1139 | 10 corners, 57 × 23 m, 890 m², 7.6 m OSM tag, no LoD2 | One street-level gallery about 3.7 m tall under a thick, near-level white-edged roof. The wall line sits back about 0.65 m. The roof widens at Piękna and narrows into the higher park ground | fixed: separate the roof from the approach and set its rim at 4.8 m at Piękna and 4.45 m at the park end |
| Lower gallery and entry court | No separate part. The north jogs fall within the single outline | Lower glazed gallery faces a sunken court at the north and east. The visible lower row is about 3.7 m high. Further basement space is below the visible exterior | differs: build one lower shell and a court floor 3.0 m below the approach. The current terrain grid covers the depression in the city |
| Piękna entrance bridge | No separate OSM building part | One short, roughly 5 m wide paved bridge over the court to the middle of the north glass front | fixed: fit a separate deck between the mapped approach and the recessed north wall |
| Central roof garden | Within the main outline | Green centre and dry olive planted margins. The terrace begins about 5.5 m in from the broad roof edge and ends around 16 m before the park tip | fixed: use two continuous planted tones within the pale lip |
| L-shaped roof recess | No separate OSM part | One dark cut into the roof near the northeast corner of the turf. Pale coping encloses a low tan-grey object in the larger pocket | fixed: open a shallow L-shaped well and place a low plant housing in its broad end |
| Canadian Embassy visa section at 131, 1080 | 25 × 12 m, 297 m², OSM 14.0 m, only an edge of the neighboring LoD2 band | Pale building and low portions on the north side of Piękna beyond the foreground roofs | not ours: embassy across Piękna |
| North building at 121, 1069 | 47 × 23 m, 926 m², OSM 10.9 m, LoD2 bands 15 and 20 m | Separate stepped pale and grey roof mass across the street. About four to five office levels | not ours: north compound |
| North outbuilding at 160, 1082 | 5 × 4 m, 18 m², OSM 4.3 m | Small ground structure near the opposite corner. Trees obscure its roof | not ours: north of Piękna |
| Sejm projection at 229, 1068 | 17 × 4 m, 58 m², OSM 23.5 m | Narrow continuation of the taller grey, flat-roofed committee building visible north of Piękna in the orbits | not ours: Sejm compound |
| East embassy slab at 226, 1136 | 76 × 22 m, 1,674 m², OSM 10.9 m. LoD2 shows a broad roof band | Three visible levels under a broad, grey-blue flat roof with a long, lighter centre. Separated from the pavilion by Johna Lennona | not ours: French Embassy |
| East outbuilding at 211, 1107 | 14 × 8 m, 103 m², OSM 4.3 m | Separate low grey roof along the embassy frontage north of the east slab | not ours: east compound |
| Park toilet at 163, 1178 | 4 × 2 m, 9 m², OSM 4.3 m | Small freestanding park structure south of the tapered end. Tree cover obscures its cap | not ours: park service structure |

## 3. Facade

On Piękna, four exhibition groups flank the double-door entrance at the
head of the bridge. The five groups follow `kit_rhythm` weights
`[2, 2, 3, 2, 2]`. The outer groups have paired tall panes, each with
a muted exhibition panel. Two glazed `kit_shopfront` units fill the
broader central group, and slim rails define both edges of the bridge.

The Johna Lennona gallery has two runs of slender panes under a
continuous shaded head. From Piękna toward the park, use `kit_rhythm`
`[2, 2, 2, 2, 2, 2, 2, -1, 2, 2, 1, 1]` for 20 panes including the
narrow end, with a blind break. This count is provisional because
vegetation and the embassy obstruct the head-on view. Both street
fronts use tall `kit_panes` with slim aluminium `kit_lesenes`. The
park return has 12 panes that end as the gallery meets the bank. The
bottom edge of the north court has 14 panes, with two smaller closing
light panels flanking the bridge. The high city grade conceals this
lower row in normal street views.

## 4. Roof

`refs/desa_unicum/3dtiles/desa_unicum_top.png` shows one broad, pale roof
lip around a continuous green wedge. Read the main turf as a muted
green panel bounded by a dry khaki-green margin, narrow along the
long sides and deep at the ends. Two thin pale strips cross the ends
of the turf. Keep the slope shallow and the lip continuous through
the chamfered park tip. The roughly 5 × 7 m dark
L-shaped roof well lies beside the northeast turf corner. Use a
0.2 m pale coping, a recess about 1.15 m deep and one low grey-brown
plant piece in its broad end, below the surrounding rim.

## 5. Colour and material

| Role | Colour | Material |
| --- | --- | --- |
| Wall and roof fascia | Chalky concrete `#deded5`, with a darker underside | `M_STONE` |
| Accent | Graphite court and spandrel `#4f5353` | `M_STONE` |
| Window frame | Cool aluminium `#979c9c` against muted blue-grey glass `#697b7c` | `M_STONE`, `M_PANE` |
| Turf and margin | Muted grass `#607850` and dry olive `#85835e` | `M_STONE` |

The grey-blue gallery wall (`#586467`) backs the recessed glazing.
Thin aluminium frames and the darker head distinguish the panes
beneath the pale concrete rim.

## 6. Ground

Keep the pale bridge inside the approach and carry it to the recessed
door plane. Its pavement is almost street level. The court has dark
retaining walls and a lower terrace. The park rises towards the south
tip. Preserve the surrounding streets and park terrain. The building
mesh can show the court floor in isolation. An exposed lower terrace
in the live city needs a terrain cut.

## 7. Night and hours

Night check: no night photo (the indexed dusk photograph suggests warm gallery light, but the original is blocked and no photo verifies the late-night lighting), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Bridge axis and north entrance glazing under the roof lip | warm cream | dusk and evening, off by dead of night | `kit_lobby(..., true)` |
| lobby | Recessed foot of the north front beside the bridge, where the lower court is visible | subdued warm white | dusk and evening, off by dead of night | `kit_lobby(..., true)` |

By day and in rain: Low western sun warms the rim and the park-side concrete, and the north entrance glass mirrors the cool sky. In rain the pale bridge and wet paving frame the warm door glow. The planted roof and the lower court walls read dark.

## 8. Detail level and budget

L2 triangle budget 600, set in Phase 1. The Phase 2 curtain-wall plan
estimated 578 triangles. The reviewed full-height panes and mullions
estimate 468, with 180 for the signed massing and two bridge rail caps.

```sh
python3 -I tools/facade_budget.py panes:60 lesenes:1:70 shade:4 shopfront:2 --base=180 --budget=600
```

Use the lit top and the north, east, south and west orbits for the
shape review. In Phase 2 check the north entrance and Lennona glazing
in the closeup sheet, by day, dusk, night and late night.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| gallery | Recessed tapered solid | About 50 m long, 3.7 m nominal exposed storey | Beneath the rim from Piękna into the park bank | `M_STONE` grey-blue | One gallery above the street datum |
| lower_gallery | Inset lower solid and court floor | One exposed lower level at north, nominal 3.7 m | Below the entry deck and east side | `M_STONE` graphite | Building set into a sunken court |
| roof | Tapered slab with continuous rim and planted deck | About 50 × 22 m at the broad end, 0.6 m thick lip | Park slope, behind the Piękna approach | `M_STONE` white, green and olive | Low turf roof that follows the park |
| roof_well | Recess, coping and low plant | About 5 × 7 m, 1.15 m deep | Northeast edge of central turf | `M_STONE` pale rim, grey-brown plant | Dark notch visible from above |
| bridge | Shallow slab and slim balustrade rails | About 5 × 6 m | On the axis of the Piękna double doors | `M_STONE` pale paving | Access over the court |
| fronts | `kit_rhythm`, `kit_panes`, `kit_lesenes`, `kit_shopfront`, `kit_shade` | One tall gallery band and a lower row at the court | Piękna, Johna Lennona and exposed park side | `M_STONE`, `M_PANE` | Long dark glass band and narrow posts |
| entrance_light | `kit_lobby(..., true)` | Warm light centred on the bridge | Doors and lower entry panes | Scheduled `M_PANE` | Modest gallery light after dusk |

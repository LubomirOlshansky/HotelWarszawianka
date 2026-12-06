# Dom Katolicki Roma

## 1. Identity

The theatre complex at Nowogrodzka 49 has a long pale interwar front
under a silver roof, a lower west range on Świętej Barbary, a broad
rounded auditorium and a tall flat-topped stage house in the rear.
The theatre's survey separates the auditorium, stage, south backstage
range and two original office ranges.
[Theatre history](https://www.teatrroma.pl/teatr/historia-teatru-2/)
[Theatre building survey, page 8](https://www.teatrroma.pl/wp-content/uploads/2018/07/Za%C5%82%C4%85cznik-nr-7h.4-Ekspertyza-plafonu.pdf#page=8)

## 2. Massing

3D check: refs/dom_katolicki_roma/3dtiles/dom_katolicki_roma_top.png 2026-12-01

The 2026-12-04 top and orbit captures resolve the complex despite missing
tiles farther from the site. The main frontage runs east-northeast from
(−1148.0, 715.2) along (0.943, −0.332). Keep the service and light yards
open around the barrel-sided auditorium. The taller building across the
east seam is the existing CST site.

Survey: `python3 -I tools/massing_parts.py -1185,660,-1035,795 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nowogrodzka frontage and west elbow | Named 28-corner outline at −1115, 709, 61 × 23 m and 1078 m². h 17.5 m, GUGiK roof at 23–24 m | Five levels over the street with an unusually tall ground floor. Five at 3.7 m give 18.5 m before the taller base and eaves. Long light silver shallow hipped roof with a deeper corner | fixed: 21.4 m eave and silver ridge at 24.1 m, keep the corner elbow |
| West office wing | Part at −1121, 747, 17 corners and 622 m², h 10.9 m. Main GUGiK bands 17–19 m | Lower hip-roofed wing south of the elbow. Theatre survey records three office storeys. Roof sits visibly below the main street rise | fixed: 15.6 m eave, 18.7 m silver ridge, no join across the courtyard |
| West to stage link | Low east arm of the same OSM part, GUGiK band around 14 m | Short grey flat connector closes the south end of the west yard | match: cap at 13.9 m |
| Auditorium drum | Curved part at −1099, 732, 47 corners and 836 m², h 10.9 m, roof bands 17–23 m | Broad curved cream wall, with a low sloped blue-grey roof between the narrow service yards. The auditorium volume spans several floor heights | fixed: preserve the curve with a 16.2 m eave, then roof shoulder at 20.4 m |
| Auditorium upper roof | GUGiK upper band around 23 m over the centre of the auditorium | Smaller raised angular silver-grey crown on the rounded body, with hips down either flank | fixed: intersecting shallow hips crest at 23.4 m |
| Stage fly tower | High GUGiK band around 29 m and 470 m² inside the southern part at −1089, 762, whose OSM height is 17.5 m | Wide square fly tower directly behind the auditorium with a darker flat cap and a light upper band | fixed: rise to 29.9 m above the lower backstage deck |
| South dressing and office wing | Same 23-corner southern outline, 73 × 29 m, 1483 m². Lower GUGiK band about 23 m | Five above-ground storeys per theatre survey. Five at 3.7 m give 18.5 m before higher stage-service levels and parapet. Broad flat roof stepped toward Świętej Barbary, around the tower | fixed: keep stepped base at 22.6 m, light grey-buff walls and dark membrane |
| East high block at −1064, 716 | 39 corners, 1987 m², h 27.4 m and GUGiK bands up to about 37 m | High flat-roof office with dark strips and plant across the east service seam | not ours: existing CST slab and tower |
| Across the street at −1134, 671 | 27 corners, 1528 m², h 20.8 m and GUGiK bands up to 31 m | Bank building with green pitched roof and tall stone façade across Nowogrodzka | not ours: former Bank Rolny |
| Dom Parafialny at −1162, 753 | Named 18-corner ring, 682 m², h 10.9 m and GUGiK bands 11 and 15 m | Separate flat-roofed brick and cream range across the west street | not ours: parish property |
| Part at −1038, 700 | 8 corners, 58 m², h 4.3 m, OSM only | Small separate structure at the east edge of the survey | not ours: beyond CST |
| Part at −1180, 747 | 5 corners, 139 m², h 4.3 m, GUGiK floor-height residual | Low piece behind the west parish range | not ours: behind the separate parish building |

## 3. Facade

Nowogrodzka has a tall entrance floor, three rows of tall sash and a
short attic row. Read the street in five segments from the west corner
to the east seam. Use `kit_rhythm` on each step in the signed wall.
The west stretch is `[1.2, 1, 1, 1, 1, 1, 0.92]`, the first
projection `[1.2, 1.1, 1.2]`, the setback stretch
`[1, 1, 1, 1]`, the theatre projection
`[1.15, -0.35, 1.45, -0.35, 1.15]`, and the short east end
`[1, 0.88]`. The east seam is partly occluded. A low red-brown
plinth and layered reveals frame the entrance. Separate the short
attic windows from the tall sashes with a continuous shade break.

On the exposed west wing use `[1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1]` for
the lower sash range. The taller west corner has a separate
`[1.1, 1, 1, 1, 1.1]` run. On the south backstage face the lower
groups are `[1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1, 1, 1]` and
`[1, 1, 1, 1]`, split by the two projecting stair bays.
Use lean casements and a narrow pane band under the stage cap. Use
simple panes along the open courts and leave the curved auditorium
walls mostly blind.

## 4. Roof

The top view shows a light silver north hip, a darker small strip
at the east seam, a pale pitched west wing and rounded blue-grey
auditorium slopes around a raised angular crown. The stage fly
tower and lower south wing use separate dark flat caps. Keep the
open slots around the auditorium. Reserve only the conspicuous
roof heads and vents for the detailed pass.

## 5. Colour and material

Use warm cream stone `#d4c9b1`, a red-brown plinth accent `#986e5f`
and dark bronze window frames `#53483e`. Use silver `#aeb7bf` on the
street hips, muted blue-grey `#737e8b` on the auditorium and dark grey
`#60656c` on the stage and service decks. Shells use M_STONE. Glazing
uses M_PANE, and the theatre entry uses M_PAVILION.

## 6. Ground

The theatre doors are along Nowogrodzka under the entry sign. Model the
stone entrance and the west corner at their actual setbacks with a
clear pavement. Use the fictional `RAMA` as the venue lettering.
The backstage rooms use the Świętej Barbary side and the yard link.

## 7. Night and hours

Night check: no night photo (the installer publishes facade images and a lighting description, and the image host denied the local download), family default

Family: floodlit stone, neon and letters

Profile: public_dark

The installer describes colour-changing entrance floods, vertical lines
and a lit cornice. Use the warm preset as the representative production
colour. [Prolight installation](https://prolight.com.pl/projects/teatr-muzyczny-roma.html)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Nowogrodzka theatre doors | warm cream | dusk to late evening | kit_lobby with closing hours |
| letters | above the Nowogrodzka doors | warm white | dusk to dawn | shared neon letters for RAMA |
| edges | verticals on both sides of the main entrance | amber gold | dusk to dawn | kit_edge_line with M_LAMP |
| crown | cornice directly over the entrance bay | warm cream | dusk to dawn | kit_crown_band |
| flood | stone around the main entry | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) scoped to the entrance stone surround |

By day and in rain: Late oblique sun warms the west return, and the silver roof holds the cooler sky colour. Rain picks up the entrance letters and vertical amber highlights in short streaks below the doors.

## 8. Detail level and budget

L2 triangle budget 2650. Before build the plan totals 2402 triangles
including the roof masses, signs and allowance for the night kit.
Review the auditorium and stage from both sides before the facade and
night sheet.

```sh
python3 -I tools/facade_budget.py casement_dressed:88 casement:68 panes:64 shopfront:6 gateway:2 canopy:1 shade:16 lesenes:1:20 letters:1:55 --base=530 --budget=2650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| frontage | long hip roof with west elbow | 61 m long, 24.1 m ridge | Nowogrodzka | M_STONE cream and silver | Five-storey street front |
| west range | hipped wing with flat link | 18.7 m ridge, 13.9 m link | Świętej Barbary and west yard | M_STONE cream and zinc | Lower side wing and the yard seam |
| auditorium | rounded shell and stepped roof crest | roughly 31 × 31 m, 23.4 m total | between the yards | M_STONE cream and blue-grey | Broad drum with an angular crown |
| backstage | stepped rear block | up to 73 m wide, 22.6 m deck | south range | M_STONE pale buff and grey | Separate flat-roof wing |
| stage | rectangular fly tower | about 24 × 20 m, 29.9 m high | immediately south of auditorium | M_STONE pale buff and dark grey | High square cap |
| entry and sash | kit_gateway, kit_casements, kit_lobby and letters | entrance floor and grouped upper bays | street front | M_STONE, M_PANE, M_PAVILION and M_LAMP | Recessed entrance and theatre sign |

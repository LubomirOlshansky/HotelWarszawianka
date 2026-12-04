# Bazar Polna

## 1. Identity

The market hall at Polna 13 is a low, apricot-coloured two-storey block beside the
tall glazed offices at the southern edge of the centre. Its flat grey roof extends
over the Polna entrance, where slender steel posts frame the raised gallery,
stairs and red letters. The back narrows to a plain service end.
[Entrance and floor listing](https://www.niepelnosprawnik.pl/D54Ywo7ZYW2),
[Front panorama](https://www.mapillary.com/app/?pKey=1296716119269493),
[Street corner](https://www.mapillary.com/app/?pKey=124397603651707)

## 2. Massing

3D check: refs/bazar_polna/3dtiles/bazar_polna_top.png 2026-12-01

The reference folder's provenance records the capture on 2026-12-04. Survey from
the market across its parking and service lanes to the buildings in the orbits
with `python3 -I tools/massing_parts.py -835,1630,-590,1785 --heights`. Use the
mapped nine-point eave outline and its diagonal rear cut. From the southwest at
(−730.1, 1731.0) the 46.25 m long run goes northeast to (−695.6, 1700.2).
Set the wall back about 5 m from the front canopy over most of the short side.
Keep the Polna gallery open below the canopy and maintain the two
parking-side steps. Two commercial levels at roughly 3.7 m each give a 7.7 m
wall and a 0.45 m roof edge to 8.15 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Market shell at −697, 1725 | Bazar Polna, 9 corners, 46 × 32 m, 1084 m², h 7.6 m, OSM only | Two tall commercial levels, warm masonry at the service end, diagonal southwest end and stepped southeast parking side | fixed: inset the wall on the Polna end and use a 7.7 m wall top |
| Polna canopy and stair head | Front eave included in market outline | Approximately 5 m deep steel canopy at Polna, four visible principal supports, one taller enclosed stair landing on the northwest corner | fixed: keep the roof edge continuous over an open approach with a recessed stair mass at one end |
| Market roof plant | No separate outline | Two pale fan housings on the long deck and a darker rectangular head near the street end. Smaller vents in groups | fixed: add the three main housings to the grey flat deck |
| Polna Corner at −616, 1692 | h 34 m, OSM with earlier low LoD2 remnants | Tall ribbon-glazed office bar facing Waryńskiego | not ours: companion site polna_corner |
| −701, 1641 | h 34 m, LoD2 32–34 m | Taller decorated rental block along Polna | not ours: across the street |
| Electronics Faculty at −829, 1670 | h 27.4 m, LoD2 26–28 m | Long teaching slab northwest of the market, beyond the open lane | not ours: pw_elektroniki |
| −682, 1647 | h 27.4 m, LoD2 29–31 m | Pale embellished corner tenement opposite the market | not ours: across Polna |
| −651, 1674 | h 24.1 m, LoD2 23–25 m | Pale tall tenement around the grey roof and west court | not ours: west end of the Polna Corner block |
| −628, 1716 | h 17.5 m, LoD2 20–22 m | Lower white gabled Polna frontage below the modern office | not ours: Polna 40, part of polna_corner |
| −644, 1643 | h 17.5 m, LoD2 20–22 m | Inner residential wing beyond Progi | not ours: northern block |
| −649, 1697 | h 17.5 m, LoD2 20–22 m | Red-roofed part of the old frontage across Polna | not ours: independent tenement beside Polna 40 |
| −623, 1671 | h 14.2 m, LoD2 20–22 m | Grey-roofed house along Progi behind the office slab | not ours: Progi 1, part of polna_corner |
| −641, 1683 | h 14.2 m, LoD2 20–22 m | Narrow green-roof rear wing in the western court across Polna | not ours: old western block |
| −670, 1635 | h 14.2 m, LoD2 17 m | Lower wing behind the large corner tenement | not ours: northern block |
| −783, 1639 | h 7.6 m, LoD2 10 m | Small campus wing behind the teaching bar | not ours: part of the university grounds |
| −785, 1671 | h 7.6 m, LoD2 12–15 m | Flat campus annex in the comb behind the faculty | not ours: part of the university grounds |
| −829, 1660 | h 7.6 m, LoD2 12 m | Low link within the faculty's mass | not ours: part of the university grounds |
| −830, 1668 | h 7.6 m, LoD2 11–14 m | Low roof in a gap between teaching wings | not ours: part of the university grounds |
| −744, 1715 | h 4.3 m, LoD2 7 m, 16 × 11 m | Separate low grey-roof pavilion northwest of the hall, with a lane between | not ours: detached pavilion |
| −764, 1732 | h 4.3 m, OSM only | Tiny utility enclosure beside the campus access | not ours: across the service lane |
| −764, 1733 | h 4.3 m, OSM only, silo | Small round utility part within the enclosure | not ours: across the service lane |
| −786, 1709 | h 4.3 m, OSM only | Low structures and ground in the campus service strip | not ours: beyond the detached pavilion |
| −796, 1666 | h 4.3 m, 39 m² garage near LoD2 campus runs | Small service projection within the campus | not ours: part of the university grounds |
| International Business Center | No matching market-zone OSM outline | Much taller glazed building south of the pollarded trees and parking row | not ours: beyond the market lot, outside the southern extent of the baked building data |

## 3. Facade

On the Polna short front, use `kit_rhythm` from the northwest stair to the
southeast corner as `[1.1, 1, 1.6, 1, 0.85]`. This groups the glazed stair
landing, small gallery glass, wide central letters above the entrance, and
the two smaller end fields. Use two glass levels under the canopy, with
the upper gallery set behind the posts and a solid base below. The northwestern
access-lane side reads as `[1.45, 1, 1, 1, 1.25, -1.55]` from Polna toward the
back. Use ribbon glazing in the five upper openings and leave the far
service bay blind. On the southeast parking side from Polna use
`[1, 1.3, 1, -1.6, 1.15, 1.3]`, breaking the rhythm at the parking-side
step. Group the small window pairs at the west service end on two levels.
Use `kit_shopfront` at the entry and `kit_casements` with Bars.MULLION
where separate window units are visible. The middle bay has a dark sign
fascia and the narrower bay to its southeast keeps the shop glass lit.
Set the gallery guard and steel stair below the recessed glass.

## 4. Roof

The grey membrane in `refs/bazar_polna/3dtiles/bazar_polna_top.png`
has one broad, nearly level plane. Keep the southeast edge's two steps
and the bevel at the southwest end. Put two pale fan housings at about
two-fifths and three-quarters of the long axis, nearer the parking side.
The third raised rectangle is darker and sits nearer the Polna end.
Group small vents on the northwest half of the deck for the detail pass.

## 5. Colour and material

Use muted apricot wall `#ba9a7e`, blue-grey accent `#60747b` at the
plinth and steelwork, and light painted aluminium frames `#d1d6d4`.
The roof is slate grey `#646e79`. Fan tops are light galvanized grey.
Use M_STONE for the shell and roof, M_PANE for the upper glazing and
M_PAVILION for the inner entry.

## 6. Ground

The Polna entry has a wide sheltered paved landing with stairs up to
the gallery and a lower stair down at the centre. The northwest corner
has an external stair and one boxed upper landing. Keep collision at the
body and canopy posts and keep the pavement, forecourt and loading lane
clear. Use the generic sign TARG NA POLNEJ and omit tenant branding.

## 7. Night and hours

Night check: no night photo (market name and address searches and local street captures showed the hall in daylight), family default

Family: screens and shop glass, neon and letters

Profile: retail_podium

Use the retail profile at the doors and occupied gallery bay. Keep the
rest of the upper gallery and the service windows dark after hours so
the sign and canopy lamps read above the entrance.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | above the central gallery on the recessed Polna front | saturated red | dusk to market close, subdued after close | kit_letters with M_LAMP |
| lobby | two glazed main-entry bays below the sign | warm cream | dusk to market close, entrance glow later | kit_lobby with M_PAVILION |
| edges | short fixtures directly under the canopy at the landing | warm white | dusk to dawn | short kit_edge_line segments |

By day and in rain: Low sun warms the apricot service end. The canopy shades the
Polna glazing, and wet paving catches small red and cream highlights by the stairs.

## 8. Detail level and budget

L2 triangle budget 640, set from the initial estimate of 584. Counting the
sign's merged glyph rectangles gives 602, including 170 for the hall, canopy,
structural posts and larger roof plant. Review the massing in the turntable
first and use the driving-zoom facade and night rows in phase 2.

```sh
python3 -I tools/facade_budget.py shopfront:6 ribbon:3:5 casement_dressed:14 panes:10 shade:8 lesenes:1:5 letters:1:51 canopy:1 --base=170 --budget=640
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | stepped prism | 46 × 32 m eave outline, 7.7 m wall | Polna 13 | M_STONE apricot | Low broad market with a diagonal back |
| front roof | flat slab over structural posts | 5 m overhang, top 8.15 m | Polna entrance | M_STONE grey | Open canopy and sheltered gallery |
| roof plant | three low boxes | 0.8–1.05 m high | main deck | M_STONE metal grey | Pale ventilation houses and a darker front head |
| gallery | kit_ribbon and kit_shade | four glazed modules and centre sign bay | beneath canopy and north return | M_PANE and M_STONE | Recessed glass over the entry |
| stair | light steel treads and guard | 7 m run to the upper landing | northwest end under the canopy | M_STONE blue-grey | Diagonal approach to the gallery |
| entrance | kit_shopfront, kit_lobby and kit_letters | two doors beneath red letters | central paved approach | M_PAVILION and M_LAMP | Market name and covered entry |
| side windows | kit_casements and kit_panes | two levels | parking and service faces | M_PANE | Plain rear with paired openings |

# Gmach Biblioteki Ordynacji Krasińskich

## 1. Identity

The library at Okólnik 9, designed by Juliusz Nagórski and built under
Henryk Gay, opened in 1930. Four tall grey columns frame three broad
central openings in a warm pale front, beneath a sculpted attic with
the motto Amor Patriae Nostra Lex. A steep, dark roof rises behind the
low green street apron. [National Library history](https://www.bn.org.pl/download/document/1236004197.pdf#page=7)

The 2019 Mapillary fronts in `refs/bibl_krasinskich/photos/` show the
central entrance and the separate taller residential wings. [2024 heritage photographs](https://zabytek.pl/pl/obiekty/zespol-biblioteki-i-muze-673182)

## 2. Massing

3D check: refs/bibl_krasinskich/3dtiles/bibl_krasinskich_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -210,-182,-72,-104 --heights`.
The supplied 3D Tiles source manifest records its render capture on 2026-12-04.
Use the named outline at (−153, −141) to replace the building shell and
the library LoD2 run centred at (−157.06, −140.47). In the front frame
from (−149.7, −157.9), u increases south along (0.388, 0.922) and
+v runs into the plot. The wider heritage ensemble also contains
two separate residential wings. [Warsaw local plan, § 9](https://bip.warszawa.pl/documents/53790/4419672/1278_uch.pdf/767d4599-4b08-a7fc-ccca-02ea79fb60bd?t=1720537659520#page=21)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named Okólnik library hall at −153, −141 | 38 corners, 30 × 28 m overall, 629 m². h 17.5 m, LoD2 main roof bands 19 and 22 m | High base and two principal tiers, two of them combined behind the columns, with a deep attic band. Tiled hip rises behind a low grey-green street strip | fixed: main hall to 17.2 m including the attic, pitched roof to 21.8 m and shallow apron under its street slope. Three institutional tiers at 3.7 m plus high base and attic |
| North hip behind the attic | Inside the named hall and its LoD2 roof band | Short dark hip at the north shoulder, linked by a valley to the higher south hip | fixed: split the tile roof at the valley, with the north ridge at 20.45 m |
| Rear stack wing of the library | Westward rectangle inside the named outline, 15 × 10 m. Lower LoD2 band about 17 m | Lower volume running back into the west court, with a dark pitched roof and inset returns | fixed: 13.9 m eaves and 17.8 m ridge, lower than the hall and set in from both end walls |
| Two side passage bays | Both included in the named outline | Narrow green-grey shoulders flank the high front attic. North shoulder is shorter in plan, south shoulder wraps toward the yard | fixed: retain the recessed passage bays with caps at 15.5 m |
| Part at −165, −160 | h 17.5 m, 30 × 11 m, 309 m², LoD2 around 23–24 m | Pale north residential wing, about six levels including the attic, long green-grey hipped roof | not ours: Okólnik 9A residential wing |
| Part at −150, −119 | h 17.5 m, 30 × 14 m, 288 m², LoD2 about 23–25 m | Taller residential wing to the south, five to six visible levels, grey roof behind a taller companion | not ours: south residential wing |
| Part at −150, −110 | h 34.0 m, 30 × 9 m, 261 m², LoD2 around 32 m | Tallest south-front wall, approximately eight levels, flat grey roof, hides the library in the south orbit | not ours: separate southern building range |
| Part at −193, −154 | h 30.7 m, 121 × 21 m, 1,342 m², LoD2 27–28 m | Long west courtyard range with seven to eight levels, muted brick faces and a dark roof | not ours: long courtyard-side building |
| Part at −179, −175 | h 20.8 m, 36 × 28 m, 558 m², LoD2 26–27 m | Pale rear/northwest range with six to seven levels and a grey pitched roof | not ours: the next north courtyard building |
| Part at −90, −178 | h 14.2 m, 90 × 60 m, 5,238 m², OSM only | Separate modern mass across the street, with pale bands and about four visible levels | not ours: development on the opposite side of Okólnik |

## 3. Facade

The Okólnik frontage, north to south, has `kit_rhythm`
`[0.65, 0.95, 1.5, 1.5, 1.5, 0.95, 0.65]`. The three wide centres
are the portico bays across four monumental columns. Each carries
a tall vertically divided glazed field. The lateral two have a
narrow window on each of two levels, and the passages at the ends
have their own narrow axis. Use `kit_curtain` for the three middle
fields, dressed casements for the plainer sashes, real stone
`kit_tenement_window` hoods beneath the lateral sills and heads,
and `kit_gateway` at the centre and passage. The central door
breaks the lower window row. Use `kit_colonnade` with four shafts
and a continuous cornice and shaded base.

The attic reads as a long blank band broken by four upright
reliefs, two outer wreath panels and a central motto panel.
Retain the historic motto in muted relief if legible. Use simple
panes on the few visible sides and rear, counted against the
three lower tiers in the court. Tuck the stack wing's shade strips
under its lower eaves. The residential wings are separate buildings.

## 4. Roof

The top image shows a low grey-green apron along the main street
edge. A valley divides the small north hip from the larger south
hip behind it. The lower west wing has its own hip with a ridge
running into the courtyard and a narrow zinc margin. Use two low
chimney masses only where they read above the tile. The taller
grey and green roofs belong to the neighbouring buildings.

## 5. Colour and material

Use warm ivory wall `#d9d4c8`, grey-beige stone columns and base
`#93897b`, dark grey-brown sash `#514b43`, and grey glass
`#687278`. The street apron is muted zinc-green `#727f7f`.
Use grey-brown tile `#66636b` for the upper slopes. Use
`M_STONE` for the solid planes and `M_PANE` for the panes.

## 6. Ground

Steps and a stone jamb mark the central door at the back of the
portico. Keep the Okólnik pavement and the shallow passage at
the south end clear. The forecourt is the pavement itself.
The later inscription carries the historic motto and no commercial mark.

## 7. Night and hours

Night check: no night photo (Okólnik 9 and Polish illumination searches returned daytime or archival photographs), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | base of the Okólnik columns and central stone front | warm cream | all night | kit_flood(FLOOD_CREAM) |

By day and in rain: Morning sun grazes the east-facing columns and the tall glass reflects the opposite side of the street. At night keep the upper floor dark and let the wet Okólnik pavement catch a low, dim cream wash.

Keep the plain rear panes dark throughout the night.

## 8. Detail level and budget

L2 triangle budget 1200, rounded from the pre-build plan of 1080
triangles. The allowance covers the shell, roof and four columns.
Compare the roof and the rear wing from above and in orbit in Phase 1.
In Phase 2 compare day, dusk, evening and dead-of-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:13 tenement_window:9 panes:26 curtain:3:6 lesenes:2:4 shade:8 gateway:2 chimney:2 --base=570 --budget=1200
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | stepped prism and low side shoulders | 30 × 18 m hall, attic to 17.2 m | Okólnik edge of named outline | M_STONE warm ivory | tall public hall below the recessed roof |
| roof | shallow apron and hipped roof | 21.8 m ridge over the hall | set behind the street attic | M_STONE green-grey and dark tile | dark ridge over green street apron |
| stacks | prism and smaller hip | 15 × 10 m, ridge at 17.8 m | west projection inside the named outline | M_STONE grey-brown and ivory | lower rear cross wing |
| portico | kit_colonnade, kit_curtain and kit_shade | four columns and three tall glazed bays | main Okólnik face | M_STONE grey-beige and M_PANE grey | four-column front between the narrow ends |
| laterals | kit_casements, kit_tenement_window and kit_panes | two visible side window rows and three courtyard tiers | sides of portico and west court | M_STONE surround, dark sash, M_PANE grey | smaller vertical windows |
| attic | kit_attic, kit_cornice and shallow stone relief | four upright motifs and two wreaths | above the portico | M_STONE ivory and grey-beige | sculpted band and motto |
| entry | kit_gateway and kit_flood | central door and south passage | pavement level | M_STONE cream | central entrance and night wash |

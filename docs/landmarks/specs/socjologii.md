# Wydział Socjologii, Karowa 18

## 1. Identity

The white former ZASP building at Karowa 18 has five regular window
axes on the street, five levels including the tall glazed ground
floor, and a deep hooked plan behind the pale cornice. A rear wing
turns back along the slope around a light court. The tan projecting
boxes of Karowa 18a and the pale apartment slab downhill frame its
street elevation. [UW address and access](https://ws.uw.edu.pl/deklaracja-dostepnosci/),
[Adrian Grycuk's square-on facade](https://commons.wikimedia.org/wiki/File:Budynek_przy_ul._Karowej_18_w_Warszawie_2024.jpg).

## 2. Massing

3D check: refs/socjologii/3dtiles/socjologii_top.png 2026-12-01

The line uses the queue reference date. The source set was rendered live on
2026-12-04. The baseline is `python3 -I tools/massing_parts.py -501,-1032,-397,-936 --heights`.
The main outline covers 626 m². From the uphill corner (−439.3, −959.1)
run ENE along the street (0.821, −0.570). Keep the street bar 21 m wide,
its 16 m depth, a spine about 7 m wide and the transverse northern range
up to 38 m back from Karowa. Five levels at 3.7 m give 18.5 m plus the
tall base and roof lip. The street deck is 22.8 m above the
lowest foot, or 20 m above the uphill pavement. The spine and rear deck
are about 0.55 m lower. The extra rear window
rows are exposed along the lower garden grade. The LoD2 run tops at
25.74 m absolute including rooftop housings. Its per-part summary
depends on isolated low mesh vertices and is unsuitable as a street
wall height. The main LoD2 bounds centre (−443.60, −979.13) falls in
the court, so a small replacement zone covers that point. A separate
keep zone preserves the low return at the back of the named hook.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Karowa street bar at −449, −979 | Named 28-corner shell, h 17.5 m, 29 × 38 m overall | Five levels at Karowa. White rectangle between the tan bay house and pale apartment wing, with a graphite flat roof | fixed: raise the street silhouette to about 20 m over pavement |
| Uphill connecting spine | Narrow hook in the same outline | Long blind party wall toward Karowa 18a and a glazed court face under a continuous grey deck | match: retain the narrow spine and leave the light court open |
| Transverse rear wing | Back arm of the named shell | Long white bar along the north below the trees with flat grey membrane. More lower wall is exposed at this end | fixed: keep the rear bar and lower its deck by 0.55 m from the street bar |
| Roof housings | Main LoD2 run reaches 25.74 m absolute | One grey lift box behind the street eave, a sloped light service head over the back of the spine, a small blue cap by the court, pale vent heads on the rear roof | fixed: model the prominent roof forms over the grey deck |
| University part at −442, −987 | h 4.3 m, 235 m², sparse LoD2 samples | Deep open light court above a dark low surface. No tall infill breaks the courtyard void | differs: leave the courtyard at map grade. The low OSM part has no separate visible LoD2 mass |
| Rear low part at −448, −998 | h 7.6 m, 57 m², LoD2 about 8 m | Low return at the eastern end of the back wall, largely behind trees | differs: retain its separate low city mass pending a ground view |
| Rear low part at −467, −986 | h 7.6 m, 55 m², LoD2 about 9 m | Low grey service roof near the far uphill wall, below the rear wing | differs: retain the separate mapped service part pending boundary confirmation |
| Karowa 18a at −465, −953 | h 30.7 m, 44 × 13 m, LoD2 26–32 m | Taller tan building with projecting staggered bays and large grey-and-tan roof boxes | not ours: existing `karowa18a` whole model |
| Downhill apartments at −418, −993 | h 27.4 m, 28 × 33 m, LoD2 26–31 m | Pale adjoining wing with balconies and grey plant-filled roof | not ours: separate residential volume |
| Court infill at −427, −1001 | h 7.6 m, 456 m², patchy LoD2 samples on adjacent roofs | Low strip on the far side of the light court along the adjoining downhill property | not ours: beyond the faculty's east boundary |
| Uphill office at −491, −945 | h 20.8 m, LoD2 25–30 m | Larger stepped structure farther uphill beyond 18a | not ours: separate uphill block |
| North-west buildings at −491, −982 | h 14.0 m, LoD2 13–19 m | Stepped or flat roofs further into the west block | not ours: separate rear cluster |
| Small part at −485, −983 | h 3.0 m, 76 m², LoD2 about 2 m | Small round feature in the west compound | not ours: rear neighbour feature |
| Low garage at −475, −963 | h 4.3 m, 504 m², roof at 5–8 m | Flat deck below the uphill neighbours | not ours: behind Karowa 18a |
| Garage at −407, −1028 | h 4.3 m, 103 m², near-grade LoD2 roof | Low feature along the north-east block edge | not ours: outside the faculty grounds |
| Polskie Towarzystwo Higieniczne at −405, −936 | h 10.9 m, 703 m², LoD2 17–19 m | Red hipped roof and decorative light wall across Karowa | not ours: existing `pth_higieniczne` site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Karowa | 0 | refs/karowa_14_16/street/map_2644756192483324.jpg | yes | white front of five axes: dark door uphill, four tall dark windows, three with a white U, four rows of narrow white sashes |
| south-east | Karowa from the bend | 315 | refs/karowa_14_16/street/map_460760381879138.jpg | yes | the same front beside the tan bay house, thin string courses, the U glazing close up |
| north | rear and light court | 180 | none (closed court behind the street range, no street sees it) | no | plain teaching-room panes and a stair strip, from the 3D view |

The street rhythm from west to east is `[1, 1, 1, 1, 1]` across about
20 m. The ground-floor entrance occupies the uphill bay and four tall
glazed units fill the rest. Above are four rows of narrow white
sashes with a cross of bars, 1.5 by 2.15 m. The ground-floor units are
dark, with thin white bars, and three of the four carry a white U
(street photos, 2026-12-23). Use `kit_casements`, `kit_gateway` and shallow `kit_shade` under the
cornice and sill bands. Leave a narrow blind margin by the party
walls. Behind the street front, simplified panes face the light court
and the exposed rear wall. A glazed stair strip sits at the uphill
elbow. The large blind wall toward 18a stays plain.

## 4. Roof

The top view shows a dark flat deck folding back around the light
court, a square unit set back from the street edge, a grey sloping
service head farther inland, a small blue pitched skylight at the
inside elbow, and two pale vent heads at the back. The taller boxes
over the tan building are Karowa 18a. The tile-coloured terrace and
the larger run of silver plant downhill belong to the neighbours.

## 5. Colour and material

Use white plaster `#eeefec` in M_STONE, ash-grey stone bands
`#918b80` as the accent, and warm near-white sash `#fbfcf5` against
cool grey M_PANE. The deck is `#666770`, with pale grey service walls
and a muted blue-grey skylight cap.

## 6. Ground

Keep the Karowa pavement against the front wall. The photographed
wood-framed entrance is uphill at the junction with 18a, with a dark door. Keep the rear open to light and preserve the grade behind
the wings.

## 7. Night and hours

Night check: refs/socjologii/night/socjologii_night_1.jpg 2019-12-14

Family: screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | uphill Karowa entrance and its overlight | cool white | dusk through evening | kit_lobby with closing schedule |
| stairwells | narrow inner return on the uphill side of the court | muted warm white | with the teaching rooms | kit_stair_strip with office_rows |

By day and in rain: Low sun catches the pale Karowa wall under the dark roof rim. Wet pavement would pick up the cool vestibule under brighter street lamps. The photo shows a few scattered bright panes and a brighter neighbour at the bend.

## 8. Detail level and budget

L2 triangle budget 950. Pre-build estimate 844, including base
allowance for the shell, roof housings and lobby glass. Phase 1 compares
the silhouette and the court from above and around all sides.

```sh
python3 -I tools/facade_budget.py casement_dressed:20 panes:84 shopfront:4 gateway:1 shade:10 stair_strip:1:6 --base=350 --budget=950
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | flat-roofed hooked prism | 21 m street face, about 38 m depth, decks 22.25–22.8 m above low grade | named Karowa outline | M_STONE chalk plaster | Deep plan and light court |
| housings | flat lift room, sloped service head, small cap and vents | up to about 3 m above the deck | set back from the street and on the north arm | M_STONE neutral grey and blue-grey | Recognisable roof silhouette |
| street | sashes, shade courses, ground glass | four rows of five plus the tall ground floor | Karowa 18 | M_STONE, M_PANE and M_PAVILION | Five pale axes and large base openings |
| rear | compact panes and small stair strip | five to seven exposed levels | court and rear | M_PANE | Teaching-room elevation down the slope |

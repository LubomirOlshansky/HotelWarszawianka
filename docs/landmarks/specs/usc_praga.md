# Urząd Stanu Cywilnego Warszawa Praga-Północ

## 1. Identity

The Praga-Północ registry office at Kłopotowskiego 1/3 occupies Antonio
Corazzi's former Komora Wodna. Its pale temple front has three tall
arches under a triangular Poseidon relief. The green copper gable rises
over two lower grey-roofed colonnades beside the Wisła.
[Warsaw 19115 office listing](https://warszawa19115.pl/web/guest/-/urzad-stanu-cywilnego-m-st-warszawy)
[Komora Wodna photographs](https://commons.wikimedia.org/wiki/Category:Komora_Wodna_w_Warszawie)
[Komora Wodna architectural description](https://stacjapraga.pl/kompendium/komora-wodna-na-ul-klopotowskiego-1-3/)

## 2. Massing

Use the named OSM outline. The long axis follows Kłopotowskiego ENE
from the northwest corner of the southwest wing at (235.8, −1636.5),
along (0.8255, −0.5645). The main hall is about 19.2 m wide. It extends
6.24 m behind the line of the wings and slightly forward of the
colonnade fronts. Take the front pavement as the height datum.

3D check: refs/usc_praga/3dtiles/usc_praga_top.png 2026-12-01

Map survey via `python3 -I tools/massing_parts.py 200,-1725,325,-1580 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Central hall of the Komora Wodna | Named 15-corner outline, 52 × 16 m overall, 607 m², tag 7.6 m. Centre LoD2 bands at about 11 and 13 m | Two high civic levels visible at the back (2 × 3.7 m plus raised base and cornice). The green gable has a ridge perpendicular to the street, with the front and rear triangular ends above the lower wings | fixed: use 9.4 m eaves and a green gable to 13.2 m |
| Southwest wing toward the river | Southwest portion of same outline. Lower LoD2 band about 8 m | Single tall colonnade level over a shallow base, a flat grey roof with a low pale edge and a row of five housings. Front roof spans the recessed walkway | fixed: model a 16.4 m long wing with a 2.4 m deep street recess and 7.0 m deck |
| Northeast wing toward Kłopotowskiego | Northeast portion of same outline. LoD2 footprint ends short of the mapped front | Matching low flat grey roof with about five housings. Its street edge is a little farther forward than the southwest wing | fixed: model a 16.5 m long wing with a 2.7 m deep street recess and 7.0 m deck |
| Apartment slab at 228, −1666 | 661 m², h 40.6 m, LoD2 about 36/39 m | About eleven residential levels × 3.2 m, with an orange-red spine, pale window grid and raised rooftop room | not ours: apartment slab across the rear garden |
| Apartment slab at 286, −1690 | 655 m², h 40.6 m, LoD2 about 36 m | Gold and pale slab of similar height beyond the north car park. Foliage hides the lowest rows | not ours: apartment slab north of the site |
| Apartment slab at 316, −1618 | 656 m², h 40.6 m, LoD2 about 36/40 m | Red end wall, pale apartment grid of about eleven levels and a small rooftop headhouse across Kłopotowskiego | not ours: apartment slab across the street |
| Outbuilding at 227, −1701 | 35 m², h 4.3 m, OSM only | Low service plot behind the northwest tower, obscured in the site views | not ours: service building belonging to the housing |
| Bin shelter at 325, −1653 | 17 m², h 2.0 m, OSM only | Small service plot across the street, obscured at the edge of the view | not ours: housing bin shelter |

## 3. Facade

Facing southeast on Kłopotowskiego, the centre uses
`kit_rhythm` `[-0.35, 1, 1, 1, -0.35]` for the three tall
round-headed entrances and the solid end piers. Use `kit_gateway`
inside each opening and keep the central entrance darkest. Put the
Poseidon relief in the triangular tympanum between the roof and
the broad pale entablature.

The wings have recessed porticoes below their flat entablatures. Lay
out five clear colonnade openings per run with `kit_rhythm`
`[-0.28, 1, 1, 1, 1, 1, -0.28]` and six slender columns, checking the
partly screened southwest end at the next facade review. Dress tall
windows on the set-back wall with shallow arch surrounds and dark
glass. The southwest end facing Wybrzeże Helskie has a single
arched recess `[-0.55, 1, -0.55]`. Across the rear gable use five bays
in two levels, with low contrast stone sills and upper hoods where
the rear view shows them. Use simple repeated panes on the wings'
garden walls.

## 4. Roof

`refs/usc_praga/3dtiles/usc_praga_top.png` shows two broad copper faces
on the centre, yellow-green in sun and cooler green on the other
slope. The ridge is perpendicular to the street, with a gable at both
ends. Both wings have grey decks and thin pale parapets. Five small
dark housings line each deck from the street end of the central hall
toward the tips.

## 5. Colour and material

Use pale limestone-coloured plaster `#ddd6c6` for the wall, darker base
stone `#908370` for the accent and warm dark timber `#514238` for frames.
Use M_STONE for plaster, grey wing decks `#67686b` and muted patinated
green `#78956d` on the centre slopes. Windows use M_PANE and the
small soffit lamps use M_LAMP.

## 6. Ground

Keep the existing pavement and road alignment. The hall meets the
street on shallow steps. The recessed passages under the wing roofs
remain open in front of the backing walls, with a low solid base at
the ends. Run collision along the solid footprint, behind the walkway
under each wing.

## 7. Night and hours

Night check: refs/usc_praga/night/usc_praga_night_1.jpg 2026-08-26

Family: floodlit stone

Profile: public_dark

The blue-hour panorama from the riverside corner shows warm pools at
the southwest end niche and under the colonnade. The roof and upper wall
stay dark. The second panorama shows the rear largely dark. Keep the
portal, gallery and rear glass subdued so that the fixtures read first.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | inside the southwest end niche and under the street colonnade soffits | warm amber | dusk to dawn | kit_edge_line with M_LAMP and small FLOOD_WARM stone patches |

By day and in rain: Low sun catches the pale southwest return and portico edges. At night wet stone in the recess picks up small pools of amber and the wet street reflects its existing street lamps.

## 8. Detail level and budget

L2 triangle budget 1290. Pre-build estimate 1180 triangles. Base allowance
covers the walls, roof, portico columns, relief, steps and the small
lights. Review wings and ridge from above first, then compare day and
night close-ups with the views from the Kłopotowskiego corner.

```sh
python3 -I tools/facade_budget.py tenement_window:18 gateway:3 casement_dressed:10 panes:14 shade:6 chimney:10 lesenes:2:6 --base=480 --budget=1290
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | prism and gabled roof | 19.2 × 16.0 m, eaves 9.4 m and ridge 13.2 m | middle of the outline | M_STONE pale plaster and green copper | Recessed rear arms and green gable |
| southwest_wing | prism and projecting flat deck | 16.4 × 8.9 m, deck 7.0 m | riverside arm | M_STONE ivory and grey | Recessed gallery and low silhouette |
| northeast_wing | prism and projecting flat deck | 16.5 × 9.2 m, deck 7.0 m | east arm along Kłopotowskiego | M_STONE ivory and grey | Second low gallery |
| porticoes | kit_colonnade and kit_shade | five openings in each wing | street face of both wings | M_STONE pale plaster | Open passage under each wing roof |
| entries | kit_gateway and solid triangle relief | three arches, one tympanum | central Kłopotowskiego front | M_STONE and dark timber | Arched entrances under Poseidon |
| windows | kit_tenement_window, kit_gateway and kit_panes | two rear rows and wing backing walls | rear and wings | M_PANE and timber | Recessed civic glazing |
| housings | kit_chimney | five per grey deck | centreline of both roofs | M_STONE dark grey | Repeated low roof silhouettes |
| downlights | short M_LAMP strips | small pools inside roof recesses | southwest niche and wing soffits | M_LAMP amber | Lit colonnade at blue hour |

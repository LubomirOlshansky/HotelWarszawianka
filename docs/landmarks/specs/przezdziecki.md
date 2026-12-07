# Pałac Przezdzieckich

## 1. Identity

Foksal 6 is the pale neo-Renaissance palace with the double-height columned
terrace, a green-roofed upper storey set back from it and a long, low wing that
turns around the north service court. The palace dates to 1878–79, with an
1891–92 addition and a postwar reconstruction. [Monuments register](https://mwkz.pl/download/wykaz-zabytkow-wez-i-wpisanych-do-rejestru-pdf?wpdmdl=9041#page=73)

The Foksal gates and portico appear in the 2019 Mapillary photos in
`refs/przezdziecki/photos/`. The full front and its five axes are clearer in the
street-level photographs below. [Polskie Zabytki, 2024 front](https://www.polskiezabytki.pl/m/obiekt/7855/Warszawa_-_Palac_Przezdzieckich__ul._Foksal_6_/) · [Wikimedia Commons, 2015 front](https://commons.wikimedia.org/wiki/File:Pa%C5%82ac_Przezdzieckich_w_Warszawie_2015.jpg)

## 2. Massing

3D check: refs/przezdziecki/3dtiles/przezdziecki_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -128,-116,2,-33 --heights`.
The supplied 3D Tiles source manifest records its render capture on 2026-12-04.
Use the named OSM ring for the shell replacement and claim the palace's LoD2 run
at (−60.81, −80.38) separately. That run's centre is in the court. The
Foksal frame begins at (−70.3, −55.1), runs east-northeast along
(0.936, −0.352), and goes inward in −v. Two tall ceremonial floors at
about 3.7 m each plus their raised base and ceiling allowances put the
eave at 12.2 m. The third storey sets back and ends at a 17.5 m ridge.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace main body at −60, −73 | Named 41-corner L, 43 × 28 m, 697 m². OSM h 10.9 m, LoD2 about 13 m over the lower roofs | Broad, pale front block with two tall columned levels below the copper roof and a grey terrace strip | fixed: a 28 × 20 m body at 12.2 m, open court north of it |
| Long east wing running north | Same outline and LoD2 run, about 7 m wide, extends 23 m beyond the main body | Two pale storeys with a continuous light grey, nearly flat roof and a blind square north end | match: hold the 12.2 m eave to the north tip and keep the west side of the court open |
| Setback third storey | LoD2 roof bands about 18 m; no separate OSM part | Pale upper room with five openings on the long fronts, set back on all sides below a shallow patinated green hip | fixed: rectangular 17 × 14 m crown, inset roughly 4 m from the west and 3 m from Foksal. Eave 16.4 m, ridge 17.5 m |
| Foksal 8 at −82, −52 | h 14.0 m, 29 × 28 m, 577 m², LoD2 about 20–21 m | Taller three main rows, cream street house and darker grey roof beside the palace | not ours: the existing `adwentysci` skin and model own Foksal 8 |
| Street range at −108, −39 | h 10.9 m, 28 × 19 m, 528 m², LoD2 18–19 m | Three visible tall rows under the grey pitched roofs extending west on Foksal | not ours: continuation of the neighbouring Foksal frontage |
| West block at −119, −69 | h 10.9 m, 36 × 27 m, 739 m², OSM only | Rectangular grey block beyond the service court, partly cut by the west frame | not ours: separate western plot |
| Part at −25, −65 | h 10.9 m, 27 × 8 m, 175 m², OSM only | Thin low range across the eastern garden edge, trees obscure parts of its roof | not ours: mapped piece on the Zamoyski garden side |
| SARP exhibition pavilion at −9, −77 | Named h 4.3 m, 35 × 14 m, 407 m² | Low garden volume through the trees east of the palace grounds | not ours: named SARP pavilion beyond the palace |
| Part at −24, −93 | h 4.3 m, 9 × 8 m, 70 m², LoD2 about 4 m | One low cap at the far edge of the garden | not ours: pavilion-side garden outbuilding |
| Part at −83, −79 | h 4.3 m, 23 × 7 m, 136 m², LoD2 about 5 m | One-storey dark flat cap enclosing the opposite side of the yards | not ours: attached on the Foksal 8 side of the property line |
| Part at −95, −85 | h 4.3 m, 9 × 6 m, 53 m², OSM only | One low roof beyond the west court boundary | not ours: separate yard building |
| Part at −99, −62 | h 4.3 m, 14 × 7 m, 101 m², OSM only | One dark low roof in the Foksal 8 service yard, west of the pale palace | not ours: the neighbouring yard |
| Translucent garden canopy | No corresponding shell in the palace ring | One low rectangular canopy with pale ribs in the garden east of the long wing | differs: leave the detached canopy to the garden parcel while its ownership is unconfirmed |

## 3. Facade

Read the Foksal front from west to east. The portico is five openings
`kit_rhythm([1, 1, 1.2, 1, 1])` on two floors, with the front door in the
centre and the upper terrace above. Use real column sets and light arch
infill in the lower colonnade, shallow `kit_balcony_run` slabs and rails
at the terrace levels, and `kit_shade` below each slab. The west flank has
two narrow bays `[0.82, 0.82]` below the terrace. The setback
storey repeats five tall sashes `[1, 1, 1.1, 1, 1]`. Use tenement-style
hoods only for the ten dressed principal-front openings and cross bars
on the ordinary tall sashes. The bottom has the broad stair and plinth.

The east side shows six usable axes across the length of the return
`[1, 1, 1, -0.8, 1, 1, 1]` and the shorter formal shoulder has two tall
paired openings. Garden trees hide parts of the lower row. The north
end of the long wing is blind `[-1]`. On the court return the two
tall rows have five visible openings on the main block and four on
the wing. Keep court and party faces simple with bare panes and retain
the north end wall as a single pale face.

## 4. Roof

The top image shows a pale green, shallow hipped cap with a very short
ridge and grey service decks around it. The green cap is about
17 × 14 m with a 1.1 m rise above the upper walls. The grey roof
continues up the long wing. A round vent sits near the wing junction
and four small dark fittings break up the green cap.

## 5. Colour and material

Wall limestone-white `#e4e1d9`, warm grey plinth and dressings
`#9d9384`, brown-grey frames `#4f4b45`, and muted glass `#67747c`.
Grey wing and terrace roof `#7e8790`, with the copper cap
`#92a58a`. Keep wall, accent and sash distinct. Plain solids use
`M_STONE`, ordinary glazing uses `M_PANE`, and the warm entrance
uses `M_PAVILION`.

## 6. Ground

Broad low steps run to the middle bay in the paved Foksal court.
Keep the front forecourt open and leave its trees and gate at the
street line. The ground behind the north wing remains service court.
Use the historic address only if a small plaque is added.

## 7. Night and hours

Night check: no night photo (searches for Foksal 6 returned daylight or event lighting at the neighbouring Foksal 2 palace), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | bottom of the Foksal portico and the adjacent pale wall | warm cream | all night | kit_flood(FLOOD_CREAM) |
| lobby | glazed leaf in the central Foksal doorway | warm amber | all night | kit_lobby |

By day and in rain: Low sun from the west warms the Foksal return and picks out the columns. The upper sashes mirror the sky and the wet entry court carries a subdued cream reflection. The entry light reads brighter than the lit windows and the wall wash.

Keep the plain service-court panes dark throughout the night.

## 8. Detail level and budget

L2 triangle budget 1500. The pre-build estimate is 1392 triangles,
including the solids, steps, columns and ledges in the base allowance.
Review top and orbit pairs in Phase 1, then the facade sheet at day,
dusk, evening and dead of night in Phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:43 tenement_window:10 panes:30 arcade:2:5 lesenes:1:8 shade:11 balcony_run:2 gateway:1 chimney:4 --base=410 --budget=1500
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| lower_shell | L-shaped prism | 28 × 20 m body, 7 × 23 m extension, eave 12.2 m | named Foksal and north-wing footprint | M_STONE pale white | low court wing and broad main block |
| crown | setback prism and low hip | 17 × 14 m, 17.5 m ridge | above the south body | M_STONE pale white and green copper | recessed upper storey |
| roofs | level decks and kit_chimney boxes | light grey flat wing and four small crown-roof objects | wing and upper roof | M_STONE grey and muted copper | stepped crown from the air |
| portico | kit_colonnade, arched kit_tenement_window and kit_balcony_run | two five-bay levels | southern Foksal face | M_STONE grey-white and dark rail | formal columned terrace |
| glazing | kit_tenement_window, kit_casements and kit_panes | two body rows, one crown row | street, garden and court faces | M_PANE blue-grey, dark sash | five-axis central frontage |
| entrance | kit_gateway, stone steps and kit_flood | broad centre doors and warm wash | Foksal court | M_STONE cream | entrance axis and night identity |

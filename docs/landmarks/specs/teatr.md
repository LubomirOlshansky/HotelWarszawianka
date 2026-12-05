# Teatr Wielki – Opera Narodowa and Teatr Narodowy

## 1. Identity

Corazzi's classical front faces Plac Teatralny. A ten-column portico, Apollo's bronze
quadriga and a relief pediment occupy the centre, between two cream wings with lower
arcades. Above the green roofs, the opera auditorium's low copper dome and the tall
square stage house give the rebuilt complex its skyline. The Wierzbowa-side wing
contains Teatr Narodowy's Sala Bogusławskiego and its own entrance from the square.
The company's Wierzbowa 3 stages occupy the separate building across the street.
[Polish heritage inventory](https://zabytek.pl/pl/obiekty/g-281552),
[Teatr Narodowy venue guide](https://www.teatr.narodowy.pl/dostepnosc%2Cdostepnosc_pytania_i_odpowiedzi.html)

## 2. Massing

Use the named Teatr Wielki outline in `centrum.json`, covering the square frontage,
the attached returns and the post-war block. The named outline contains the attached OSM wings and the
LoD2 bounds centre. The building frame starts at (−903.1, −952.5).
Its u axis runs along the square frontage toward Moliera, (0.7956, −0.6058).
The v axis runs into the complex, (0.6058, 0.7956). The frontage is 169 m across and
the portico projects to v = −154 m. The geographic southwest wing is on Wierzbowa,
on the right as seen from the square. The open courtyard is inside the Moliera wing.
All heights below are from pavement.

3D check: refs/teatr/3dtiles/teatr_top.png 2026-12-01

The supplied captures' source file records 2026-12-05. Map survey command
`python3 -I tools/massing_parts.py -1040,-1142,-773,-910 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Whole opera and main National Theatre | Named outline and 39-corner OSM shell at −890, −1012, tagged 17 m. Main LoD2 run at −918.04, −1042.85 with bands near 24, 31, 35, 37 and 49 m | Broad 169 m front, pinched rear, historic returns and an open yard | fixed with stepped volumes across the full plot |
| Portico and central front | Parts near −951, −1097 and −950, −1095, tagged 9 and 19 m, plus attic and portico projections at −955, −1101, −957, −1105 and narrow column parts | Low projecting arcade, upper colonnade, attic with quadriga, flanking bays and a tall gable running inland | fixed with the projection at v −154, 8 m base, attic around 24 m and pediment ridge at 34 m |
| Wierzbowa wing | 64 × 18 m wing at −976, −1047, narrow return at −986, −1015, short end at −949, −996 and raised room at −954, −1044 | Patinated hip to the square and a narrow hip along Wierzbowa. The lower backfield is occupied by grey-roofed rooms | fixed with an 18.4 m eave, 22.6 m ridge and stepped rear roofs at 20–28 m |
| Moliera wing | 63 × 17 m square wing at −897, −1104, narrow angled return at −859, −1094, courtyard ranges at −878, −1078 and inner link at −853, −1068 | Copper wraps the outer street edges and terminates at a short green return. The internal yard has pale walls and a flat-roofed inner range | fixed with a copper front and angled return, an open tapered yard and the lower roof on the inner return |
| Foyer pavilion and plant | 29 × 16 m block near −933, −1066 with three small rooftop parts near −930, −1067 | A shorter pyramidal copper roof with a small rectangular rooftop light | match with 32.5 m eave, 37.5 m ridge and low roof light |
| Auditorium podium and dome | 52 × 37 m podium at −920, −1049 and circular 34 m part at −914, −1047, tags 26 and 30 m | Shallow patinated dome occupies most of the flat white podium. Broad grey aprons remain visible at its flanks | fixed with 29.5 m podium, 17 m dome radius and roughly 38 m crown |
| Rear skirt and service blocks | 82 × 57 m upper part at −877, −999 inside the rear outline. Substantial LoD2 bands around 31–35 m | Short side returns and a broad terrace below the stage-house box. Rear wall gently bows in at the centre, below a shallow curved upper wall | fixed with 22.5 m street walls, flanking setbacks and 34.5 m stage terrace |
| Fly tower | Rectangular 41 × 33 m OSM part at −894, −1020, tagged 36 m. Highest LoD2 band near 49 m | White rectangular fly tower with a dark cap, shallow vertical reveals and a broad blind rear panel | fixed with a 48.5 m cap above the stage terrace |
| Separate Wierzbowa stages and adjoining frontage | Named Teatr Narodowy outline at −982, −950 and nearby part at −994, −911. Theatre LoD2 centre −988.84, −948.37 | Detached building on the far side of Wierzbowa, with its own street entrance | not ours, preserve both buildings |
| Wierzbowa offices | Opposite parts at −1024, −989 and −1046, −1028 | The transverse street separates them from the return and rear yards | not ours, preserve their LoD2 and sites |
| Moliera frontage | Parts at −802, −1051, −827, −1114, −813, −1107, −792, −1099 and −794, −1127 | Independent long street frontage and smaller houses across Moliera | not ours, preserve the full opposite frontage |
| Curved office south of the opera | 87-corner OSM outline at −803, −935 and its wings and rooftop parts | Curved Metropolitan complex across the rear street | not ours, preserve the Metropolitan site |

## 3. Facade

The square wings each have three groups of upper window axes, roughly 8 / 8 / 8 on
Moliera and 8 / 8 / 7 on Wierzbowa. Use `kit_rhythm` with a weight of 1 per bay and
narrow blind joints between groups. The piano nobile has tall narrow sashes with
muted framing and crossbars. A shorter square sash repeats above it. Pilasters and
a crisp shaded main cornice hold the two storeys together. Below, the repeated dark
arch openings and projecting pale piers read as a continuous rusticated arcade.
At the Wierzbowa end, mark the National Theatre entrance within the square frontage.

The raised centre uses ten columns above the projecting base. Five broad entrance
arches line up below the colonnade. Blank ends with paired pilasters flank the
portico. The smaller pavilion front behind Apollo has seven upright bays beneath
the relief pediment. Use larger breaks in the Wierzbowa and Moliera returns and set
off the arched accents against rows of paired rectangular windows. The rear has
three tiers of openings, with wider service entries in the rusticated base and
windows grouped between taller piers. Use lean panes in the courtyard and in high
service ranges. Use the supplied square-on elevations for counts on visible axes.

## 4. Roof

The supplied `teatr_top.png` shows green hips above both square wings and along
the street returns, with scattered vents and low dormers. The central gable runs
back to the smaller hipped foyer roof. Behind it the dome is low and broad, with
subtle changes in the copper around the ring. Dark grey membrane covers the
service rooms, stage terrace and fly tower, with small roof lights on the stage
house and a pale parapet at the stepped edges.

## 5. Colour and material

Cream-white limestone **#e7e2d4**, rusticated grey-beige base **#b4a993** and dark
bronze-grey sash **#635c50** are the three facade colours. Pale off-white columns,
grey-blue glass, green patinated copper **#72998a**, darker bronze for the quadriga
and graphite grey **#50545a** for modern decks. Use existing vertex colours and
M_STONE, M_PANE and M_PAVILION in the shared building material.

## 6. Ground

Shallow steps lead to the five central entrance arches. The west wing has a
separate door for Sala Bogusławskiego. Keep the square's pavement and both street
crossings clear. Put collision on the building walls and central stoop.

## 7. Night and hours

Night check: no night photo (the network proxy blocked image downloads from Wikimedia and other photo hosts), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | square-facing stone, columns and pediment | warm cream-white | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | centre arcade entrances under the portico | muted golden cream | dusk to dawn | kit_lobby |

By day and in rain: Low northwest sun warms the square's pale stone. Wet paving
in front of the portico catches the warm pool at the entrance.

## 8. Detail level and budget

L2 with a triangle budget of 7,300. The budget exception covers the long civic
front, roofs, courtyards, four street faces and signature portico, dome and bronze
group. The estimate is 6,616 triangles before headroom. Geometry shares one
building surface.

```sh
python3 -I tools/facade_budget.py casement_dressed:216 panes:172 gateway:41 arcade:2:10 lesenes:5:18 joints:12:10 shade:35 chimney:20 --base=2330 --budget=7300
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | stepped ranges and copper hips | 64 m each across the square | either side of the centre | M_STONE | Historic street wall, angled returns and open courtyard |
| portico | kit_colonnade, kit_cornice, kit_attic | 10 columns over a 25 m projection | centre of square front | M_STONE | Corazzi's column order |
| entrance | kit_gateway and kit_lobby | five central arches and a separate west wing entry | ground level | M_STONE and M_PAVILION | Opera and National Theatre entrances |
| civic_bays | kit_rhythm, kit_casements, kit_arcade, kit_shade | two sash rows above each base | historic wings and returns | M_STONE and M_PANE | Grouped openings and rusticated base |
| gable | kit_pediment and gable roof | over the centre pavilion | behind attic | M_STONE, copper | High relief pediment |
| quadriga | low-poly bronze sculpture group | four horses, chariot and Apollo | attic facing the square | M_STONE bronze | Silhouette above the colonnade |
| foyer_dome | hipped pavilion and circular dome | 34 m dome diameter | central spine | M_STONE, dark copper | Auditorium roof silhouette |
| stage | stacked prisms and flat terraces | 41 × 33 m tower to 48.5 m | rear spine | M_STONE, graphite roof | White fly tower and stage base |
| service | stepped shells, kit_panes and flat caps | ranges to 28 m | around the auditorium and rear | M_STONE and M_PANE | Surrounding theatre workshops and service roofs |

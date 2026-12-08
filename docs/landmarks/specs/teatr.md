# Teatr Wielki – Opera Narodowa and Teatr Narodowy

## 1. Identity

Corazzi's classical front faces Plac Teatralny. A ten-column portico, Apollo's bronze
quadriga and a relief pediment occupy the centre, between two cream wings with lower
arcades. From Plac Piłsudskiego, six four-column Corinthian groups and the sweeping
white shell stand below the flat-topped fly tower. A low copper dome rises behind
the historic wings. The Wierzbowa-side wing contains Teatr Narodowy's Sala
Bogusławskiego and its own entrance from the square.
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

3D check: refs/teatr/3dtiles/teatr_top.png 2026-12-05

The four face views and eight orbits were checked against F's aerial and street
photos. Map survey command
`python3 -I tools/massing_parts.py -1040,-1142,-773,-910 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Whole opera and main National Theatre | Named outline and 39-corner OSM shell at −890, −1012, tagged 17 m. Main LoD2 run at −918.04, −1042.85 with bands near 24, 31, 35, 37 and 49 m | Broad 169 m front, pinched rear, historic returns and an open yard | fixed with stepped volumes across the full plot |
| Portico and central front | Parts near −951, −1097 and −950, −1095, tagged 9 and 19 m, plus attic and portico projections at −955, −1101, −957, −1105 and narrow column parts | Low projecting arcade, upper colonnade, attic with quadriga, flanking bays and a tall gable running inland | fixed with the projection at v −154, 8 m base, attic around 24 m and pediment ridge at 34 m |
| Wierzbowa wing | 64 × 18 m wing at −976, −1047, narrow return at −986, −1015, short end at −949, −996 and raised room at −954, −1044 | Patinated hip to the square and a narrow hip along Wierzbowa. The lower backfield is occupied by grey-roofed rooms | fixed with an 18.4 m eave, 22.6 m ridge and stepped rear roofs at 20–28 m |
| Moliera wing | 63 × 17 m square wing at −897, −1104, narrow angled return at −859, −1094, courtyard ranges at −878, −1078 and inner link at −853, −1068 | Copper wraps the outer street edges and terminates at a short green return. The internal yard has pale walls and a flat-roofed inner range | fixed with a copper front and angled return, an open tapered yard and the lower roof on the inner return |
| Foyer pavilion and plant | 29 × 16 m block near −933, −1066 with three small rooftop parts near −930, −1067 | A shorter pyramidal copper roof with a small rectangular rooftop light | match with 32.5 m eave, 37.5 m ridge and low roof light |
| Auditorium podium and dome | 52 × 37 m podium at −920, −1049 and circular 34 m part at −914, −1047, tags 26 and 30 m | Shallow patinated dome occupies most of the flat white podium. Broad grey aprons remain visible at its flanks | fixed with 29.5 m podium, 17 m dome radius and roughly 38 m crown |
| Rear skirt and service blocks | Rear outline under LoD2 bands around 24–35 m | 96 m Plac Piłsudskiego front, about 60 m side returns and two solid, coved corners. A flat grey apron separates the street attic from the upper white shell | fixed: 22.6 m attic above the rear giant order and side pilasters, with stepped roofs behind |
| Stage house and fly tower | 82 × 57 m upper part near −877, −999 and 41 × 33 m tower part near −894, −1020, with highest LoD2 band near 49 m | F1 and face307 show the white stage-house wings, a dark stepped deck and a distinct flat-topped fly tower with vertical reveals and a semicircular blind rear panel | fixed with a 48.5 m tower coping and roofs that step down from both sides to the terraces beside the tower and the central deck behind the shell |
| Curved white auditorium shell | Piłsudskiego edge of the 82 × 57 m upper part, behind the street attic | F1, h000, h315 and the top show an inward bow across about 60 m between straight shoulders. From the square, F2 and F3 show the coping dipping toward mid-span. The copper dome is further inland | fixed: ten segments for the bow, about 8 m inward at centre, with a belt at 28.5 m and a coping at about 36 m at the ends and 34.8 m at the centre |
| Separate Wierzbowa stages and adjoining frontage | Named Teatr Narodowy outline at −982, −950 and nearby part at −994, −911. Theatre LoD2 centre −988.84, −948.37 | Detached building on the far side of Wierzbowa, with its own street entrance | not ours, preserve both buildings |
| Wierzbowa offices | Opposite parts at −1024, −989 and −1046, −1028 | The transverse street separates them from the return and rear yards | not ours, preserve their LoD2 and sites |
| Moliera frontage | Parts at −802, −1051, −827, −1114, −813, −1107, −792, −1099 and −794, −1127 | Independent long street frontage and smaller houses across Moliera | not ours, preserve the full opposite frontage |
| Curved office south of the opera | 87-corner OSM outline at −803, −935 and its wings and rooftop parts | Curved Metropolitan complex across the rear street | not ours, preserve the Metropolitan site |

### Rear roof volumes

Footprints are in local u/v metres. Heights are metres above pavement. Where a
parapet is present, the table gives the roof surface first and the coping second.
Dimensions are visual estimates from F4, the overhead tiles and the south close-up.

| Part | Previous footprint and top | Footprint in local u/v | Top height | What the reference shows |
| --- | --- | --- | --- | --- |
| Rear attic apron | Full coved rear mass at 22.6 m | u −2.4 to 99.2, v −63.8 to −0.1, inset from the street walls | 22.6 | Broad lower grey apron between the colonnade and the shell in F1 and F4 |
| Stage base and side terraces | One continuous deck at 34.5 m, u 7.1 to 89.8, v −63 to about −6 | Same stage outline. West terrace beside the tower at u 21.8 to 27.8, v −63 to −19.5. East recess about u 68.4 to 83.8, v −58 to −26 | 31.8 base deck, 32.15 in the paved east recess, 33.0 along the west passage | F4 and the south close-up show narrow lit passages below the stage roofs and a wider paved recess beside the east wall of the tower |
| Wierzbowa stage range and shoulder | Slab at u 3 to 17.2, v −61.8 to −21.8, top 36.1 | Long range u 7.1 to 21.8, v −63 to −19.5. Shoulder u 7.1 to 20.8, v −19.5 to the shell end around −7 | 35.4 / 35.75, stepping to 35.25 at the shoulder | The dark long roof in F4 and F5 sits directly over the continuous windowed wall. A shorter roof at the square end joins the shell |
| Moliera stage range and shoulder | Slab at u 73.7 to 85.7, v −61.7 to −31.9, top 35.8 | Outer strip u 83.8 to 89.8. Returns at v −62 to −58 and v −26 to the shell, widening toward u 68 around the south shoulder | 35.25 / 35.65 along the outside and recess | F4 and the overhead view show a dark strip wrapping the open recess and widening beside the skylight |
| Central stage deck and curved shell | Common 34.5 m roof behind an inward bow with a 34.8–36 m coping | Deck from the fly tower's rear face at v −31.4 to the inward bow, about u 28 to 68. Shell spans u 7.1 to 89.4, about v −6 to −15 | Deck 34.15. Shell coping 34.8–36.0 | F4 and the south close-up show the lower dark membrane meeting the sweep of the white wall between solid shoulders |
| Moliera skylight | Flat glass-topped plate at u 74.3 to 87.7, v −21 to −14.6, top 35.15 | u 72 to 85.4, v −19.8 to −12.9, set into the shoulder roof | 35.35 glass / 35.95 curb | A shallow glazed rectangle inside a pale curb in F4 |
| Fly tower | u 27.8 to 68.4, v −64 to −31.4, projecting solid cap at 48.5 | Same tower plan, with a recessed membrane and a narrow perimeter coping within the walls | 48.0 / 48.5 | F4 shows the white tower and its blind lunette, with a thin light rim framing the dark roof |
| West workshops and dome link | Scattered rectangles above a 20.4 m base, tallest at 28 m | Angled field behind the copper wing, about u −26.5 to 22.8, v −114 to −63. Tall room u −0.5 to 22.7, v −113.5 to −90.5. Cross-link u −0.5 to 22.45, v −71 to −62.8 | 20.4–22.5 field, 24.1 cross-link, 27.7 / 28.0 tall room | F4 and overhead show connected lower roofs, a single raised square room and a step up to the dome podium |
| Dome podium and Moliera service roofs | Podium at 29.5 m. Detached upper strip at u 74.3 to 81.3, v −112.4 to −70.8, top 26 | Podium u 22.4 to 74.5, v −99.8 to the stage wall near −62.5. Court-side roof u 74.05 to 92.95, v −112.7 to −62.2, with the higher strip at u 81.3 to 92.95, v −112.4 to −76 | 20.0 low roof, 22.53 court return, 25.8 higher strip and 29.5 podium | The dark service roofs step down from the dome to the open Moliera court and join the rear range |
| Links from the square wings to the podium | Short separate rooms stopping before the podium | West u 19.3 to 34, v −120.8 to −99.8. East u 63.5 to 80.1, v −118.8 to −99.8 | 20.7 west and 21.1 east | The overhead tiles show low roofs filling the space at both sides of the foyer |

## 3. Facades

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-west | Plac Piłsudskiego | 0 | refs/teatr/photos_f/f3_from_plac_pilsudskiego.jpg, refs/teatr/photos_f/f2_colonnade_street.jpg, refs/teatr/photos_f/f1_aerial_from_south.jpg | yes | six groups of four giant Corinthian columns over the arched rusticated base, cornice and attic, the white stage house with its sweeping top behind |
| south-east | Moliera | 90 | refs/teatr/photos_f/f1_aerial_from_south.jpg | no | the copper-roofed street range and the courtyard return, grouped sashes between pilasters |
| north-east | Plac Teatralny | 180 | none (the proxy blocked the Commons downloads on 2026-12-05; pages listed in refs/teatr/photos/SOURCES.md) | no | the ten-column portico, five entrance arches, Apollo's quadriga, arcaded wings |
| north-west | Wierzbowa | 270 | refs/teatr/photos_f/f1_aerial_from_south.jpg | no | the coved rear corner, grouped sashes and shallow pilasters, the copper wing toward Plac Teatralny |

Dimensions are visual estimates calibrated against the 96 m mapped rear frontage
and the 22.6 m street roof. Face numbers are camera headings in the 3D Tiles set.

### Face 307 · Plac Piłsudskiego

The square-facing rear wall has six projecting groups of four free-standing
Corinthian columns, as visible across all of F3 and the h315 orbit. The six
centres stand about 6, 23, 40, 57, 73.5 and 90 m from the Wierzbowa end.
Shaft axes are 2.15 m apart within a group, with a 6.45 m first-to-last span
and a roughly 9 m wide entablature. The end corners stay solid where they
turn the sides.

The pale rusticated base reaches 7.5 m. A round-headed opening sits under each
giant-order group. Between them are five shallow entrance bays with four short
columns each. The giant shafts rise from 7.5 to 17.5 m, about 1.3 m off the
wall, with square bases, flared capitals and abaci. The architrave, frieze and
cornice break forward above each group. The main cornice is around 19.2 m, with
a plain attic up to 22.6 m. Tall lower sashes and a shorter upper row occupy each
of the eleven alternating bays, with three axes per bay. The columns frame the
axes in their own bays. The walls between groups carry three closely spaced axes
in a `[1, 1, 1]` rhythm with a margin to either side.

### Face 037 · Wierzbowa return

The short rebuilt return in F3 and face037 has zero free-standing giant columns.
A solid corner links the rear order to about five groups of three paired sash
axes on the return. Shallow wall piers mark these groups. The smaller basement
openings sit in the 7.5 m rusticated base, and the 19.2 m cornice and plain
attic turn the corner. The historic wing continues with the patinated hip and
three arched accents distributed among the regular sashes.

### Face 217 · Moliera return

The rear skirt is partly screened by the copper-roofed range. The exposed wall
in face217 and h270 carries the same base, shallow piers, short upper sashes,
cornice and plain attic, with zero free-standing giant columns. Five groups of
three axes continue the side rhythm behind the street range. The historic
Moliera frontage keeps three taller arched accents within its sash rhythm and
the tapered courtyard stays open.

### Face 127 · Plac Teatralny

Ten free-standing columns over five broad entrance arches at the existing portico.
Blank ends with paired pilasters flank the portico, and seven upright bays sit
beneath the relief pediment behind Apollo's quadriga. The square wings have
three groups of upper window axes, 8 / 8 / 8 on Moliera and 8 / 8 / 7 on
Wierzbowa, over continuous arcades. A separate National Theatre entrance stands
at the Wierzbowa end. Portico and historic wings use the existing geometry.

## 4. Roof

The supplied `teatr_top.png` shows green hips above both square wings and along
the street returns, with scattered vents and low dormers. The central gable runs
back to the smaller hipped foyer roof. Behind it the dome is low and broad, with
subtle changes in the copper around the ring. Dark grey membrane covers the
service rooms, stage terrace and fly tower. The fly roof carries two larger roof
lights and small vents inside a narrow parapet. The white shell carries a sweeping
coping across the lower middle stage deck. Its ends meet the short west shoulder
and the wider Moliera shoulder with the glazed skylight.

## 5. Colour and material

The rebuilt faces use white walls and columns **#efede8**, a rusticated pale
stone base **#cdc4b4** and dark bronze-grey sash frames **#635c50**. The historic
front uses cream-white limestone **#e7e2d4**, grey-beige base **#b4a993** and the
same dark sash frames. Green patinated copper **#72998a** covers the historic
roofs, with darker bronze on Apollo's quadriga and graphite grey **#50545a**
on the flat decks. Vertex colours and M_STONE, M_PANE and M_PAVILION share
the building material.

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
| flood | Plac Piłsudskiego Corinthian groups, rusticated arches and side returns | warm cream-white | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | centre arcade entrances under the portico | muted golden cream | dusk to dawn | kit_lobby |

By day and in rain: Low northwest sun warms the square's pale stone. Wet paving
in front of the portico catches the warm pool at the entrance.

## 8. Detail level and budget

L2 with a triangle budget of 11,000. The budget exception covers the rear colonnades and
curved stage-house shell requested by F, as well as the square front, roofs and
courtyard. The mesh check measures 10,993 triangles on the shared building surface,
up from 10,826 before the rear roof refit.

```sh
python3 -I tools/facade_budget.py casement:148 casement_dressed:102 gateway:49 arcade:2:10 joints:10:7 shade:42 --base=6550 --budget=11000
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
| stage | stepped wings and flat-topped fly tower | 41 × 33 m tower to 48.5 m | rear spine | M_STONE, graphite roof | White stage house and dark upper deck |
| auditorium_shell | ten-segment bow and sweeping coping | about 60 m across, 8 m bow | behind the rear attic | M_STONE | Curved white silhouette from Piłsudskiego |
| rear_order | kit_colonnade CORINTHIAN, kit_cornice, kit_attic WALL, kit_gateway | six groups of four over six arches | Plac Piłsudskiego | M_STONE and M_PANE | Giant order, rusticated base and broken entablature |
| service | stepped shells, kit_panes and flat caps | ranges to 28 m | around the auditorium and rear | M_STONE and M_PANE | Surrounding theatre workshops and service roofs |

# Naczelny Sąd Administracyjny, Boduena and Jasna

## 1. Identity

The court's modern Boduena 3/5 building has two tall pale wings with dark two-storey
crowns and a lower glazed link. Across Boduena, its older Jasna 6 building is the
Seydenbeuthl tenement, with a tall square corner cap above pale stone and a dark
setback roof addition. The public entrance to the new building is under the Boduena
colonnade. [Court property register](https://nww.nsa.gov.pl/bip/informacje-ogolne/1-informacje-ogolne/majatek/),
[designers' expansion description](https://samiarchitekci.com/portfolio/naczelny-sad-administracyjny),
[Jasna 6 heritage inventory](https://lapidarium.fundacja-hereditas.pl/index.php/2021/08/27/kamienica-ul-jasna-6/)

## 2. Massing

Use both `Naczelny Sąd Administracyjny` outlines and the low rear service wing
on the Jasna 6 outline. Boduena remains open between the two buildings. The modern
court's origin is (−777.9, 63.5), with u toward Szpitalna (0.948, −0.319)
and v toward Boduena (−0.319, −0.948). Jasna 6 uses (−788, 37.7)
and follows the skew of the two mapped street walls. The long Wojewódzki
Sąd Administracyjny (WSA) building on the south remains a separate building.
Keep its separate LoD2 run.

3D check: refs/nsa/3dtiles/nsa_top.png 2026-12-01

Map survey used `python3 -I tools/massing_parts.py -840,-35,-650,95 --heights`.
The supplied captures' SOURCES.md dates them 2026-12-03. The heights at Boduena
come from seven stone levels plus two recessed levels in the tall wings.
The tall ground floor and plinth account for the height beyond nine times 3.7 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Jasna 6 at −776, 17 | 687 m² named outline, 20.8 m tag, LoD2 roof bands at 31 and 35 m | Pale L-shaped tenement with six main rows including the ground floor and a taller dark upper addition | fixed: stone cornice at 26.0 m, open rear notch and later setback tiers reflected in separate rows below |
| Jasna 6 attic | Higher 35 m band on both limbs of the L | Flat charcoal addition running back along both streets, set off the street edge, and a deep step beside the corner | fixed: setback charcoal shell to 33.2 m |
| Jasna 6 corner cap | Highest LoD2 patch at about 36 m | Square dark corner tower with a low silver-grey hip | fixed: square cap to 34.4 m and 36.3 m hip |
| Jasna 6 plant | Incidental relief on the attic band | Two light rooftop plant blocks visible above the charcoal attic, with an equipment recess toward the rear | fixed: two plain roof boxes to 35.5 m |
| Rear wing at −771, 8 | 108 m², tag 10.9 m, separate LoD2 roof around 14 m | Lower grey flat service wing below the north-facing notch, leaving the tall rear lightwell exposed | fixed: 12.9 m service wing below the court |
| Boduena 3/5, −729, 37 | Named outline and 1554 m² OSM base shell, tag 5.9 m. LoD2 around 14, 25, 38 and 40 m including plinth datum | Long podium between Jasna and Szpitalna. A low setback glazed base gives way to the three larger upper bodies | fixed: 5.2 m base with northern entry cut and taller masses set out below |
| West wing, −766, 53 | 631 m² upper part, h 30.7 m above 4.9 m lower edge in the tags, LoD2 roof 38–39 m from lowest point | Seven pale tiers counting the recessed ground, then two dark tiers pulled back and a grey flat lid | fixed: stone band to 29.8 m, two-storey recessed crown to 37.0 m |
| East wing, −691, 26 | 639 m² upper part, h 30.7 m above 4.9 m, LoD2 roof 38–40 m from lowest point | Second seven-level pale wing projects over Szpitalna, with a dark metallic setback and taller plant | fixed: slightly taller east wing, 30.4 m to stone cornice and 37.6 m to crown |
| Centre link, −731, 34 | 646 m² centre part, h 17.5 m above 4.9 m, LoD2 roof bands 13, 21 and 24 m | Five levels of darker vertical glazing between the wings, with the Boduena entrance set into the front | fixed: 21.3 m on the main connector and an open entrance recess |
| Rear atrium | Low LoD2 band about 14 m across the seam between the new NSA and WSA | Narrow low glazed strip between the two court buildings. The architect identifies it as the atrium roof | fixed: 13 m dark roof on the south seam |
| Modern plant | Highest patches on both tall wings | Low grey rooftop plant on each flat cap | fixed: plain boxes to 38.3 m west and 39.2 m east |
| Column point −728, 32 | 1 m² tag 5.9 m | Small ground pilaster in the entrance rhythm | fixed: account for footprint at the base, column detail in Phase 2 |
| Column point −731, 33 | 1 m² tag 5.9 m | Small ground pilaster in the entrance rhythm | fixed: account for footprint at the base, column detail in Phase 2 |
| Column point −734, 34 | 1 m² tag 5.9 m | Small ground pilaster in the entrance rhythm | fixed: account for footprint at the base, column detail in Phase 2 |
| Dom pod Orłami, −832, 44 | 846 m², 20.8 m tag, roof 26–28 m | Separate old masonry building and sculpted roof across Jasna | not ours: across Jasna |
| Narodowy Bank Polski, −794, −9 | 785 m², h 20.8 m, LoD2 23–28 m | Lower six-level stone range with grey-green roof north of Jasna 6 | not ours: former bank frontage |
| −710, 53 | 1410 m², h 20.8 m, LoD2 at 28 m | Long rectangular WSA wing with narrow stone fins and flat grey roof | not ours: the separate WSA outline and run |
| −746, 9 | 407 m², h 20.8 m, LoD2 29–31 m | Lower residential frontage toward the square, with grey-green deck and lighter eaves | not ours: Boduena neighbour east of the old court |
| −761, −26 | 427 m², h 20.8 m, LoD2 27 m | Six-storey return behind the bank courtyard | not ours: north block |
| −754, −1 | 322 m², h 7.6 m, LoD2 about 8 m | Low court fill behind the Boduena apartments | not ours: north court |
| −730, −24 | 1021 m², h 4.3 m tag, LoD2 24–28 m | Long six-to-seven-level block line beyond the rear yards | not ours: northern block |
| −740, −11 | 475 m², h 4.3 m, LoD2 9–10 m | Low ancillary roof along northern block | not ours: north court |
| −753, −30 | 117 m², h 4.3 m, LoD2 27 m | Roof over the north block's east leg | not ours: beyond the rear yards |
| −764, −11 | 75 m², h 4.3 m, LoD2 about 3 m | Ground structures at court edge | not ours: adjoining northern yard |
| −765, −23 | 273 m², h 4.3 m, LoD2 27 m | Higher roof over north neighbouring range | not ours: northern block |
| −774, −5 | 277 m², h 4.3 m, LoD2 9–10 m | Two-storey court volume behind the bank | not ours: separate low range in the bank rear |
| −716, 10 | 1 m² narrow roof tag, h 4.3 m | Edge of roof at the east of the old block | not ours: opposite side of Boduena from the new court |
| −693, 75 | 878 m², h 30.7 m | Street frontage beyond the long south wing | not ours: southern block |
| −659, 70 | 422 m², h 27.4 m | Smaller separate mass beyond the eastern junction | not ours: south-east block |
| −741, 72 | 50 m² narrow strip, h 9.2 m | Low rear street edge | not ours: south of the court |
| −733, 70 | 2 m², h 7.6 m | Small projection at the south frontage | not ours: south of the court |
| −751, 76 | 2 m², h 7.6 m | Small projection at the south frontage | not ours: south of the court |
| −657, 85 | 1 m², h 5.9 m | Small base feature along the far office front | not ours: south-east block |
| −664, 87 | 1 m², h 5.9 m | Small base feature along the far office front | not ours: south-east block |
| −672, 90 | 1 m², h 5.9 m | Small base feature along the far office front | not ours: south-east block |
| −680, 92 | 1 m², h 5.9 m | Small base feature along the far office front | not ours: south-east block |
| −688, 82 | 1558 m², h 5.9 m base outline | Long lower perimeter across the southern street | not ours: south block base |
| −688, 95 | 1 m², h 5.9 m | Small base feature across the southern street | not ours: south block |
| −731, 94 | 1 m², h 5.9 m | Small base feature across the southern street | not ours: south block |
| −733, 86 | 1 m², h 5.9 m | Small base feature across the southern street | not ours: south block |
| −741, 89 | 1 m², h 5.9 m | Small base feature across the southern street | not ours: south block |

## 3. Facade

At Jasna 6, a brick-brown stone base supports the pale vertical bays.
On Jasna, use the corner and six punched axes grouped as
`[1.45, -0.55, 1, 1, 1, 1, 1, 0.85]`. On Boduena use the corner,
five central tall bays and the thinner pier-separated end group
`[1.45, -0.45, 1, 1, 1, 1, 1, -0.45, 0.8, 0.8]`.
Use `kit_casements` with crossbars, `kit_lesenes` and
`kit_shade` at the stone cornice. Use `kit_curtain` at the square dark
corner cap and simpler panes on the old court sides.

The new tall wings carry offset pairs of slender openings. On the
Boduena west range use `[1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, -0.4]`,
and on the east range from Szpitalna toward Jasna use
`[1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, 0.65, 1.35, 0.65]`.
The Jasna return is `[1.3, 0.7, 1.3, 0.7, 1.3, 0.7]` and
the square-facing Szpitalna return is `[1.3, 0.7, 1.3, 0.7, 1.3, 0.7, 1.3]`.
Use `kit_rhythm` to place the broad and narrow fields. The broad fields
take two panes, with `kit_curtain` between the stone piers. The low centre uses larger dark glass bays
`[1, 1, -0.5, 1.4, 1.4, 1.4, -0.5, 1, 1]`, split by the
entry recess and capped at five levels. The set-back upper bands are
dark, finer-framed and largely glazed. On the south side of the new
court, use simpler pane rows above the atrium facing WSA.
The orbit views partly hide the ends of the Boduena wings. The wing
pair widths use the street photos and the architects' published views.

## 4. Roof

From the top view, Jasna 6 has a charcoal L with a shallow zinc hip over
its square corner, two small raised grey plant blocks and a lower dark
service roof in the rear notch. Boduena 3/5 has two dark grey flat roofs
with shallow plant rooms, and a lower link with a darker atrium roof.

## 5. Colour and material

Use pale limestone wall `#c4b9a4` and umber plinth `#877368`
at Jasna. On Boduena use pale buff stone wall `#c8ba9f`
and dark patinated grey-green accent `#5b6867` on the upper bands.
Frames are dark bronze `#3c3835`. Roofs are slate grey `#64686c`
and the square hip is bright zinc `#929ba1`. Use shared M_STONE,
M_PANE and M_PAVILION.

## 6. Ground

The Boduena 3/5 portal sits back behind square stone piers and a broad
lintel. Keep the pavement clear beneath the cantilevered stone wings.
Jasna 6 has an inset door and shallow steps, with three-dimensional
walls along both street edges. The volumes on either side of Boduena
have separate collisions with no bridge across the street.

## 7. Night and hours

Night check: refs/nsa/night/nsa_night_1.jpg 2026-12-03

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Jasna 6 corner piers facing the junction | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| edges | under the square cap at Jasna 6 | warm-white | dusk to dawn | kit_edge_line |
| lobby | entrance recess on Boduena 3/5 and glass under the stone overhangs | warm neutral | dusk to dawn | kit_lobby |
| edges | underside of the modern stone wing facing Jasna | warm cream | dusk to dawn | M_LAMP inset strips |

By day and in rain: The Jasna corner takes the late sun and the dark crowns take on the sky's blue-grey. In the rainy night view the warm kerb and vestibule stand out along the dark paving.

## 8. Detail level and budget

L2 triangle budget 3900 (exception: two full court buildings with three public street fronts). The pre-build count is 3464, including two massing
assemblies, spare triangles for plant, entrance glazing and lighting.
Take the turntable and reference comparison in Phase 1 and day, dusk,
night and late-night driving closeups in Phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:113 curtain:22:14 ribbon:10:8 panes:110 lesenes:1:66 shopfront:15 shade:24 canopy:2 --base=670 --budget=3900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| jasna | notched L prism and setback attic | 33 × 28 m, 26.0 and 33.2 m high | old corner north of Boduena | M_STONE pale and charcoal | historical court with open rear notch |
| hip | square cap and low pyramid | 8.5 × 8.5 m, top 36.3 m | Jasna 6 street corner | M_STONE dark with zinc | square raised corner |
| service | low flat prism | top 12.9 m | rear of Jasna 6 | M_STONE grey | low grey wing |
| podium | notched footprint | 110 m long, top 5.2 m | south of Boduena | M_STONE darker stone | continuous base and entry recess |
| wings | two prisms and inset crowns | west 37.0 m, east 37.6 m | Jasna and Szpitalna ends | M_STONE buff and grey-green | two stone masses with glass-colour caps |
| link | stepped prism | top 21.3 m | middle of new court | M_STONE dark grey | low middle linking volume |
| atrium | shallow flat prism | 87 × 3.5 m, top 13 m | seam behind the new court | M_STONE dark grey | low glazed link with WSA |
| old fronts | kit_casements, kit_lesenes, kit_shade and kit_curtain | six full rows and setback tiers | Jasna 6 | M_STONE and M_PANE | deep old window axes and cap |
| new fronts | kit_curtain, kit_ribbon and kit_lesenes | seven stone levels and two setback rows | Boduena, Jasna and Szpitalna | M_STONE and M_PANE | narrow pairs in tall wings |
| entrance | kit_lobby and inset strips | main ground level | Boduena colonnade | M_STONE, M_LAMP and M_PAVILION | recessed entry |

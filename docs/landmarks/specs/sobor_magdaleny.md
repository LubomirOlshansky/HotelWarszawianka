# Sobór św. Marii Magdaleny

## 1. Identity

The Orthodox metropolitan cathedral at al. Solidarności 52 in Praga, built in
1867–69 to Nikołaj Syczew's Byzantine-Russian Revival design. The street and
roof views read the compact cross plan, the tall central drum and four corner
towers, the five swept onion silhouettes with Orthodox crosses, and the
round-ended roofs above pale plaster. The bell-tower mass is in the western
corner pair flanking the entrance porch. [National Heritage Institute](https://zabytek.pl/pl/obiekty/cerkiew-prawoslawna-pw-sw-marii-magdaleny-warszawa)
and [architectural overview](https://en.wikipedia.org/wiki/Cathedral_of_St._Mary_Magdalene,_Warsaw#Architecture).

## 2. Massing

3D check: refs/sobor_magdaleny/3dtiles/sobor_magdaleny_top.png 2026-12-04

Survey box (580, −2360)–(690, −2240). The model is centred near (630.6, −2301)
and follows the OSM axis about 32° north of east. Liturgical west faces
southwest on the map. Heights are above the foot of the church and estimated
by comparing the face and orbit proportions with the footprint. The nave is
one tall church space over a crypt, with a high window register. The upper
drums are distinct tiers above the nave roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named cathedral shell at 632, −2302 | 120 corners, 34 × 29 m oriented bounds, 665 m², tagged 4.3 m. LoD2 roof bands near 17, 19, 26 and 35 m | Compact cross with reentrant shoulders and a long west arm. One tall nave storey, plus lower crypt and upper window register | fixed: use the outline to replace the mapped shell and LoD2. Rebuild a pale cross-plan base to an 11.2 m spring line |
| West entrance arm | Part of named shell; no separate height | Long west projection between the two bell towers, with a pale semicircular gable and blue-grey barrel roof to about 16.7 m | fixed: extend the west arm and give it its own curved roof |
| West porch | Within the end of the west arm | Lower rounded entrance projection below the facade, with a small blue-grey metal hood about 6 m up | fixed: use a shallow curved porch mass beneath the gable |
| North transept | Part of named shell | Short transverse arm between the tower shoulders, with a half-round gable and blue-grey roof about 16.8 m | fixed: build the northwest-facing arm with its own barrel |
| South transept | Part of named shell | Corresponding southeast-facing short arm, with a semicircular gable and blue-grey roof about 16.8 m | fixed: build the matching southeast barrel |
| East arm and sanctuary apse | East bulge of named shell | Dark blue-grey roof facing the apse. The lower rounded sanctuary end projects beyond the taller end wall. Trees hide the bottom | fixed: continue the east barrel behind a stepped, round-ended apse with a lower half-dome roof |
| Crossing and drum | Coarse 17, 19 and 26 m bands under centre | Blue-grey sloping shoulders rise into a pale octagonal drum. One tall arched register reads above the crossing, with its cap line near 28 m | fixed: carry the crossing roof to 18.3 m and taper the 9 m-wide drum slightly at its top |
| Central onion and finial | Coarse top LoD2 band around 35 m | Approximately 10.7 m wide. Shoulders swell out from the neck, then pull in to a narrow gold finial above a blue-green bulb, roughly 36–37 m overall | fixed: keep blue-green patina on all five bulbs and gold on the crosses. Lengthen the swept neck while keeping the central cross just over 37 m |
| Northwest liturgical corner tower | Shared north-west shoulder of named shell | West bell-tower drum over the northwest shoulder, about 2 m radius and one tall register. Patinated onion with a narrow gold cross | fixed: shoulder roof, stockier octagonal drum, blue-green onion and cross to about 27 m |
| Southwest liturgical corner tower | Shared south-west shoulder of named shell | Matching western bell-tower drum south of the porch axis. Blue-green onion and cross | fixed: mirror the west pair's footprint and height across the porch axis |
| Northeast liturgical corner tower | Shared north-east shoulder of named shell | Set back toward the apse and smaller-looking in the orbit. A tall pale drum with a blue-green onion and cross | fixed: match the setback and use a slightly smaller roof than the west pair |
| Southeast liturgical corner tower | Shared south-east shoulder of named shell | Matching setback toward the apse. Blue-green onion on a pale drum above the south roof and an independent cross | fixed: match its northeast partner's stepped shoulder, drum and crown |
| Part at 595, −2321 | h 17.5 m, LoD2 levels at 7 and 18 m, 20 corners, 70 × 17 m | Long multi-storey pale block with a broad grey roof across the garden lane | not ours: freestanding northwest block |
| Part at 688, −2299 | h 4.5 m, OSM only, 6 corners, 4 × 3 m | Small structure east of the grounds. Tree cover and the view edge obscure its profile | not ours: separate mapped part beyond the cathedral footprint |
| Part at 595, −2300 | h 4.3 m, OSM only, 6 corners, 24 × 8 m | Low roof west of the forecourt, with a separate footprint | not ours: west-side low building |
| Part at 605, −2301 | h 4.3 m, OSM only, 7 corners, 10 × 3 m | Narrow low outline by the west-side structures, partly masked by trees | not ours: separate west-side mapped part |

Local plan uses u toward the apse and v toward the southeast transept. The
four small drums sit 8.4–8.75 m off each axis. The crossing is at u/v 0/0, the
west gable is at u −15.55 m, the porch reaches u −16.8 m, the east apse reaches
about u +16 m, and the transept ends
are about 14 m from the crossing. The heights are review estimates.

## 3. Facade

The four 3D face images establish the facade bay patterns.
Mapillary photos in `refs/sobor_magdaleny/photos/` corroborate the southeast
base and the small dome colours. Use `kit_front_out` and
`kit_rhythm` on each exposed wall run. The lists read from left to right as
seen facing the elevation, with negative units marking blind wall or piers.

| Elevation | Counted rhythm and storeys |
| --- | --- |
| West approach, face058 | The barrel gable has paired tall arches `[-1, 1, 1, -1]` above the single broad arched portal `[-1, 2, -1]`. Each flanking tower has one narrow lower arched bay `[-1, 1, -1]`. |
| North transept, face148 | The broad gable has two close vertical openings `[-1, 1, 1, -1]` with a single lower narrow arched opening on each returned shoulder `[-1, 1, -1]`. |
| South transept, face328 | Pair the narrow central openings `[-1, 1, 1, -1]` beneath the round gable and use one narrow opening on each tower shoulder `[-1, 1, -1]`. The trees mask parts of the lower register. |
| East sanctuary, face238 | The rounded apse interrupts the centre. Use a wider blind end bay between the two narrow visible reveals `[1, -2, 1]`, with a single narrow bay on each returned shoulder. Avoid copying a street window grid across the curved face. |
| Drums | Eight arched bays, one per facet, in a single tall central register. Each small drum has two outward arched bays and two corresponding inward bays. Two zigzag peaks cross each central drum facet above the arches. |

The main arched pairs start at 5.5 m, the crossing register at 19.9 m
and the four side drum registers at 16.1 m. Use
`kit_tenement_window(Head.ARCH)` on the axial pairs, six lower shoulder bays
and all drum arches. Use dressed `kit_casement`s on the four less exposed
east return and apse bays. The rounded arch mouldings frame the barrel
ends. Place the zigzag frieze from 25.55 to 26.65 m, between the main
drum window crowns and the onion shoulder. Use the arched `kit_gateway`
under the west porch, with restrained `kit_lesenes` and `kit_shade`
at the main returns and below the roof lips. Trees obscure the lower apse
in the reference, so the curved flank opening positions are approximate.

## 4. Roof

`refs/sobor_magdaleny/3dtiles/sobor_magdaleny_top.png` shows four blue-grey
barrel ends around the centre, the shorter rounded apse roof and five separate
metal bulbs. The centre is about 2.5 times the width of a small onion. Revolve
a profile with a fitted neck, a convex lower overhang, then an inward sweep
and a narrow tip. Use 24 sides for the centre and 12 for each corner bulb.
Place one thin gold Orthodox cross above each tip. All five bulbs use dark
blue-green patina. The taller profiles pull inward to a long pointed neck,
above stockier corner drums. The main roofs use dark blue-grey metal. The dark spring lines and
pale drum walls make the roofs legible from driving height.

## 5. Colour and material

- Wall: pale warm plaster `#dbc9a4`, shared `M_STONE`.
- Accent: muted dark red-brown `#775b4f` on the plinth and masonry trim, shared `M_STONE`.
- Window frame: dark walnut `#403631`, with cool subdued glazing `#3b464e` in `M_PANE`.
- Barrel and apse metal: dark blue-grey `#45545e`. All onions: dark
  blue-green `#3b6266`. Crosses: gold `#c6a357`. Roofs and crosses use
  the shared `M_STONE` surface.

## 6. Ground

The broad front steps rise off the west paved approach, with a low masonry
base beneath iron garden railings. Street photos show the iron line continuing
toward Targowa. Preserve the garden and paths as map features. The facade kit
has a wall-opening gateway and no standalone kit part for the garden gate and
its matching iron fence. Three broad masonry treads carry the entrance down to the west approach.

## 7. Night and hours

Night check: no night photo (image hosts deny local downloads), family default

Family: floodlit stone

Profile: public_dark

Two reference listings describe a warm outdoor wash. [NWR night ride](https://nwr.bike/Night-Patrol-Warszawa-po-zmroku)
and [Dissolve cathedral exterior](https://dissolve.com/stock-photo/1869-Metropolitan-Cathedral-Saint-Mary-Magdalene-Orthodox-church-royalty-free-image/101-D4688-57-006).
Closing time for the exterior lights is unverified. Use the church family
default schedule. Keep the ordinary nave and drum windows quiet after hours.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | west entrance and pale exterior walls, catching the drum masonry | soft warm amber | all night | kit_flood(FLOOD_WARM) |

By day and in rain: Low western sun warms the porch front and upper drum.
Arched glass takes subdued blue sky. In rain the wet approach stays dark
below the warm walls, with brighter highlights under nearby street lamps.

## 8. Detail level and budget

L2 triangle budget 2950. The Phase 2 facade plan allows 2080 triangles
for massing, gable mouldings, the zigzag and front steps. The calculator
uses a nominal 20-triangle window and the site mesh check measures the
actual arch styles. The cap stays at the Phase 1 figure.

```sh
python3 -I tools/facade_budget.py tenement_window:36 casement_dressed:4 gateway:1 lesenes:1:11 shade:17 --base=2080 --budget=2950
```

Review the turntable, top and orbit comparison, and driving-zoom closeups
in day, dusk, night and dead of night.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | cross-plan prism and plinth | roughly 32 × 28 m oriented, 11.2 m spring height | cathedral footprint | M_STONE plaster and brown stone | low cross-plan mass |
| porch | projecting curved entrance hood | about 6 m wide and 6 m high | west axis | M_STONE plaster and blue-grey metal | lower entrance volume |
| barrels | four half-round roofs | about 10–12 m wide, ridge around 17 m | axial ends | M_STONE blue-grey metal | short round gables facing out |
| apse | round-ended wall and half-dome | 5 m east projection, top around 14 m | east end | M_STONE plaster and blue-grey metal | lower sanctuary butt |
| crossing | hipped shoulder and octagonal drum | roof to 18.3 m, drum to about 28 m | crossing | M_STONE plaster and blue-grey metal | tall central drum |
| towers | four roof shoulders and octagonal drums | drum feet around 15 m, caps around 22 m | four corners | M_STONE plaster and blue-grey metal | western belfry pair and east counterparts |
| onions | five lathes with finials and crosses | central 10.7 m diameter, corner bulbs about 4 m | on the drums | M_STONE patinated blue-green and gold crosses | five crowns |
| arches | kit_tenement_window Head.ARCH and kit_casements | tall nave openings and smaller drum recesses | front rhythms and drum faces | M_STONE and M_PANE | arched register |
| frieze | stepped chevron band | two peaks per drum facet | under the central onion | M_STONE red-brown trim | zigzag above the arched register |
| steps | three broad masonry treads | 6 m wide, 0.6 m total rise | west approach | M_STONE worn grey stone `#a49f96` | entrance base |
| portal | kit_gateway arched with shade | one broad doorway under the porch | west approach | M_STONE dark timber and trim | shadow at the entrance |
| wash | kit_flood FLOOD_WARM | whole masonry surface | cathedral walls | shared floodlit M_STONE | warm diffuse night light |

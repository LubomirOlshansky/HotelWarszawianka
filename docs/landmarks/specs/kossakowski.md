# Pałac Kossakowskich, Nowy Świat 19 (with the Pijalnia front)

Site `kossakowski`, Nowy Świat 19, game (-281, 188), west side of the street, facing east-north-east.
Rebuilt 2026-12-22 (F: "the Pijalnia looks a bit odd"): the first build had no night photo and a bus
stood in front of the ground floor in its only street view. The street face below is read from
street panoramas of June to September 2026, by day and at dusk (house number 19 is on the pier beside the gateway).
Requested for the late-night rainy reel: the house must read in a shot that turns from the palm
onto Nowy Świat, with its bar front lit.

## 1. Identity

Long white neoclassical front on the west side of Nowy Świat, 42 m on the street, running
north-north-west to south-south-east, one step north of Nowy Świat 15/17. Five features:
a heavily rusticated ground floor with shops; a first floor of tall windows under small
triangular and segmental hoods with pilasters between them; a plain second floor with
smaller windows under a deep modillion cornice and a stone balustrade carrying a row of
standing statues; a taller end pavilion at each end with its own hipped roof; a deep
low-arched gateway passage in the third bay from the south, matched by the kebab house's arch
in the ninth, and an iron balcony over the middle bay and over each end tower's shop.

## 2. Massing

3D check: refs/ns19/3dtiles/ns19_top.png 2026-12-22

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace main range | `Pałac Kossakowskich`, 648 m², 21 corners, 22 × 42 m, 10.9 m OSM tag, LoD2 roof levels 15 m (51 m²), 17 m (354 m²), 19 m (212 m²) | One long range along the street, about 15 m deep from the street face to the court, three floors over the ground floor level, a low pitched and flat-topped roof behind the balustrade, ridge about 17 m | fixed: OSM tag 10.9 m is about 6 m too low; take eave 14.5 m and ridge 17 m from LoD2 |
| North pavilion | part of the same ring, z 167 to 178 | One bay wide (4.7 m), one full storey over the main cornice with three square windows under blind round heads, hipped roof, top about 19.6 m | fixed: one bay, not two; attic storey 14.5 to 18.1 m and hip |
| South pavilion | part of the same ring, z 194 to 205, balcony bay | Taller end block, hipped roof top about 19 m, abuts the NS 15/17 wing | fixed: same height as the north pavilion, hip |
| Rear court and wings | the ring's west notches (x −290 to −302, z 170 to 200) | Low rear wings and a service court under trees | match: keep the map and LoD2 rear as is, model only the street wall and the two returns for 8 m |
| Outbuilding | `part at -306, 177`, 100 m², 2.5 m | Low shed behind the north end under trees | not ours: a separate low outbuilding, stays the generic block |
| Nowy Świat 15/17 | site `nowy_swiat15` | Green copper roofs directly south of the palace | not ours: its own site |
| Across the street | 165 m² corner part at (−247, 188) | Separate low block | not ours: another parcel across the street, dressed by the generic block |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Nowy Świat | 90 | refs/ns19/full/857177497413458.jpg (dusk), refs/ns19/full/998699079596170.jpg (dusk), refs/ns19/full/952988757496375.jpg, refs/ns19/full/1669679830990559.jpg, refs/ns19/full/2307178660135634.jpg (day) | yes | Eleven bays; ground floor of bars in plain rusticated wall, two low arches; first floor tall windows, blind round heads over the middle three and the towers, straight hoods between; four statues on the frieze of the middle three bays; second floor with straight hoods; modillion cornice, balustrade with urns, end towers |
| north | Nowy Świat north return | 0 | refs/ns19/streetview/j9rFOToqtb-tHqNg8gU3Nw_h315.jpg | no | The north pavilion's side wall, plain cream wall with two storeys of small windows and the hipped roof |
| south | Party wall at Nowy Świat 15/17 | 180 | none (party wall against the NS 15/17 wing, only the roof shoulder and one plain wall are ever seen) | no | Plain plastered wall above the neighbour's roof |
| west | Rear court | 270 | none (rear court is behind the block and under trees, not seen from a street) | no | Plain plaster wall |

Street face: 11 bays, `kit_rhythm` `[1.35, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.35]` (the towers 4.7 m, the rest
3.48 m). Stone plinth to 0.6 m, rustication to 4.6 m, string course. First-floor windows 2.35 m tall from
5.75 m, a pilaster with a capital on every pier, frieze and ledge at 9.3 m. Second-floor windows 1.6 m tall
from 10.15 m. Cornice at 14 m with modillions, balustrade 1 m high with an urn on each of its 8 piers.
Four standing figures on the ledge, on the piers of the middle three bays only. Quoins on the towers.
Iron balconies one bay wide over bays 1, 6 and 11.

Ground floor, from south to north:

| bay | real (2026) | ours |
| --- | --- | --- |
| 1 (tower) | dark shop | dark shop |
| 2 | cocktail bar, pink and blue script neon | KOZY I GORYLE, pink and blue letters |
| 3 | low-arched gateway with a lamp | open passage, 3.2 m wide, arch top 3.75 m |
| 4, 5 | the Pijalnia's windows: blue tube round the glass, blue light box in the head, warm bulbs on the wall, amber room with framed papers and guests | the same |
| 6 | its door, small white-blue letters over it, under the middle balcony | PIJALNIA / WÓDKI I PIANY |
| 7 | shisha lounge window: amber letters, violet glass, neon script | MEZALIANS |
| 8 | the lounge's black glass door with teal and magenta light | the same |
| 9 | kebab house in the second low arch, black fascia, row of white bulbs | KEBAB KSIĄŻĘ |
| 10, 11 (tower) | its windows, frosted below, bulbs in the head | the same |

The sign letters are larger than life (PIJALNIA 0.6 m high, the real ones about 0.4 m) so that they
read at the driving zoom.

## 4. Roof

Top view `refs/ns19/3dtiles/ns19_top.png`, orbit `ns19_h090.png`: two end pavilions with wide hipped
roofs (silver-grey zinc, a small ridge each, a skylight on the south one), between them a long flat
low-pitch roof behind the balustrade with a few skylights and brick chimneys. Eaves 14.5 m, ridge of
the range 17 m, pavilion ridges 19.6 m, pavilion eave 18.1 m.

## 5. Colour and material

White plaster `#ece9e2`, rusticated base `#dedad1`, plinth `#b3aca0`, trim `#e2ded5`, statues
`#bdb6a8`, window frames `#f4f2ed` with dark glass `#46535a`, shop joinery `#26282b`, roofs silver zinc
`#9ea6a9`, iron `#2e2c2b`.

## 6. Ground

Raised pavement kerb as the map already has. The gateway is walkable (open void) and collides at the
back. Collide the full street wall, shops are not enterable.

## 7. Night and hours

Night check: refs/ns19/full/998699079596170.jpg and refs/ns19/full/857177497413458.jpg 2026-12-22 (dusk, July 2026)

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the rooms behind the Pijalnia's glass (bays 4 to 6), the lounge (7), the kebab house (9 to 11) | amber #80581f, violet #3f1a6e, warm white #7c6440 (times 2.4 at night) | dusk to dawn (the bar is open 24 h) | `_kquad` in M_NIGHT_LAMP over closed shop glass |
| letters | PIJALNIA / WÓDKI I PIANY over the door, KOZY I GORYLE, MEZALIANS, KEBAB KSIĄŻĘ | white-blue #6ea6ea, pink, blue, amber, cream | dusk to dawn | `kit_letters` in M_LAMP |
| edges | the blue tube round the Pijalnia's two windows, the strings of warm and white bulbs | #1f7dff, #ffb45a, #e8e6dc | dusk to dawn | `_kquad` in M_NIGHT_LAMP |

Upstairs is dark after hours (offices) but for two windows. The walls are not floodlit: the street lamps'
wash on this front is halved (`KOS_WASH_DROP`), so the plaster stays grey and the colour comes from the neon.

By day and in rain: the front faces east-north-east and stands in shade from noon, so the white trim and the
balustrade carry it; in rain the pavement mirrors the blue tubes, the amber rooms and the violet pane.

## 8. Detail level and budget

L2, budget 3000 triangles (2644 used). Shared building surface and the facade kit's lean parts only; no new
material, light or MultiMesh.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | prism of the mapped street ring, extruded | 42 × 15 × 14.5 m | Nowy Świat west side | white plaster | main wall to the cornice |
| pavilion_n | prism with hipped roof | 4.7 × 14.5 m, 18.1 m eave, 19.6 m ridge | north end | white plaster, zinc | end tower, three attic windows under blind round heads |
| pavilion_s | prism with hipped roof | 4.7 × 14.5 m, 18.1 m eave, 19.6 m ridge | south end | white plaster, zinc | the same, with a skylight |
| roof | low pitch and flat behind balustrade | 31 × 15 m | over the range | silver zinc | skylights, two chimneys |
| base | plinth and rustication bands | 42 × 4.6 m | ground floor | pale plaster | shop bays, two arches |
| windows | kit_casement, kit_tenement_window | 11 + 11 | first and second floors | white frames, dark glass | tall first, short second |
| heads | half-round fans, Head.HOOD | 5 + 6 | over first-floor windows | pale stone | blind round heads in the middle and on the towers |
| cornice | kit_cornice, balustrade boxes, urns | 42 m | at 14 m | pale stone | modillions, eight urns |
| statues | frustum figures | 4 × 1.7 m | on the frieze, middle three bays | grey stone | robe, shoulders, head |
| balconies | kit_balcony_run SCREEN | 3 × 3 m | bays 1, 6, 11, first floor | iron | dense ironwork |
| gateway | low round arch | 3.2 × 3.75 m, 12 m deep | bay 3 | pale plaster | open passage |
| pijalnia | _kos_pijalnia | 10.4 m | bays 4 to 6 | glass, neon | tubes, light boxes, bulbs, guests, name over the door |
| neighbours | _kos_shops | bays 2, 7 to 11 | ground floor | glass, neon | cocktail bar, shisha lounge, kebab house |

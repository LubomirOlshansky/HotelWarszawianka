# Pałac Kossakowskich, Nowy Świat 19 (with the Pijalnia front)

Site `kossakowski` (today a kept LoD2 skin, `SKINS` in `landmarks/shared.gd`; the build replaces it).
Requested for the late-night rainy reel: the house must read in a shot that turns from the palm
onto Nowy Świat, with its bar front lit.

## 1. Identity

Long white neoclassical front on the west side of Nowy Świat, 42 m on the street, running
north-north-west to south-south-east, one step north of Nowy Świat 15/17. Five features:
a heavily rusticated ground floor with shops; a first floor of tall windows under small
triangular and segmental hoods with pilasters between them; a plain second floor with
smaller windows under a deep modillion cornice and a stone balustrade carrying a row of
standing statues; a taller end pavilion at each end with its own hipped roof; a deep
round-headed gateway passage near the south end and one projecting iron balcony over the
door of the south pavilion.

## 2. Massing

3D check: refs/ns19/3dtiles/ns19_top.png 2026-12-18

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace main range | `Pałac Kossakowskich`, 648 m², 21 corners, 22 × 42 m, 10.9 m OSM tag, LoD2 roof levels 15 m (51 m²), 17 m (354 m²), 19 m (212 m²) | One long range along the street, about 15 m deep from the street face to the court, three floors over the ground floor level, a low pitched and flat-topped roof behind the balustrade, ridge about 17 m | fixed: OSM tag 10.9 m is about 6 m too low; take eave 14.5 m and ridge 17 m from LoD2 |
| North pavilion | part of the same ring, z 167 to 178 | One floor taller than the range, wide hipped roof with a small ridge, top about 19 m, projects 0.4 m | fixed: add the extra attic floor and hip |
| South pavilion | part of the same ring, z 194 to 205, balcony bay | Taller end block, hipped roof top about 19 m, abuts the NS 15/17 wing | fixed: same height as the north pavilion, hip |
| Rear court and wings | the ring's west notches (x −290 to −302, z 170 to 200) | Low rear wings and a service court under trees | match: keep the map and LoD2 rear as is, model only the street wall and the two returns for 8 m |
| Outbuilding | `part at -306, 177`, 100 m², 2.5 m | Low shed behind the north end under trees | not ours: a separate low outbuilding, stays the generic block |
| Nowy Świat 15/17 | site `nowy_swiat15` | Green copper roofs directly south of the palace | not ours: its own site |
| Across the street | 165 m² corner part at (−247, 188) | Separate low block | not ours: another parcel across the street, dressed by the generic block |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Nowy Świat | 90 | refs/ns19/streetview/j9rFOToqtb-tHqNg8gU3Nw_h270.jpg, refs/ns19/streetview/j9rFOToqtb-tHqNg8gU3Nw_h225.jpg, refs/ns19/streetview/j9rFOToqtb-tHqNg8gU3Nw_h315.jpg | yes | Rusticated ground floor with seven shop bays, a gateway arch, a door under the iron balcony; first floor tall windows with hoods; second floor short windows; modillion cornice, balustrade with statues, taller end pavilions |
| north | Nowy Świat north return | 0 | refs/ns19/streetview/j9rFOToqtb-tHqNg8gU3Nw_h315.jpg | no | The north pavilion's side wall, plain cream wall with two storeys of small windows and the hipped roof |
| south | Party wall at Nowy Świat 15/17 | 180 | none (party wall against the NS 15/17 wing, only the roof shoulder and one plain wall are ever seen) | no | Plain plastered wall above the neighbour's roof |
| west | Rear court | 270 | none (rear court is behind the block and under trees, not seen from a street) | no | Plain plaster wall |

Street face: 12 bays of about 3.5 m (`kit_rhythm` `[1,1,1,1,1,1,1,1,1,1,1,1]`), the pavilion bays at
each end 0.4 m proud. Ground floor rustication to 4.6 m (horizontal grooves every 0.55 m).
First-floor windows 1.9 m tall from 5.4 m with a hood on every second bay (alternating triangular and
segmental, from the photo). Second-floor windows 1.4 m tall from 10.0 m. Pilasters between bays on the
first floor. Cornice at 14.5 m, modillions, balustrade 1.1 m high with 22 small statues (simple
figures on 0.5 m plinths, one per bay pair). Iron balcony run over the south pavilion door, 3 bays wide
at first-floor sill level. Gateway: 3.2 m wide, 3.6 m to the spring, round-headed, a dark void deep 12 m
(passage under the range), at the second bay from the south end.

Ground floor shops, from south to north (all on the street face): bay 1 glass shop with a blue-lit
display; bay 2 the gateway; bay 3 wall; bays 4 and 5 the **PIJALNIA** shop, two wide display panes with
a white-on-blue fascia and a lit sign; bay 6 a dark door; bay 7 the door under the balcony; bays 8 and 9
a café with a small awning; bays 10 to 12 shop glass and the entrance of the north pavilion.

## 4. Roof

Top view `refs/ns19/3dtiles/ns19_top.png`, orbit `ns19_h090.png`: two end pavilions with wide hipped
roofs (silver-grey zinc, a small ridge each, a skylight on the south one), between them a long flat
low-pitch roof behind the balustrade with a few skylights and brick chimneys. Eaves 14.5 m, ridge of
the range 17 m, pavilion ridges 19 m, pavilion eave 16.5 m.

## 5. Colour and material

Warm white plaster `#ede6d2`, rusticated base slightly darker `#d9d0b8`, window frames white `#f2efe6`
with dark glass `#46535a`, statues and balustrade pale stone `#e6dfcb`, roofs silver zinc `#9ea6a9`,
iron balcony `#2e2c2b`. Three colours: wall, trim, glass.

## 6. Ground

Raised pavement kerb as the map already has. The gateway is walkable (open void) and collides at the
back. Collide the full street wall, shops are not enterable.

## 7. Night and hours

Night check: no night photo (Street View is day only, no night photo of the house was found), family default

Family: screens and shop glass

Profile: palace_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the two PIJALNIA display panes and the lit fascia over them, plus the café panes in bays 8 and 9 | warm honey #FFD088, the Pijalnia sign white-blue #CFE6FF | dusk to dawn (the bar is open 24 h) | `kit_display_window` warm preset, neon sign word via `neon_signs.gd` LANDMARK_WORDS |
| flood | none | none | none | none |
| letters | fascia over bays 4 and 5 reads PIJALNIA WÓDKI I PIANY (parody of the real chain; the real name goes into `brand_denylist.json`) | white-blue neon on dark blue | dusk to dawn | `neon_signs.gd` words PIJALNIA, WÓDKI, I, PIANY |

By day and in rain: the white plaster takes the low sun and a warm side light on the pilasters; in rain the
wet cobbled pavement mirrors the two warm display panes and the blue sign.

## 8. Detail level and budget

L2, budget 3000 triangles. Shared building surface and the facade kit's lean parts only (kit_casements, kit_rhythm,
kit_balcony_run, kit_ledge, kit_cornice_ring, kit_display_window, kit_front_out). Statues are 6-sided
frustums, 22 of them, about 90 triangles in all. One new material is not allowed.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | prism of the mapped street ring, extruded | 42 × 15 × 14.5 m | Nowy Świat west side | white plaster | main wall to the cornice |
| pavilion_n | prism with hipped roof | 11 × 15 × 16.5 m eave, 19 m ridge | north end | white plaster, zinc | taller end block |
| pavilion_s | prism with hipped roof | 11 × 15 × 16.5 m eave, 19 m ridge | south end | white plaster, zinc | taller end block with balcony bay |
| roof | low pitch and flat behind balustrade | 42 × 15 m | over the range | silver zinc | skylights, two chimneys |
| base | rustication bands | 42 × 4.6 m | ground floor | darker plaster | shop bays, gateway, door |
| windows | kit_casements | 12 + 12 | first and second floors | white frames, dark glass | tall first, short second |
| hoods | kit_ledge pairs | 12 | over first-floor windows | pale stone | alternating pediment shapes |
| cornice | kit_cornice_ring | 42 m | at 14.5 m | pale stone | modillions, balustrade |
| statues | frustum figures | 22 × 1.4 m | on the balustrade | pale stone | silhouette against the sky |
| balcony | kit_balcony_run IRON | 10 m | south pavilion first floor | iron | open rail |
| gateway | round-headed void | 3.2 × 3.6 m, 12 m deep | bay 2 | dark void | night dark |
| pijalnia | kit_display_window + neon words | 7 m | bays 4 and 5 | glass, neon | lit sign, lit panes |

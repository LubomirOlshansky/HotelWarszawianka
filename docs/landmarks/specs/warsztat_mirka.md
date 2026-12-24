# Warsztat u Mirka (Emilii Plater): spec

Site key `warsztat_mirka` in `game/scripts/landmarks/mirek.gd` (`_find_warsztat_mirka`,
`_build_warsztat_mirka`); the game side (the platform, the question, the car screen) in `garage.gd` and
`garage_card.gd`. First built 2026-11-24 on Grzybowska; rebuilt 2026-12-22 on Emilii Plater from F's ask
("the empty lot by the stop, between the two high-rises: a really awesome garage, cars standing beside it,
lifts; you drive in and do the upgrades"). An **invented** business on a real plot: no photo of a real
building to match. The plot is the slab of the pavilion taken down between InterContinental and the Warsaw
Financial Center, 68 x 26 m, empty behind a hoarding (Google's 3D view; Street View, June 2026).

## 1. Identity

What makes it read, in order:

1. **The car tower**: 30 m, two cars on every one of eight open floors, a lit lift shaft with a car on its
   way up, U MIRKA round the crown and the maps' spanner on top. The third high-rise between two real ones.
2. **The drive-in bay**: a hazard-striped portal with WARSZTAT U MIRKA, four steel ribs with pink and cyan
   tubes, no roof (the follow camera looks in), a lift platform on a lit blue ring, a wall of tools.
3. **The hall**: three open doors, a car up on a lift in each; CHIP TUNING on the fascia; **ZROBI SIĘ!** and a
   cream hatchback on the roof.
4. **The lot**: four cars for sale under KOMIS; the Bawarka in its oil (OLEJ DO BAWARKI), a stripped car, an
   office of two containers. Five customers' cars wait before the hall.

## 2. Massing

The frame (mirek.gd WM_O, WM_A): u along Emilii Plater's southbound carriageway (north to south), v away
from it into the plot (west); WM_O is the carriageway's middle at -1449.2, 102.45.

| Thing | u | v | Height |
| --- | --- | --- | --- |
| Site (zone, no trees, no parked cars) | -33.6 .. 33.6 | 22.4 .. 48.5 | |
| Ground opened in the hoarding (site_free) | -34.6 .. 34.6 | 21.8 .. 49.4 | |
| Car tower | -33 .. -22 | 36.6 .. 47.6 | floors to 25.9 m, crown 29.3, disc 35 |
| Hall | -21 .. 5 | 34 .. 48 | 6.6 m |
| Drive-in bay | 6 .. 18 | 31 .. 48 | ribs 6.4 m, portal 8.4 |
| Lift platform (WM_PAD, garage.gd SPOT) | 12 | 41 | ring radius 3.7 |
| Cars for sale (WM_SALE) | 21.6, 25.2, 28.8, 32 | 27 | |
| Way out and return of a test drive (WM_WAY_OUT) | 12 | 26 | |
| Roadside sign | -30.6 | 22.9 .. 30.7 | board 6.2 to 10.7 m |
| Office | 26.4 .. 32.4 | 44.9 .. 47.4 | 5.2 m |

## 3. Facade, base to top

An invented building has no photo (`tools/check_spec.py` INVENTED); `shows` is what is built.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| front (east) | Emilii Plater | 90 | none (invented building) | yes | the tower's open floors, the hall's four doors, the portal and the bay, the lot |
| south | Śliska and InterContinental | 0 | none (invented building) | yes | the lot, the bay's ribs from the side, the tower over the hall's roof |
| north | Pańska and the Financial Center | 180 | none (invented building) | no | the tower's side with its lit floors, the hall's end under it |
| back (west) | the slab of flats | 270 | none (invented building) | no | ribbed cladding, the tower's core, U MIRKA on the crown |

The hall's doors stand in hazard posts; one is a tagged grey shutter, three are open in blue LED frames.

## 4. Roof

The hall: dark grey, a chequered front parapet, two yellow racing stripes, the maps' spanner 7 m across, the
roof car and its board. The tower: a dark crown with the spanner disc upright on it. The bay has none.

## 5. Colour and material

Graphite cladding and ribs, hazard yellow and black, black boards, concrete #6a6b6d. Lights (M_LAMP): the
garage blue #5aa0ff, pink, cyan, warm white. Everything is the city's building surface: +0 draw calls; the
words are the landmark neon MultiMesh's (neon_signs.gd LANDMARK_WORDS), night only.

## 6. Ground

Concrete draped over the plot, which rises about half a metre from the street. Solid: the hall, the tower, the
pylons, the ribs' legs, the lift's four posts, the tool wall, every car, the office, the signs' posts. Free to
drive: the apron and the bay (6.4 m between the lift's posts). The hoarding is taken out (site_free).

## 7. Night and hours

Night check: no night photo (invented building), the genre: a lit workshop under neon.
Family: neon and letters
Profile: industrial (no ordinary windows; the light is the open doors, the floors and the signs)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the portal, the crown's four sides, the fascia, the roof board, the lot, both faces of the sign | pink, yellow, cyan | all night | neon_signs.gd LANDMARK_WORDS |
| edges | the tower's floors, the doors' frames, the fascia, the platform's ring, the chevrons | garage blue | all night | M_LAMP strips |
| edges | the bay's ribs, the tower's shaft | pink and cyan | all night | M_LAMP strips |
| lobby | behind the hall's open doors, the back of each floor | warm white | all night | M_LAMP strips |
| flood | two masts over the forecourt: the concrete, the cars, the walls from below | warm, the walls cool white | all night | M_LAMP heads, M_STONE_LIT, kit_flood |

By day and in rain: the boards and the lit edges keep their colour in the sun; at night the wet apron
carries the pink portal and the blue chevrons.

## 8. Detail level and budget

L3. About 9,000 triangles (measured 9,013 on 2026-12-22; a third is the tower's seventeen cars), budget
10,800 (`check_mesh_quality.gd`; exception: a whole yard with a tower and thirty cars on one plot), +0 draw calls.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tower | core, four posts, eight slabs, crown | 11 x 11 x 29.3 m | u -33..-22 | steel, blue edges | cars on every floor |
| shaft | two posts with tubes, a platform | 3 m wide | the tower's front middle | cyan M_LAMP | a car on its way up |
| hall | wall boxes, lintels, ribs | 26 x 14 x 6.6 m | u -21..5 | graphite | three lit doors |
| lifts | two-post lifts with cars | 3.7 m cars, 1.63 m up | behind each open door | yellow posts | blue, stripped, orange |
| portal | two pylons, a board, the spanner disc | 12 x 8.4 m | v 31 | black, hazard, pink neon | the way in |
| ribs | four frames with tubes | 12 x 6.4 m | v 34.4 to 44.6 | steel, pink and cyan | the neon tunnel |
| platform | ring, plate, runways, four posts | 7.4 m across | u 12, v 41 | blue M_LAMP, steel | where Mirek asks |
| tool_wall | board of tools, three chests, tyres | 12 x 5.4 m | v 47.5 | red chests | the end of the bay |
| lot | two supercars, the Porsza, a gold hatchback, price boards, KOMIS | 14 m | v 27 | lime, red, orange, gold | cars for sale |
| yard | the Bawarka, the stripped car, drums, tyres, two containers | 14 x 10 m | v 37 to 47 | dark blue, primer, blue and pink | the memes |
| guests | five hatchbacks, four with underglow | 3.7 m | u -19..-1.4, v 27.6 | mixed | customers waiting |
| totem | two hazard posts, a board, the disc | 7.8 x 4.5 m board | u -30.6 | black, blue M_LAMP | read along the street |

# Muzeum Powstania Warszawskiego: spec

Site key `mpw` in `game/scripts/landmarks.gd` (`_find_mpw`, `_build_mpw` and the `_mpw_*`
helpers). Written 2026-11-02 from F's Mac photo pass: `refs/mpw/` (gitignored) holds 25 Wikimedia
Commons photos (SOURCES.md: authors and licences), the GUGiK orthophoto (0.085 m/px) and
REPORT.md / PARTS.md in game coordinates. Heights from photos and LoD2 (the halls 12-20 m, the
tower's square at x -2905..-2898, z 191..199). It replaces LoD2's and OSM's blocks for the
museum, the office block, the gatehouse, the KASA pavilion, the Tobruk (mapped as a 14 m box)
and four 4 m "buildings" on the line of the Wall of Remembrance.

## 1. Identity

1. **The tram power station of 1904-1908** (OSM "Elektrownia Tramwajów Miejskich"), the Warsaw
   Rising Museum since 2004: orange-red Romanesque-revival brick on Przyokopowa, round arches,
   cream attics and frieze.
2. **The observation tower** at the halls' south-east corner: an open stair frame with a concrete
   wedge on the east carrying the white Kotwica. A grey steel platform, open rails and a glazed
   cabin sit at 28-31.5 m below the flag.
3. **The Wall of Remembrance** in Freedom Park: a long, gently curved black granite wall with
   the bell "Monter" in a recess. Four open steel exhibit frames stand along the paved terrace.

Card: "Muzeum Powstania Warszawskiego", PL "Dawna elektrownia tramwajowa z 1908 roku. Wieża z
Kotwicą, a w Parku Wolności Mur Pamięci z nazwiskami poległych." No humour on this card.

## 2. Massing

Frame: u east, v south from the outline's NW corner (-2955.1, 160.4), turned 2.4 degrees with
the west wall (the east edge then sits at u 57.7 all along).

- West leg on Przyokopowa: W1 (north corner block, u -0.8..9.5, v 0..12, brick to 15 m, cream
  attic to 19 m), W2 (the arcade hall, u 0..18, v 12..63.5 plus its white north end u 9.5..18,
  v 4.5..12, 17 m; the hall is brick to 14 m, attic to 15.5 m), W3 (south corner block, u -0.8..18.3, v 63.5..73.5,
  to 15 / 17 m). The corner blocks stand 0.8 m forward of the hall. Of W3 only the street part
  (u -0.8..5.5) is brick; the yard part (u 5.5..18.3, 15.6 m) is white render.
- Low yard wing: v 0.3..4.5, 12.5 m, pale render from u 9.5 to 40.6 and brick from there to 57.7.
- Halls in pale render: M1 (u 18..40.6, v 4.5..23, eaves 12, ridge 16.5), M2 (v 27..44.5,
  ridge 16), E1 (u 40.6..57.7, v 4.5..23, ridge 17), E2 (v 27..45, eaves 11, ridge 15), a cross
  gable between them (v 23..27, ridge 14).
- Tower: u 48.8..55.8, v 32.7..40.7.
- Office block: 22 x 13.2 m at (-2931, 130), turned 14.7 degrees, eaves 12.5 m, hip to 17.9 m.
  Each long face has one central brick projection continuing up into a cross-gable.
- Gatehouse x -2959..-2949.6, z 142.3..148.4; KASA pavilion x -2911.5..-2904.5, z 139.5..151.

3D check: refs/wola_mpw/3dtiles/wola_mpw_top.png 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West leg and halls | -2924, 181: 74 x 58 m, 14.2 m (LoD2) | the long leg under a dark flat roof with a pale light strip, two pairs of grey metal gables, white walls to the court | fixed: white court side and south block, darker roof |
| Tower | in the same outline | open stair frame, concrete wedge, steel deck and glazed roof cabin | fixed: four columns and stepped landings under the deck, with a recessed lift core |
| Office block | -2933, 130: 16 x 22 m, 14.2 m (LoD2) | brick, steep red tile hip, a central cross-gable and two rooflight groups per long slope | fixed: centered cross-gables and cream panels on both long faces |
| Ticket pavilion | -2907, 144: 8 x 11 m, 4.3 m | small gabled house by the memorial wall | match |
| Gatehouse | -2955, 145: 9 x 6 m, 4.3 m | dark gabled roof at the street wall | match |
| Memorial wall | four parts from -2884, 183 to -2871, 211, 4.3 m | one long curved wall along the park path | match: one wall in place of the four |
| Freedom Park exhibits | paved strip inside the wall | four separate steel frames in the aerials and GUGiK ortho | fixed: four grounded frames between z 184 and 211 |
| Tobruk | -2926, 117: 5 x 3 m; -2936, 121: 8 x 4 m | under trees and a tent, not legible | differs: the shell stands at the mapped spot, the 8 x 4 m shed is not built |
| South shed | -2951, 255: 4 x 2 m, 4.3 m | hidden by trees | not ours: the map's own block |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | Przyokopowa | 270 | refs/mpw/14.jpg, refs/mpw/17.jpg | yes | Brick corner blocks with paired arched windows, between them the arcade hall: tall fan windows between piers, small arches below, a cream frieze and attic. |
| North | the entrance court | 180 | refs/wola_mpw/street/map_150001257072352.jpg, refs/wola_mpw/street/map_464352054799132.jpg | yes | Pale render with round-headed windows and blind arches; its east end is brick with tall round arches under slim cream panels. |
| East | Freedom Park | 90 | refs/mpw/8.jpg | no | Two pale gables behind steel grids, the tower's open stair frame beside the Kotwica wedge, and open exhibit frames on the terrace. |
| South | the gravel court | 0 | refs/mpw/5.jpg | yes | The brick corner block and beside it the white four-storey block with four columns of windows and banners. |

- W2 street front: brick piers every 4.6 m (0.6 x 0.3 m); in each of the 11 bays two small
  arched windows (0.84 m, sill 0.8, spring 2.3) under one brick archivolt, a small arch over them
  (sill 4.0, spring 4.8), a tall fan window (2.4 m wide, sill 6.2, spring 9.4); the 4th bay from
  the north blind (a cream arch, no glass); a cream frieze 12.2-13.6 m; the cream attic.
- W1: three floors (sills 1.0 / 5.4 / 9.6) of arched windows, a single and a pair to the street,
  one to the north; the city's arms (cream disc, red centre) at 12.4 m on the street face.
- W3: three narrow windows per floor to the street, one to the south; its white part has four
  storeys of four windows to the south and three to the court. The hall's court wall is white too.
- W2 yard side: four tall windows to the gravel court.
- Low wing: the museum's doors (three, under a cream arch) and five rows of arched windows to the
  yard; its brick end has six tall round arches at the ground under pairs of slim cream panels.
- Halls: the red steel grids (six posts, four rails) on E1's and E2's park gables, a door and
  three small windows in E1's gable, arched windows along the south wall of M2 and E2.
- Office block: brick, four floors of windows, cream panels framing the upper windows on both
  sides of each brick projection, six rooflights flanking each cross-gable.
- Gatehouse: brick, three stepped pinnacles. KASA: three cream blind arches round the door.

## 4. Roof

Flat dark grey `#6c7073` behind the attics on the west leg with a pale light strip on W2;
grey-blue standing-seam metal gables `#8394a0` on the halls; the low wing flat `#55585c`;
the office block's steep hip in brick-red tile `#a8492f`, with one central cross-gable per long
slope and two brick chimneys. The aerials and the mapped facade projections agree on the gable
positions. The gatehouse's gable is dark metal and the KASA's grey metal.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Brick | #b4553f | M_STONE |
| Archivolts | #8a4a3c | M_STONE |
| Attics, frieze, blind arches | #d9cdb5 | M_STONE |
| Halls' render | #cbc5ba | M_STONE |
| Glass | #3a4248 | M_PANE |
| Gable grids | #9a2a25 | M_STONE |
| Tower concrete | #8a8a88 | M_STONE |
| Tower steel, rail and mullions | #5c666b | M_STONE |
| Kotwica | #f2f0ea | M_STONE |
| Light on the platform edge | #bfd8ff | M_LAMP |
| Wall of Remembrance | #3a3b3d | M_STONE |
| Office roof tile | #a8492f | M_STONE |

No new material or draw call (the city's one building surface).

## 6. Ground

Car collision: the museum's outline, the office block, the gatehouse, the KASA, the fence runs
the exhibit posts and the Wall of Remembrance. The frames stand on the paved museum side of the
wall, clear of the path and trees. The brick fence on Przyokopowa (1.2 m wall, cream coping, posts
every 6.5 m with tile caps, black railing to 2.35 m) runs 3 m out from the west wall from z 155
to 235 and from 114 to 142; the black steel gate between z 148 and 155. The Tobruk is a low
concrete shell at OSM's spot (-2926, 117) (*photo check*: the museum's own bunker may stand
elsewhere in the park).

## 7. Night and hours

Night check: refs/mpw/11.jpg 2026-12-26

Family: floodlit stone

Profile: public_dark

The Commons evening photo from Grzybowska shows the street walls and the office block washed from
the ground. Its red light belongs to one event and is not copied: ours is the brick's own colour in
a low warm wash. The cream attics stay dark. The arches, south block and office use `M_PANE` at
rank 0.99 to keep the whole window dark. The three entrance doors have warm panes. The tower has
a blue-white outline and a soft glow in the cabin. Nothing blinks and nothing is lettered.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the brick of the street leg, of the yard wing's end and of the office block | warm, low | dusk to dawn | M_STONE + FLOOD_SOFT |
| flood | the Kotwica on the tower's shaft | warm white | dusk to dawn | M_STONE_LIT |
| edges | outer fascia and upper lip of the tower platform | blue-white #bfd8ff | dusk to dawn | M_LAMP |
| crown | observation tower cabin glazing | soft warm-white | dusk to dawn | M_PANE and M_NIGHT_LAMP |
| lobby | the three doors under the cream arch | warm | evening | M_PANE (PANE_LOBBY) |

By day and in rain: The afternoon sun lights the brick on Przyokopowa and leaves the piers' shadows
in the arcade; the wet cobbles of the court reflect the sky.

## 8. Detail level and budget

L3, 4524 triangles, budget 5429. Shots: from Przyokopowa `--at=-2970,195 --yaw=90`, from
Towarowa over the park `--at=-2843,190 --yaw=270`; `--prebuilt` for the sector path.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| w1 | prism + attic | 10.3 x 12 m, 15 / 19 m | NW corner | M_STONE | 2 massing |
| w2 | prism + attic | 18 x 51.5 m, 14 / 15.5 m | Przyokopowa | M_STONE | 1 identity |
| w3 | prism + attic | 19.1 x 10 m, 15 / 17 m | SW corner | M_STONE | 2 massing |
| piers | 11 boxes | 0.6 x 0.3 x 14 m | W2 front, 4.6 m pitch | M_STONE | 3 facade |
| fan windows | arched panels | 2.4 m, sill 6.2 | W2 front, 10 + 1 blind | M_PANE | 1 identity |
| small arches | arched panels | 0.84 m in pairs | W2 ground floor | M_PANE | 3 facade |
| frieze | panel | 1.4 m | W2 front, 12.2 m | M_STONE | 3 facade |
| corner windows | arched panels | 1.1 / 0.9 m | W1, W3 | M_PANE | 3 facade |
| arms | two discs | r 0.8 / 0.5 | W1 street face, 12.4 m | M_STONE | 3 facade |
| low wing | prisms | 31.1 and 17.1 x 4.2 x 12.5 m | yard side | M_STONE | 2 massing |
| doors | arched panels | 3 x 1.4 m | low wing, u 12.4-16.6 | M_PANE | 6 ground |
| halls | prisms + gables | eaves 11-12, ridges 14-17 | behind W2 | M_STONE | 4 roof |
| grids | beams | 6 posts + 4 rails | E1, E2 east gables | M_STONE | 3 facade |
| tower frame | four columns, open landings and stair flights | 7 x 8 m, landings every 2.7 m | halls' SE corner | M_STONE | 1 identity |
| lift core | prism | 1.9 x 5.3 m to 27.55 m | recessed behind the stairs | M_STONE | 1 identity |
| wedge | frustum | 7 m wide, 0 to 1.5 m out | shaft's east face, 12-27.5 m | M_STONE | 1 identity |
| kotwica | 9 strokes | 5.5 x 3.9 m | on the wedge, 20 m | M_STONE | 1 identity |
| platform | slab and open rail | 10.35 x 9.45 m | 28 m | M_STONE | 1 identity |
| cabin | glazed bays under a steel roof | 4.7 x 4.7 x 3.5 m | on the platform | M_STONE, M_PANE | 1 identity |
| platform light | continuous edge strip | 0.13 m upper lip | on the outside of the platform | M_LAMP | 7 night |
| flag | pole + 2 quads | 4.5 m, 2.5 x 1.6 m | cabin roof | M_STONE | 1 identity |
| office | prism, hip and two cross-gables | 22 x 13.2 m, 12.5 / 17.9 m | (-2931, 130) | M_STONE | 2 massing |
| office panels | cream panels | 1.64 x 4.9 m | around upper windows flanking the gables | M_STONE | 3 facade |
| gatehouse | prism + gable + 3 pinnacles | 9.4 x 6.1 m, 6.5 m | at the gate | M_STONE | 6 ground |
| kasa | prism + gable + 3 arches | 7 x 11.5 m, 5.5 m | in the yard | M_STONE | 6 ground |
| fence | low wall, posts, railing | 1.2 / 2.5 m | 3 m off the west wall | M_STONE | 6 ground |
| gate | slab between posts | 6.3 x 2.5 m | z 148-155 | M_STONE | 6 ground |
| tobruk | frustum | r 1.8 m, 0.7 m | (-2926, 117) | M_STONE | 6 ground |
| wall of remembrance | mitred band | 0.6 x 4 m, about 125 m | (-2903, 141) to (-2848, 255) | M_STONE | 1 identity |
| exhibits | four open steel frames and muted panels | 4.4 x 2.3 x 7.1 m each | centres from (-2886.6, 184) to (-2873.4, 211.4) | M_STONE | 6 ground |
| bell | recess + frustum | 1.8 x 2.2 m, bell 0.9 m | (-2873, 204), west face | M_STONE | 1 identity |

F's look check (2026-11-03): the pale bannered wing added (MPW_LOW, three storeys, 12.5 m, banners and flags); W2's arches deeper (wide archivolt, dark reveal, piers 0.6 m out). The platform overhang direction stays provisional.

# Stadion Narodowy · al. Ks. J. Poniatowskiego 1 · (1480.5, −605.1)

North of the avenue on the Praga bank, with the Arka facing northeast and the river sign
opposite. The sign above the arch identifies it in
`refs/nar_sv/streetview/n_dW4BRiRusE2y-w0AIE7A_h241.jpg`.
[Venue address](https://www.orlennarodowy.com.pl/kontakt).
Site `stadium` belongs to `game/scripts/landmarks/praga.gd` and the shared building shader.

## 1. Identity

1. A flared basket of staggered mesh panels, deep red below, silver-beige above.
2. A crown of 72 paired steel supports with crossing stays and white pin lights.
3. A quilted white canopy around a dark scalloped opening over the pitch.
4. A striped spindle, small Polish flag and gathered fabric hanging over the centre.
5. Widely spaced NARODOWY letters over the Arka and the opposite entrance.

## 2. Massing

3D check: refs/narodowy/3dtiles/narodowy_top.png 2026-12-26

Read the top and h000 through h315 in 45° increments against `refs/stadium/ortho.jpg`
and `1.jpg`. The top and obliques show the retractable centre closed. The orthophoto
shows it open and fixes which side of the dark strip bounds the hole. The survey used
`python3 -I tools/massing_parts.py 1290,-795,1670,-415`. That rectangle also includes
neighbours. Heights below are in metres above the lowest street sample except where
marked deck or pitch. The plan uses x east, z south.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Outline and axis | 72 inner columns to 50 m, 72 outer mast tips at 60 m, radii 121.7–152.2 m | Oval on a NW–SE axis with one roof valley per pair | Match the surveyed points and principal axis, about 58.3° from +x |
| Terrace | Large 14 m base and 13 edge blocks at 14 m | Flat paved ring, grass banks cut by radial stairs | Differs because terrain, mapped stairs, the promenade and cut already form the plinth |
| Lower gallery | 89 parts at 10 m and 37 at 15 m, including the main ring | In shadow beneath the overhang, resolved in h092 and 3.jpg | Fixed with an open arcade and recessed glazing at 0.935 of the inner radii |
| Skin | Ten 2.2 m courses ending at 24.2 through 44 m | Basket flares nearly to the rail, continuous over the entrances | Match ten courses from the existing foot to 43.55 m. Keep the bend at 45% of the rise |
| Rim and canopy | 46.2 m rim and 44.5 m roof, support parts at 35–38.5 m | Scallops, radial troughs and concentric bows with a light edge | Fixed with eight rows of 1.1 m pillows between 72 valleys, eave at 44 m, rail at 45.85 m |
| Centre | 44.6 m infill, roughly 139 × 106 m in the survey box | Closed pale centre inside a dark rounded rectangle | Differs by roof state. Keep the open ortho view, 124 × 92 m power-four opening at 40.5 m and 5 m glazed border |
| Stands | Repeating sectors at 11.7, 13.4, 16.7, 17.9, 18.4, 20, 21.7, 22.9, 23.4 and 25 m, intermediate rings and upper structure to 38.5 m | Hidden by closed roof, two tiers and boxes visible in h360 | Match the existing bowl, lower seats at pitch +1.4 to +13, boxes to +19, upper seats to street +38.5 and 36 narrow aisles per tier |
| Pitch | Centre terrain and principal axis | Exposed in ortho, green rectangle with run-off | Match 105 × 68 m at pitch +0.4 m within 122 × 84 m |
| Hub and needle | Hub to 43 m, 21 m folded roof to 63 m and needle to 100 m | Circular bundle below the mast, flag visible in 1.jpg | Fixed with pleated neck and cap at 51.5–63.5 m over the suspended 37–43 m hub, tip to 100.5 m |
| Arka | Small parts in second zone, service road down the cut | h225 and h270 show two stair banks around the cut | Match the existing sunken approach, cheek walls and single low 13 m arch, verified in h241 and the Arka front |
| Other small parts | 4–8 m slivers, huts and kiosks outside the two zones | Kart circuit to NW, coach parking to east, separate station and neighbouring buildings | Not ours. The city retains them outside the mast ring × 1.08 and the Arka zone |

## 3. Facade

The old spec had no sides table. Views below are game yaw, rounded to the nearest
available sheet angle. The panorama suffix records the camera heading, not yaw.
The source list dates h092 to July 2018 and the interior h360 to September 2012.
The three other exterior panoramas are from 2026.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Northeast | Arka and Gate 1 | 135 | refs/nar_sv/streetview/n_dW4BRiRusE2y-w0AIE7A_h241.jpg, refs/stadium/arka-day-aerial-F.png, refs/stadium/arka-night-front-F.png | yes | One white stone arch, paired stair banks, diagonal across blue glass, red gate heads. Four masts frame three sign bays over a light rail |
| West | Wybrzeże Szczecińskie | 270 | refs/nar_sv/streetview/Ry8wTVK6tUbunvaBzMjT0g_h092.jpg, refs/stadium/2.jpg | yes | Pale broad steps and parallel rails against the bank, at least two diagonal runs behind paired leaning legs and a fine crown |
| Southwest | River approach opposite Arka | 315 | refs/stadium/3.jpg, refs/nar_sv/streetview/obsF6pQlne_TK3kVk_-I0w_h040.jpg, refs/stadium/1.jpg | yes | Two horizontal panels per mast interval, three visible diagonal runs, deep-set glazing, a sign on two carrier bars, one heavy grey prop and a slim post per apex, crossing ties |
| Southeast | Gate 3 and the avenue | 45 | refs/nar_sv/streetview/m2ej0xZuh16EEMNu0DnbjQ_h330.jpg | yes | Pale stair through grass, open base partly screened by gate and trees, about twelve clear central bays, toothed pale upper edge and mast cable |
| North and northwest | Station and kart circuit | 180 | none (no dedicated street frame in this pack) | no | 1.jpg and h135/h180 support only the continuous crown, basket and repeating approach rhythm. No bespoke openings inferred |

**Photo decisions.** In 3.jpg and the Arka night front there are ten courses between
the lower edge and the separate railing, consistent with the ten mapped rings. The
brief estimated 14–15. Use ten, with the height following the existing foot, about
2.3 m per row on the regular crest. The 3.2 × 1.6 m weave in the old spec was too fine.
One bay is two panels, staggered by half a panel on alternate rows. The silver count
per course from the foot up is 3, 14, 25, 51, 62, 73, 84, 95, 128 and 139 out of
144. Courses 4–8 have runs of at most two of either colour, including across the
closing seam. Joints retain 84% of the adjacent panel tone. The frozen Adreno
shader keeps the same ten rows in its original UV units, its older paired colour
selection and the original membrane glow. Keep only the
requested word from the photographed signs.

The inner foot remains at 0.965 of the inner radius. The belly and upper edge sit
13% and 52% of the way from the inner to the outer mast. Under the mesh the
thin red canopies project 2.35 m over every fourth gate bay. Nine diagonal flights
with real treads and sloping steel supports serve the visible approaches. Each sign
uses `kit_rhythm(0, span, [1, 1, 1, 1, 1, 1, 1, 1])` across three mast bays.

## 4. Roof

The outer bow rises 1.05 m and projects 0.65 m past the valley chord. Each fabric
cell rises another 1.1 m between bows. The white faces have geometric normals.
At the throat, the outer seam of the dark glazing bows back 0.75 m. Its inner lip
rises 0.32 m at midspan without altering the opening in plan. The radial cables
meet the hub wall. Twelve alternating folds gather into the spindle under a shallow
round cap. Five red and white shaft sections lead to the flag and red tip.

## 5. Colour and material

| Part | Day colour from reference | Shared mode |
| --- | --- | --- |
| Basket | Deep red and warm silver with tonal joints, 3.jpg | M_WEAVE, linear RGB in weave() |
| Roof and border | Cool white #eef3fa and blue-grey #46525c, ortho and top | M_MEMBRANE |
| Steel | Pale posts #e4e6ea, grey braces #a7afb9 and darker wires #697481, 3.jpg | M_STONE |
| Glass and gate heads | Blue-black #293644, red #e7343a, h092 and Arka day | M_PAVILION and M_STONE |
| Sign | Navy #233960, 3.jpg | M_STONE with M_NIGHT_LAMP face |
| Steps and rails | Pale concrete #c5bfb2 and #ded6c4, h092 | M_STONE_LIT |

## 6. Ground

Keep the two zones, the skin-foot collider, the terrain and the grass bands from
`_find_embankment`. The promenade runs from 0.955 to 1.04 of the inner mast radius,
with a kerb down to the ground. Its edge trace and the stair nosings and rails take
a warm wash at night. The Arka keeps the road down the cut, the stair flanks,
granite cheeks and white stone surround. The mapped road and plaza meet directly
without a second asphalt strip. Perimeter fences and gates remain under
[stadium grounds](../stadium-grounds.md).

The two courts on each approach appear as dark bars in arka_0060 and st_s_0060.
Each bar consists of two mapped building parts of kind `steps` with 5 m undersides
and 6 m tops. Their centres fall outside the replacement zone. There is no
corresponding `lines` entry. The stadium omits its light strips on these short
links and leaves the mapped geometry intact. Indices in centrum.json start at zero.

| Approach | buildings | steps |
| --- | --- | --- |
| Arka, north | 5244, 5260 | 229, 249 |
| Arka, south | 5248, 5261 | 250, 221 |
| River, north | 5265, 5269 | 241, 225 |
| River, south | 5249, 5256 | 242, 238 |

## 7. Night and hours

Night check: refs/stadium/arka-night-front-F.png 2026-12-26 and refs/stadium/stairs-night-drone-F.png

Family: edge and crown, neon and letters

Profile: glass_lantern

The two photos show evening lighting. Holding the fixed features through the dead
of night is a game choice. All use the existing city light fade. The broad wall
is internally lit mesh. The granite at the entrance stays dark, so this site has
no whole-building stone wash.

F did not like the bowl at night (2026-12-26). The roof was one flat blue slab, the mast
halos a string of beads and the gallery a yellow ring. The lit bowl is an event-night look
held every night, a game choice; the two photos do not show the inside.

| Element | Where | Colour | Hours | Kit |
| --- | --- | --- | --- | --- |
| crown | Each of the 72 mast points | Cool white | Dusk to dawn | kit_aviation with white head and matching existing halo |
| aviation | Central needle only | Red | Dusk to dawn | M_LAMP cap |
| letters | Arka and opposite, above rail | White over navy | Dusk to dawn | Heavy kit_letters, M_NIGHT_LAMP over M_STONE |
| screen | Whole staggered basket | Coral red and cool white in four brightness steps | Dusk to dawn | M_WEAVE |
| flood | Quilted fabric only | Near-black navy, about 35% of standard membrane emission luminance | Dusk to dawn | kit_tensile_bay, M_MEMBRANE + 0.125 |
| lobby | Every fourth lower bay (the gates), portal doors and Arka fanlight; dark glass between | Warm white | Dusk to dawn | M_PAVILION + 0.75 at the gates, M_PAVILION + 0.96875 between |
| flood | Stands, pitch and roof cables floodlit, the roof glowing round the opening and fading to blue at the masts | Neutral white | Dusk to dawn | M_MEMBRANE + 0.5; the cloth's own glow in building.gdshader |
| edges | Promenade posts, Arka corners and portal header strips | Warm ivory | Dusk to dawn | M_LAMP |
| stairwells | Bank stair nosings (every second), handrails and promenade edge | Gold over pale stone | Dusk to dawn | M_LAMP + 0.125 over M_STONE_LIT |

By day and in rain: Low sun picks out the raised ribs and the beige upper mesh.
Blue glass catches the sky under the red canopies. Check for warm stair and gate
reflections on wet paving without a bright continuous roof stripe.

## 8. Detail level and budget

L3 exception, triangle budget 19480 in `check_mesh_quality.gd`. Measured 17014 on
2026-12-26 with the night lines, up from 16234. The budget adds 20% rounded down. The membrane and glazed
edge account for 3744 triangles. Nine 34-riser flights and their stringers use 1368.
All geometry joins the building surface. Mast colours reuse the existing halo batch.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| skin | Two bands of 72 quads | 144 panels × 10 courses | Crest +6 m to 43.55 m above street | M_WEAVE | Flag basket |
| gallery | Recessed glass, leaning beams and kit_canopy | 72 intervals, 2.85 m light band and 18 gate heads 0.10 m thick | Behind the mast feet | M_PAVILION and M_STONE | Open base |
| crossings | kit_stair_flight and stringers | 9 runs, 2.4 m wide | Across the glass | M_STONE | Diagonal stair rhythm |
| promenade | Deck, kerb, post lamps and edge trace | 72 spans and 36 posts | Embankment crest | M_STONE, M_LAMP and M_STONE_LIT | Luminous approach |
| bank | Existing mapped flights with nosing and rail strips | 0.6 m pitch, 0.95 m rails | Broad stairs within 270 m with runs of at least 3 m | M_STONE_LIT | Warm approach |
| arka | Granite recess and arch with glazed doors | 13 m opening, 3.3 m spring line, 2.7 m rise, 14 segments | NE cut | M_STONE and M_PAVILION | Arka |
| masts | Through columns and tapered _beam props | 72 pairs, 0.46 m column, 1.22 to 0.26 m prop | Deck and valley to 60 m | M_STONE | A-shaped crown |
| ties | kit_stay | 72 head links and 144 crossed ties | Mast tips to neighbouring rim nodes | M_STONE | Cable network |
| heads | kit_aviation | 72 × 0.68 m | Spike tips | M_LAMP | White points |
| railing | kit_railing continuous wire and scalloped soffit | Three posts a bay | Above skin | M_STONE | Fine rim |
| signs | Heavy kit_letters on two carriers | Two sets of eight letters 4.2 m high | 49 m over street, on Arka axis and opposite | M_STONE and M_NIGHT_LAMP | Name |
| canopy | kit_tensile_bay | 72 × 8 fabric cells, 5 m glazed band | Rim to opening | M_MEMBRANE | Quilt |
| bowl | Five rings of 72 sectors, 36 pale 1.2 m aisles in each seating tier | 122 × 84 m to 0.86 inner radius | Below opening | M_STONE | Two tiers |
| pitch | Grass cap, stripes and line quads | 105 × 68 m playing area | Along principal axis | M_STONE | Open centre |
| hub | Dark decagon and radial kit_stay cables | 15.6 m across, 72 grey spokes 0.16 m wide | Centre at 37–43 m | M_STONE | Suspended hub |
| folds | Five pleated frustums | 12 folds, 21 m maximum diameter | 51.5–63.5 m | M_STONE | Stored roof |
| needle | Tapered spindle, kit_bicolour_flag and tip | 30–100.5 m, flag approximately 8 × 4.5 m | Through hub | M_STONE and M_LAMP | Striped skyline |

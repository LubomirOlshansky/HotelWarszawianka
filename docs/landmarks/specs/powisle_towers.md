# Most Poniatowskiego's gate towers by Warszawa Powiśle (site `powisle_towers`)

Written 2026-12-22 for F's Młotek light reel ("these towers can be remodelled too, and think about
their lighting"). It replaces the block model of 2026-11-13. Two towers stand where Al. Jerozolimskie
leaves the ground over the cross-city line: north at x,z 181.9, 96.8, beside the station's glass
pavilion; south at 190.4, 124.4, with the arcade, the open gallery and the end pavilion of Al. 3 Maja 8
behind it. Built in `game/scripts/landmarks/river.gd` (`_build_powisle_towers` and the `_pwt_*`
functions) from the facade kit; the shared pieces it added to the kit are `kit_arch_wall`,
`kit_arch_lattice`, `kit_night_pane`, `kit_silhouette`, `kit_scroll_crest`, `kit_finial_ball`,
`kit_flood_wall` and `kit_light`.

## 1. Identity

The west gate of the Poniatowski viaduct (1904-1914, Stefan Szyller's neo-Renaissance hand). Two pale
towers with arched belfries, carved crowns with stone balls, iron-latticed portals, stair turrets on
corbels and wrought-iron lanterns on the corners. The south tower ties a five-arch glazed arcade with
an armorial gable (along the walk, west) to a six-arch open gallery and an L-shaped pavilion (south,
down the escarpment), whose river side stands on a wall of honey and salmon rubble. In the game the south tower
keeps the parody club sign WIEŻYCZKA. The toilet kiosk on the square west of the station belongs to
the same site: a round-ended drum of pale concrete, not the small Baroque pavilion drawn before
(refs/pwt_kiosk/street, Mapillary 2026-05-21 and 2026-06-02).

## 2. Massing

3D check: refs/pwt/3dtiles/pwt_top.png 2026-12-22 (plus 8 orbits, `pwt_h000` to `pwt_h315`; Google
Photorealistic 3D Tiles, reference only). Heights are over the walk.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| north tower (181, 98) | h 10.9 m tag, 6 x 6 m; LoD2 top 16.6 m | square shaft, wider cornice, belfry, crown; a half-hexagon stair turret on the river side to 11.4 m | fixed: belfry, crown and turret built; it stands 1.1 m off the mapped outline, away from the kerb lane (check_drive) |
| south tower (191, 125) | 6 x 6 m | the same tower and turret | fixed: same build |
| arcade (179, 127) | 13 x 5 m | one storey to 6.2 m, merlons to 7.2 m, west gable to 8.8 m, touching the tower | fixed: it stopped 0.5 m short of the tower; gable, posts and volutes added |
| gallery (195, 135) | 5 x 19 m | open six-arch loggia at deck level under a flat roof, on a solid wall down to the yard | fixed: was a solid block with flat windows |
| end pavilion (199, 144) | h 10.9 m, 11 x 10 m, L outline | L plan, lower cornice in line with the gallery's, an upper stage to 9.2 m, its own crest | fixed: was an ordinary city building outside the site; the site's zone now takes it |
| station pavilion (173, 88) | the station | glass hyperbolic roof | not ours: site `powisle` |
| kiosk (142, 78) | 3.5 x 3.5 m | plain pale drum 3 m tall | fixed: was a cube with a scroll gable; within 1.75 m of its centre, cars park beside it |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| road, south tower and arcade | north | 180 | refs/pwt/streetview/S_from_deck_n.jpg refs/pwt/streetview/z_arc_n.jpg | yes | latticed portal with keystone and ball, one window, oculus; high sill, blind west block, five latticed arches between small columns; merlons, ball post, volute |
| road, north tower | south | 0 | refs/pwt/streetview/N_from_deck_s.jpg refs/pwt/streetview/z_N_mid_s.jpg | yes | the same shaft front; lanterns on both corners; three slim leaded slits in niches |
| west ends | west | 90 | refs/pwt/streetview/N_from_deck_sw.jpg refs/pwt/streetview/A_from_w.jpg refs/pwt/streetview/z_gable_w.jpg | yes | north tower: a second portal; arcade: door under a lunette, gable with the oval arms between two ball posts; red-brown door from the south tower to the roof |
| river side | east | 270 | refs/pwt/streetview/S_from_ne.jpg refs/pwt/streetview/z_S_turret_ne.jpg refs/pwt/streetview/z_gallery_ne.jpg refs/pwt/streetview/z_pav_ne.jpg | yes | stair turrets with sheet-metal hoods; six arches on Corinthian columns; pavilion with grouped slits; below the deck honey rubble with white framed arches (3D view and refs/pwt/streetview/S_from_e20.jpg, W_ps212.jpg, W_ps222.jpg) |
| yard side | west | 90 | refs/pwt/streetview/z_ps176_pav.jpg refs/pwt/streetview/z_ps212_gal.jpg refs/pwt/streetview/z_ps222_gal.jpg | no | the gallery's inner arches without a balustrade; the pavilion's three slits over one small window |
| pavilion, south | south | 0 | none (trees and a private yard hide it from every street) | no | built plain with one group of slits, from the 3D view |

Heights over the walk: battered foot 0 to 0.9 m; portal 2.3 m wide, springing 3.85, top 5.0; window 7.5
to 8.75; oculus 10.6; main cornice 11.55 to 12.45, 0.44 m out; belfry to 15.3, 0.2 m narrower than the
shaft, three niches 0.82 m wide and 0.22 m deep with an impost and incised triangles; upper cornice to
16.05; corner posts and balls to 17.7. Turret: 4.3 m at the wall, 2.6 m at the front, 1.2 m deep, on
corbels 1.2 to 2.6 m under the deck, cornice 9.45 to 10.15. Arcade: sill 2.0, arches 1.32 m wide in
1.95 m bays, cornice 5.6 to 6.3. Gallery: springing 3.62, crest to 7.2 with a ball on every third merlon.

## 4. Roof

Flat weathered roofs inside the crests, a small pale hatch on each tower, grey sheet-metal hoods
`#74797c` on the turrets (refs/pwt/3dtiles/pwt_top.png).

## 5. Colour and material

Kiosk concrete `#c6bcae`. Pale limestone render `#ece7dc`, cornices and surrounds `#d9d2c3`, soffits `#b9b1a2`, rubble
`#bd8f66` on grey granite `#7c7a76`, red-brown doors `#6e3b2c`, black iron, dark leaded glass
`#252a2f`. All of it in the shared building surface: no new material, light or draw call.

## 6. Ground

The walk, kerbs and yard are the map's. Every volume has a collision wall from under its ground to 6 m
over the walk; the north tower's stops at the shaft, inside its 0.25 m plinth, so a bus in the kerb lane
passes (check_drive).

## 7. Night and hours

Night check: no night photo (web and street-level search on 2026-12-22 found none), family default
Family: floodlit stone
Profile: public_dark

The `powisle` spec records a night photo that showed the towers "floodlit warm white"; the file is no
longer in the store and was not read again.

The order of brightness: lanterns, belfries, the lit gates and the arcade's hall, stair windows, the
washed walls, the ground. The shafts take the cream wash, the belfries over their
cornices and the wings the soft one, so the gate leads and the amber stands out. The
wash is ours to design: the city's warm white illumination of the viaduct is the model, the amber
belfries are our addition.

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| flood | all walls from the foot | warm white | dusk to dawn | `kit_flood(FLOOD_CREAM)` on the shafts, `FLOOD_SOFT` on the belfries and wings, joined by `kit_flood_wall` |
| crown | 24 belfry slits, 11 pavilion slits | amber #a5601a | dusk to dawn | `kit_night_pane` over dark leaded glass |
| lobby | 3 portals, 10 arcade arches, the lunette, the gallery's 6 pendants and floor | warm #5e3f1c, #54381a, #ffe090 | dusk to dawn | `kit_night_pane`, `M_LAMP` |
| stairwells | shaft window, upper turret and pavilion windows; the oculi, lower windows and rubble arches stay dark glass, so a window is clearly awake or asleep | amber-brown #9a5f22 | dusk to dawn | `kit_night_pane` |
| edges | 4 wrought-iron corner lanterns | warm #ffe090 | dusk to dawn | `M_LAMP` |
| letters | WIEŻYCZKA over the south portal | pink | dusk to late | `signs` |

Every light is listed by the builder in `site_lights` with a stable id
(`powisle_towers/S/belfry/N/1`), its place, facing and size, so a reel can play them one by one;
`--lights-out` builds the same towers with those lights dark. `check_mesh_quality.gd` guards the list.

By day and in rain: low sun rakes the niches, cornices and merlons and leaves the road front of the
south tower in shade; a wet carriageway mirrors the lit gates and the pale shafts.

## 8. Detail level and budget

L2, budget 8000 triangles (exception: five buildings and a kiosk in one site 65 x 78 m across, a hero of
the reel, with really cut arches seen through from both sides; built 7963).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | four fronts, battered foot | 5.2 and 5.6 m square, 11.7 m | both towers | M_STONE #ece7dc | cut portals, windows, oculi |
| portal | arch 0.55 m deep, lattice, archivolt, keystone, ball | 2.3 x 5.0 m | road fronts, north tower's west | M_STONE, iron | see-in gate, lit at night |
| turret | half hexagon, cornice, hood | 4.3 x 1.2 m, 12.6 m | river side of both towers | M_STONE, #74797c | corbelled under the deck |
| belfry | 3 cut niches a side, leaded slits | 2.9 m tall | over the main cornice | M_STONE, glass | amber at night |
| crown | corner posts, balls, volutes, 2 merlons a side | 1.7 m | tower tops | M_STONE #d9d2c3 | carved outline |
| lantern | rod, arm, scrolls, hood, lamp | 1.45 m out | road corners at 9.2 m | iron, M_LAMP | street lantern |
| arcade | 5 cut arches a side, small columns | 13.1 x 4.6 x 6.3 m | west of the south tower | M_STONE, glass | latticed hall |
| gable | carved outline, cartouche, crown, leaves | 4.6 x 2.6 m | arcade's west end | M_STONE | city arms |
| kiosk | round-ended drum, door slot | 3.4 x 2.7 x 3.0 m | square west of the station | M_STONE #c6bcae | plain concrete |
| gallery | 6 and 7 cut arches, Corinthian columns, balustrade | 14.7 x 4.7 x 6.3 m | south of the tower | M_STONE | open loggia with pendants |
| rubble | honey panel, 5 framed openings, granite foot | 14.7 m, deck to yard | under the gallery, east | M_STONE #bd8f66 | white quoined arches |
| pavilion | L prism, two cornices, grouped slits, crest | 10 x 11 x 9.2 m | south end | M_STONE | closes the gallery |

Left out, for the budget and because trees or walls hide them from the road and from the reel: the small
porch with a scroll gable at the pavilion's corner and the balcony under the south turret.

# Sobór św. Marii Magdaleny

## 1. Identity

Sobór metropolitalny św. Marii Magdaleny, the Orthodox metropolitan cathedral at
al. Solidarności 52, Praga Północ; game x,z of the footprint centre (630.6, −2301.0). It stands
in its fenced garden on the north side of al. Solidarności by Targowa; the entrance front
(liturgical west) faces south-west onto the square and the street. Built 1867–69 to Nikołaj
Syczew's Byzantine-Russian Revival design; the facade renovation finished in 2024. The street
photos (refs/sobor_magdaleny/photos/web_2024_after_renovation_dpa.jpg, straight on to the west
front through the garden fence on al. Solidarności) show the building itself: the compact cross
plan, the tall central drum and four corner towers (the west pair belfries), five onions with
crosses on gilt orbs, saturated yellow ochre walls on a grey granite plinth. [National Heritage Institute](https://zabytek.pl/pl/obiekty/cerkiew-prawoslawna-pw-sw-marii-magdaleny-warszawa)
and [architectural overview](https://en.wikipedia.org/wiki/Cathedral_of_St._Mary_Magdalene,_Warsaw#Architecture).

**Gold domes (F, 2026-12-19).** The real five bulbs are dark patinated scaled copper (the 2024
and 2025 photos) and green in the older 3D Tiles imagery. A Praga beta tester asked for golden
domes ("Można jeszcze dać złote kopuły do cerkwi") and F decided: all five bulbs are gilded in the
game (`M_GOLD`, the Palace spire's gold). This is the one deliberate departure from the photos.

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
| Named cathedral shell at 632, −2302 | 120 corners, 34 × 29 m oriented bounds, 665 m², tagged 4.3 m. LoD2 roof bands near 17, 19, 26 and 35 m | Compact cross with reentrant shoulders and a long west arm. One tall nave storey, plus lower crypt and upper window register | fixed: use the outline to replace the mapped shell and LoD2. Rebuild the cross-plan base to an 11.2 m spring line on a 1.7 m granite plinth |
| West entrance arm | Part of named shell; no separate height | Long west projection between the two bell towers, with a semicircular gable and blue-grey barrel roof to about 16.7 m | fixed: extend the west arm and give it its own curved roof |
| West porch | Within the end of the west arm | Entrance frontispiece across the whole arm: two pylons and a flat entablature about 4.7 m up (the 2024 photo; the 3D view blurs it into a rounded projection) | fixed: pylons, recessed door and flat entablature 10.4 m wide, 1.25 m deep |
| North transept | Part of named shell | Short transverse arm between the tower shoulders, with a half-round gable and blue-grey roof about 16.8 m | fixed: build the northwest-facing arm with its own barrel |
| South transept | Part of named shell | Corresponding southeast-facing short arm, with a semicircular gable and blue-grey roof about 16.8 m | fixed: build the matching southeast barrel |
| East arm and sanctuary apse | East bulge of named shell | Dark blue-grey roof facing the apse. The lower rounded sanctuary end projects beyond the taller end wall. Trees hide the bottom | fixed: continue the east barrel behind a stepped, round-ended apse with a lower half-dome roof |
| Crossing and drum | Coarse 17, 19 and 26 m bands under centre | Blue-grey sloping shoulders rise into a yellow octagonal drum. One tall arched register reads above the crossing, with its cap line near 28 m | fixed: carry the crossing roof to 18.3 m and taper the 9 m-wide drum slightly at its top |
| Central onion and finial | Coarse top LoD2 band around 35 m | Approximately 10.7 m wide (about 1.2 times the drum). The 2024 and 2025 photos: a broad bulb about 0.64 times as tall as wide, full low, a round crown closing on a short neck under the orb (green in the older 3D imagery, dark patinated copper in the photos), roughly 36–37 m overall | fixed (fix round 1): bulb 0.65 times as tall as wide on a 0.3 m dark metal ring, round crown and short neck, no pointed tip; all five gilded (F's decision), gilt orb and cross on top, central cross about 37.4 m |
| Northwest liturgical corner tower | Shared north-west shoulder of named shell | West bell-tower drum over the northwest shoulder, about 2 m radius and one tall register, standing on the corner bay carried up square (the 2024 photo: the bay's small gable runs straight into the belfry's foot; 3D Tiles h225) | fixed (fix round 1): a yellow square base flush with the bay's outer walls from the 11.2 m cornice to the belfry foot at 15.35 m, the bay's gables on its faces, no dark shoulder; octagonal drum, gilt onion, orb and cross to about 26.9 m |
| Southwest liturgical corner tower | Shared south-west shoulder of named shell | Matching western bell-tower drum south of the porch axis. Onion and cross | fixed: mirror the west pair's footprint and height across the porch axis |
| Northeast liturgical corner tower | Shared north-east shoulder of named shell | Set back toward the apse and smaller-looking in the orbit. A tall drum with an onion and cross on a square base with small gables on its outer faces (face148) | fixed: square base on the east corner bay like the west pair, slightly smaller bulb |
| Southeast liturgical corner tower | Shared south-east shoulder of named shell | Matching setback toward the apse. Onion on a drum above the south roof and an independent cross | fixed: match its northeast partner's square base, drum and crown |
| Part at 595, −2321 | h 17.5 m, LoD2 levels at 7 and 18 m, 20 corners, 70 × 17 m | Long multi-storey pale block with a broad grey roof across the garden lane | not ours: freestanding northwest block |
| Part at 688, −2299 | h 4.5 m, OSM only, 6 corners, 4 × 3 m | Small structure east of the grounds. Tree cover and the view edge obscure its profile | not ours: separate mapped part beyond the cathedral footprint |
| Part at 595, −2300 | h 4.3 m, OSM only, 6 corners, 24 × 8 m | Low roof west of the forecourt, with a separate footprint | not ours: west-side low building |
| Part at 605, −2301 | h 4.3 m, OSM only, 7 corners, 10 × 3 m | Narrow low outline by the west-side structures, partly masked by trees | not ours: separate west-side mapped part |

Local plan uses u toward the apse and v toward the southeast transept. The
four small drums sit 8.4–8.75 m off each axis. The crossing is at u/v 0/0, the
west gable is at u −15.55 m, the frontispiece reaches u −16.8 m, the east apse reaches
about u +16 m, and the transept ends
are about 14 m from the crossing. The heights are review estimates.

## 3. Facade

Sides, read from the photos (refs/sobor_magdaleny/photos/, refs/sobor_sv/streetview/,
refs/sobor_sv2/streetview/); the view column is the turntable yaw that looks at the side.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west front (entrance arm and both side bays) | the square and al. Solidarności by Targowa | 315 | refs/sobor_magdaleny/photos/web_2024_after_renovation_dpa.jpg, refs/sobor_magdaleny/photos/web_2025_west_front_tipio.jpg, refs/sobor_sv/streetview/CAoSF0NJSE0wb2dLRUlDQWdJQ01vcWlDdkFF_h000.jpg | yes | arm: two pylons with two Corinthian column pairs each (4 + 4), each pair under a forward break of the entablature, door recessed between them with two small columns a side under a flat entablature, broad granite steps (7 risers) the whole frontispiece wide, portal arch with roundel above the entablature, two tall arched windows with a colonnette between on a sill band, cornice, dark metal flashing on the cornice tops, big zakomara gable with a ring of small blind arches, two stepped half rings and a big roundel in its own ring; each side bay: granite plinth, one tall arched window (sill about 4.5 m) between pilasters, cornice level with the capitals, a small zakomara with roundel running into the belfry's square base; the belfries above with open arches; a small chapel porch (pale granite foot, arched opening between two columns, a second arch on its side, half-round gable with roundel, dark curved hood, gilt cross) before the left (north-west) side bay |
| south transept and south flank | al. Solidarności through the garden trees | 45 | refs/sobor_magdaleny/photos/web_winter_snow_south_square_woldanski.jpg, refs/sobor_sv2/streetview/pIUCpPwSch0SiqZgKLYU_Q_h330.jpg | yes | round gable over a pair of tall arched windows, single arched windows on the tower shoulders, yellow walls on the grey plinth, the south-east tower and drum above; the lower register mostly behind trees |
| north transept | the garden and the block to the north-west | 225 | none (garden side, no street photo; 3D Tiles face148 only) | no | 3D view: round gable, a pair of arched windows, one window on each shoulder; built as the south transept |
| east apse | the garden and the street behind | 135 | none (trees hide it in the Mapillary set refs/sobor_magdaleny/street/) | no | 3D view: half-domed apse with narrow flank windows; kept as before |
| drums and towers | every side, above the trees | 0 | refs/sobor_magdaleny/photos/web_2025_west_front_tipio.jpg | yes | central octagonal drum: one tall arched window per face, pointed kokoshnik peaks under the onion; west belfries open-arched; gilt orbs under the five crosses |

Counted rhythms (`kit_rhythm`, left to right facing the elevation; negative is blind wall):

| Elevation | Counted rhythm and storeys |
| --- | --- |
| West arm | Pylons 0–2.8 m and 7.6–10.4 m with column pairs at their middles; door recess 4.8 m; window pair at ±1.12 m from the axis, sill 7.3 m; portal arch spring 4.7 m, 2.5 m radius; cornice 10.85–11.15 m. Built in `_sobor_west_front`. |
| West side bays | One bay `[c]`, sill 4.5 m; pilasters at both edges 1.9–10.0 m; capped cornice at 10.0 m; zakomara spring 10.37 m. Built in `_sobor_side_bay`. |
| North and south transepts | `[-1, 1, 1, -1]` arched pair at 5.5 m between lesenes, heads 0.5 m under the capped spring cornice (10.95 m); gable archivolt and roundel. Shoulders `[-1.25, 1, -1.25]` at 4.8 m; above them the tower bases' small gables (spring 11.27 m, roundel). |
| East end | `[1, -2, 1]` dressed casements at 5.05 m; apse flanks `[-1, 2, -1]`. |
| Drums | Central: eight arched bays at 19.9 m and sixteen pointed kokoshniks 25.35–26.9 m, 0.35 m proud of a dark recess. Corner drums: two outward bays each at 16.1 m (west pair dark open belfry arches) on square bases 11.2–15.35 m. |

Kit parts: `kit_column` (Corinthian) for the column pairs, the door and window colonnettes and
the chapel porch, `kit_tenement_window(Head.ARCH)` for every arched window (west front and side
bays `Bars.GRID`), `kit_door`, `kit_gateway`, `kit_ledge`, `kit_pilaster`, `kit_lesenes`,
`kit_shade`, `kit_casements`. The zakomara mouldings and the portal arch are half rings
(`_sobor_arch`, `_ktri`); the roundels are `_disc` pairs; the cornices are `kit_ledge` with its new dark
metal `flash` on top; the kokoshniks are `_ktri` fronts with `_quad` sides
(`_sobor_kokoshnik`).

## 4. Roof

`refs/sobor_magdaleny/3dtiles/sobor_magdaleny_top.png` shows four blue-grey barrel ends around
the centre, the shorter rounded apse roof and five separate bulbs. The centre is about 2.5 times
the width of a small onion. Each bulb is a revolved profile with a fitted neck, a convex lower
swell low and a round crown closing on a short neck (height 0.65 of the width, fix round 1 from the
dpa and tipio photos), on a 0.3 m dark metal ring: 24 sides for the centre, 12 for each corner bulb.
**All five bulbs are gold** (F's decision, see Identity): `M_GOLD` in `SOBOR_GOLD`, so they
shine by day and glow warm at night like the Palace spire. On every tip a gilt orb (8 sides; 0.46 m
radius on the centre, 0.3 m on the corners, the 2025 photo) carries a gold Orthodox cross with
three bars, also `M_GOLD`. Central cross top about 37.5 m. The barrels, crossing, shoulders, drum
caps and apse stay dark blue-grey metal; the chapel porch has its own small dark curved hood.

## 5. Colour and material

Sampled with PIL on neutral-light wall (fix round 1): the 2024 dpa photo (overcast, neutral sky
`#f6f7fc`) `#e8b75d`, hue about 39 degrees; the Street View photosphere at the porch `#ebdbac`,
`#deca92`, hue 44-45 degrees. The wall sits between them (hue 42.6) so the gilt bulbs part from the
drums. Granite plinth from Street View `#a4a39f`; the steps `#8e8b7c`.

- Wall: warm yellow `#e8c05e`, shared `M_STONE` (floodlit at night).
- Trim (cornices, columns, mouldings, roundels, the drum's kokoshniks): paler yellow `#f4dea0`;
  the ground between the kokoshniks a dark `#5a4a30` so they read in relief; dark metal flashing
  `#4a4f55` on the cornice tops and the ring under each bulb.
- Accent: grey granite plinth `#9d9b95` to 1.7 m and steps `#96938a`; the chapel porch's pale
  granite foot `#c9c7c0`.
- Window frame: dark wood `#3a2e28`, glazing `#3b464e` in the kit panes; door leaves `#4a3022`
  with two small gilt crosses. West belfry arches dark (`KIT_SHADE`).
- Roofs: dark blue-grey metal `#45545e`.
- Domes, orbs and crosses: gold `#d6a943`, `M_GOLD`.

## 6. Ground

Broad granite steps, seven risers of 0.17 m, the whole 10.4 m frontispiece wide and 2.5 m out
before the pylons, climb from the west approach into the door recess (Street View h000 and h030:
the flight is wider than the recess). The garden, its paths and the
iron fence on the granite kerb along al. Solidarności stay map features (no kit fence part).
The small chapel porch stands on its own granite foot before the north-west side bay; it has no
collider of its own (it is inside the fenced garden). The porch collider now covers the whole
width of the entrance frontispiece (10.4 m by 1.3 m), the same call as before.

## 7. Night and hours

Night check: refs/sobor_magdaleny/photos/web_night_winter_west_dreamstime.jpg 2026-12-19

Family: floodlit stone

Profile: public_dark

The January night photo from the square: warm floodlight from the ground on the yellow walls,
brightest low on the west front, fading up the gables and the drum; the bulbs catch the light; the
windows are dark; no signs. Sampled (fix round 1, lit wall pixels by brightness): the brightest 2 %
`#e9c07e` (near clipping), the 10-25 % band `#d8a346`, 25-50 % `#c28f3c`: a warm amber yellow, not
orange. `FLOOD_CREAM` on the new wall renders `#fed67a` / `#e7b358` / `#db9d23` (hue within two
degrees, about 10 % brighter); `FLOOD_WARM` rendered orange (`#fab80e`). The kit's wash is already
brightest low (building.gdshader `palace_flood`: about 55 % of the foot's level at the gable spring
and 50 % on the drum). The windows stay dark: the side bays' windows sit above public_dark's lit
ground floor. In the game the gilt bulbs glow warm (`M_GOLD`), at about the floodlit wall's
brightest (`#ffc90e`): the glow follows the gold's own colour, so dimming it below a lit window
needs a shader fraction (not in this change). Closing time of the exterior lights is unverified: all night, church family default.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | all the yellow masonry, strongest low on the west front | warm cream-amber | all night | kit_flood(FLOOD_CREAM) |
| crown | the five gilt onions, orbs and crosses | warm gold | all night | M_GOLD (building.gdshader gilt glow) |

By day and in rain: Low western sun turns the west front and the gold bulbs bright; the arched
glass takes the sky. In rain the granite steps and approach go dark under the warm walls, and
the street lamps give highlights on the wet paving.

## 8. Detail level and budget

L3 (hero landmark, gold refit 2026-12-19, fix round 1 the same day). Triangle budget 6000 (the L3
cap): measured 5857 by `check_mesh_quality.gd --site=sobor_magdaleny`. The massing with the gilt
lathes and orbs, the four tower bases, 21 Corinthian columns, the wide steps, the mouldings, the
gables' archivolts and roundels, the 16 kokoshniks and the chapel porch take about 5100; the facade
parts the rest.

```sh
python3 -I tools/facade_budget.py tenement_window:30 casement_dressed:6 gateway:3 lesenes:1:11 shade:13 --base=5100 --budget=6000
```

Review the turntable, top and orbit comparison, and driving-zoom closeups in day, dusk, night
and dead of night, plus a true top-down plan tile (`--topdown`) and a drum close-up.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | cross-plan prism on a granite plinth | roughly 32 × 28 m oriented, 11.2 m spring height, plinth 1.7 m | cathedral footprint | M_STONE yellow ochre and grey granite | low cross-plan mass |
| frontispiece | two pylons and a flat entablature | 10.4 m wide, 1.25 m deep, 4.7 m high | west arm front | M_STONE yellow, granite foot, dark metal top | entrance front |
| columns | Corinthian kit_column pairs | 0.33 m radius, 4.7–10.5 m | on the two pylons | M_STONE pale yellow | paired columns |
| steps | seven granite treads | 10.3 m wide, 1.2 m rise, 2.5 m out before the pylons | before the frontispiece and into the door recess | M_STONE granite `#96938a` | entrance base |
| portal | kit_door, two small columns a side, gilt crosses | 2.1 m door, columns 1.2–3.9 m | back of the recess | M_STONE dark wood, M_GOLD | the door |
| portal arch | half ring and tympanum with roundel | 2.5 m radius from 4.7 m | over the entablature | M_STONE pale and deeper yellow | arched panel |
| barrels | four half-round roofs with zakomara rims | about 10–12 m wide, ridge around 17 m | axial ends | M_STONE blue-grey metal, pale rim | short round gables |
| west gable | nine blind arches, two stepped half rings, roundel in its own ring | rings 0.35 m, roundel 2.2 m across in a 2.7 m ring | west zakomara | M_STONE pale yellow, deeper yellow arches | gable ornament |
| side bays | window, pilasters, capped cornice, small zakomara with roundel | 5.7 m wide | both west side bays | M_STONE | belfry bases |
| tower bases | square blocks flush with the corner bays, cornice and dark flashing under the drum, small gables with roundels on the outer faces | 5.6 × 5.7 m, 11.2–15.35 m | four corners | M_STONE yellow, dark metal top | square belfry bases |
| gables | transept and east archivolts and roundels | 0.32 m rings, roundels 0.8 / 0.62 m | transept and east zakomaras | M_STONE pale yellow | gable ornament |
| chapel porch | box on a pale granite foot, arched opening, two columns, side arch, half-round gable with roundel, curved hood, cross | 2.9 × 1.9 m, 4.4 m high | before the north-west side bay | M_STONE yellow and pale granite, blue-grey hood, M_GOLD cross | small kiot |
| apse | round-ended wall and half-dome | 5 m east projection, top around 14 m | east end | M_STONE yellow and blue-grey metal | sanctuary |
| crossing | hipped shoulder and octagonal drum | roof to 18.3 m, drum to about 28 m | crossing | M_STONE yellow and blue-grey metal | tall central drum |
| towers | octagonal drums on the square bases | drum feet 15.35 m, caps around 22 m | four corners | M_STONE yellow and blue-grey metal | west belfries open-arched |
| onions | five gilt lathes on dark metal rings | central 10.7 m wide and 7 m tall, corner bulbs about 4.3 m wide, 0.65 as tall | on the drums | M_GOLD `#d6a943`, ring `#4a4f55` | five gold crowns |
| orbs and crosses | gilt balls and three-bar crosses | orb 0.46 / 0.3 m radius, cross 1.75 / 1.28 m | on the onion tips | M_GOLD | gold finials |
| arches | kit_tenement_window Head.ARCH and kit_casements | tall nave openings and drum windows | front rhythms and drum faces | M_STONE and panes | arched register |
| frieze | pointed kokoshniks in relief | two per drum facet, 0.35 m proud | under the central onion | M_STONE pale yellow on a dark recess `#5a4a30` | crown band |
| wash | kit_flood FLOOD_CREAM | whole masonry surface | cathedral walls | floodlit M_STONE | warm night light |

# Padel hall on the Błonia (in game: PALETY PADEL, parody of the real club)

## 1. Identity

A big temporary-looking membrane hall for padel on the Błonia, the paved meadow north of Stadion Narodowy, between the stadium car parks and the tram line on Aleja Zieleniecka. The real club has 10 covered, heated courts (blue courts, red posts) and opened its hall in 2026 (Street View of September 2026 shows it finished; Mapillary of May 2026 still shows open-air courts). On screen it is a parody, **PALETY PADEL** ("pallets", a pun on the paddles), never the real club's name. Features that make a passer-by name it:

1. **One long, low, bright-white gabled membrane hall**, about 58 m long and 36 m wide, long axis running NNW to SSE parallel to Zieleniecka; a shallow roof with one straight ridge and no dormers or plant.
2. **Regular aluminium portal frames every ~3.2 m** (18 bays on the long sides, counted on Street View), read as thin grey vertical legs on the walls and slightly darker seams across the roof.
3. **A glazed lower band**: the bottom ~2.2 m of every wall is clear, so the blue court floors and the dark glass court walls show through, under a pale grey-white upper wall band to the eave.
4. **Plain triangular gable ends** at the north and south, white membrane, with the same glazed lower band and a double door.
5. A black-green mesh fence along the east side and coaches and cars parked along the west service road.

## 2. Massing

3D check: refs/rakiety/3dtiles/rakiety_top.png 2026-12-11, with the eight orbit views `rakiety_h000.png` through `rakiety_h315.png` (`node tools/tiles3d/render.mjs --lat=52.2425574 --lon=21.0482212 --slug=rakiety --area=90`). The 3D Tiles capture is OLDER than the hall: it shows the site while the frames were being put up (bare aluminium portal frames over the hall's footprint, a short white-covered tent at its north end and a second bare frame further north). The footprint, axis and frame spacing are read from that capture; the finished cover, wall bands and gable ends are read from Street View of 2026-09 (refs/rakiety/photos/). Top view scale 0.194 m/px (range 269 m, 60° over 1600 px), centre = the pin at game (1651.3, −946.2).

Map survey: `python3 -I tools/massing_parts.py 1630,-960,1720,-840 --heights` prints 0 mapped parts: OSM in our bake has no building here (the hall is newer than our extract), the ground is grass and paving.

Footprint (game metres, +x east, +z south), a rectangle 36 × 58 m, long axis bearing 164° (unit along the hall from north to south `(0.276, 0.961)`, across from west to east `(0.961, −0.276)`):

- north-west (1645.5, −943.3), north-east (1680.1, −953.2), south-east (1696.1, −897.5), south-west (1661.5, −887.6).

Length (fixed after the first build, 2026-12-11): the 3D Tiles frame is 96 m long, but the finished hall in Street View 2026-09 is not. From the Zieleniecka pano (52.242458 N 21.049664 E) the hall's south gable stands in the open at bearing ~249° with bare paving and sky beyond it (E1UY h240/h260), which puts the south end about 45–58 m south of the north end; the builder (Gemini) triangulated ~58 m from three panos and counted 18 bays on h260. The north end and axis match the frame. So the hall is the north 58 m of the old frame; the frame's southern 38 m is open ground now.

Check against Street View: from the pano at 52.242458 N 21.049664 E (Zieleniecka, east of the hall) the hall's north gable stands at bearing ~287° and the frame's north-east corner computes to 283°; from the pano at 52.242013 N 21.049881 E the north gable reads at ~306–311° and computes to 308°. The south gable is seen in the open from the Zieleniecka pano (see Length above).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Padel hall, centre about (1671, −920) | none: no OSM outline, no LoD2 (hall built 2026, after our extract) | A long bare portal-frame skeleton 36 × 96 m, gable trusses across, long axis 164°; Street View 2026-09 shows the finished white gabled membrane hall over only its north ~58 m (18 bays), eave ~5.5 m, ridge ~10 m | fixed: built new as one gabled hall 36 × 58 m, 18 bays, eave 5.5 m, ridge 10.0 m, on the north part of the frame |
| Southern 38 m of the 3D Tiles frame, about (1688, −873) | none | Bare portal frames continuing south | differs: Street View 2026-09 (E1UY h240) shows open paving south of the hall's south gable; not built |
| Short white tent at the hall's north end, about (1660, −958) | none | A white-roofed tent ~39 × 23 m overlapping the hall's north end, slightly rotated | differs: the construction-stage cover; Street View 2026-09 from the north (0kA4 h230/h250) shows open ground there, so it is not built |
| Second bare frame further north, about (1640, −1030) | none | Another skeleton frame ~37 × 80 m north of the gap | not ours: a dismantled event frame; 2026-09 Street View h250 from the north shows open ground and fence, nothing is built |
| Small white tent west of the hall, about (1655, −915) | none | A small 10 × 16 m white tent beside the west side | differs: a site tent of the construction stage, not in the 2026-09 photos; not built |
| Stadion Narodowy | its own site to the south | Red-white bowl and mast ring beyond the trees | not ours: the stadium landmark in praga.gd |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east (long side) | Aleja Zieleniecka and the tram line | 90 | refs/rakiety/photos/E1UY3HozGOvuOW0bu9Bmyw_h260.jpg, refs/rakiety/photos/E1UY3HozGOvuOW0bu9Bmyw_h280.jpg, refs/rakiety/photos/E1UY3HozGOvuOW0bu9Bmyw_h240.jpg | yes | one unbroken 58 m wall of 18 equal bays between thin grey aluminium legs; bottom ~2.2 m clear glazing with blue court floor, dark court glass and a few dark posts behind; above it a pale grey-white membrane band to a straight eave; the white roof rises gently to one ridge; a black-green mesh fence in front |
| south (gable) | the stadium approach and car park | 0 | refs/rakiety/photos/xHS3IpwNReDqKDoAoWPinA_h290.jpg | yes | seen obliquely from the south-east: a plain low white triangle over the wall bands, same lower glazed band, frame legs at the corners; coaches parked at its foot |
| north (gable) | the gap towards the northern car park | 180 | refs/rakiety/photos/xHS3IpwNReDqKDoAoWPinA_h310.jpg, refs/rakiety/photos/0kA4iJKrNs-fVVlI4nxFSA_h210.jpg | yes | white triangular gable end with the ridge line, same two wall bands as the long side; entrance doors at the foot (the club's access is from this side of the service road) |
| west (long side) | the service road and parked cars | 270 | none (no 2026 photo from the west: Mapillary of May 2026 predates the hall; the frame is symmetric, so the west wall repeats the east wall's 18 bays) | no | not seen in a photo; build as the east side, with one double door at the middle bay as the reception |

Base: a 0.15 m grey concrete kerb (the hall stands on paving). Long walls: 18 bays of ~3.2 m. In each bay, from the ground: 2.2 m clear glazing (dark blue-grey glass showing blue inside), a 0.12 m grey rail, then 3.2 m of pale grey-white membrane to the eave at 5.5 m. Legs: aluminium, 0.20 m wide, standing 0.10 m proud of the wall, at every frame line including the corners. Gable ends: the same two bands up to 5.5 m, then the white membrane triangle up to the 10.0 m ridge; two intermediate gable posts split each gable into three panels. North gable: a 3 m wide double glass door at its middle. West side: a double door in the middle bay.

## 4. Roof

Read from refs/rakiety/3dtiles/rakiety_top.png (frame spacing and axis) and the Street View photos (cover). A symmetric gable over 18 bays: eave 5.5 m, ridge 10.0 m on the long axis, so each slope rises 4.5 m over 18 m (14°). White membrane, slightly cooler and brighter than the walls, with 17 faint darker seams across at every inner frame (0.15 m strips, about 8 % darker). A 0.25 m overhang at the eaves and gables, a thin grey gutter line along both eaves. Nothing on the roof: no plant, no skylights, no chimneys.

## 5. Colour and material

Wall (upper band): pale grey-white membrane `#e6e9ec`, `M_STONE` flat (no window grid). Accent: the glazed lower band, blue-grey glass `#5d7a96` with the court blue `#2f63b8` showing through, `M_PAVILION` glass. Frames: aluminium legs and rails `#9aa0a6`. Roof: white membrane `#f2f4f5`, seams `#dcdfe2`. Kerb: `#9c9a94`. Fence: dark green-black `#2b332e`. The sign: white letters on a dark navy board `#1f1d3d`, a red racket arc `#d9312b`.

## 6. Ground

The hall stands on paving between the service road (west) and the footpath and tram line (east). Along the east side, 2 m off the wall, a 2 m mesh fence runs the hall's 58 m length (dark green-black panels with posts every 2.5 m), as in the east photos. At the north gable door: a 4 × 2 m paved apron and the club's sign board on two posts, 3 m high, with **PALETY / PADEL** on two lines. Do not add parked cars (traffic owns them).

## 7. Night and hours

Night check: no night photo (none found for a hall finished in autumn 2026; the club plays 7:00 to 24:00 and heats the courts in the evening, so the whole hall is lit inside until midnight), family default
Family: screens and shop glass
Profile: glass_lantern (the membrane glows evenly from inside while the courts are open; the glazed lower band is the brightest band)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glazed lower band on all four sides (court lights through clear glazing) and the two entrance doors | cool white with blue from the courts (`#d8e6ff`) | dusk to 24:00 | `kit_lobby(..., closes = true)` |
| letters | PALETY / PADEL sign at the north door | white letters, red arc | dusk to 24:00 | neon sign word in `neon_signs.gd` LANDMARK_WORDS |

By day and in rain: the white roof catches the low sun and reads as the brightest thing between the dark trees of Park Skaryszewski and the stadium; in rain the wet paving of the service road mirrors the lit lower glazing as a cold blue-white strip.

## 8. Detail level and budget

L2, triangle budget 1550 (a plain shed: two slopes, two gables, 38 wall legs, 17 seams, two wall bands, fence, sign).

Shots to take:
- Turntable (`tools/turntable.sh padel_blonia`): all sides lit, flat, silhouette and night, plus the top.
- Facade sheet (`tools/closeups.sh padel_blonia`): the east side and the north gable at driving zoom, day, dusk, night.
- Compare sheets (`python3 -I tools/refs_compare.py padel_blonia` and `--sides`, local in `refs/` only).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall_walls | four wall prisms in two bands: glazed lower band and membrane upper band | 36 × 58 m, lower 0–2.2 m, rail 2.2–2.32 m, upper 2.32–5.5 m | the footprint in section 2 | `M_PAVILION` glass `#5d7a96` lower, `M_STONE` membrane `#e6e9ec` upper | glazed band with blue courts behind |
| hall_roof | gable roof, two slopes and 0.25 m overhang | eave 5.5 m, ridge 10.0 m along the long axis | over the footprint | `M_STONE` white membrane `#f2f4f5` | the long white roof |
| gable_ends | two triangular membrane panels with two posts each | 36 m base, 4.5 m high | north and south ends | `M_STONE` `#e6e9ec`, posts `#9aa0a6` | plain gable ends |
| frame_legs | thin boxes on every frame line, both long sides | 0.20 × 0.10 × 5.5 m, 19 per side | every ~3.2 m along both long walls | `M_STONE` aluminium `#9aa0a6` | regular portal frames |
| roof_seams | thin strips across both slopes | 0.15 m wide, 17 strips | at every inner frame line | `M_STONE` `#dcdfe2` | membrane panel seams |
| doors | glass double doors with a grey frame | 3.0 × 2.4 m north, 2.4 × 2.4 m west | north gable middle; west side middle bay | `M_PAVILION` glass, frame `#9aa0a6` | entrances, lit at night |
| east_fence | mesh fence panels with posts | 2.0 m high, 58 m long | 2 m east of the east wall | `M_STONE` `#2b332e` | fence along Zieleniecka |
| sign | board on two posts with neon words | 3.2 × 1.4 m board, 3 m to the top | on the apron 4 m north of the north door | `M_STONE` navy `#1f1d3d`, neon white and red | PALETY / PADEL parody sign |

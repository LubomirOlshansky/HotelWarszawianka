# Padel hall on the Błonia (in game: PALETY PADEL, parody of the real club)

## 1. Identity

A big temporary-looking membrane hall for padel on the Błonia, the paved meadow north of Stadion Narodowy, between the stadium car parks and the tram line on Aleja Zieleniecka. The real club has 10 covered, heated courts (blue courts, red posts) and opened its hall in 2026 (Street View of September 2026 shows it finished; Mapillary of May 2026 still shows open-air courts). On screen it is a parody, **PALETY PADEL** ("pallets", a pun on the paddles), never the real club's name. Features that make a passer-by name it:

1. **One long, bright-white gabled membrane hall**, about 58 m long and 36 m wide, long axis running NNW to SSE parallel to Zieleniecka; a clean ~21° pitched roof (6.0 m eave, 12.8 m ridge) with one straight ridge and no dormers or plant.
2. **Regular aluminium portal frames every ~3.2 m** (18 bays on the long sides, 6 bays on each gable end with a centre post to the apex), read as thin grey vertical legs on the walls and slightly darker seams across the roof.
3. **A two-band PVC wall**: the bottom ~45 % (~2.7 m) of every wall is clear glazing showing the blue court turf and dark glass/mesh walls behind, topped by a bright white horizontal valance hem and a ~55 % white upper membrane band to the eave.
4. **A dark navy modular clubhouse block** along the south gable (24 × 5 × 3.2 m, flat roof, three grey AC condensers on its south face, dark indigo sign panel on its west end facing the service road with **KORTY DO PADLA** and **PALETY / PADEL**) and a **red-and-white modular kiosk container** (3 × 3 × 2.65 m) standing off the north-west corner.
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
| Padel hall, centre about (1671, −920) | none: no OSM outline, no LoD2 (hall built 2026, after our extract) | A long bare portal-frame skeleton 36 × 96 m, gable trusses across, long axis 164°; Street View 2026-09 (E1UY h260, 44cq h096, 53nu h131, KkLF h032) shows the finished white gabled membrane hall over only its north ~58 m (18 bays), eave ~6.0 m, steeper ~21° gable pitch (~12.8 m ridge on the 36 m footprint) | fixed: built new as one gabled hall 36 × 58 m, 18 bays, eave 6.0 m, ridge 12.8 m, on the north part of the frame |
| Navy clubhouse block at south gable, about (1678, −889) | none | Not in older 3D Tiles; Street View 2026-09 (KkLF h032) shows a 24 × 5 × 3.2 m flat-roofed navy modular container block along the south gable from ~3.5 m east of the SW corner, with west-facing sign panel and three south AC units | fixed: built new grounded on local terrain |
| Red-and-white kiosk container off NW corner, about (1649, −952) | none | Not in older 3D Tiles; Street View 2026-06 (3N5U h190) and 2026-09 (53nu h131) show a 3 × 3 × 2.65 m red-framed white modular kiosk ~5.2 m north of the NW gable end | fixed: built new grounded on local terrain |
| Southern 38 m of the 3D Tiles frame, about (1688, −873) | none | Bare portal frames continuing south | differs: Street View 2026-09 (E1UY h240) shows open paving south of the hall's south gable; not built |
| Short white tent at the hall's north end, about (1660, −958) | none | A white-roofed tent ~39 × 23 m overlapping the hall's north end, slightly rotated | differs: the construction-stage cover; Street View 2026-09 from the north (0kA4 h230/h250) shows open ground there, so it is not built |
| Second bare frame further north, about (1640, −1030) | none | Another skeleton frame ~37 × 80 m north of the gap | not ours: a dismantled event frame; 2026-09 Street View h250 from the north shows open ground and fence, nothing is built |
| Small white tent west of the hall, about (1655, −915) | none | A small 10 × 16 m white tent beside the west side | differs: a site tent of the construction stage, not in the 2026-09 photos; not built |
| Stadion Narodowy | its own site to the south | Red-white bowl and mast ring beyond the trees | not ours: the stadium landmark in praga.gd |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east (long side) | Aleja Zieleniecka and the tram line | 90 | refs/rakiety/photos/E1UY3HozGOvuOW0bu9Bmyw_h260.jpg, refs/rakiety/photos/E1UY3HozGOvuOW0bu9Bmyw_h280.jpg, refs/rakiety/photos/E1UY3HozGOvuOW0bu9Bmyw_h240.jpg | yes | one unbroken 58 m wall of 18 equal bays between thin grey aluminium legs; bottom ~45 % (~2.7 m) clear glazing with blue court turf and dark court glass/mesh behind, white valance hem at the band joint, ~55 % pale white membrane band to the 6.0 m eave; white ~21° pitched roof with 17 seams; black-green mesh fence in front |
| south (gable) | the stadium approach and car park | 0 | refs/rakiety/photos/KkLFfzveFWwTWsqKn92PNQ_h032.jpg, refs/rakiety/photos/xHS3IpwNReDqKDoAoWPinA_h290.jpg | yes | 6 equal gable bays (5 intermediate posts, centre post to ridge apex), ~20.5° white triangular gable over the 45 %/55 % wall bands; in front of the south gable from ~3.5 m east of the SW corner stands the 24 × 5 × 3.2 m dark navy flat-roofed clubhouse with three grey AC units and an east door on its south wall and the dark indigo KORTY DO PADLA / PALETY PADEL sign panel on its west face |
| north (gable) | the gap towards the northern car park | 180 | refs/rakiety/photos/53nuMGoY3i0tm8Cd86ChdQ_h131.jpg, refs/rakiety/photos/0kA4iJKrNs-fVVlI4nxFSA_h210.jpg | yes | 6 equal gable bays (5 intermediate posts, centre post to ridge apex), ~22.8° white triangular gable over the 45 %/55 % wall bands; open entrance doorway in bay 2 from the NE corner; no freestanding sign board; 5.2 m north of the NW quadrant stands the 3 × 3 × 2.65 m red-framed white modular kiosk container with north and west windows |
| west (long side) | the service road and parked cars | 270 | refs/rakiety/photos/44cqxH5QyQ1ajPF3hhGUGw_h096.jpg, refs/rakiety/photos/53nuMGoY3i0tm8Cd86ChdQ_h131.jpg, refs/rakiety/photos/KkLFfzveFWwTWsqKn92PNQ_h032.jpg | yes | 18 equal bays between thin silver-aluminium legs; thin white PVC bottom skirt (~0.2 m), ~45 % (~2.5 m) clear lower glazing showing blue court turf and dark glass/mesh walls behind, prominent bright-white horizontal valance / rolled-curtain hem at the band joint, ~55 % white upper membrane band to a straight white eave; no protruding framed door |

Base: a 0.12 m grey concrete base under a 0.12 m white PVC bottom skirt. Long walls: 18 bays of ~3.22 m. In each bay, from the ground: clear lower glazing up to 2.70 m (~45 % of the 6.0 m eave, dark blue-grey glass showing cobalt-blue court turf inside), a 0.22 m bright-white horizontal valance/hem band at the joint, then pale white membrane up to the 6.0 m eave (~55 %). Legs: silver aluminium, 0.18 m wide, standing 0.14 m proud of the wall, at all 19 frame lines including corners. Gable ends: the same two bands up to 6.0 m, then the white membrane triangle up to the 12.8 m ridge (~20.7° pitch on the 36 m width); five intermediate gable posts split each gable into 6 equal bays with the centre post running to the apex. North gable: a 2.8 m wide double glass entrance door in bay 2 from the NE corner. South gable: fronted by the 24 × 5 × 3.2 m navy clubhouse block starting 3.5 m east of the SW corner.

## 4. Roof

Read from refs/rakiety/3dtiles/rakiety_top.png (axis), refs/rakiety/photos/53nuMGoY3i0tm8Cd86ChdQ_h131.jpg (22.8° north gable), and refs/rakiety/photos/KkLFfzveFWwTWsqKn92PNQ_h032.jpg (20.5° south gable). A symmetric gable over 18 bays: eave 6.0 m, ridge 12.8 m on the long axis, so each slope rises 6.8 m over 18 m (20.7°). White membrane, slightly brighter than the walls, with 17 faint darker seams across at every inner frame (0.15 m strips, about 8 % darker). A 0.25 m overhang at the eaves and gables with a crisp white fascia line. Nothing on the roof: no plant, no skylights, no chimneys. The south clubhouse and NW kiosk have flat dark/pale sheet roofs.

## 5. Colour and material

Wall (upper band): pale white membrane `#e6e9ec`, `M_STONE` flat; valance and eave fascia `#f1f3f5`. Accent: the glazed lower band, cool dark glass `#3f5c80` with cobalt-blue court turf `#2f63b8` (confirmed on 3N5U h190 / Ha5Y h211) showing through, `M_PAVILION` / closing `M_PANE` glass. Frames: aluminium legs `#9aa0a6`. Roof: white membrane `#f2f4f5`, seams `#dcdfe2`. Kerb: `#9c9a94`. Fence: dark green-black `#2b332e`. Clubhouse: dark navy container `#1c3766`, fascia `#14264a`, AC boxes pale grey `#d4d0c6`, west sign panel indigo `#1f1d3d` with white neon text and red racket arc `#d9312b`. Kiosk: signal-red steel frame `#b82927`, pale off-white corrugated panels `#d8dad6`, white window frames `#f1f3f5`.

## 6. Ground

The hall stands on paving between the service road (west) and the footpath and tram line (east). Along the east side, 2 m off the wall, a 2 m open mesh fence runs the hall's 58 m length (dark green-black posts every ~2.5 m with four horizontal rails), as in the east photos. Along the south gable (0.3 m off the wall, starting 3.5 m east of the SW corner) stands the 24 × 5 × 3.2 m navy modular clubhouse with its west sign face turned to the service road (**KORTY DO PADLA** / **PALETY** / **PADEL**). Off the north-west corner (4.5 m east of NW, 5.2 m north of the north gable) stands the 3 × 3 × 2.65 m red-and-white modular kiosk container. Both annexes sit on their own terrain samples. Do not add parked cars (traffic owns them).

## 7. Night and hours

Night check: no night photo (none found for a hall finished in autumn 2026; the club plays 7:00 to 24:00 and heats the courts in the evening, so the whole hall is lit inside until midnight), family default
Family: screens and shop glass
Profile: glass_lantern (the membrane glows evenly from inside while the courts are open; the glazed lower band is the brightest band)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the glazed lower band on all four sides, the north entrance door, the clubhouse east window and the kiosk windows | cool white with blue from the courts (`#d8e6ff`) | dusk to 24:00 | `kit_lobby(..., closes = true)` |
| letters | KORTY DO PADLA / PALETY / PADEL sign panel on the navy clubhouse's west end face | white letters, red racket arc | dusk to 24:00 | neon sign words in `neon_signs.gd` LANDMARK_WORDS + `M_LAMP` arc |

By day and in rain: the white roof catches the low sun and reads as the brightest thing between the dark trees of Park Skaryszewski and the stadium; in rain the wet paving of the service road mirrors the lit lower glazing as a cold blue-white strip.

## 8. Detail level and budget

L2, triangle budget 1550 (gabled shed with 18 bays, 38 wall legs, 10 gable posts, 17 roof seams, two wall bands with valance, east fence, south navy clubhouse and NW red-and-white kiosk).

Shots to take:
- Turntable (`tools/turntable.sh padel_blonia`): all sides lit, flat, silhouette and night, plus the top.
- Facade sheet (`tools/closeups.sh padel_blonia`): all four sides at driving zoom, day, dusk, night, dead of night.
- Compare sheets (`python3 -I tools/refs_compare.py padel_blonia --slug=rakiety` and `--sides`, local in `refs/` only).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall_walls | four wall prisms in two bands with white bottom skirt and valance | 36 × 58 m, skirt 0.12–0.24 m, lower glass 0.24–2.70 m (45 %), valance 2.66–2.88 m, upper 2.88–6.00 m (55 %) | the footprint in section 2 | closing `kit_lobby` glass `#3f5c80` + court blue `#2f63b8` lower, `M_STONE` `#e6e9ec` upper, `#f1f3f5` valance | 45/55 two-band PVC wall with blue courts behind |
| hall_roof | gable roof, two slopes and 0.25 m overhang | eave 6.0 m, ridge 12.8 m (~20.7° pitch) along the long axis | over the footprint | `M_STONE` white membrane `#f2f4f5`, white fascia `#f1f3f5` | steep bright-white membrane roof |
| gable_ends | two triangular membrane panels with five intermediate posts each | 36 m base, 6.8 m rise (6 bays) | north and south ends | `M_STONE` `#e6e9ec`, posts `#9aa0a6` | 6-bay gable ends with centre ridge post |
| frame_legs | thin boxes on every frame line, both long sides | 0.18 × 0.14 × 5.88 m, 19 per side | every ~3.22 m along both long walls | `M_STONE` aluminium `#9aa0a6` | regular 18-bay portal frames |
| roof_seams | thin strips across both slopes | 0.15 m wide, 17 strips | at every inner frame line | `M_STONE` `#dcdfe2` | membrane panel seams |
| doors | glass double door in aluminium frame | 2.8 × 2.7 m | north gable, bay 2 from NE corner | closing `kit_lobby` glass, frame `#9aa0a6` | north entrance, lit dusk to 24:00 |
| east_fence | open mesh fence posts with four horizontal rails | 2.0 m high, 58 m long (24 posts, 8 spans) | 2 m east of the east wall | `M_STONE` `#2b332e` | see-through fence along Zieleniecka |
| clubhouse | flat-roofed modular container block with 3 AC units, east door/window and west sign panel | 24.0 × 5.0 × 3.2 m | 0.3 m south of south gable, starting 3.5 m east of SW corner | `M_STONE` navy `#1c3766`, fascia `#14264a`, indigo sign `#1f1d3d`, `M_LAMP` red arc, white neon KORTY DO PADLA / PALETY / PADEL | south navy clubhouse and parody sign |
| kiosk | flat-roofed modular container with red steel frame, white panels and north/west windows | 3.0 × 3.0 × 2.65 m | 4.5 m east of NW corner, 5.2 m north of north gable | `M_STONE` red `#b82927`, panels `#d8dad6`, white frames `#f1f3f5`, closing lit windows | NW red-and-white kiosk container |

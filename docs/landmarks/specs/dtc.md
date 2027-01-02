# Domy Towarowe Centrum (the Eastern Wall's stores): spec

Site key `dtc` in `game/scripts/landmarks/centre.gd` (`_find_dtc`, `_build_dtc`, `_dtc_sign`).
Sawa stands at game x −883, z 211, on the east side of Marszałkowska and faces west. Its north corner and
west curtain wall are identified by the signs in `refs/dtc/real/front2024_m008_1035146838080975.jpg`.
Written 2026-11-01 in a cloud thread (first scene item 3, docs/design/first-scene.md) from
the OpenStreetMap parts in `centrum.json`: each store is mapped in 3D (a glazed ground floor
0 to 5.5 m, the curtain-wall box 5.5 to 17.5 m whose outline is the named landmark, and top
parts to 20.5-23.5 m). The reference photos live on the Mac (`refs/`) and were not reachable
here: values marked *(photo check)* are the ones the side-by-side check should confirm.

**Mac photo check, 2026-11-01 (spec A, start spot `--at=-961.6,95.0 --heading=339.8`)**: the
curtain wall is dark blue-grey reflective glass (#56656e), not green-teal, in a vertical-led grid
(strong dark grey #3f474c mullions every 1.5 m, only a thin spandrel line per floor, new skin
S_EASTWALL); the shop floor is dark and 4-5 m deep under the cantilever; the soffit and fascia
are light aluminium #c9cdcf; the top storey stands back 3 m on the long sides and 8 m at the
ends; its roof lights are small square skylights in pairs and 2 x 2 clusters with curved vents
and a few big plant boxes; Junior's roof is stepped; printed ad banners hang on the faces the
camera sees. The sections below are updated to it.

**Photo pass, 2026-11-08** (thread "Rebuild Rotunda and Eastern Wall stores"): F's photo set
`/mnt/project-files/pkin-surroundings/photos/E1-centre/` (the drone and Varso aerials, the
Marszałkowska front by day and at dusk, Junior's corner, the 2025 Junior front, the Wiecha side by
day and night), F's aerials M015/M016/M023 (`~/Documents/warsaw-other-buildings-part/`), the Mac's
`refs/dt_centrum/` (Commons 1-4, ortho) and Mapillary (Wars's street face 2024-09 straight on, 14
photos; Sawa 9; Junior 8). What the photos changed:
- **The curtain wall is pale blue-grey glass (#7f97a4) in big panes**, a light silver grid (mullions
  every 3 m, four rows of 2.7 m), not dark glass with strong dark mullions: the 2026-11-01 check
  was a dusk view. Skin S_EASTWALL redrawn.
- **The cornice is a light band 0.9 m deep** along the roof edge.
- **The top storey is a light grey louvred screen** (#b4babd, skin S_FINS), not pale panels; it
  carries the shops' boxes on the street face: Junior UNIKAT, Sawa PÓŁ CENY (the off-price store,
  parody), Wars TAK MAKS (`eastern_wall_shops.json`, `top`).
- Not changed (the photos agree): the massing and set-backs, the recessed shop floor under the
  aluminium fascia, the roof's skylights and vents, the banners and shop fronts (from F's photos,
  2026-11-05).
- Still to shoot (only F): Sawa's street face straight on (Mapillary has none since 2021), the
  three stores' east (Wiecha) faces in daylight, the roof from the Metro footbridge.

**Photo pass 2, 2026-11-15** (thread "Rebuild Wars Sawa Junior at the start"; F's 7 photos of the stores and their arcade, 2026-11):
- **The roof crown is bronze vertical louvres** (#8a6d4a, solid: the S_FINS skin draws silver-white fins and the building shader is at its budget), running nearly to the ends (3 m off the ends, 1.6 m in from the long sides) with **rounded corners** (3.5 m).
- **The wall is frosted pale green-grey** (#a6bdb4) in big panes with **dark strip-window panels** on the street faces (banners with no words in `eastern_wall_shops.json`).
- **The arcade's ceiling is white and slatted** (#eceeea) with a row of small recessed lights (lit at night) and a few dark dome cameras (`_dtc_ceiling`).
- **Junior's cube**: a silver box hung at the south end of Junior's street face, the green bullseye and JUNIOR on its street face and its arcade face (`_dtc_cube`); a white rooftop sign box with CITY in blue beside it (`_dtc_corner_box`).
- **Ads, parodies only**: BUCIK obuwie (black), MANGUSTA (white wall), TRZY PASKI (sportswear, black), PÓŁ CENY (peach posters), UNIKAT's poster stack stays.
- **People under the arcade**: five standing sites `street_arcade_*` in crowds.gd FIRST_SCENE (window gazers, bags) next to the walkers of `BUSY_BANDS`.
- Triangle budget 2250 (2223 measured; was 1950).

**Street-level refit, 2026-12-31** (Mapillary references in the facade table). Junior's six west
leases and north lease run along the recessed shop wall. At a mapped jog a lease carries through as
glazing on the adjacent segment. Pale stone fills the gaps between leases and a grey-beige band
closes the wall above the signed fascias. Sawa has six west shops and a second door into the
corner bookshop on the south return. Both stores have warm-toned display backs behind dark
frames, with silhouettes of mannequins or goods. Wars keeps its tenant mix.

**Round 2, 2027-01-01** (Behind views in `refs/round2/`). Wars's west and south
runs use the recessed fronts from `eastern_wall_shops.json`. On Marszałkowska,
PUDERNICA, KIKS and PSTRYK lead to TAK MAKS. KROMKA and GRZBIET fill the stretch
to POPIEL and the two-storey FROGS XXL corner. FROGS, POPIEL and DOKŁADKA continue
along Widok. Sawa's north and south ends and Junior's north return continue the
warm displays and coloured fascias. The new street words are at least 0.5 m tall
with light from the established night shader mode.

## 1. Identity

Zbigniew Karpiński's three department stores of 1962-1970 on Marszałkowska's east side,
between Świętokrzyska and Aleje Jerozolimskie, opposite the Palace. Junior stands right of
the car at the game's start; Sawa and Wars follow south towards the Rotunda. What makes a
passer-by say "the Eastern Wall's stores":

1. **Long, low glass boxes** (17.5 m) against the Palace and the towers behind them.
2. **The box floats over a recessed glazed shop floor**: the upper floors cantilever over the
   pavement on all sides, an aluminium slab edge over the shop windows.
3. **Sawa's alternating glass**: four rows of milky blue-green panes, clear windows to the two
   sales floors, and flush pictures or a near-black panel.
4. **The Sawa arcade and strip of pleached trees**, with the lower red-trimmed link at the south end.
5. **Junior and Wars's names on the roof**, read from far down Marszałkowska.

## 2. Massing

Per store, all from its OSM parts (no frame of its own: the parts are in world plan).

| Volume | Plan | Heights above ground | Source |
| --- | --- | --- | --- |
| Shop floor | the outline drawn in 4.5 m, cut to the largest mapped part with mh 0 and h <= 6.5 (its jogs are the mapped piers) where that is deeper | 0 (from -0.4) to 5.5 m | OSM part h 5.5, #B2E1C7 |
| Fascia | the landmark outline | 5.5 to 6.3 m | the slab edge |
| Curtain wall | the landmark outline | 6.3 to 17.0 m | OSM part h 17.5, mh 5.5, #78B3A1 |
| Cornice and roof | the landmark outline | 17.0 to 17.5 m | |
| Top storey | the outline drawn in 3 m, cut back 8 m from each end along the street (photos: 6-10 m) | 17.5 to 20.5 m | OSM parts h 20.5-23.5, #E4E5DE |
| Junior's raised strip | the top storey's east half | 20.5 to 21.7 m | photo check |

Ground: the lowest terrain under each outline. Junior: 25 x 100 m; Sawa: 27 x 107 m; Wars:
27 x 85 m.

3D check: refs/dtc/3dtiles/dtc_top.png 2026-12-01 (the top and orbit views and F's aerial photos were read on the Mac on 2026-12-01 per the build commits; this table is from tools/massing_parts.py and the code of PR #1264. game/map/lod2.bin was not present when it was written, so LoD2 roof levels are not measured here).

The 2026-12-01 code (F's aerial of Domy Towarowe Centrum, PR #1264): the glazed links stand only
in the gaps between the stores, the raised crown stands only on Junior's north end and Wars's
south half, one-storey-lower service boxes step along every east side, a continuous sedum run
follows the street side. The 2026-11-01 table above is the first model; this table wins.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Junior shop floor | part at -931, 80: h 5.5 m (OSM tag only), 30 corners, 91 x 24 m, 2116 m2 | glazed shop floor set back under the cantilever | match: shop floor 0 to 5.5 m, set back 4.5 m, fascia 0.8 m |
| Junior box | part at -931, 71: h 17.5 m (OSM tag only), 16 corners, 97 x 30 m, 2875 m2 | one long curtain-wall box | match: curtain wall to 17.5 m, cornice 0.9 m |
| Junior crown | part at -931, 79: h 20.5 m (OSM tag only), 12 corners, 86 x 23 m, 1812 m2 | a lower bronze-louvred crown on the north end only | differs: the map's 20.5 m part spans the whole store; built 3.6 m high on the north end only (F's aerial) |
| Sawa shop floor | part at -875, 215: h 5.5 m (OSM tag only), 28 corners, 99 x 24 m, 2295 m2 | glazed shop floor | fixed: west refit, 0 to 5.5 m, outer glass 4.65 m inside the upper box; mapped east shop datum kept |
| Sawa box | Sawa at -883, 211: h 17.5 m (OSM tag only), 20 corners, 104 x 30 m, 3100 m2 | one long curtain-wall box, no crown | match: west refit keeps the mapped 17.5 m slab, 16.9 m glass head; thin pavilion visible in the 2024–26 street photos |
| Sawa and Wars tops | parts at -863, 249 (h 20.5 m, 42 corners, 194 x 24 m, 4497 m2) and -869, 247 (h 23.5 m, 44 corners, 194 x 24 m, 3597 m2) | the 3D view shows no 20 to 23 m volume over Sawa | differs: the two 194 m map volumes overstate the height. Sawa's street photos show a narrow 2.76 m pavilion; Wars's south crown retains its 3.6 m height |
| Wars shop floor | part at -846, 294: h 5.5 m (OSM tag only), 26 corners, 83 x 24 m, 1915 m2 | glazed shop floor | match: 0 to 5.5 m |
| Wars box | Wars at -853, 308: h 17.5 m (OSM tag only), 29 corners, 84 x 30 m, 2489 m2 | one long curtain-wall box | match: 17.5 m |
| Wars-Sawa link | parts at -868, 260: h 17.5 m (20 x 30 m, 545 m2) and h 5.5 m (8 x 18 m, 138 m2), unnamed | a glazed link, lower, narrower and farther back from the street | fixed: the glass link is 0.85 m lower at the street edge, with the existing upper line along Pasaż Wiecha |
| Junior-Sawa gap | no part; footpaths cross it | an open street with parked cars (Mapillary 1289763325519989 of 2024-09, 133908462404550 of 2022-07) | fixed 2026-12-31: the code drew a second glazed link here, with no collider; removed, and the two store ends it hid are dressed |
| service boxes | not mapped | lower boxes stepping along the east sides | fixed: two boxes per store, 13.7 m and 10.8 m, on the east side (`_dtc_service`); heights not measured on the view |
| Scena Relax | part at -886, 97: h 14.0 m (OSM tag only), 6 corners, 38 x 24 m, 910 m2 | a low block between Junior and Sawa | not ours: its own model `_build_scena_relax` |
| slabs and Dom pod Orlami | parts at -862, 86 (h 37.3 m, 41 x 12 m), -853, 190 (h 37.3 m, 67 x 9 m), Dom pod Orłami at -832, 44 (h 20.8 m, 51 x 29 m) | the housing slabs and the house behind the stores | not ours: sites `slabs` and the map's own extrusion |
| Eastern Wall towers | parts at -898, 59 (h 75.0 m, 29 x 16 m) and -816, 264 (h 75.0 m, 28 x 1 m) | the 75 m point blocks | not ours: sites `tower_white` and `tower75` (their specs) |

## 3. Facade, base to top

- **Base (0–5.5 m)**: slim dark joinery, glazed double doors and warm displays set back about
  4.5 m under the slab. Junior is framed along the whole west and north shop walls. The catalogue
  supplies the names and colours of HEJ BEJBE, SZAFISKO and ROSOMAK.
- **Fascia (5.5-6.3 m)**: a plain light aluminium band all round (#c9cdcf), the slab's edge; the
  soffit under the cantilever the same aluminium.
- **Middle (6.3-16.6 m)**: pale green-grey glass between the banners. The west ground-floor leases keep their existing layout.
- **Banners**: Junior's cream UNIKAT / NOWA SERIA panel and Wars's PIERÓG SPORT
  and PSTRYK emblems sit below 12 m, with solid printed strokes and gaps of at least 0.12 m.
  LODY and PROMOCJA face Marszałkowska on Wars above them, clear of the LED screen.
- **Shops and ads**: `game/data/eastern_wall_shops.json` places the banners, shops and furniture.
  The `interior` swatch sets the daylight display colour and `goods` selects shelves for small shops.
  The recessed fronts follow the mapped shop wall. The fascia stands 0.20 m proud of the glazing
  and its letters are modelled with `kit_letters`. The glass starts 0.15 m above the higher
  pavement sample and runs to a high transom. A 1.80 m double entrance is set 0.24 m back from
  the display line. A `two_storey` entry still colours the curtain wall's first floor. The
  TAK MAKS portals mark their recessed doors. The Wars–Sawa link has a SZAFISKO
  entrance from the passage and a separate TAK MAKS entrance from Marszałkowska. DOKŁADKA has a wider navy fascia beside POPIEL on Widok.
- **Cornice (17-17.5 m)**: aluminium, the roof's edge.
- **Top storey (17.5-20.5 m)**: pale panels in M_SKIN S_DARK (a fine dark grid), 3 m in from
  the edge on every side.
- **Sign**: the parody name of Junior or Wars (JUNIOREK, WARSIK) on a
  steel frame standing on the cornice over the south end, the face the game's camera sees
  from the street (down Marszałkowska); letters at most 3.2 m tall, the word over 75 % of the
  end; lit by day and night like the other landmark signs (`signs`, the neon atlas). Real
  stores carry their names on the street faces *(photo check)*: the south end is a game
  choice for the iso camera, which sees the stores' street faces only edge-on.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/dtc/real/strip24.jpg, refs/dtc/real/drive2026aug_m-28_1805984907242648.jpg, refs/s1_dtcn/street/map_1069142070384686.jpg, refs/s1_dtcn/street/map_1547114349346042.jpg, refs/s1_dtcn/street/map_1889845351502999.jpg, refs/s1_pkos/street/map_398608398935953.jpg, refs/s1_pkos/street/map_1182216236373221.jpg | yes | Two display rows, banners and corner LED over the shaded arcade and street shops. |
| south | Chmielna and Złota | 0 | refs/first_route/day/000.jpg, refs/first_route/day/005.jpg | yes | The curtain wall's end, banners and the shops wrapping the Widok corner |
| north | Sienkiewicza | 180 | refs/dtc/real/drive2026aug_m-46_1612927533900664.jpg, refs/dtc/real/drive2026aug_m-60_2165855133966713.jpg, refs/s1_pkos/street/map_392727975492100.jpg | yes | Sawa’s pale green return, maroon poster field and red strips by the clear corner. The recessed shopfront wraps the corner. |
| east | Pasaż Wiecha | 90 | none (F's written ground-floor survey, 2027-01-01) | no | Ivy stair towers, a shallow arcade, tenant glazing and four-row blocks of colour |

### Sawa on Marszałkowska

The red 0 m tick is at x 36 on the 3,494 px September 2024 strip. Ten metres measure 182 px.
The 106 m elevation fits the 103.1 m mapped slab. The glazed link is set back in the 19.4 m
gap between Sawa and Wars. The August 2026 approach at m−46 and m−60 shows the north return
with a maroon poster field at the left and two red strips beside the clear corner.

**Round 4, 2027-01-02.** The round 3 day and night sheets in `refs/dtc/real/round3/`
score 4/5 for recognition across all six 20 m sections. The ground floor scores 4/5
across five sections and 3/5 at 80–100 m. Round 4 concentrates on that shopfront,
the distant night view and the street furniture seen from the carriageway.

The final driving-view pass gives TRZY PASKI a dim grey room with lit shoes and three dark
plinths. Both marks show a zebra crossing with one corner peeled up. White PÓŁ CENY lettering
is brighter than the coloured coats after dusk. A shallow lit display follows the north bevel,
beside the north-facing POMARAŃCZ sign. A thin red strip follows the TAK MAKS link frame and
the drum at 60 m moves 1.5 m south with its collider. The four southern arcade groups use the
street curve through 19:00, then taper from 0.95 at 20:00 to 0.1 at midnight.

**Previous ground-floor round.** On the 120 m review run the ground floor scored 4/5 at
20–40 and 60–80 m, and 3/5 at 0–20, 40–60, 80–100 and 100–120 m. Measure those ranges
along Marszałkowska from the north corner. The shop data still uses the strip scale,
where 106 m equals 103.1 m of façade. On the mapped street ROSOMAK spans about 37–43 m
and KROMKA follows at 43–47 m. PÓŁ CENY has display bays either side of that pair.

The last driving review passed five of six sections and flagged the 100–120 m ground floor.
The September 2024 and November 2026 photos show a recessed entrance below the red canopy
and nearly black upper glass with a faint warm trace of two rooms. The TAK MAKS double door
is 2.36 m wide and 2.50 m back. The small sign hangs at the recess mouth, 0.55 m south of the
door centre. A lit strip runs from the threshold to the pavement. The display immediately
north of the door has its own pale back wall, ceiling light and mannequin. Clothes also
turn into the recess on both sides. The car walls follow the displays and recessed shopfront.
Upstairs the amber room backs use 0.03–0.07 linear gain, with two rows of small ceiling points.
Dark mullions and the dark slab separate the glow. The white TAK MAKS letters sit in front
of the glazing with at least 0.35 m clearance to the red frame, which lights on all four sides.

| Strip metres | Upper wall, 6.3–16.9 m | Ground floor or pavement |
| --- | --- | --- |
| 0–4 | Blue-grey clear corner with two lines of PÓŁ CENY | The lit display follows the whole north return and turns into the passage at the north-east pier |
| 4–16.5 | Scarlet PÓŁ CENY campaign, illustrated boar | LOTNY KOT toys and POMARAŃCZ gifts, with projected signs |
| 16.5–34 | Pale green frost by day, almost black at night | White ZAWIJAS, PÓŁ CENY sales boards and mannequins, three round planters and a grey drum with a pale cap and an orange boar poster |
| 34–45.5 | Blue-grey clear bays, pale slab edges, short white lights and red sales floors after dark | Wide white-and-red ROSOMAK first, then green KROMKA |
| 45.5–58 | Scarlet PÓŁ CENY campaign, illustrated pigeon | KROMKA gives way to clothes rails and the red PÓŁ CENY entrance at 52, with two lit picture panels and white lettering on the lintel |
| 58–71 | Pale green frost by day, almost black at night | Advertising column around 60, then the first TRZY PASKI sports bays |
| 71–86 | Grey-brown field by day (#6f6861), nearly black at night, with the three wide diagonals cropped at the bottom | Pale transoms, stocked shelves, colour blocks of clothes and four shoppers on the pavement near 78 mapped metres |
| 86–99 | Blue-grey clear bays with two lines of white letters | A lit 2.4 × 1.4 m shoe screen, pale shelves with shoes and boxes, a warm till, 0.62 m shop capitals and three slanted bars beside the entrance |
| 99–106 | Frosted glass meets the south return and the cool, dim link flank | Lit displays at the arcade return and beside the link. The southernmost tree's seat turns across the kerb to clear the oval planter |
| 106–121 | Blue-grey by day, near-black glass with a faint warm trace after dusk. White TAK MAKS letters sit inside the 0.25 m lit red frame | Canopy sign, recessed double door and lit clothes bays. Two groups of four shoppers, with one walking along the glass |

The opaque clear bays show two shallow sales floors with blue-grey backs, pale edges and
columns. Two rows of white ceiling lights show in each floor. The frost uses four rows of
about 1.5 m wide panes, darker 0.10 m joints, and an existing night-only mode on nearly black
faces. The double aluminium cornice has a fine rail. The 2.76 m pavilion starts about 4 m in
from the north corner, with dark fins and a rounded coping. SAWKA stands lit above the south
return. Pavilion fittings rise only where their full footprint fits. A closed riser joins
the link's lower west roof to its passage-side cap, 0.85 m higher.

The shop fronts sit 4.65 m back under a dark soffit with round downlights, a high transom
and pale piers. North of TRZY PASKI the backs and reveals read as a charcoal band by day,
with slight changes in hue. Across the 62–101.5 m sports shop the lighter transoms and
backing expose four levels of supported shelves, with shoes and boxes reaching head height.
Bright clothing racks break up the shoe displays. After dusk the back wall lights between
the shelves, small bright points dot the ceiling, and the till wall warms the southern end.
The screen uses flat coloured quads in the building mesh
and shows a zebra crossing and a running boot. The north-east return has a continuous shop-height
display across the old 4.90 m closure and adjoining 1.42 m pier, under the soffit and above the plinth.
Entrances are spaced about 8–10 m along the department stores, with closer pairs between
the small corner tenants. A mid-grey stone plinth closes the joint from shop glass to paving.
The two front prints and the tightly cropped pigeon on the north return share the single
opaque campaign surface. Two windows beside the return print glow red over the lit corner
shops at night. White ink and the large striped sign use less night emission.
The switched winter fringe follows the street-side lower lips of the slab and the set-back
link for about 120 m. Its 0.07 m drops range from 0.15 to 0.45 m long with an uneven repeating
rhythm, spaced about 0.30 m apart. Each drop carries two bright knots on one quad. The small
PÓŁ CENY board sits on the portal lintel 0.27 m below the longest drop, with 0.43 m white capitals.
The IBM Plex Sans lettering is triangulated in the shared building surface, with each projecting
shop sign ahead of its pier line. The KROMKA and ROSOMAK boards sit 0.35 m lower for clearance
under the wire in the opposite carriageway view.

The granite joins the mapped kerb through the north curve and runs between the two
stair entrances. It follows the city's terrain grid and stops outside each sunken rim.
Six boxed trees stand at 51, 57.1, 63.5, 80, 94.1 and 100.4 strip metres. Each sits on a single
trunk with a rounded crown, a 0.4 m bevel and a low timber bench round its foot. Five mapped
lamp supports and their night pools stay. The site clears scan trees and duplicate furniture
from the rebuilt pavement and eight trees from the tram median north of the crossing.
Three round bowls stand between the stairs and four longer bowls sit by the link. The
Sawa underpass stair descends 3.35 m and its collider reaches the stone coping. The existing
Metro Centrum north stair (`mw_cen_1`) has the same pink-grey granite and lower coping at the
street, so the treads are visible from the approach. The planter feet and tree benches close
to the granite. Recessed glazing, piers, stair walls, returns, bowls, columns and trees are solid.
The existing street crowd owner places six standers by the red portal, four by TRZY PASKI and
four at the north corner, with at least 0.9 m between their slots.

### Pasaż Wiecha

The fronts use the surveyed `s` in `eastern_wall_shops.json`, measured north from
`FirstScene.FRAME_O`. The glazing line is t 60.1. The #3a3e40 steel towers run from
local grade to the parapet with a dark, fine mesh about 0.7 m across. Four
concrete tubs flank each pale double door. Three irregular curtains, roughly
2–4 m wide with tapered tips, fill about half the face by area. The outer
curtains grow from the ground and the centre descends from the top of the
12 m treated zone above the door. Overlapping 0.4–0.8 m leaves use three greens
and scattered autumn red. Wars's east front begins 0.6 m inside the
south end of the recessed slab, where its return meets the backing squarely.

| Store face | Stair tower s range (m) | Width (m) |
| --- | ---: | ---: |
| Wars | −133.8 to −120.2 | 13.6 |
| Wars | −105.8 to −92.2 | 13.6 |
| Sawa | −60.9 to −49.9 | 11.0 |
| Sawa | −26.8 to −13.2 | 13.6 |
| Sawa | +12.6 to +25.4 | 12.8 |

The west-to-east crossing between Sawa and Junior uses the mapped break around
s 42–68. The toy and gift front at s 26–40 sits on Sawa's mapped slab. The shoe and
clothes run crosses from the north end of Wars to the existing recessed Wars–Sawa
link. The link's SZAFISKO fascia reads toward Chmielna. POPIEL and DOKŁADKA
face Widok on the maroon and navy returns. All three signs use lit letters
and are placed toward the passage approach. MANGUSTA faces the north mouth.

| s (m) | Ground floor | Upper detail |
| --- | --- | --- |
| −165 to −134 | TAK MAKS, frosted pale green with two amber display bays and a lit red fascia near Widok | Magenta, violet and pink near the south tower |
| −120 to −106 | Clear warm fashion displays | Magenta, violet and pink near the north tower |
| −92 to −64 | BUCIK and SZAFISKO | Shop glazing continues on the recessed link |
| −50 to −38 | MOJITKA, three figures on a low stage | Curtain wall |
| −38 to −27 | Recessed TAK MAKS doors between vertical blades | Orange and white panes |
| −13 to +12 | PÓŁ CENY, lit black fascia, warm displays behind three posters and a red entrance | Muted orange and gold panes and the backlit HOP DO MISKI board |
| +26 to +40 | LATAJĄCY KOT, white film, red heart and greeting | Curtain wall |
| +72 to +112 | MANGUSTA, steel letters and white waves over amber displays through the north entrance | Green panes |

Two pale stone sculptures sit at s −133 and −18. The low planted boxes follow the
shop side of the passage at t 64.1 in the first-scene prop mesh. Their outer edge
stays below t 64.5, clear of the six-metre lane from t 65.5 to 71.5. They stay
opaque when the camera dithers the building. Christmas curtains and firs follow the shared glazing line in
`wiecha_swieta.gd` with their spans fitted between entries and towers.

## 4. Roof

Flat at 17.5 m, #4f5559; the top storey's roof at 20.5 m #5d6468. Down its middle every 12 m:
small square skylights (2.2 m, 0.45 m tall, lit at night: M_GLASS_ROOF), alternately a 2 x 2
cluster and a pair, every fourth place a curved half-cylinder vent (2 m across, 4 m long);
two big plant boxes (3.4 m square, 1.9 m tall) at the north end. Junior: a lighter raised strip
(1.2 m) over the east half, a light-blue glazed skylight block on it (10 x 5.2 m, 1.4 m tall,
near the south end), a third plant box; its skylights move onto the lower west half. Optional
A6 (a second parody name on the west top-storey face) is not built: the iso camera never sees
the west faces (parked in QUESTIONS).

2026-12-24 (the first two minutes; 3D Tiles top and h000 to h270): the three stores' own plant is placed by hand from the aerial, `DTC_ROOF_ROWS` drawn by `_roof_rows`: grey housings, white units, fan rows, light wells, felt fields and welts, so the roofs beside the start no longer read as blank lids.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Shop windows, doors and sign bands | Warm display backs, dark aluminium #303638, and tenant fascias | M_PAVILION, M_PANE, M_STONE, M_LAMP |
| Street-side piers and band above shop signs | #cfc9c0 and #8f8a82 | M_STONE |
| Fascia, cornice, soffit, sign frame, roof-light kerbs | #c9cdcf (frame darker) | M_STONE |
| Banners | #c8322e, #1f3f8f, #e0a21c, #2c8a57, #252a33, #8a2b7a | M_STONE (words: neon atlas) |
| Vents | #b4babd | M_STONE |
| Junior's strip, glazed block | #848b8f; #a9c6d6 glass | M_STONE; M_PAVILION + 0.5, top M_GLASS_ROOF |
| Curtain wall | #56656e, mullions #3f474c | M_SKIN + S_EASTWALL / 16 |
| Top storey | #dfe1dc | M_SKIN + S_DARK / 16 |
| Roofs | #4f5559, top storey #5d6468 | M_STONE |
| Roof lights | #cfd8dc | M_GLASS_ROOF |
| Air-handling units | #a3aaac, top #8d9497 | M_STONE |
| Sign | tube (1.0, 0.86, 0.55), warm white | neon atlas (LandmarkSigns) |

Sawa’s rooms, glazing, trim, lettering and furniture share the city’s building surface.
The campaign prints and switched fringe share the existing opaque ad surface. Granite slabs
join the existing flat ground batches, using the ground material’s plaza paving.

## 6. Ground and night

The pavement under the cantilever is open up to the recessed shop wall. Collision follows the
piers and closed door recesses. Thresholds take the higher of two samples half a metre out.
Display figures stand on sill plates attached to the plinth. Sawa’s west paving is part of the city ground batch and its solid furniture is part of the site. The opposite pavement furniture
comes from first-scene items 4–5 (`first_scene.gd`). Card:
"Domy Towarowe Centrum", PL "Trzy szklane domy towarowe Ściany Wschodniej, 1962–1970. Nazwy
po Warsie i Sawie z legendy.", EN "The Eastern Wall's three glass department stores,
1962–1970, named after the legend's Wars and Sawa."

## Night and hours

Night check: refs/dtc/real/night2026nov_m012_2333981944110701.jpg 2027-01-01 and
refs/dtc/real/night2026nov_m084_1188786820350193.jpg. The other site fronts use
refs/s1_pkos/street/map_392727975492100.jpg (Mapillary dusk reference, reviewed 2026-12-31).

Family: screens and shop glass, neon and letters

Profile: retail_podium for the site, retail for the recessed named shops.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | four-row blocks above the passage shops | Own colour, softly lit | Dusk through dawn | Existing pavilion glass and diffuse glow modes |
| lobby | the lower panes under the cantilever and their slatted ceiling | Warm glass behind fixed groups of panes | Dusk through dawn | `kit_curtain_grid`, `_dtc_ceiling` |
| lobby | west banners and PÓŁ CENY's passage windows and dog board | Warm shop glass, backlit oat board and muted red print | Dusk through dawn | Existing pavilion glass, M_LAMP, M_MEMBRANE and neon atlas |
| screen | Wars's corner facing Marszałkowska and Widok | The colours of its loop (tiles, Christmas window, washes, the permit board) | Day and night | Existing `dtc_screen` |
| letters | shop names and the hanging cube under the cantilever | Bright tenant lettering | Dusk through dawn | `kit_letters`, M_LAMP |
| letters | JUNIOREK, SAWKA and WARSIK over the south ends | Warm white | All night | Neon atlas (`_dtc_sign`) |
| lobby | Sawa's shop arcade and clear upper rooms | Warm, white and red displays, cool upper ceiling strips, strong red at 34–45.5 m | Dusk through dawn | M_LAMP, M_NIGHT_LAMP and M_MEMBRANE on solid room surfaces |
| screen | Sawa's flush campaign prints on the street and north return | Red light boxes, reduced glow on pale ink | Day and night | One compressed 1024 × 1024 atlas with mipmaps, loaded into the opaque street-ad material |
| letters | Sawa's shop and upper names | White tenant strokes, with red lettering on the pale ROSOMAK lightbox | Day and night | Font triangles in the shared building mesh |
| screen | North stair advertising drum and TRZY PASKI window | Orange boar, star and type blocks on the drum. A crossing and a running boot in the sports window | Day and night | Existing M_PAVILION and M_MEMBRANE faces |
| edges | TAK MAKS upper frame and Sawa's soffit fringe | Saturated red over the full perimeter and white Christmas drops | Night, with the white drops only during Christmas | M_NIGHT_LAMP on the surround, switched fringe in the opaque campaign draw |
| lobby | TAK MAKS upper glass | Faint amber room backs, dark pane grid and slab, small ceiling points | Dusk through dawn | M_NIGHT_LAMP on the room surfaces, M_LAMP on the word |
| lobby | TAK MAKS ground floor and link flanks | Warm entrance leaves and threshold, lit clothes bays, cool subdued flank panes | Dusk through dawn | Existing M_STONE, M_MEMBRANE and M_NIGHT_LAMP |
| lobby | TRZY PASKI, 62–101.5 m | Bright wall behind the shelves, paired ceiling points and a warm till wall | Dusk through dawn | M_NIGHT_LAMP over the day finishes |

By day and in rain: the frosted west panes read pale green-blue by day and near-black green
at night. The dark west soffit frames the warm shop light and the wet pale pavement.

## 7. Detail level and budget

L2 for the whole site, with Sawa's photographed street elevation modelled at L3. The DTC site
budget is 52,000 triangles, an exception for the three department stores. Before the refit DTC emitted
25,782 triangles on flat ground. Round 2 emitted 43,109. Round 3 measures 41,582 triangles in the
shared building tiles, 12 for the prints, 642 for the Christmas drops and 5,926 granite triangles
on the map's terrain, for 48,162 total. The prints and 321 switched drops share the same opaque
draw as in round 2. Round 4 measures 41,782 building triangles, 14 for the prints, 814 for the
407 switched drops and 5,926 for the granite on the map's terrain, for 48,536 total. The
campaign still uses one draw and the fringe stays within its 1,500-triangle limit. The granite
joins the existing ground tiles.

The final ground-floor pass measures 42,334 building triangles, 14 prints, 814 switched
fringe triangles and 6,830 granite triangles on this worktree's map, for 49,992 total.
The previous model on the same map emitted 42,035 building triangles. The displays, the sports
screen and the drum art use the existing building batch and shader modes.

The link, night displays and lintel follow-up adds 299 triangles on the same flat ground,
from 43,212 to 43,511 DTC triangles. The geometry uses the existing building tiles and shader modes.

The recessed entrance and night lighting bring DTC to 44,059 triangles on flat ground,
an increase of 548. The site still uses four building mesh tiles and the existing shader modes.
On the city's terrain the count is 43,181 building triangles, 14 prints, 814 fringe triangles
and 6,830 granite triangles, for 50,839 total.

The 72–120 m pass adds 164 building triangles. DTC measures 44,223 triangles on flat ground
and 51,003 on the city's terrain including the prints, fringe and granite. The four building
tiles and the pavement crowd cell keep their existing surfaces.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shop wall | `kit_wall`, `kit_proud_block` | recessed outline, piers 0.22 m proud | pavement to y 5.5 m | M_STONE, M_PAVILION | shop floor below the cantilever |
| display and door | `kit_curtain_grid`, sill plate, goods, figures and pulls | door 1.80 × 2.40 m, recess 0.24 m | Marszałkowska, the store ends and the passage | M_STONE, M_PAVILION, M_PANE | glazing and activity |
| shop sign | `kit_letters` on a projecting fascia | 0.20 m proud, bold 1 m letters on 1.4 m bands where space permits | over store entrances | M_STONE, M_LAMP | entrance wayfinding |
| fascia | prism of the outline | 0.8 m tall | y 5.5..6.3 | M_STONE #c9cdcf | 2 floating box |
| soffit | downward cap of the outline | per store | y 5.5 | M_STONE #c9cdcf | 2 floating box |
| wall | prism of the outline | 10.7 m tall | y 6.3..17.0 | M_SKIN S_EASTWALL #56656e | 1 glass box, 3 curtain wall |
| banners | a poster and its top edge, a word | to 10 m wide, 9.9 m tall | 0.2 m proud, south end and curtain walls | M_STONE colours, neon atlas | SAMSONG on Sawa and LODY and PROMOCJA on Wars face the west carriageway at 12.5–16.1 m above ground |
| cornice | prism of the outline, roof | 0.5 m tall | y 17.0..17.5 | M_STONE #c9cdcf, roof #4f5559 | 1 glass box |
| top | prism of the outline drawn in 3 m, 8 m off the ends | 3 m tall | y 17.5..20.5 | M_SKIN S_DARK #dfe1dc, roof #5d6468 | 1 glass box |
| lights | square skylights, pairs and 2 x 2 clusters | 2.2 x 2.2 x 0.45 m, every 12 m | the top's middle line | M_STONE sides, M_GLASS_ROOF #cfd8dc | 4 roof |
| vents | half-cylinders | 2 x 4 m | every fourth place | M_STONE #b4babd | 4 roof |
| plant | big boxes | 3.4 x 3.4 x 1.9 m | 2 at the north end (3 on Junior) | M_STONE #a3aaac | 4 roof |
| strip | Junior's raised east half | 1.2 m tall | on the top roof | M_STONE #848b8f | 4 roof |
| glazed | Junior's skylight block | 10 x 5.2 x 1.4 m | on the strip near the south end | M_PAVILION + 0.5, M_GLASS_ROOF | 4 roof |
| frame | two posts and a rail | 0.3 m posts, word width + 0.6 m | the south end, 1 m in from the edge | M_STONE #949795 | 4 names |
| sign | neon word | letters up to 3.2 m | on the frame, facing south | neon atlas | 4 names |

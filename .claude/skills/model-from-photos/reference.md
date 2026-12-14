# model-from-photos: reference (moved detail)

Long material moved out of SKILL.md so the preloaded core stays small. Sections use the same numbers as SKILL.md. The text below is the original wording, kept whole. SKILL.md holds the rules; this file holds the background, history, examples, tables and command options.

## 0. Background

The user, 2026-10-31: "I want more detailed models", compared against real photos, the way a
good isometric city game builds each landmark as a small program from photos and maps, tested
for defects, with a person making the final pick. Until then specs came from the OSM outline,
GUGiK LoD2 heights and what the model remembered; nobody put a photo beside the shot.

## 1. Reference photos (detail)

**The order (Ufficio Primo pilot, F 2026-11-26).** Each source answers different questions; take
them in this order and write no spec line before steps 2 and 3 are back.

| Step | Source and command | Answers | Cost |
| --- | --- | --- | --- |
| 1 | Facts: Wikipedia, the owner's or architect's site (a `web-fetch` or Haiku `Explore` run) | storeys, year, architect, materials, what stands on the roof | 1 min, ~50k tokens in a subagent |
| 2 | Google 3D Tiles: `node tools/tiles3d/render.mjs --building="NAME" --slug=KEY --angles=8 --pitch=-25` (start it first, in the background; 8 views at -25 match the turntable's low ring for `refs_compare.py`; the tool's default 6 at -28 pairs only 6 sides; with `--building` it adds 4 square-on face views at pitch -10 that show the whole height down to the ground, `--no-faces` skips them) | massing, true height, **the roof** (the game's main view), hidden and back faces, the neighbours | 5-7 min, 1 billable run |
| 3 | Street View: `python3 -I tools/streetview_fetch.py --building="NAME" --slug=KEY --fov=100` | bays and storeys per face, ground floor, doors, colour | 10 s, ≤ 16 images |
| 4 | Mapillary / Panoramax / Commons / F's photos (below) | only what 2-3 lack: older or newer state, a detail | as needed |
| 4b | **Night photo** (below, "Night photos"): search "NAME nocą", "NAME w nocy", "NAME night"; the owner's, architect's or lighting maker's page; F's photo packs | what lights up, its colour and place, how the windows read at night (the spec's "Night and hours") | one per L3 site and per tower |
| 5 | GUGiK orthophoto (below) | true footprint under a leaning tower | optional: the cloud proxy blocks geoportal |

- **Every side, a photo, before the spec (F, 2026-12-06; `check_spec.py` rule S7).** Teatr
  Wielki's first build gave its Plac Piłsudskiego side a flat wall with small windows instead of six
  groups of giant columns: the photo search found only the famous front, the builder's sandbox proxy
  blocked the downloads, the 3D Tiles blur columns into a flat wall, and the brief described the side
  from memory. So: the **lane session** (not the sandboxed builder) fetches at least one street-level
  photo of every side a street, square or park sees into `refs/KEY/photos/` before the brief
  (Mapillary or Panoramax by the side's coordinates, Commons, F's photos; Street View where allowed),
  and checks the files are really there. A side with no photo is a hole in the spec, not a side to
  invent: `none (WHY)` is allowed only for a side that is not a hero.
- `--building` takes the name as `game/map/centrum.json` has it (both tools). Street View picks one
  Google panorama per side of the outline's bounding rectangle, aims three shots (the side's
  middle and both ends), sets the pitch from the height, skips user photospheres and sides it sees
  more than 45° off square. **A building set back in a garden or a yard** (a church behind trees,
  a palace in a park) gets nothing useful from Street View: its faces come from 3D Tiles.
- **Google images stay local** (Street View, 3D Tiles, and any sheet that holds them such as
  `refs/KEY/KEY_vs_refs.png`): in `refs/` only, never in a PR, an artifact, a post or a message's
  attachment (show F the turntable and city shots instead), and not pushed to the shared store
  (`refs_store.py push` skips `streetview/` and `3dtiles/`). Delete them when the model is
  accepted (`rm -r refs/KEY/streetview refs/KEY/3dtiles`): what the spec measured from them is
  in the spec. Google's terms limit storing and deriving from its content; this is reference by
  eye only (F decides on anything more).
- **The shared folder holds our own pictures only**: `/mnt/project-files` (and any page or reply)
  gets the turntable, city shots and other renders of the game, never a Street View image, a 3D
  Tiles render or a compare sheet that shows one. To hand Google references to another thread,
  give it the command that renders them; it renders its own into its working copy's `refs/`.
- **A square, a street front or a block of houses is one 3D Tiles run**, not one per house: aim
  it with `--lat/--lon` (or game `X Z`) at the middle and `--area=R` with R holding the whole group
  (the Old Town, Plac Zamkowy: 8 orbits at pitch -35 plus the top), then crop per house from the views. Unnamed OSM
  buildings use the X Z forms of both tools.
- **Look at one sheet, not twenty files**: `montage refs/KEY/streetview/*.jpg -tile 4x -geometry
  420x420+2+2 /tmp/sv.jpg` (or `game/tools/shot_sheet.gd`), and the 3D renders the same way. A
  reviewer reads one image per source; a crop at full size only for a count (bays, skylights).
- **The spec may start while the render runs**, but its Roof section and the roof rows of the
  parts table say "pending top view" until the render is back, and the builder starts with the
  walls (the pilot's first spec guessed the roof and had it wrong).
- **Count and measure on the top view**: element counts (skylights, roof lights, chimneys), their
  size against the face length, and colours of the roof come from the 3D Tiles top view; the first
  Ufficio spec, written before it came, had the dome 40 % too small and the wrong colour.
- **OSM `h` is a guess** (Ufficio Primo: 17.5 m mapped, 24 m real): heights come from the storey
  count × the photo and the 3D Tiles side views.

- **Any photo from the internet (F, 2026-11-08)**: when a building lacks photos, download them yourself from anywhere (Commons, Mapillary, Panoramax, news, blogs, company or architect sites, any search result) without checking the licence: they are modelling references only, kept in the gitignored `refs/`, never shipped in the repo or the game. Don't wait for the user for photos.
- **Where**: the shared store `/mnt/project-files/refs/<slug>/` is the home (a network mount all cloud
  threads see; the Mac does not mount it). `refs/<slug>/` at the repo root, gitignored, is the working
  copy (other people's photos, whatever their licence, never go into the repo; Google's Street View and
  3D Tiles images live only in the working copy, never in the store). Before writing a spec
  `python3 -I tools/refs_store.py pull <slug>`; right after gathering `push <slug>` (it re-runs the index).
  A cloud thread reads the store's `INDEX.md` first (ranked like the inventory; `gaps` lists what is
  missing, `where TEXT` finds a slug) and asks for the Mac only for what the store lacks. `SOURCES.md` lists each file: Commons
  page URL, author, licence, and one line on what it shows (angle, which face). The slug is the site key in
  `landmarks.gd` when there is one; `tools/refs_slugs.tsv` ties slugs to inventory rows.
- **What**: 3-4 photos a building: one street-level front, one elevated or aerial view that
  shows the whole silhouette and roof (the game is seen from above), one detail (base,
  entrance, crown), in daylight; and **one night photo for every L3 site and every tower**
  (below), for an L2 site when one is found.
- **Night photos (night build plan, 2026-11-29)**: Mapillary, Panoramax and Street View are
  daylight almost always, and 3D Tiles has no night. Search "NAME nocą", "NAME w nocy", "NAME
  iluminacja", "NAME night"; the owner's, the architect's or the lighting designer's page (a
  floodlit church or a tower's LED crown is often a lighting maker's reference project); news
  photos of the opening; F's photo packs in the project files. Keep it as
  `refs/<slug>/night/<slug>_night_N.jpg` with its SOURCES.md line and the hour it shows when
  known. Read from it: which parts light up and in what colour (crown, edges, floodlit stone,
  letters, lobby, screens, red aviation lamps), whether the windows read as rows of offices, as
  flats, or dark, and what the wet street reflects. The cloud reaches few photo hosts: the Mac's
  browser fetches them when it is online; otherwise the spec writes
  `Night check: no night photo (WHY), family default` and takes the family's default below
  (allowed for L1 and L2 only; an L3 site waits for the photo). Google imagery rules unchanged.
- **From**: Wikimedia Commons first (the API
  (`commons.wikimedia.org/w/api.php`, `generator=search`, `gsrnamespace=6`,
  `prop=imageinfo`, `iiprop=url|extmetadata`, `iiurlwidth=1600`), the 1600 px thumb, a
  descriptive User-Agent. Free downloads are pre-approved (CLAUDE.md "Hard rules").
- **Google Street View (F, 2026-11-26)**: `python3 -I tools/streetview_fetch.py --building="NAME" --slug=<slug>` (above), or one spot: `X Z --slug=<slug> [--headings=0,90,180,270 | --heading-to=LAT,LON]` (`--list` first; metadata is free); 640 px views into `refs/<slug>/streetview/` with SOURCES.md lines. Needs `GOOGLE_STREETVIEW_KEY` in the environment (setup: docs/design/streetview-setup.md). Often the best-dated and sharpest street view in Warsaw; use it next to Mapillary, Panoramax and fotopolska. Reference only: never committed, shipped or traced. Fetch few headings (images are the billable call).
- **Also from street level (F, 2026-11-04)**: Mapillary and Panoramax, both CC BY-SA 4.0 (Panoramax
  also etalab-2.0, per photo): `python3 -I tools/street_photos.py X Z --r=40 --slug=<slug>` saves the
  newest photos whose camera faces the point into `refs/<slug>/street/` with their SOURCES.md lines
  (`--list` to look first). This works **in the cloud** (Mapillary needs `MAPILLARY_TOKEN` in the
  environment, a client token from F's free developer app; Panoramax needs no key), so a cloud thread
  can gather street photos for a landmark itself. Use them for what Commons rarely has: the
  shopfronts and ground floor, the facade from the street the player drives, side and back faces,
  street furniture, recent changes (Commons photos are often years old; Mapillary is often 2024-26).
  Take several headings round the building (run it from 2-4 points on its streets). Car-mounted
  photos are low and wide-angle: verticals lean, so read storeys and bays, not proportions, from
  them. Faces and plates are blurred by the services; never crop a person into a reference. Google
  Street View only through `tools/streetview_fetch.py` (above).
- **Who**: Commons and the orthophoto from the Mac (or a Remote Control session on it); street-level
  photos from anywhere. Cloud containers get 403 from
  Wikimedia: a cloud thread fetches from other web sources itself, the Mac, or the photos the user drops in chat.
  Photos are never published, never traced into textures, and never shipped in the game.
- Open every photo before using it; drop the wrong building, crops and interiors.
- **The view from above: `refs/<slug>/ortho.jpg`**, a crop of GUGiK's orthophoto (geoportal.gov.pl,
  free open data since 2020; the official WMS, `PZGIK/ORTO/WMS/HighResolution`, else
  `StandardResolution`): the footprint plus 30 m (at least 120 m square, ~250 m for the Palace
  and the stadium), about 2048 px wide, with the WMS, layer, bbox and CRS in SOURCES.md. The
  game is seen from above, so this is the photo that shows what the player sees most: the roof
  (shape, skylights, plant, courtyards), the footprint against the OSM outline, what stands
  round it. Game x/z to lat/lon: the map's `origin` and `project` in `tools/bake_osm.py`.
  What worked (2026-10-31): `https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution`,
  layer `Raster`, WMS 1.3.0, EPSG:4326 (axis order lat,lon in the bbox), image/jpeg, up to
  4096 px, no key (a User-Agent only). It is not a true ortho: **towers lean**, their roofs
  shifted off the base (Varso, Złota 44, Warsaw Unit, WCF); take roof plans from low
  buildings, and a tower's footprint from OSM. Some sites are blurred by the Geoportal itself
  (Dom bez Kantów, parts round the Presidential Palace).
  Apple's 3D views may be looked at, never downloaded or copied (their terms); Google's only through
  `tools/tiles3d/render.mjs` (below), which keeps to Google's terms.
- **Google 3D renders: `refs/<slug>/3dtiles/`** (F, 2026-11-26). `node tools/tiles3d/render.mjs
  --building="NAME IN centrum.json" --slug=NAME` (or `--lat= --lon=`, or game `X Z`) renders the building live from Google Photorealistic
  3D Tiles: 6 orbit views and a top-down, Google's attribution on each image, in the cloud or on the
  Mac (docs/design/tiles3d-setup.md). Best for roof shapes, heights, back and courtyard faces. The saved screenshots are local-only references that
  never leave `refs/`: not in the repo, posts, PRs or artifacts. Look,
  measure by eye and write values into the spec; never export, cache, trace or import the mesh
  (Google's terms). One run is one billable root request: one run per building, not per view.

## 2. The spec (detail)

The spec is self-contained text: the Sonnet builder may have no photos, so everything the
photos say goes into the spec as values. Sections, every value filled:

1. **Identity**: the 3-5 features that make a passer-by say its name (Palace: the stepped
   tiers, the spire, the corner pinnacles, the attic parapets). These are judged first.
2. **Massing**: footprint from the OSM outline (`centrum.json`), heights from LoD2 and from the
   photos (storeys × ~3.2 m, or proportions measured against the footprint), each volume's
   setbacks. **The shape is checked against the 3D view volume by volume, for a new build and
   for every refit** (F, 2026-11-28; `check_spec.py` rule S5 fails without it). A mapped outline
   is not a volume until the view says so: one outline may be two volumes of different heights,
   an OSM height tag may be wrong by floors, and a part inside the site's box may be a
   neighbour's building. So: `python3 -I tools/massing_parts.py X0,Z0,X1,Z1` prints the map side
   (every mapped part in the zone, with whether LoD2 covers it); open the 3D top view and the
   orbit views and write the section's **volumes table** (`volume | map | 3D view | verdict`),
   one row per mapped part and per volume the view shows: its storeys counted on the view
   (× 3.2 m for flats, × 3.7 m for offices), its setbacks and roof, and the verdict `match`,
   `fixed: ...` (what the build changes: a split outline, a new height, an added volume),
   `differs: ...` (kept on purpose, with the reason) or `not ours: ...` (a neighbour: its own
   look or left to the city). Above the table one line `3D check: refs/SLUG/3dtiles/SLUG_top.png
   YYYY-MM-DD`. **A refit never inherits the old spec's massing**: its spec comes off
   `tools/spec_massing_legacy.txt` in the same change. The PR repeats the table and shows the
   turntable's top tile (our render), never the Google image.
3. **Facade, base to top**: the base (arcade, plinth, shop glass, entrance, steps), the middle
   (window grid: bays per face, storey bands, recess depth, piers or fins), the top (cornice,
   attic, parapet). Window rhythm in bays and storeys, not "some windows". **Each street front's
   bays are written as a `kit_rhythm` list counted on Street View** (`[2, 1, 1, -1, 1, 1, 2]`:
   wide, narrow, a blind stair bay as a negative), with the frame colour and glazing bars of
   its windows (`Bars.CROSS`, white) and where the balconies or loggias stack; an even
   `width / 3.5` grid is allowed only on courtyard and back faces
   (docs/design/facade-kit.md section 9, the recipe).
   **The sides table** (rule S7) opens the section, one row per side a street, square or park sees:

   | side | faces | view | photo | hero | shows |
   | --- | --- | --- | --- | --- | --- |
   | south-west | Plac Piłsudskiego | 0 | refs/teatr/photos/sw_1.jpg | yes | six groups of four giant columns over an arched base |

   `view` is the turntable/closeups yaw that looks at that side (0 = from the south). **Hero** sides
   are the ones the reel camera, a busy road or a square sees most; they take the detail budget and
   the strictest look. `shows` is written from the photo, never from memory, and counts what makes
   the side: orders, column groups, bays, openings.
4. **Roof**: shape, crown, skylights, plant, spire, flagpole, counted and placed from a top view
   (the 3D Tiles `*_top.png`, or `ortho.jpg`), not guessed; the section names the file it read.
5. **Colour and material**: sampled from the daylight photos, then mapped to the art bible's
   palette (the game's colours stay calmer than the photo); which material code each part uses.
   **Three colours named apart: wall, one accent, the window frames.** Calming must not merge
   them: a trim within 10 % of the wall's lightness is invisible at the game's zoom.
6. **Ground**: what stands at its foot (steps, a forecourt, a canopy, the sign under a parody
   name). (Specs before 29 Nov have "Ground and night": the heading still counts as Ground.)
7. **Night and hours** (night build plan, 2026-11-29; `check_spec.py` rule S6). Night is data,
   not chance: the spec says what the building is after dark and how it changes from dusk to the
   dead of night, the same way the Massing section says its shape. Lines, each starting with
   its label (sub-headings are allowed, without the words "budget" or "parts"):
   - `Night check: refs/SLUG/night/SLUG_night_1.jpg YYYY-MM-DD` naming the night photo that
     was read, or `Night check: no night photo (WHY), family default` (L1 and L2 only).
   - `Family:` one or two of: **office tower** (rows of lit floors that empty by the hour),
     **edge and crown** (an LED line on the edges, a lit top), **floodlit stone** (warm or
     cream light washing the walls from below), **residential grid** (flats lit one by one, warm),
     **neon and letters** (a sign is the identity), **screens and shop glass** (a bright
     ground floor, dark above), **bridge and river** (lamps in a row, reflections).
   - `Profile:` how its ordinary windows are lit through the night: `flats_warm` (default for
     housing), `panel_estate`, `office_rows`, `hotel_grid`, `public_dark` (museums, ministries,
     courts: dark but the entrance), `retail_podium`, `glass_lantern` (lit all night: a lobby box,
     a pavilion), `industrial`, or `skin` for a tower drawn by a shader skin. Part B of the plan
     wires the profile into the build (`kit_night(profile)`); until then the builder writes it
     beside the site's `kit_flat` call as a comment and changes nothing else.
   - **The light elements table** `| element | where | colour | hours | kit call |`, one row
     per element: `crown`, `edges`, `flood`, `letters`, `lobby`, `aviation` (steady red lamps
     on anything over about 55 m), `screen`, `stairwells`. Hours as `dusk to 01:00`, `all night`
     (the default for crowns, floods, neons, lobbies and stairwells), `with the offices`. The kit
     call names the part (`kit_edge_line`, `kit_crown_band`, `kit_lobby`, `kit_aviation`,
     `kit_flood(CREAM)`, an `M_LAMP` strip, a neon sign) even before it exists: the Part B PRs
     build what the specs ask for. A building with nothing but lit windows writes one row
     `| none | - | - | - | WHY (a plain block: its profile only) |`.
   - `By day and in rain:` one line on the low sun (which face goes gold at golden hour, which
     glass mirrors the sky) and on what the wet street reflects at night.
   **The family defaults** (when there is no night photo): an office tower is `office_rows`
   with `aviation` and `lobby`; a tower of flats `flats_warm` with `aviation` and `stairwells`;
   a church, palace or ministry `public_dark` with `flood` (warm); a museum or theatre
   `public_dark` with `flood` and `lobby`; a block of flats `flats_warm` (or `panel_estate`)
   with `stairwells`; a shopping centre `retail_podium` with `letters` and `screen`; a hotel
   `hotel_grid` with `letters` and `lobby`.
   **The ladder** (night build plan, risk "too bright"): lamps and letters brightest, then lit
   windows, then floodlit wall, then lit ground. A floodlit wall never outshines a lit window.
8. **Detail level and budget** (below), and the shots to take.
9. **Parts table**: one row per part (id, shape, size, position, material code, which identity
   feature it serves). The builder names its functions after the part ids, and a failed check
   or a reviewer's fix points at a row, not at prose. **Ordinary windows are `kit_casements`,
   balconies `kit_balcony_run`, loggias `kit_loggia` (the lean parts, 6 to 20 triangles); the box
   styles of `kit_window` only where real stone shows (a pediment, a hood, an arch). Pick the
   building's archetype row in the kit doc's section 9 (tenement `kit_tenement_window`,
   `kit_gateway`, `kit_oriel`; socialist realism `kit_arcade`, `kit_lesenes`; panel block
   `kit_joints`, `kit_balcony_cells`, `kit_stair_strip`; office `kit_ribbon`, `kit_curtain`;
   shops `kit_shopfront`), count the plan with `python3 -I tools/facade_budget.py` and set the
   budget from that count before the build.** Windows, balconies, ledges, cornices,
   pilasters, columns, pediments, porticos and lanterns are **facade kit parts**
   (`docs/design/facade-kit.md`): the shape cell names the part and its style
   (`kit_window SILL_HEAD`, `kit_balcony IRON`), and the material cell a palette name
   (`PAL_SANDSTONE`) unless the photo gives the building a colour of its own. A part the kit
   lacks is written as a new kit style, not as a helper of the landmark.

The spec lives at `docs/landmarks/specs/<slug>.md`, and `tools/check_spec.py` (a `verify.sh` step,
`spec`) FAILs one that lacks a section, a level, a budget number or a filled parts-table cell
(columns: id, shape, size, position, material, feature), a 3D check (S5) or a Night and hours
section (S6). Specs older than S6 are on `tools/spec_night_legacy.txt`; a spec that is touched
for any reason (a rebuild, a refit, a fix round) takes its Night section and leaves the list in
the same change. Run it before handing a spec to the builder.

## 3. Detail levels (detail)

| Level | What it has | For |
| --- | --- | --- |
| L1 silhouette | the right massing, heights and colour | background buildings |
| L2 articulation | L1 + the facade's base/middle/top, real window rhythm, cornices, roof shape | every named landmark |
| L3 signature | L2 + every identity feature modelled in 3D (columns, pinnacles, fins, arcades, crowns, sculpture as blocks) and its ground | hero landmarks: the first scene (docs/design/first-scene.md), the Palace, the Old Town square, the Castle, the stadium, the bridges, the towers on the skyline |

**Detail costs triangles, not draw calls.** The phone's frame grows with draw calls
(DEVELOPMENT.md "Performance budgets"), so detail goes into the one shared building material
through the landmark material codes (no draw call of its own), merged into the site's mesh.
Budgets in triangles (a spec value by level, never raised after the build to make the check
pass: a site over its level says why in the spec): L2 up to ~3,000, L3 up to ~8,000 a site (the Palace and the stadium may go
higher, named in the spec); the site's triangle budget goes into `BUDGET` in `game/tools/check_mesh_quality.gd` in the same change (a site without an entry fails the check).
No new material, light or MultiMesh without a measured before/after draw-call count. Window
grids belong in `building.gdshader`'s window rhythm, not one mesh per window.

## 4. The checks (detail)

Cheap checks first, the expensive eye last: retrying on error feedback is what makes code-built
models work; longer agent runs don't improve the shape, and the commonest failures (floating
parts, z-fighting) are ones a judge looking at shots misses.

1. **Automatic** (the builder, before any review): the site's triangle budget and the mesh check
   for the one site, in the inner loop (`godot --headless --path game --script
   res://tools/check_mesh_quality.gd -- --site=KEY`, 14 s; the whole run takes 6-7 min in the
   cloud and is the gate once, before the PR, with `tools/verify.sh --quick`): coplanar
   overlapping faces, zero-area and flipped triangles, parts touching neither the ground nor
   another part. A FAIL goes back to the builder, not to the reviewer. A new site on an **unnamed**
   OSM outline also needs its box in `tools/bake_sectors.py` `SITE_AREAS`, or the runtime city
   draws nothing there (no headless check catches it; the turntable does not either).
   **Another model may already stand in the outline**: a street block (`game/data/street_blocks`,
   `blk_<id>` sites), a photo front or a skin. The turntable builds the site alone and hides it;
   `check_sites.gd` (headless, seconds) fails on a landmark over a street block, and the fix is the
   block's id in `fronts.gd` `_find_blocks`' skip list (Ufficio Primo's first city shot showed the old
   block's dome over the new model). Run it with the mesh check, and take one city shot at the end.
2. **The builder's own look, in stages**: massing first (render, then
   `python3 -I tools/refs_compare.py KEY` and compare every volume of the spec's volumes table
   with the 3D view on that sheet, the top pair first: this step is not optional and comes
   before any facade work), then the facade, then the roof and the small details, each stage rendered
   and compared before the next (a wrong silhouette is cheapest to fix before the facade);
   the night last, on the facade sheet's dusk and night rows and the turntable's night row,
   against the night photo and the spec's light elements table.
   Measurable gaps (a height, a storey count, a setback) are fixed against the photo inside
   the stage; anything the photos don't settle goes to Escalate.
3. **The per-side review** (section 6c): a reviewer who did not build it reads the
   `refs_compare.py KEY --sides` sheet. A missing defining feature on a hero side fails the build.
4. **The reviewer** (`art-director`, Opus), section 5 below.
5. **At most two fix rounds** between builder and reviewer; still failing after two, the spec
   is wrong or open: the lane session re-specs or asks the user. No third guess.

**Detail without draw calls.** The Mobile renderer has no automatic instancing: N copies of
a column as separate nodes cost N draw calls. Cornices, pilasters, columns, battlements and
lamps on a landmark are triangles merged into the site's mesh with the shared material; only a
kind repeated across the whole map gets one MultiMesh. No new node, material or decal per detail.

## 5. The photo check (detail)

- **Matched shots**: for each reference photo that shows the silhouette, a game shot from the
  nearest angle (`--at=x,z` and the camera, helicopter for aerial views), at 2532x1170, day.
  For the top view, the turntable's top tile against the 3D Tiles top (`refs_compare.py` pairs
  them) or `ortho.jpg`.
  Plus the usual before/after at the default view.
- **Shots for the judge**: besides the lit matched shots, one unlit (flat colour) shot and one
  silhouette on a plain background per main angle, with the landmark alone when the flag
  exists: shape errors hide in lighting and street clutter.
- **References beside the model, on one sheet**: after the turntable,
  `python3 -I tools/refs_compare.py KEY` pastes the 3D Tiles renders (row 1) over the turntable
  tiles seen from the same side (row 2) and the two top views
  (`refs/KEY/KEY_vs_refs.png`). The builder's stage looks and the reviewer's scores
  start from this sheet; the Ufficio Primo fix round came from it in one look. It holds Google
  imagery: it stays in the working copy's `refs/`, never in a PR, a post or an artifact.
- **The turntable is the first look at any model**: `tools/turntable.sh KEY` (about a minute) gives
  every side of the site on one sheet (lit from 8 sides at two heights, flat, silhouette, top
  view), so a builder and F check the whole model before any single matched shot is taken. The
  sheet is `shots/turntable_KEY/KEY_turntable.png`; open it and look, then take matched shots for
  the sides that need a closer look. A kept skin (a SKINS entry, LoD2's mass recoloured) works the same:
  the sheet shows its LoD2 building alone, in the skin.
- **The facade sheet is the second look**: `tools/closeups.sh KEY` (about two minutes) renders
  the four sides at the driving camera's zoom in four rows, **day, dusk, night (Evening) and dead
  of night (01:00 to 05:00: offices empty, a few flats lit, crowns and floods still on)**, on
  `shots/closeups_KEY/KEY_closeups.png` (`--rain` adds a wet night row: use it for L3 sites and
  street fronts). The turntable shows the model 250 px wide: right for massing and the roof,
  blind to windows; its **night row** (the low ring at night) shows the light elements from
  every side. Put each day tile beside the Street View of that side, the night tiles beside the
  night photo, and answer the seven questions of docs/design/facade-kit.md section 9 (windows
  read as windows; the bay count and grouping; wall, accent and frame apart; balconies in place;
  the night tile names the building; every light element shows; the ladder and the dusk line).
  A "no" is fixed before the pull request; the sheet goes into the PR and to F with the turntable
  (it holds no Google imagery).
- **Show the turntable to F**: every "model done" reply opens with the turntable sheet, attached,
  and says in a line what it shows; city shots come after it. F judges the whole model from it
  (F, 2026-11-16: "why you do not show turntables after the modeling done"). When the thread
  can attach no more files, put the sheet on the lane's turntable page (an Artifact) and link it
  at the top of the reply; a path in the shared folder alone is not showing it.
- **Side by side, photo first**: the reviewer opens the photos and shots and scores them
  *before* reading the spec (a judge favours what it wrote or read; the spec comes after, to
  name what is missing). Scores 1-5 on silhouette, proportions, colour, identity features
  (each one named: there or missing), facade rhythm, roof (against the top view), ground,
  **night identity** (the night tiles against the night photo, or the spec's family when there
  is none). Every score cites what in the
  shot earns it ("the spire's base is 1.4x too wide against photo 2"). Pass: every score ≥ 4
  for L3, ≥ 3 for L2 (night identity: ≥ 4 for L3, ≥ 3 for L2). A missing identity feature is
  a fail whatever the scores. A one-point
  difference is within a judge's noise: a borderline score is looked at again, not argued.
- **Anchors** (what the numbers mean, the same for every landmark):

  | Score | Silhouette and proportions | Colour | Identity features | Facade rhythm | Ground |
  | --- | --- | --- | --- | --- | --- |
  | 5 | reads as the photo's outline from its angle; every volume's ratio within ~10 % | the photo's hues, calmed to the palette, right light/dark split | all there and placed right | bays and storeys counted right, base/middle/top clear | what stands at its foot is there |
  | 3 | recognisable, one volume or ratio clearly off | right family, one part wrong | all there, one misplaced or crude | rhythm close, one band or level missing | partly |
  | 1 | could be another building | wrong colour family | one or more missing | generic grid | nothing |

  Night identity (the night rows): **5** the photo's light pattern, colour and crown, the
  building named from its night tile alone; **3** the right family, one light element missing
  or in the wrong colour; **1** random lit windows only, could be any building.

- **Choosing between two builds**: compare them pairwise, twice with the order swapped; if the
  two answers disagree, call it a tie.
- **Defects** (automatic where a check exists, by eye always): z-fighting and flicker on
  coplanar faces, a part inside another, floating or sunken parts, gaps at joins, faces that
  vanish at a zoom.
- **The user picks last**: the report to the user shows photo, before and after for each hero
  landmark; the user's "no" sends it back.

**The list**: `docs/LANDMARKS.md` holds every landmark's state and the plan by priority; a
thread that lands an item ticks its row there. **A log per landmark**: `docs/landmarks/<slug>.md` (short): the spec's link, the scores per
pass, what was fixed, what still differs from the photos. The next thread reads it first.

## 6. Who does what (detail)

| Step | Who | Model | Pilot time (Ufficio Primo, cloud) |
| --- | --- | --- | --- |
| Facts | `web-fetch` or `Explore` | Haiku | 1 min |
| 3D Tiles + Street View (section 1 steps 2-3), the sheets | the lane session runs the tools | (no model work) | 7 min in the background |
| Write the spec from the sheets | the lane session | Opus | 15 min |
| Build to the spec, mesh check per site, turntable | `object-modeler` | Sonnet | 55 min (most of it waiting on the whole mesh check, now `--site`) |
| Fix rounds from `refs_compare.py` | the lane session, small edits itself; a large one back to the builder | Opus | 10 min a round |
| Street photo of every side into refs/KEY/photos/ (section 1, rule S7), before the brief | the lane session (a builder's sandbox may block downloads) | Haiku `Explore` for the search | 5 min |
| Per-side review (section 6c): `refs_compare.py KEY --sides`, "what does the photo have that ours does not?" | not the builder: `art-director` or a fresh run | Opus | 5 min |
| Score against the photos (section 5) | `art-director`, every L2 and L3 site: one read of the compare sheet and the turntable, photo first, at most ~300 words, after the lane's first fix round (the pilot's author-made fix moved the dome's colour the wrong way) | Opus | 5 min |
| City shots (before and after, both paths) | the lane session, once at the end | | 14 min a shot in the cloud (software Vulkan): two in parallel |
| Final pick | the user | | |

Fable is not used for acceptance (F, 2026-12-11): only for one final critique of a plan of more than a day of work (CLAUDE.md).

## 6a. The NIGHT paragraph (verbatim text for briefs)

Every brief to a builder (the Codex and Gemini lanes, `object-modeler`) carries this beside the
SHAPE FIRST paragraph:

> NIGHT AND HOURS: the spec's "Night and hours" section is part of the build. Build every row
> of its light elements table that the kit can make today in the named colour and place
> (`M_LAMP` strips, `M_PAVILION` lobby glass, the stone floodlight of `FLOODLIT_SITES`, neon
> signs); a row whose kit call does not exist yet is left for Part B and named in the report.
> Write the `Profile:` beside the site's `kit_flat` call as a comment. Run `tools/closeups.sh
> KEY` (rows day, dusk, night, dead of night) and `tools/turntable.sh KEY` (its night row) and answer questions
> 5 to 7 of docs/design/facade-kit.md section 9 in the report: from the night tile alone, could
> you name the building; does every light element show; is the ladder kept (lamps and letters,
> then windows, then floodlit wall, then ground).

## 6b. A place that is not a landmark site (detail)

Furniture, signs, standing people or a small structure at one spot (a bar's terrace, a kiosk row)
is a **place script**, not a site in `landmarks.gd` and not a `_build_x` hook in `main.gd`: a script
that `extends "res://scripts/place.gd"`, static meshes through `pour(...)`, plus one row in
`Places.TABLE` (`game/scripts/places.gd`) with its triangle budget. `check_place_scripts.gd` holds it
(docs/architecture/extending.md).

## 6c. The per-side review (detail)

The builder's own scores are not the acceptance: Teatr Wielki's first build scored itself 4 of 5
everywhere from a whole-building sheet while a hero side had none of its columns. After the
turntable and `tools/closeups.sh KEY`, the lane session runs `python3 -I tools/refs_compare.py KEY
--sides` (row 1 each side's street photo, row 2 our model from that side's view) and gives only that
sheet and the spec's sides table to a reviewer that did not build the model (`art-director`, or a
fresh Codex or subagent run with no build context). The question, per side: **"What does the photo
have that ours does not?"**, as a list (orders, column groups, bays, openings, roof line, colour).
A defining feature missing on a hero side is a FAIL that goes back to the builder with that list;
on a side that is not a hero it is a note. The sheet holds the photos: it stays in `refs/`.

## 6d. The SOURCES paragraph (verbatim text for briefs)

Every brief to a builder carries this beside SHAPE FIRST and NIGHT:

> SOURCES, NOT MEMORY: this brief names the sources (the 3D Tiles folder, the photos in
> refs/KEY/photos/, the addresses) and the hero sides; it does not describe how a facade looks.
> Your first output, before any code, is a side-by-side inventory written from the photos: for each
> row of the spec's sides table, what that side's photo shows (orders, column groups and their
> count, bays, openings, roof line). If anything in this brief or the spec disagrees with a photo,
> write the conflict at the top of your report and follow the photo. A side with no photo is not
> invented: say so and stop on it.

## 6e. The builder brief (template)

Taken from the brief that got the Kruczkowskiego viaduct houses accepted on the first try
(2026-12-11, after two inline passes were rejected). Fill every heading; the builder may never have
seen the place. Google images stay in `refs/` (the brief names folders, never attaches them).

```markdown
# Brief: <build or rebuild> <name> (site `KEY`) from photos

Read CLAUDE.md, .claude/skills/model-from-photos/SKILL.md (Gates) and docs/design/facade-kit.md
first. Do NOT run git; the lane session commits.

## What and why
Where it stands, what it is (age, architect, style), why now (reel, row, F's ask). F's rejection
words, quoted verbatim, one line per rejected pass. The camera(s) it must read at (reel frame,
driving zoom).

## Code today
File, functions and constants to replace; what to keep (finder, outlines, zone, names other code
calls). Spec path to update (shape table, sides table, night, parts) and the check_spec command.

## References (local, gitignored)
- 3D view: refs/KEY/3dtiles/ (an --area orbit round the whole group + top; heading in the name).
  SHAPE FIRST from these: <one line per building: rises from where to where, what stands on what>.
- Street View: refs/KEY/sv/ (file name says which building and face).
- F's photos and others: refs/KEY/photos/ (one line per file: what it shows, from where).

## What the photos show (check it yourself against them)
Per building or pair, base to crown: plinth; window groups (count, shape, glazing pattern, reveals,
sills, heads); plaques, doors, shop windows; bands and cornices; the stage over (count of openings,
pilasters, columns); parapet (posts, balls, scrolls), gables, lamps; colours. Differences between
the buildings of the group. Then: "Compare every face with the 3D views: heights, setbacks, where
it meets its neighbours."

## Rules
Kit only (check_facade_kit.py); a missing window, lattice or parapet style is added to the kit, not
approximated. One surface, no new materials or draw calls. Budget (BUDGET entry). Colliders.
SHAPE FIRST, NIGHT AND HOURS and SOURCES, NOT MEMORY paragraphs (sections 6a, 6d) pasted here.

## Verify (iterate)
turntable.sh KEY and closeups.sh KEY; put each building's tiles beside its photos and iterate until
every face matches; mesh check --site=KEY; check_facade_kit, check_spec, check_architecture.

## Report
Per building and face: what was built and the photo it was matched against. Triangle count, check
output lines. Side-by-side sheets in build/KEY/sheet_*.png (model next to photo, per building).
```

## 7. Evals (detail)

To learn whether this skill beats a plain brief: build the **Palace**, the **Rotunda** and the
**Muzeum Sztuki Nowoczesnej** twice each, once with the skill (photos, a spec that passes
`check_spec.py`, the checks of section 4) and once with a one-paragraph brief and the same
Sonnet builder. Score both with `art-director` by section 5 (photo first, same anchors, the
pairwise order-swap rule), using `tools/shots.sh --set=first` for the solo flat and silhouette
shots. Record scores and triangle counts per landmark in `docs/landmarks/<slug>.md`. Needs the
reference photos in `refs/` and a Mac or GPU run, so it waits for the first hero thread that has them.

## 8. Full text of the SKILL.md steps (moved 2026-12-13)

The SKILL.md keeps the Gates verbatim and a short line per step. The full text of every step,
unchanged except for the retired Fable and `scout` mentions, is here.

### 1. Reference photos (before any spec)

Order: (1) facts (Haiku `Explore`); (2) 3D Tiles, started first in the background: `node tools/tiles3d/render.mjs --building="NAME" --slug=KEY --angles=8 --pitch=-25`; (3) Street View: `python3 -I tools/streetview_fetch.py --building="NAME" --slug=KEY --fov=100` (a building set back in a garden gets its faces from 3D Tiles); (4) Mapillary, Panoramax, Commons, F's photos for what is missing; (4b) a night photo ("NAME nocą", "NAME w nocy", "NAME night"); (5) GUGiK orthophoto, optional. Write no spec line before steps 2 and 3 are back.

- **Every side, a photo, before the spec** (S7). The lane session (not the sandboxed builder) fetches at least one street-level photo of every side a street, square or park sees into `refs/KEY/photos/` and checks the files are there. A side with no photo is a hole, not a side to invent; `none (WHY)` only for a non-hero side.
- **Google images stay local** (Street View, 3D Tiles, any sheet holding them, e.g. `refs/KEY/KEY_vs_refs.png`): in `refs/` only, never in a PR, artifact, post or attachment, never pushed to the shared store. Delete `refs/KEY/streetview` and `refs/KEY/3dtiles` when the model is accepted. Look by eye only; never export, cache, trace or import the mesh.
- **The shared folder holds our own pictures only**, never a Street View image, 3D Tiles render or compare sheet showing one. To hand Google references to another thread, give it the command that renders them.
- **The pack a builder gets, at least**: one `--area=R` 3D Tiles orbit round the whole group (a per-house `--radius` render under a bridge deck or arcade puts the camera inside it); Street View aimed at each building with `tools/streetview_fetch.py X Z --heading-to=LAT,LON` from three standpoints (one per street that sees it); F's photos. Two frames of one face is not a pack.
- A square, street front or block is one 3D Tiles run (`--area=R`), not one per house (one run is one billable request; fetch few Street View headings, images are the billable call). Look at one sheet per source, not twenty files. Open every photo before use; drop wrong buildings, crops, interiors.
- The spec may start while the render runs, but Roof and the roof rows say "pending top view" until it is back. Count roof elements and colour on the top view. OSM `h` is a guess: heights come from storeys x the photo and 3D Tiles side views.
- **Any photo from the internet is allowed** (F, 2026-11-08), any licence, reference only, kept in gitignored `refs/`, never shipped. Do not wait for the user for photos.
- Store `/mnt/project-files/refs/<slug>/`, working copy `refs/<slug>/`: `python3 -I tools/refs_store.py pull <slug>` before a spec, `push <slug>` after gathering. Every file gets a `SOURCES.md` line.
- Take 3-4 daylight photos a building (street front, elevated view with the roof, a detail) and one night photo for every L3 site and tower, in `refs/<slug>/night/<slug>_night_N.jpg`. With none, the spec writes `Night check: no night photo (WHY), family default` (L1 and L2 only; an L3 site waits for the photo).
- Street level: `python3 -I tools/street_photos.py X Z --r=40 --slug=<slug>` from 2-4 points. Car photos lean: read storeys and bays, not proportions. Never crop a person into a reference. Photos are never published, traced into textures or shipped. Apple 3D views: look only, never download or copy. Orthophoto towers lean: roof plans from low buildings, a tower's footprint from OSM.

Details: reference.md §1.

### 2. The spec (Opus, from the photos)

Self-contained, every value filled (the builder may have no photos):

1. **Identity**: the 3-5 features that make a passer-by say its name. Judged first.
2. **Massing**: OSM footprint, heights from LoD2 and photos (storeys x ~3.2 m), setbacks. **Check the shape against the 3D view volume by volume, for a new build and every refit** (S5). Run `python3 -I tools/massing_parts.py X0,Z0,X1,Z1`, then write the **volumes table** `volume | map | 3D view | verdict`, one row per mapped part and per volume the view shows (storeys counted on the view, x 3.2 m flats, x 3.7 m offices). Verdicts: `match`, `fixed: ...`, `differs: ...` (reason), `not ours: ...`. Above it: `3D check: refs/SLUG/3dtiles/SLUG_top.png YYYY-MM-DD`. **A refit never inherits the old spec's massing**: its spec comes off `tools/spec_massing_legacy.txt` in the same change.
3. **Facade, base to top**: base, middle (bays per face, storey bands, recess, piers), top.  Each street front's bays are a `kit_rhythm` list counted on Street View (`[2, 1, 1, -1, 1, 1, 2]`) with frame colour, glazing bars and where balconies stack; an even `width / 3.5` grid only on courtyard and back faces. **The sides table** (S7) opens the section: `side | faces | view | photo | hero | shows`, one row per side a street, square or park sees. `view` is the turntable yaw (0 = from the south). Hero sides (most seen by the reel camera, a busy road or a square) get the detail budget and the strictest look. `shows` is written from the photo, never from memory, and counts orders, columns, bays, openings.
4. **Roof**: shape, crown, skylights, plant, spire, counted from a top view (`*_top.png` or `ortho.jpg`), not guessed. Name the file read.
5. **Colour and material**: sampled from daylight photos, mapped to the art bible's palette, a material code per part. **Name three colours apart: wall, one accent, window frames.** A trim within 10 % of the wall's lightness is invisible.
6. **Ground**: what stands at its foot.
7. **Night and hours** (S6). Labelled lines: `Night check: refs/SLUG/night/SLUG_night_1.jpg YYYY-MM-DD` (or the no-photo form above); `Family:` one or two from the list in reference.md §2; `Profile:` one from that list (`flats_warm` is the housing default; until Part B the builder writes it beside the site's `kit_flat` call as a comment, nothing else); the **light elements table** `| element | where | colour | hours | kit call |` (elements: `crown`, `edges`, `flood`, `letters`, `lobby`, `aviation` = steady red lamps on anything over ~55 m, `screen`, `stairwells`; none: one row `| none | - | - | - | WHY |`; the kit call names the part even if it does not exist yet); `By day and in rain:` one line. **Ladder**: lamps and letters brightest, then lit windows, then floodlit wall, then lit ground. A floodlit wall never outshines a lit window. Family defaults and lists: reference.md §2.
8. **Detail level and budget** (section 3), and the shots to take.
9. **Parts table**: id, shape, size, position, material code, identity feature. The builder names functions after part ids. **Ordinary windows are `kit_casements`, balconies `kit_balcony_run`, loggias `kit_loggia`**; `kit_window` box styles only where real stone shows. Set the budget from `python3 -I tools/facade_budget.py` before the build (archetype rows: reference.md §2). Windows, balconies, ledges, cornices, pilasters, columns, pediments, porticos and lanterns are kit parts (`docs/design/facade-kit.md`): the shape cell names part and style, the material cell a palette name. A part the kit lacks is a new kit style, not a helper of the landmark.

Spec path: `docs/landmarks/specs/<slug>.md`. `tools/check_spec.py` FAILs a missing section, level, budget number, parts-table cell, 3D check (S5) or Night section (S6). A spec touched for any reason takes its Night section and leaves `tools/spec_night_legacy.txt` in the same change. Run it before handing the spec to the builder.

Details: reference.md §2.

### 3. Detail levels

L1 silhouette (background). L2 articulation (base/middle/top, real window rhythm, cornices, roof shape; every named landmark). L3 signature (L2 + every identity feature in 3D and its ground; hero landmarks).

Detail costs triangles, not draw calls: it goes into the one shared building material via the landmark material codes, merged into the site's mesh. Budget is a spec value by level, never raised after the build to pass the check (a site over its level says why in the spec): L2 up to ~3,000, L3 up to ~8,000 triangles. The budget goes into `BUDGET` in `game/tools/check_mesh_quality.gd` in the same change (no entry fails). No new material, light or MultiMesh without a measured before/after draw-call count. Window grids belong in `building.gdshader`, not one mesh per window.

### 4. The checks, in this order

1. **Automatic** (builder, before any review): the site's budget and mesh check (`godot --headless --path game --script res://tools/check_mesh_quality.gd -- --site=KEY`); the whole run is the gate once before the PR, with `tools/verify.sh --quick`. A FAIL goes to the builder, not the reviewer. A new site on an unnamed OSM outline needs its box in `tools/bake_sectors.py` `SITE_AREAS`. Another model may already stand in the outline: run `check_sites.gd` (fix: the block's id in `fronts.gd` `_find_blocks`' skip list) and take one city shot at the end.
2. **The builder's own look, in stages**: massing first (`python3 -I tools/refs_compare.py KEY`, compare every volume of the volumes table with the 3D view, top pair first; not optional, before any facade work), then facade, then roof and details, each rendered and compared before the next. Night last, on the facade sheet's dusk and night rows and the turntable's night row, against the night photo and the light elements table. Measurable gaps are fixed against the photo in the stage; what the photos don't settle goes to Escalate.
3. **The per-side review** (6c). A missing defining feature on a hero side fails the build.
4. **The reviewer** (`art-director`, Opus): section 5.
5. **At most two fix rounds.** Still failing: the spec is wrong or open, the lane session re-specs or asks the user. No third guess.

Detail without draw calls: cornices, pilasters, columns, battlements and lamps are triangles merged into the site's mesh with the shared material (no automatic instancing in Mobile); only a kind repeated across the map gets one MultiMesh. No new node, material or decal per detail.

### 5. The photo check (after the build)

- **Matched shots**: per silhouette photo, a game shot from the nearest angle (`--at=x,z`), 2532x1170, day; top view against the 3D Tiles top or `ortho.jpg`. Plus before/after.
- **Shots for the judge**: also one unlit (flat) and one silhouette shot per main angle.
- **One sheet**: after the turntable run `python3 -I tools/refs_compare.py KEY`. Builder looks and reviewer scores start from it. It holds Google imagery: `refs/` only.
- **Facade sheet second** (`--rain` for L3 sites and street fronts): put day tiles beside the Street View of that side, night tiles beside the night photo, and answer the seven questions of `docs/design/facade-kit.md` section 9. A "no" is fixed before the PR. The sheet goes into the PR and to F with the turntable (no Google imagery).
- A path in the shared folder alone is not showing the turntable to F.
- **Photo first**: the reviewer scores photos and shots before reading the spec. Scores 1-5: silhouette, proportions, colour, identity features (each named: there or missing), facade rhythm, roof (against the top view), ground, night identity. Every score cites what in the shot earns it. **Pass: every score >= 4 for L3, >= 3 for L2 (night identity too). A missing identity feature is a fail whatever the scores.** A one-point difference is noise: look again, do not argue. Anchors: reference.md §5.
- **Two builds**: compare pairwise twice with the order swapped; if the answers disagree, it is a tie.
- **Defects**, by eye always: z-fighting, a part inside another, floating or sunken parts, gaps at joins, faces vanishing at a zoom.
- **The user picks last**: the report shows photo, before and after per hero landmark; the user's "no" sends it back.
- `docs/LANDMARKS.md` holds each landmark's state: a thread that lands an item ticks its row. **A log per landmark**: `docs/landmarks/<slug>.md` (spec link, scores per pass, fixes, what still differs). The next thread reads it first.

### 6. Who does what

Facts: `Explore` (Haiku). Tools, sheets, spec, street photos of every side (S7, the builder's sandbox may block downloads), city shots once at the end: the lane session (Opus; `Explore` for the photo search). Build, mesh check, turntable: `object-modeler` (Sonnet). Fix rounds: the lane session, small edits itself, large ones back to the builder. Per-side review (6c): not the builder; `art-director` or a fresh run. Score (section 5): `art-director` for every L2 and L3 site, photo first, at most ~300 words, after the lane's first fix round. Final pick: the user. Times: reference.md §6.

### 6a. The NIGHT paragraph for a lane brief

Every brief to a builder (Codex and Gemini lanes, `object-modeler`) carries, beside SHAPE FIRST, the NIGHT AND HOURS paragraph: the spec's Night section is part of the build; build every light-elements row the kit can make today (`M_LAMP` strips, `M_PAVILION` lobby glass, `FLOODLIT_SITES`, neon signs) in its colour and place; a row with no kit call yet is left for Part B and named in the report; write the `Profile:` beside `kit_flat` as a comment; run `closeups.sh` and `turntable.sh` and answer questions 5 to 7 of the kit doc's section 9 in the report. Verbatim text to paste: reference.md §6a.

### 6b. A place that is not a landmark site

Furniture, signs, standing people or a small structure at one spot is a **place script**, not a site in `landmarks.gd` and not a `_build_x` hook in `main.gd`: a script that `extends "res://scripts/place.gd"`, meshes through `pour(...)`, one row in `Places.TABLE` (`game/scripts/places.gd`) with its triangle budget. `check_place_scripts.gd` holds it (docs/architecture/extending.md).

### 6e. The builder brief (template)

Every builder run gets a written brief in this shape (reference.md §6e holds the template, taken from the accepted Kruczkowskiego brief): what and why, with F's rejection words quoted verbatim; the code to replace and what to keep; the reference pack by folder, with what each file shows and which side it faces; **"What the photos show"**, a per-face inventory written by the lane session from the photos (base to crown: plinth, window groups and their glazing, bands, the stage over, parapet, gables, lamps), ending "check it yourself against them"; the rules (kit, one surface, budget, colliders); the verify loop (turntable and closeups beside the photos, iterate); and the report (per house and face, the photo it was matched against, the side-by-side sheets). After F rejects a version, the next pass gets this brief with the new words added, never a quick fix.

### 6c. The per-side review (not by the builder)

The builder's own scores are not the acceptance. After the turntable and `tools/closeups.sh KEY`, the lane session runs `python3 -I tools/refs_compare.py KEY --sides` (row 1 each side's street photo, row 2 our model from that side) and gives only that sheet and the spec's sides table to a reviewer that did not build the model (`art-director`, or a fresh run with no build context). Per side ask **"What does the photo have that ours does not?"** as a list (orders, column groups, bays, openings, roof line, colour). A defining feature missing on a hero side is a FAIL back to the builder with that list; on a non-hero side a note. The sheet holds the photos: it stays in `refs/`. Details: reference.md §6c.

### 6d. The SOURCES paragraph for a lane brief

Every brief to a builder carries, beside SHAPE FIRST and NIGHT, the SOURCES, NOT MEMORY paragraph: the brief names the sources (3D Tiles folder, `refs/KEY/photos/`, addresses) and the hero sides, and never describes a facade. The builder's first output, before any code, is a side-by-side inventory from the photos, one entry per row of the sides table (orders, column groups and count, bays, openings, roof line). If the brief or spec disagrees with a photo, write the conflict at the top of the report and follow the photo. A side with no photo is not invented: say so and stop on it. Verbatim text to paste: reference.md §6d.

### 7. Evals (planned, not run yet)

Plan: build the Palace, the Rotunda and the Muzeum Sztuki Nowoczesnej with and without this skill, score both with `art-director` by section 5. Details: reference.md §7.

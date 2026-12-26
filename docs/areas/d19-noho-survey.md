# 19. Dzielnica / NOHO / Siedmiogrodzka: survey (wave 1, 2026-12-20)

Step 1 and 2 of the construction-sites plan: what the 3D view and Street View show today, and the
estate cut into houses by map part index. Google imagery stays in the gitignored `refs/`
(`refs/d19_estate/`, `refs/kolejowa43/`); this file holds only our own words and numbers.
Reproduce the house list: `python3 -I tools/d19_footprints.py [--svg=FILE] [--json=FILE]`.

## 1. The 3D Tiles render was a bug, now fixed

The cloud run's blurred lower halves were not "tiles not settled". Cause: Google answers HTTP 404 for
some fine child tiles. With Cesium's default replace-refinement one failed child keeps its whole parent
on screen at the coarse level, and the page reported `tilesLoaded` because nothing was pending.
`tools/tiles3d/page.html` now sets `skipLevelOfDetail = true` (a loaded descendant is drawn although a
sibling failed), turns off the foveated and dynamic-SSE relaxations, and calls a view settled only when
loaded, no pending or processing requests, 20 calm frames and at least 6 s after the camera move.
`render.mjs` prints failed tile requests and page console errors. A few 404 holes remain (a blurry
strip on the top view's east edge, a seam band in the orbit views); they are Google's missing tiles.
On the Mac the render also needs `playwright` in `build/tiles3d_deps` (`npm install playwright` there,
`NODE_PATH=build/tiles3d_deps/node_modules`).

## 2. What the imagery shows

- **The estate is not cream with rust frames.** Kolejowa 43 (Street View, June 2026) is a pale warm
  beige stone block, 8 storeys: a recessed shop zone behind slim piers on the street, then a stack of
  deep loggias with glass balustrades, staggered so the front reads as stepped boxes, a blank stone end
  wall, a set-back top floor. The `d19` generator's S_PUNCHED look with rust frames matches none of the
  three photos. (F's eleven photos, which the spec was written from, are not on this Mac: the project
  store is not mounted here. They may show other houses; check before the other houses are rebuilt.)
- **The strip south of the NOHO plot (`NOHO_STRIP`, the "last stage" frames, wola.gd:1974-1988) is stale.**
  The 3D view shows two finished-shell stepped blocks (terraced floors, plant on the roofs) with a
  narrow site corridor and a crane between them and an "ATLAS WARD" cabin on the north side. A June 2026
  Street View frame shows the near block clad in dark slate and the far one with terraces, balconies and
  glazing going in. No bare concrete frames are left. These blocks are not in the OpenStreetMap parts
  (nothing mapped at z 700-740 between x -3000 and -2880), so the generic estate cannot draw them; they need
  outlines measured on the 3D top view.
- **The plot itself (`NOHO_FRAMES` 0 and 1) cannot be checked in the 3D view**: it shows the plot as bare
  sand with excavators, cabins, a hoarding cabin and one cabin block on the west edge, i.e. older than
  F's October photos (11-storey frames, cranes). The frames rest on F's photos only.

## 3. The estate as houses (explicit footprint list)

A house is a group of touching tall parts (10 m and up); podiums are listed with the house they stand
on (`*` shared). Everything is by index into `game/map/centrum.json` `buildings`. "In D19_ESTATE" is the
rule `_find_dzielnica19` had until 2026-12-22: the vertex-average centre of the part lies inside the polygon.

| house | address (Nominatim, to confirm) | tall parts (index) | podiums | today |
| --- | --- | --- | --- | --- |
| H03 | Kolejowa 49A "B" group (NE corner) | 11973, 11974, 11975, 11976, 11977 | 11978 | **missed** (all six) |
| H04 | centre -2838, 713 (no address matched) | 11979, 11980, 12860 | 11983 | in |
| H05 | centre -3039, 799 (no address matched) | 11996, 11997, 11999, 12000 | 11971, 11972, 11998 | in |
| H06 | centre -2931, 751 (no address matched) | 11984 | 11985 | in |
| H07 | centre -2918, 802 (no address matched) | 12021, 12022, 12023, 12024 | 12025 | in |
| H08 | centre -2828, 769 (no address matched) | 12016-12020, 12026-12031 | 12032 | in |
| H10 | Kolejowa 43 is its south wing (11992 + 12863); centre -2981, 865 | 11986-11994, 12004, 12861, 12862 | 8801, 11995 | split: **11992 and 12863 missed** |
| H11 | Kolejowa 45 | 12015, 12040, 12041, 12042 | 12043 | split: **12015 missed** |
| H12 | Kolejowa 49A "Miau Grau" (east green) | 12033-12038 | 12039 | split: **12034 missed** |
| H18 | retail pavilion on the east green | 5619 | none | **wrongly in** (a 69 m2 pavilion, not a house) |

H01, H02 (10674, 10662) belong to the Asbud zone. H09, H13-H15 (8178, 8198, 8199, 8179) and the many
low parts south and west (8168-8234, 12013, 12014) are the neighbouring old buildings and kiosks along
Kolejowa, outside the estate. The full table with areas and heights is the tool's output.

**Done 2026-12-22** (`D19_HOUSES`, `D19_LOOKS` in wola.gd; the "today" column above is the state before
it). The tool's `--check` compares that list with the map.

Proposal for the build wave: replace the polygon by this list (the JSON the tool writes), so a house
is named by its parts; take H03 and the split houses whole; drop 5619 from `d19` (leave it as the
map's pavilion). The pilot house (Kolejowa 43) is H10's south wing, parts 11992 and 12863.

## 4. Street View pack (refs/ only)

`refs/d19_estate/streetview/`: Kolejowa 43 from the south, west and east (June 2026), Kolejowa 45 from
two sides, Kolejowa 49A and Przyokopowa from three, the NOHO strip from the diagonal street. Panoramas
are 2019 to 2026; the June 2026 ones are the current look. `refs/d19_estate/3dtiles/` is the estate
orbit (8 views) and top.

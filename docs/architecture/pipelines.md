# Pipelines: from data to the phone

Five flows every change passes through. Each section names the commands and the one rule that
breaks things most often.

## 1. Map data (offline, Python)

```
data/raw/ (OSM extract, GUGiK LoD2 sheets, terrain, orthophoto; gitignored)
   │ tools/bake_all.sh → bake_osm.py, bake_gugik.py, bake_terrain.py, bake_structures.py,
   │                     bake_ao.py, bake_lights.py, bake_water.py, fixes (road_fixes, lane_tapers, lane_lines, road_layers, object_fixes ..., parked_thin, barrier_gates, bake_furniture)
   ▼
game/map/centrum.json, ao.bin, lights.bin, water.bin   (committed: the ODbL database)
game/map/lod2.*, terrain.json                          (derived; the "map pack" release asset)
   │ tools/bake_sectors.py
   ▼
game/map/index.json + sectors/<i>_<j>.json             (derived, gitignored)
   │ godot --script res://tools/bake_city.gd (with a renderer, never --headless)
   ▼
sectors/s_<i>_<j>.scn, proxies.scn, index.res, shared/*.res   (the prebuilt city)
sectors/weights.json                   (each sector's nodes, pieces, bytes)
```

- A fresh clone runs `tools/setup_map.sh` once (`--full` with the GUGiK raw data).
- After any re-bake: the whole chain, then `python3 -I tools/check_map_data.py`. New counts only on
  purpose, recorded in that script and the archive's "Map data" together.
- Sector borders (verify step `sectorseams`, group smoke): a thing that reaches over a border is built
  whole by both sectors and each keeps the triangles whose middle lies in it (`chunked_surface.gd`,
  `_file_solids`). A builder in `map_builder.gd` skips a thing with `_draws(middle, reach)`, never with
  `_owns`, which is for instances; a landmark reads the map's rows with `_mapped(key)`, because its
  `data` holds only what `setup_streamed` hands over. `game/tools/check_sector_seams.gd` builds
  neighbours and fails on anything one cut off and the other lacks.
- Sector weight (TD-42, verify step `sectorweight`, group smoke): `tools/check_sector_weight.py`
  holds each prebuilt sector's nodes, own pieces and bytes against `tools/sector_weight.json`; a
  sector more than 10 % heavier fails. A change that is heavier on purpose runs
  `python3 -I tools/check_sector_weight.py --record` after the bake and commits the record with
  its bench before/after; a lighter sector is a WARN until someone records it. No quiet raises:
  the PR text names each sector over the limit and by how much. The band (+10 %) is never loosened;
  if the CI bake and a local one differ, record from CI's bake. `tools/sector_weight.json` is a
  conflict hotspot: on a conflict, take main's file, re-bake the merged tree and `--record` again,
  never hand-merge the numbers.
- Skill `bake-map` before editing any bake. Roads have their own system (skill `road-design`).
- In `bake_osm.py`, `tools/object_types.py` (city objects plan step 5) assigns each barrier
  line's type, class, hazard and height.
  `tools/overlay_object_types.py` draws the type plot and the 20-sample check's contact sheets.
  After it (and `parked_thin`) runs `tools/barrier_gates.py` (walls look W8): the gaps where a footway
  crosses a line (`g`) and the gate ends at the openings the bake cut (`ge`), read by the game only
  under `barrier_look` typed and panels. `tools/centralna_ground.py` uses the finished walls and parked rows.
- Roads the 10 m ground grid tears (an embankment or a cutting smeared into the asphalt, the
  ground poking through it) get a ground profile of their own from `tools/road_profiles.py`: one
  table entry a place, applied by `bake_osm.py` after `lane_tapers.py` (and on a baked map).
  `--scan` ranks the places left; verify step `roadprofiles` keeps the count going down.
- Karowa's viaduct and its two roads (2026-12-22) take their surveyed widths, kerbs, paint, pit and
  forecourt from `tools/karowa_road.py` (after `road_profiles.py`); it also prints the ground
  shader's setts (`--setts`), and verify step `karowaroad` holds the map, the model's kerbs and the
  shader to one plan. Its heights come from `tools/karowa_heights.py` (after it, same step), the ground in
  the two passages under the viaduct included; `check_roads.py` C11 holds the ground out of every tunnel's road.
- Karowa's park, loop trees and upper street (2026-12-22) come from `tools/karowa_park.py` (after
  `karowa_road.py`; its parked cars are in `road_objects.json`); verify step `karowapark`.
- Which lane a car lands in across a junction, and which exits each lane may take, are the bake's
  (RT-2, `tools/lane_links.py`, after `road_profiles.py`): the graph edges carry `lk` (the landing
  lanes, only where they differ from `lane_graph.gd` `next_lane`'s old rule) and `tl` (each lane's
  turn code, read from the map's turn arrows, which are OSM's `turn:lanes`); the same pass seats
  those arrows on their lanes. `road_truth.py` R3 is its ratchet.
- Dead-end traps (2026-12-03): `tools/pocket_finder.py` rasterises the baked map at 1 m with the
  game's solid classes (LoD2 from `lod2.json` when it is there, the soft fences and parked cars
  passable unless `--hard`), floods the ground a car reaches from the lane graph through openings
  4.5 m wide or more, and lists the places left whose every way out is narrower (30..3000 m², the
  ways out under 9 m together), ranked by distance to the story lines; `build/pocket_finder.json`,
  `.csv` and, with `--sheet=20`, a contact sheet. A finder, not a gate (its `--selftest` is a small
  synthetic map); the game's own notch walls are `map_builder.gd` `_bridge_pockets`.
- Race cuts (R0b, 2026-12-13): `game/data/race_cuts.json` carries a fingerprint of the
  centrum.json inputs it was classified against (graph edges, footways, pedestrian zones, plazas,
  kerbs and kerb drops, steps). A re-bake that changes any of them fails `check_race_cuts` as
  stale until `python3 -I tools/race_cuts.py --classify` is re-run on top (intended: a cut must
  never be trusted against footways it was not checked on). Map-bake PRs add that step.

- Turn gaps (2026-12-22): `game/data/turn_gaps.json` lists where a police chaser may cross the
  strip between an avenue's carriageways without touching anything that stands there. Run
  `python3 -I tools/bake_turn_gaps.py` after any change of centrum.json (~4 s); verify step
  `turngaps` fails while it is stale, and the game leaves out a place that no longer fits.

### 1b. A landmark from Blender (trial, 2026-11-13: the Palace only)

`tools/blender/pkin.py` builds the Palace in Blender from the same plan as `_build_palace` and
exports `game/models/pkin/pkin_lod0.glb` (and `_lod1`). Materials are named `M<code>_<rrggbb>`
after landmarks.gd's M_* codes; UV holds the wall coordinates, UV2.y the wall's top and UV2.x the
height of the terrace whose projectors light the face (`lamp_level`; it goes into the vertex alpha as
0.75 + metres / 1024 and building.gdshader's floodlight() fades the night light up from it).
`landmarks.gd` `_palace_glb` pours its triangles into the same city mesh as the code models, so
it costs no draw call and no shader. It is used only with `--palace=blender` (or `AW_PALACE=blender`
for `bake_city.gd`); the default stays the code model until F decides. Re-export after editing the
script: `Blender -b --factory-startup -P tools/blender/pkin.py -- --lod=0` (the glb import keeps
compression and auto-LODs off, so the codes in UV2 survive). No .blend is committed.

## 2. Loading (boot.gd, then main.gd `_ready`)

0. The boot scene (`boot.tscn`, the project's main scene; TD-15): `boot.gd` and the 8 scripts it
   needs load in about 22 ms. It starts the error trap (a debug
   build's; a release build has none). A player's launch (no flags: every
   release build) puts the title up in the first frames and loads `main.tscn`, which pulls in
   every other script (about 3.5 s in a release build on a cloud core), on a thread behind it.
   A run with flags (the checks, shots and bench) loads the game's scene at once, so its
   `--quit-after` and `--shots` frames mean what they did; `--boot` asks for the player's way.
   Then the game's scene takes the boot scene's place and `main.gd` takes over the title and
   the trap.
1. Flags (`flags.parse()`, `dev_flags.gd`), gamepad, the streaming flags (`flags.parse_stream()`), the test harness (`dev_harness.gd`, only for a test flag that runs it), settings, audio buses.
2. Title screen first (the boot scene's, or a new one in a run with flags), so the first frame
   isn't blank; the radio starts.
3. Wallet (the save), then the city: runtime build or prebuilt sectors (`sector_streamer.gd`).
4. Every system in a fixed order of `_build_*` calls, each followed by `LoadYield.tick` so the
   loading bar moves; then `traffic.setup`, `trams.setup`, `trains.setup`, walkers, rivals,
   crowds, city life, police. The activities' scripts are read on a worker meanwhile
   (`LoadYield.LATE`: a script `main.gd` loads during the build belongs on that list), as are the
   sectors round the start that the title waits for (`SectorStreamer._read_early`), and on a
   first launch the shaders compile beside the build (ADR-0028, ADR-0057).
5. Title dismissed: the camera fly-in, the HUD, the guide (`first10.gd`) on a fresh save.

The place scripts (first scene, the Patelnia, Tamka ...) are one step, `_build_places`, which builds the rows of `Places.TABLE` in order with a tick after each and then merges their dressing per sector; a new place is a table row, not a step. A new system adds its `_build_x` at the right place in this list. Anything that reads another
system must be built after it. Nothing new goes into step 0: every script `boot.gd` or `title.gd`
preloads is loaded before the title can show (`check_boot` holds the list).

## 3. The save

- `user://save.cfg` (ConfigFile), owned by `wallet.gd`. `VERSION` 2; `migrate` upgrades older
  files in memory; unknown sections are kept as they were, so an older build doesn't destroy a
  newer save. `[session]` keeps the car's last spot for KONTYNUUJ.
- `user://settings.cfg`, owned by `settings.gd`, separate so a new game keeps the settings.
- `main.gd` `_notification` remembers the spot when the app goes to the background, and
  `_remember_frame` about every 5 s of driving; each of these rewrites the whole file.
- **Every write is safe** (`safe_file.gd`, TD-8): a temp file, read back, then one rename over the
  old file, for the save and the settings. A file the game writes starts with `[save] sealed=true`
  and ends with `[end] ok=true`.
- **A damaged file is never written over.** Half a ConfigFile loads without an error, so
  `wallet.gd` `damage` decides: empty, not text, not a save, `[save]` without `[wallet]`, or sealed
  without its end. The file is moved aside as `save.bad-<unix time>.cfg` (the last 3 are kept),
  the last launch's copy `save.bak.cfg` is loaded and written back, and main.gd tells the player
  (`_save_note`). No good copy: a fresh start. A missing `save.cfg` is a fresh start too, copy or
  no copy, so deleting it still resets the game.
- Tests: `check_save.gd`. Runs pass `--nosave` so a test never writes your save.
- `user://session.log` and `session.prev.log` beside them are the error trap's (section 4), not
  the save's, and only a debug build writes them. They are the one kept file written in place: a
  log that grows line by line, starts again after 2,000 lines, and is never written by a release
  build, a test run or `--nosave`.

## 4. Testing

| Layer | What | Command |
| --- | --- | --- |
| Map data | invariants and counts | `python3 -I tools/check_map_data.py`, `check_roads.py`, `check_streets.py`, `road_truth.py` (lanes, turns, roundabouts) ...; `pocket_finder.py` lists the dead-end traps off the road |
| Warszawa Centralna ground | asphalt, granite, parking paint and lamps | `python3 -I tools/centralna_ground.py [MAP_DIR] [--check]` runs as the final `bake_osm.py` pass and can also run on the finished map |
| House wall roles | per-wall roles and service types for the pilot block in `game/data/house_types.json` | **generated from centrum.json**: `bake_osm.py`, then `python3 -I tools/house_zones.py`, then `bake_sectors.py`; a PR that changes building outlines must re-run `tools/house_zones.py` or verify step `housezones` goes red |
| Saska Kępa ground | a garden round every house, paved yards, the roundabout's beds, parked cars along the kerbs | `python3 -I tools/saska_ground.py [MAP] [--check]`, from `tools/saska_ground.json`; runs in `bake_osm.py` after parked_thin and in `check_post_passes` |
| Plac Bankowy ground | the car park's bay paint, hatched borders, edge lines and 11 turn arrows | `python3 -I tools/bankowy_ground.py [MAP_DIR] [--check]` runs in `bake_osm.py` before lane_links (which reads the arrows as turn codes) and in `check_post_passes` |
| Rondo Radosława ground | the tree belts round the roundabout (208 trees the scan lacks), 43 parked cars, the garage drive under Babka, the plaza's service way | `python3 -I tools/radoslawa_ground.py [MAP] [--check]` runs in `bake_osm.py` before varso_lot | idempotent, stamped |
| Streets under open buildings | the road, kerbs, paint, pavements and both lane directions where OSM has `tunnel=building_passage` and the building is modelled open (`PASSAGES`) | `python3 -I tools/open_passages.py [MAP_DIR] [--check\|--list]` runs in `bake_osm.py` before `lane_links`; `--list` names the streets still cut |
| Car park beside Młotek | the two double rows, setts, dashed mouths, blue bays and the slabs to the Aleje; its cars, lamps and bollards by address (A01, L1) | `python3 -I tools/mlotek_carpark.py [MAP] [--check]` runs in `bake_osm.py` after powisle_ground and in `check_post_passes`; `--write-objects` writes `road_objects.json` `point_fixes.mlotek_carpark`, `--addresses` prints every car's and lamp's name and light points |
| Plac Powstańców Warszawy ground | golden gravel, granite walk, paving stripes, tones of 22 walks, 54 trees in rows | `python3 -I tools/powstancow_square.py [MAP] [--check]` runs in `bake_osm.py` after the deska pass and on the finished map (`check_post_passes`); the beds, instruments and people are the place script `plac_powstancow.gd`, the pergola a landmark site |
| The helicopter reel's ground | the bank at Skwer Cubryny (granite splash floor, slabs, brick garden paving, the red promenade strip, two footways on the river steps) and the garden lane off Leszczyńska | `python3 -I tools/heli_reel_ground.py [MAP] [--check]` runs in `bake_osm.py` after powisle_ground and in `check_post_passes`; `check_map_data` runs its `check`; the parked cars are `road_objects.json` `point_fixes` `leszczynska` and `skwer_church_road` |
| Plac Krasińskich ground | the relaid square: grey setts, slab pavements, no cycle strips, 22 trees; its parked cars, lamps and posts go to `road_objects.json` `point_fixes` | `python3 -I tools/krasinskich_ground.py [MAP] [--check\|--write-objects]` runs in `bake_osm.py` | idempotent, stamped |
| Old Town and Podwale ground | setts from wall to wall in the lanes, Kanonia's slab grid, Szeroki Dunaj, the walk between the old walls, the terrace on Gnojna Góra, green yards, planted banks, 24 trees, 83 parked cars | `python3 -I tools/stare_miasto_ground.py [MAP] [--check]` runs in `bake_osm.py` after plac_zamkowy_ground and on the finished map (`check_post_passes`) |
| Stadion Leguminy and Torwar ground | two brick forecourts, 210 parked cars, 70 trees, the meadow across the harbour, terrace steps | `python3 -I tools/legia_ground.py [MAP] [--check]` runs in `bake_osm.py` after krasinskich_ground and on the finished map (`check_post_passes`) |
| Krakowskie Przedmieście by Copernicus | pale and grey slabs, the orbit plaza, lawns, the University yard in one stone, the paving of five courts, 94 parked cars, 30 trees | `python3 -I tools/krakowskie_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground and on the finished map (`check_post_passes`) |
| The streets and yards behind Aleje, Centralna to Marszałkowska | Poznańska setts, slab passages, red cycle fields, yard surfaces and bay paint, 276 street cars, 143 yard cars, 9 new trees and 73 wider crowns | `python3 -I tools/aleje_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground and before `road_layers`. Surface tag `aleje` and marking source `aleje` identify its work on a re-run (`check_post_passes`, `check_map_data`). |
| Stadion Narodowy and Most Poniatowskiego ground | the go-kart track, lawns and gardens, 683 trees and bushes, 61 parked cars, the asphalt promenade, the podium's low edge wall | `python3 -I tools/narodowy_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground, in `check_post_passes` and `check_map_data`; needs a fresh `bake_ao.py` (`open_terraces`) |
| Lower Powiśle ground | 757 parked cars, 21 garden yards, two school courts in their colours, 239 trees on the wooded slopes and in yards, wider crowns, from Browarna to Kruczkowskiego | `python3 -I tools/powisle_squares_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground and on the finished map (`check_post_passes`, `check_map_data`) |
| Mariensztat and Bednarska ground | the market's slabs under a red grid, streets paved in blocks and setts, lawns in the yards, the riverside wood in the place of a building site, 80 trees and shrubs, 194 parked cars, the coach park, the old lattice of walks not drawn | `python3 -I tools/mariensztat_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground and on the finished map (`check_post_passes`) |
| Yards around Plac Bankowy | lawns, walks, parked rows, trees, barriers and furniture from `tools/plac_bankowy/*.json` | `python3 -I tools/plac_bankowy_ground.py [MAP] [--dry\|--check]` runs before `varso_lot`, `deska_ground` and `road_layers`. Use `--plot=AREA OUT.png` for a north-up preview. |
| Arkadia and Dworzec Gdański ground | 567 trees along the avenue and round the station, the station's forecourt, allotments, lawns, beds, 146 parked cars, hoardings round the closed field | `python3 -I tools/gdanska_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground and on the finished map (`check_post_passes`, `check_map_data`) |
| Western Wola ground | parked cars round the Uprising Museum, Okopowa, Chłodna, 19. Dzielnica and Rondo Daszyńskiego, lawns, the estate's young trees, bins and lamps | `python3 -I tools/wola_west_ground.py [MAP] [--check]` runs in `bake_osm.py` after legia_ground and on the finished map (`check_post_passes`, `check_map_data`) |
| POLIN square ground | pale setts, mulch beds, 20 trees, 74 wider crowns, 100 parked cars, two lawns | `python3 -I tools/polin_ground.py [MAP] [--check]` runs in `bake_osm.py` after krzyzy_ground and on the finished map (`check_post_passes`) |
| Emilii Plater, Złota, Widok and the Eastern Wall | planted median, street and courtyard trees, parking rows and paving | `python3 -I tools/marszalkowska_ground.py [MAP] [--check]` runs before varso_lot in `bake_osm.py` and `check_post_passes.py`; `bake_street_details.py` lays out the tubs, tables and bollards |
| Ground round the Palace of Culture | Sienkiewicza and Plac Młynarskiego finished, the theatre's yard, tones of the south square's walks, 126 parked cars, 22 trees, the pergola's old block hidden | `python3 -I tools/pkin_ground.py [MAP] [--check]` runs in `bake_osm.py` after polin_ground, in `check_post_passes` and `check_map_data` |
| Nowy Świat to Krucza ground | Surveyed paving, yard crowns, parked bays and barriers from the parts in `tools/nowy_swiat_ground.json` | `python3 -I tools/nowy_swiat_ground.py [MAP.json] [--check]` runs in `bake_osm.py` before Varso and DESKA, and in `check_post_passes` and `check_map_data` |
| Plac Zbawiciela ground | dark beds, paved tram tracks, pavements to the kerb, two hedges, 20 trees | `python3 -I tools/zbawiciela_ground.py [MAP] [--check]` runs in `bake_osm.py` after mdm_square_ground and in `check_post_passes` |
| Zachęta and Plac Grzybowski ground | 334 parked cars, the school's red courts, sand walks and hedges on Plac Dąbrowskiego, slabs on Plac Grzybowski | `python3 -I tools/zacheta_ground.py [MAP] [--check]` runs in `bake_osm.py` after florian_ground and in `check_post_passes` |
| Hala Mirowska ground | 153 parked cars and 16 trees round Plac Mirowski | `python3 -I tools/hala_mirowska_ground.py [MAP] [--check]` runs in `bake_osm.py` after florian_ground and in `check_post_passes` |
| Plac Teatralny ground | 259 parked cars, seven paved strips, the gravel yard by the bus loop, four clipped hedges and 190 trees that close Saxon Garden's crown | `python3 -I tools/teatralny_ground.py [MAP] [--check]` runs in `bake_osm.py` after florian_ground and in `check_post_passes` |
| Zamek Ujazdowski ground | the flower terrace, forecourt and car park paved, 195 trees, 7 parked cars, the footbridge's hump and rail | `python3 -I tools/ujazdowski_ground.py [MAP] [--check]` runs in `bake_osm.py` after florian_ground and in `check_post_passes`; the paint, slabs and people are `ujazdowski_park.gd` |
| Plac Zamkowy ground | four pavings (setts, granite, red setts, tan slabs), the two brick lines of the old walls, tones of 42 walks | `python3 -I tools/plac_zamkowy_ground.py [MAP] [--check]` runs in `bake_osm.py` after florian_ground and on the finished map (`check_post_passes`) |
| Quay water | the river up to the Bella Wiślana quay wall and the Patton steps | `python3 -I tools/quay_water.py [MAP] [--check]` runs in `bake_osm.py` after powisle_ground and on the finished map (`check_post_passes`); SUNKEN `quay_water_*` hold the ground under it |
| Plac Konstytucji ground | the square round its car park: 92 young and yard trees, the pale slabs, the tram bed in concrete and grass | `python3 -I tools/mdm_square_ground.py [MAP] [--check]` runs in `bake_osm.py` after mdm_ground and in `check_post_passes`; idempotent, stamped, keeps its trees' places in the list |
| Boulevard by the Syrenka | the river's real edge south of the water station, the plaza's bands, garden paving, lawns, the green bank and its stones | `python3 -I tools/bulwar_syrenka_ground.py [MAP] [--check]` runs in `bake_osm.py` after quay_water and on the finished map (`check_post_passes`); SUNKEN `bs_*` hold the ground under it |
| Vistula boulevards ground | the rest of the left bank between Most Śląsko-Dąbrowski and Most Poniatowskiego: slab and stone grounds, plaza bands, field stones, grey cycle paths, walks that the modelled steps draw themselves | `python3 -I tools/bulwary_ground.py [MAP] [--check]` runs in `bake_osm.py` after bulwar_syrenka_ground and on the finished map (`check_post_passes`, `check_map_data`); SUNKEN `bk_*`, `stone_*`, `solec_*` hold the ground under it |
| Aleje Ujazdowskie before Pod Gigantami | the grey cycle path, the dry grass strips, the gate's drive of setts, two bicycle symbols | `python3 -I tools/ujazdowskie_ground.py [MAP] [--check]` runs in `bake_osm.py` and on the finished map (`check_post_passes`), before powisle_ground there; its symbols go in before that pass's own |
| Plac Trzech Krzyży ground | the rebuilt square: 33 limes, knee rails, the grey cycle path, slab walks; its crozier lamps go to `road_objects.json` `point_fixes` | `python3 -I tools/krzyzy_ground.py [MAP] [--check\|--write-objects]` runs in `bake_osm.py` after deska_ground | idempotent, stamped |
| Rules | pure scripts, no map | `game/tools/check_*.gd` (about 200), each prints `<name>: OK` |
| Headless runs | the game for N seconds with flags; `boot-run` starts it as a player's launch does (the title first, the game loaded behind it) | `tools/verify.sh` steps `plain`, `prebuilt`, `boot-run`, `police-runs` ... |
| All of it | one PASS / WARN / FAIL table | `tools/verify.sh [--quick]`; the steps and their sets are one list, `tools/ci_steps.txt`; CI picks its jobs from the changed paths (`tools/ci_tier.py`) and sums them up in one `gate` check; main runs every group but `local`, and the nightly (`.github/workflows/nightly.yml`, 01:30 UTC) runs `local` in shards with one summary (`tools/nightly_summary.py`, artifact `nightly-summary`). A row red on main is named with its fix thread in `tools/ci_tier.py` `NIGHTLY_KNOWN_RED` and still fails the night; nobody removes a name from that list without a green run of that step (the summary then says "known red, now passing: remove the line") |
| Looks | phone-size screenshots | `tools/shots.sh`, skill `screenshot-review` |
| Cost | frame, draw calls, scripts | `--bench`, `--probe`; the phone's BENCH card |
| Play | Autopilot (AI player) on the Mac | skill `autopilot-playtest`, bug log PT-n in docs/PLAYTEST.md |
| A debug run with no log to read (the phone, not plugged in) | the errors with counts, the last printed lines, whether the last session closed by itself | Settings → DŹWIĘK → RAPORT copies it (`error_trap.gd`, debug builds); `--report` prints it when a run ends |
| Testers' builds (release) | nothing: the release engine does not report a script's mistakes (tech-debt TD-21), so a quiet TestFlight proves nothing about the scripts | find them in the rows above |
| The release engine itself | whether the game crashes on it: a call on a null typed value, on a freed object, an integer division by zero (TD-21, TD-40) | `tools/release_smoke.sh` (the Linux release template, a player's launch and an autopilot drive, 60 s each, headless, prebuilt city; `--plant` proves it catches a crash); nightly in `.github/workflows/release-smoke.yml`, not part of `gate` |

Test flags (`--at=`, `--time=`, `--shots=`, `--kino-tour=go` ...) are parsed only in `main.gd` and
listed in the archive's flags table. Every run passes `--nosave` and quits.

## 5. Builds

- iOS: `tools/export_ios.sh` (splits the map, prebuilds sectors, exports `build/ios`), then Xcode.
  TestFlight builds use the release template, which reads no flags (`release.gd`).
- Android: `tools/export_android.sh` (signed Play AAB).
- Both on GitHub, by hand and without a store key: `.github/workflows/release.yml` (docs/build-train.md section 4).
- A test app of any commit for the phones, by hand: `.github/workflows/phone-app.yml`, `tools/phone_app.py` (same section).
- Device runs (skill `device-run`) only when F says so for the current loop.
- Never overlap `export_ios.sh` and `xcodebuild`; turn Autopilot off before exports.

## 6. Reference photos

Photos of real buildings are modelling reference only: never committed, never shipped. Their home is the
shared store `/mnt/project-files/refs/<slug>/` (a network mount all cloud threads see; the Mac does not
mount it); the repo's gitignored `refs/<slug>/` is the working copy. `tools/refs_store.py` owns both:
`index` writes the store's `INDEX.md` and `INDEX.json` in the rank order of `docs/CITY_INVENTORY.md` Part 1
(slugs tied by `tools/refs_slugs.tsv`, folders that live elsewhere in the shared folder by the store's
`ALIASES.tsv`), `gaps` lists the places with no photo or no ortho (the Mac gather worklist), `show` and
`where` look a place up, `pull` and `push` sync the two copies (never deleting; a different size is a
conflict and the destination wins). Verify step `refs-store` runs its selftest.

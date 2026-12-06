# The railway as one network (tracks, stations, trains, viaducts, tunnels) — plan v1

Status: **v2 for F** (2026-12-06), after Codex Astra's critique (`/mnt/project-files/railway-system/astra-critique-plan-v1.md`). Lane: map. Model: Opus.
F's ask (6 Dec): the track texture looks odd, like artifacts; something breaks through the height
mapping; run the trains end to end through tunnels and viaducts, see where it breaks, look at how
other games do it (Cities: Skylines and others), and make the whole railway system right. The
Ochota station area is the first case.

## 1. What breaks today (measured on main b9a7dbd)

`game/tools/check_rail_network.gd` (new) walks all 41 km of track the trains use (256 tracks,
every metre, 18 s) and counts metres with each fault. Captures of the worst seven places:
`/mnt/project-files/railway-system/before/`.

| Fault | Metres | Worst | What the player sees |
| --- | ---: | --- | --- |
| BURIED: drawn ground over the drawn rails (> 5 cm) | 5,257 | 2.5 m, west of Główna | rails in dashes, ballast torn into blotches, beige ground through the tracks |
| TRAIN: the train's height leaves the drawn rails (> 15 cm) | 3,204 | 3.7 m, west of Główna | a train floating over or sunk into its track |
| WOBBLE: the profile bends > 25 cm over 20 m | 1,279 | 5.0 m, Ochota hall | tracks in lumps and mounds (F's Ochota shot) |
| STEP_V: height jumps > 15 cm within 1 m | 1,226 | 4.2 m | steps in the track |
| GRADE: steeper than 3.5 % over 20 m | 201 | 32 %, Ochota hall | a track climbing onto the station hall |
| CLEAR: a deck less than 5.6 m over the rails | 94 | Plac Zawiszy | wires and trains through a bridge |
| MAST: a catenary mast foot in a platform, under a deck or in a building | 129 | | masts through the platform and the hall roof |

Hotspots (150 m cells, faults per cell): the Wschodnia/Praga yards (1,000+ each), Główna's
throat and the cutting to Ochota (700-930 each), Ochota hall, Powiśle.

## 2. Root causes

1. **No designed vertical line.** A track's height is whatever the ground is under it:
   `deck_height(dk, x, z)` = `terrain_height` off a deck. The ground is the 10 m GUGiK DEM, which
   *contains the structures*: platforms (8.7-9.2 m bumps in Ochota's 8.0 m floor), the station hall
   deck), and it is composed from about ten rules (`_fill_height`: yard bases, slot floors, aprons,
   tunnels, deck landings, the cut). At Ochota the cut floor is a clean 8.0-8.1 m, but under the hall
   deck `_landing_blend` is 0 ("a bridge over the cut lands on its rims"), so the cut is switched off
   and the track climbs to the DEM's 14.4 m (the hall deck itself) over 15 m and back: the lumps in
   F's shot, embankment edges, blur across a 6 m cutting. Real
   railways are the opposite: the line has a designed profile (flat in stations, grades under ~2.5 %,
   long vertical curves) and the ground is cut and filled to it. Same for 3D Tiles: they are a photo
   mesh with trains, canopies and vegetation baked in, so they are evidence for a level, never a level.
2. **Tracks are paint on the ground.** Gravel, ballast and rails are flat strips draped onto the
   terrain mesh and lifted only by a depth bias in the ground shader (`view.z += UV.x`). The strips
   are cut into 10 m pieces while the ground under them bends in 1-2 m sub-cells (the cutting, the
   aprons), so the ground pokes through between corners (BURIED). Every new ground fix (cutting,
   aprons, lids, profiles) can bury them again; `check_drape` only guards the one cutting box.
3. **The track shader aliases.** Sleepers are a hard `step` every 0.65 m and ballast is a hash
   at 0.14 m cells, with no filtering. At the game's zoom a pixel is 0.1-0.25 m, so the sleeper
   rhythm sits near the pixel rhythm: moiré, crawling stripes, "artifact" blotches when moving.
   Rails are 0.2 m flat strips, so they break into dashes when partly buried or under a pixel wide.
4. **Every reader asks the height again.** Trains sample `deck_height` every 8 m and lerp; the
   drawn rails use 10 m pieces on the surface; the catenary asks per 10 m wire piece; the platforms
   stand on the DEM. Four answers for one track (TRAIN).
5. **Structures are special cases.** The cutting is inferred from the DEM in two boxes
   (`rail_cut.gd`), and Ochota's hall has no cut (the DEM there reads the hall deck). Tunnel mouths are
   hardcoded in four places (`trains.gd` TUNNEL_*/PORTALS/MOUTHS, `rail_cut.gd` WALLED,
   `object_types.py` RAIL_TUNNELS). Rails carry no OSM bridge/tunnel/layer/service tags. Clearance
   under road decks is never checked.
6. **Catenary on a world grid.** Masts stand where a track crosses a 55 m world grid line, with no
   test for platforms, covers, roofs or buildings.

## 3. How other games do it

- **Cities: Skylines 1 and 2**: a network is nodes and Bézier segments; every node has an explicit
  elevation, every segment an elevation type (ground, elevated, bridge, slope = tunnel portal,
  tunnel) and every network a max slope. The terrain is modified *by* the network (flattened,
  lowered or raised in a corridor, with banks or retaining walls; CS2 adds cut-and-fill and quays).
  Meshes are per-segment pieces bent along the curve, with UVs in metres so textures tile with
  length, mipmapped.
- **Transport Fever 2**: tracks as splines with a slope limit; the game makes embankments, cuts
  and retaining walls, and switches to a bridge or a tunnel by height above/below the ground.
- **Trainz (procedural track)**: the ballast spline is the parent; sleepers, chairs and rails are
  child splines of repeated meshes (sleepers 3 m pieces, rails 6 m); near, sleepers are geometry;
  at the far LOD they become texture on the ballast, packed in few atlases.
- **Outerra**: a road/rail profile per waypoint with embankment, border, transition and a minimum
  rise over the terrain; the terrain is reshaped to the profile.

The common rule: **the network owns its height, and the ground follows the network**, never the
other way round; the track is real geometry with filtered textures; structures (bridge, tunnel,
portal, cutting) are segment types, not special places.

## 4. The plan (v2)

One owner: a **rail network** baked once (both city paths read it; the phone gets what the bake
made). Ochota is built first as one vertical slice through every step, then the rest of the map.

| Step | What | Check (F's rule: a regression check with every fix) |
| --- | --- | --- |
| 0 | **The check made exact** (Astra S1): BURIED from the emitted sector triangles (check_drape's sampling, map-wide, deck rails too), MAST from the builder's real mast and gantry spots (one shared function), TRAIN from real car poses both ways across switches and portals, CLEAR as the deficit under the deck's underside, metres not events; gated **per place and fault** (a 50 m cell baseline, like check_walk), so a new break at Ochota cannot hide behind a fix elsewhere; fails on zero coverage. Verify step `railnet` | the step itself |
| 1 | **Network bake** `tools/bake_rail_net.py`: OSM ways keep their node identity; split at switches into segments that share height and tangent at a switch; a type per segment (ground, cutting, embankment, deck, portal, tunnel); one profile at 2 m, frozen before the ground's fine cells and lids. The profile is solved from control points in `game/data/rail_levels.json` (deck rail heights, tunnel mouths, station floors such as Ochota 8.0 m, map edges), each with its evidence (photo, 1 m NMT on exposed track, 3D Tiles, survey) and an "estimated" flag; grade limit 2.5 % (0.25 % along platforms); infeasible anchors are reported, not smoothed over. Tunnels and portals become segment types (one list replacing the four hardcoded ones). Saved in index.res, `_same_heights` extended | profile STEP_V, GRADE, WOBBLE = 0 per segment; every mouth a portal |
| 2 | **Ground follows the track** through the TD-31 store, only in open corridors: profile minus the bed, then a bank (1:1.5) or a retaining wall where there is no room. Decks, lids, the WKD slot, Zawiszy's slab, Żelazna's road profile and lane deck ids are kept as they are. `rail_cut.gd`'s DEM inference stays as the fallback until parity | BURIED = 0 per cell; check_drape, check_walk (all kinds), check_drive not worse |
| 3 | **Track look**: first the cheap fix: continuous distance UVs along each track (no phase jump at bends), sleepers integrated over the pixel and faded to their mean as they shrink, ballast grain as filtered noise; rails drawn on the profile, not the ground. Only if that is not enough: a ballast prism and raised rails as geometry (Astra's budget: ~57k triangles map-wide at 10 m pieces, no new draw call) | pans at three zooms on the Mac; bench before/after (draw calls same, sector bytes) |
| 4 | **Trains, wires, people read the profile**: car poses (ends on the rail heads), catenary wire, passengers and platform walkers | TRAIN = 0; check_trains with a real map |
| 5 | **Catenary**: the same aligned rows (the grid keeps parallel tracks in step), but a mast or gantry is moved along the row, or dropped, where its foot is in a platform, under a cover, in a building or a landmark roof; each gantry has one owner sector | MAST = 0; CLEAR = 0 |
| 6 | **Stations on the profile**: one datum each for rail head, ballast, platform (profile + 0.76 m, 0.55 where real) and street; canopies, stairs, the kiosk slab from those. Ochota first (the trench, the kiosk slab at street level, stairs, masts out of the hall, PR 1417's canopy on the new platform; F's camera replayed with a moving train), then Główna, Wschodnia, Powiśle, Stadion, Śródmieście WKD | per-station capture from F's view; platform edge to rail 1.6-1.7 m |

Order: 0, then the Ochota slice through 1-2-4-5-6, then 1-2 map-wide, 3, 4-6 for the other
stations. Steps 0-2 are map geometry (Opus); 3 shader; 5-6 on a spec can go to Sonnet or Codex.
Each step one PR with a change note and an ADR in `docs/architecture/decisions/` (rail network as
the height owner of its corridor; the track's look).

## 5. Risks and limits

- Phone: no new draw call; a geometry track is ~57k triangles at 10 m pieces (~287k at 2 m), so the shader fix goes first and pieces stay coarse (bench, sector bytes, streaming spikes).
- Prebuilt vs runtime: the network is baked data (index.res), so both paths read one store.
- Other lanes touching the same ground (TD-31 phase 2, road profiles at Zawisza, the NE area) must
  land through the same store; the rail corridor wins inside its fence lines.
- Real levels: where no photo or survey gives a level, the DEM lower envelope is used and the
  control point is marked "estimated" for a Mac look.

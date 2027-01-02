# Ground heights: one owner (TD-31) — design

Status: **phase 1 approved by F, 2026-12-03 13:45 UTC (decision card in the project thread); phase 2 open** (v2 after Fable's critique).
Lane: map. Model: Opus designs and writes the core; Codex does the mechanical pieces named below.
Source: `docs/architecture/tech-debt.md` TD-31, `docs/TECH_BACKLOG.md` item 8, the architecture
audit's C5 (`/mnt/project-files/architecture-audit/`).

## 1. Why

Heights are the game's most repeated bug class. Of the commits that touch `map_builder.gd`,
`bake_roads.py`, `road_profiles.py` and `lane_graph.gd`, 74 are about decks, ramps, tunnels,
cuttings, sunken floors, aprons or falls. The bugs fall into six kinds, each with fixes on main:

| Kind | What the player sees | Fixed on main (examples) | The patch that fixed it |
| --- | --- | --- | --- |
| A. Gaps inside one level | the car falls through a viaduct between two deck pieces, or between two approaches | 7cab93e4 (1,848 fall points at 0.5 m on the viaducts), PT-41 (7 m flicker at 937.5, -135.9), loop 3d-1 (Most Świętokrzyski's joint, 7.6 m drop) | `STRIP` (a 4.5 m search, four directions, every frame), `FILL_SEAM`, `DECK_JOINT_SLACK` |
| B. Level picked by height rules | the car drives under a ramp, gets pinned on a pier, a lane reads the wrong deck | G6 (9699fc3d), PT-18 (e91dfca4, Solec ramp), R8 (lane_graph) | `_drive_level`'s 1.2 m reach, `DECK_FOOT`, `DECK_FOOT_UP`, a deck id per lane-graph edge |
| C. What is drawn is not what is asked | holes over tunnels, ground poking through roads and beds, flicker | #1019 (hole over the W-Z tunnel), 2a19df1f, 5267578b, 71b206a6 | `_drawn_height` (a second ground function), 26 `road_profiles.py` spots, drape biases |
| D. Two cities differ | the phone's ground stood up to 7 m off the Mac's | #824 (685 of 240,464 samples) | `restore_heights()` rebuilds four lists on the prebuilt path |
| E. Shared state while reading | the car's height became NaN | #880 / 87184cc4 | one member made local; `check_height_threads` |
| F. Each new place adds a branch | a sunken square, a cut, a metro well needs its own case in `terrain_height` | Patelnia, Arka, Defilad ramp, 7 metro wells, Schodki, Plac Zawiszy cover | a new list, a new `if` in `_fill_height`, a new restore step |

The root cause is the same in all six: **a height is computed from rules at the moment it is asked**,
by whoever asks, from about ten separate stores, and the drawn meshes are built by other functions
from the same stores. Nothing guarantees that two readers get the same number, that pieces of one
bridge meet, or that the phone has the same stores as the Mac.

## 2. Today, measured on main dd556fb

Stores (all in `map_builder.gd`, 13,969 lines):

| Store | What | Saved in index.res |
| --- | --- | --- |
| `_t_h`, `_terrain` | the 10 m GUGiK grid (240,464 points) | yes |
| `_fills`, `_fill_cells` | 838 corridors: approaches (raise only) and 250 ground profiles (`s`, set up or down) | yes |
| `_aprons`, `_apron_cells` | 75 blends where a deck or tunnel end meets the ground | yes |
| `_sunk`, `_sunk_box` | `SUNKEN` floors (Patelnia, underpasses, Arka, metro wells, Tarasy plaza, Schodki...) | **no** (rebuilt) |
| `_cut`, `_yard` | the railway cutting west of Centralna and its island platforms | via `_rail_state` |
| `_cut_deck_cells`, `_cut_landings` | decks over the cut | **no** (rebuilt) |
| `_decks` (+ `_deck_cells`, `_deck_feet`, `_deck_joints`) | 317 deck pieces in 60 groups | pieces yes, indexes lazily |
| `_tunnels` | 12 tunnel pieces, 21 portals | yes |
| `_raise_*`, `_kerb_*` | islands and medians 0.15 m up, kerb lines | yes |
| `_fine_cells` | the drawn ground's 1 m sub-cells | rebuilt lazily |

Readers: `terrain_height` about 600 calls in 75 files, `ground_height` 222 in 81, `drive_height` 35 in 11,
`deck_height` 48 in 22, `top_height` 18, `tunnel_*` and `sunk_floor` a few. Two more ground functions
draw: `_drawn_height` (the ground mesh) and the road drape (`_draped_tri`: a corner on the higher of
the surface and the drawn ground). Two Python copies of the rules: `tools/check_roads.py` `Map`
(`terrain`, `drawn`, `ground_height`) and `tools/road_profiles.py`'s scan.

The map is 5.3 x 4.5 km. Roads 461 km, lanes 528 km, paths (footways, cycleways, crossings) 816 km, 2,262 stairs, lane
graph 4,710 edges. Deck vertices with a same-level neighbour 0.05-4.5 m away: about 4,416 in the
same deck group, about 145 beside an approach fill, about 31 in another group (the gaps `STRIP`
searches every frame).

Three more places write while reading, beside the stores above: `_corner_cache` (every drawn read,
from the worker too), `_index_deck_feet` (first `_decks_at` with feet), `_fine_index`, lane_graph's
lazy `_heights` and `footway_lift`'s `_buw_looked`. `footway_lift` (island platforms, the BUW roof
garden) is a level walkers read that no list above holds.

The drawn ground is deliberately not the asked ground (`_drawn_corner_raw`): it is `min(grid,
terrain)` (raised approaches are drawn by their own sides, `_build_fill_sides`), 0.1 m lower under a
lowering profile (`SET_SINK`), and a sunken ring grown by a sub-cell diagonal; sub-cells are 0.5 m
(59 `SUNKEN` entries), 1 m or 2 m (the cut), propagated across shared edges against cracks.
Since 2026-12-11 a `SUNKEN` entry may be `raise` (the Bella Wiślana quay, `bella_quay_top`): its floor wins
over the grid where it is higher too (`_fill_base`, `sunk_raised`), the drawn ground stays the grid's
under it (no sub-cells; its site's slab hides it), and a ground fill lies on the raised floor only where a
whole triangle is on it (`_emit_draped`). Guard: `game/tools/check_quay_walls.gd`. A `water` entry
(`quay_water_*`, v7 of the Pawilon reel) is the river's floor at a quay wall's foot: flat at the river's
level from the wall out to where the grid reaches it, so the water laid on the drawn ground lies flat to
the wall (the 10 m grid's bank stood up to 5.4 m out of it); `in_quay_water` tells the sites nothing stands
there. The Bella Wiślana wall has no lower quay under it (F, 2026-12-11).

## 3. What the critique changed (Fable, 2026-12-03)

The first draft (one `Heights` resource, the ground stored as one raster of what is drawn, every
road stamped into it, vehicles holding a level id, then 700 call sites moved) was checked against the
code. What it got wrong:

- **The raster would break the look and blow the budget.** The drawn ground differs from the asked
  one on purpose (above), so storing "what is drawn" as the height turns every sunken wall, cut wall
  and approach side into a 1 m slope for the car. Stamping every road makes 75,000 of 240,000 cells
  fine: about 36 MB and 15 million ground triangles against an 8 MB cap. Dropped.
- **Its composition order was not today's** (a sunken floor wins before the fills are read; the cut
  has five guards). A rewrite of the order is a behaviour change, not a move.
- **`STRIP` is not only inside one deck group**: 145 gaps are deck-to-approach and 31 cross-group.
  Seams inside a group alone would leave them open.
- **A held level id has no home**: the car's height comes from a stateless callable, seven dev
  teleports and ten checks call `drive_height` directly, and the car has no gravity, so "a real drop
  off the edge" is the old fall under a new name.
- **`heights.bin` from `bake_city.gd` is circular**: `road_profiles.py` runs inside `bake_osm.py`
  before any Godot bake, and `bake_city.gd` needs a renderer.
- **Numbers**: lanes 528 km not 900; `HEIGHT_STEP` is 8 m; only 98 paths carry a deck; stairs are
  their own list.

So the plan is now two phases: first the cheap steps that end four of the six kinds with no change
to the car's API or the look, then the bigger choices decided with the walk check's numbers.

## 4. Phase 1: end kinds A, C (measured), D, E — about 3 days

### 4.1 The walk check first (`check_walk.gd`, verify step `walk`)

Walks every lane of every lane-graph edge at **0.5 m** (about 1.06 million samples) and every deck,
tunnel and approach corridor across its width, both city paths, reading the heights the game reads
(`drive_height` carried from the previous sample, as `check_drive`'s autopilot does; `lane_graph
height`; the drawn surface). Findings:

| Finding | Rule |
| --- | --- |
| FALL | the carried height drops more than 1.0 m between two samples on a lane |
| GRADE | more than 12 % over 4 m on a lane that is not a ramp's foot (a road torn by the grid) |
| HOLE | the drawn ground over the lane's surface by more than its depth bias (ground shows through, or covers a tunnel's road) |
| LEVEL | `lane_graph.height` and the carried `drive_height` differ by more than 0.10 m (traffic on another level than the player) |
| CROSS | across each deck and approach ribbon every 5 m, between its two outer edges only: a sample with no level within 1.2 m of its neighbours (a gap to fall through) |
| PATHS | runtime and prebuilt differ by more than 1 cm at a sample |
| NAN | any height not a number |

Findings are keyed by **a fixed 20 m cell plus the finding kind**, with `--at=x,z` and the street's
name. The baseline is per key, not a total (TD-34's lesson): a new key fails even when the total
drops. Footways, stairs and sunken edges are not walked per PR (their drops are by design); paths run
in the nightly with a stair join, report only. Lanes and corridors run per PR from the index, as
`check_height_threads` does; if they pass 5 minutes in CI they move to their own shard.

**Baseline policy** (audit, 2026-12-03): the baseline is re-recorded on the actual main right before a
merge (`-- --record` on the merged tree, its sha in the PR). Any map PR that moves a baseline cell
re-records it and says why in its PR; a new cell or a worse one fails `walk` otherwise.

### 4.2 Save every height store, freeze the reads (kinds D and E)

- `_sunk`, `_sunk_box`, the cut's deck cells and landings, `_deck_cells`, `_deck_feet`, `_deck_joints`,
  `_fine_cells` and the corner table become `@export_storage` and are **built eagerly** at setup and
  in the bake; lane_graph samples every edge's heights at load (4,710 edges at 8 m, small).
- `footway_lift`'s state is built with them.
- `restore_heights()` is deleted. The prebuilt path loads exactly what the runtime made.
- `check_architecture.py` gains a lint: no member write inside the height readers (listed by name:
  `terrain_height`, `_fill_*`, `ground_height`, `drive_height`, `_drive_level`, `_decks_at`,
  `deck_height`, `tunnel_*`, `sunk_floor`, `_drawn_*`, `footway_lift`, lane_graph `height`).
- Proof: PATHS = 0 and NAN = 0 in `walk`; `heightthreads` green; every reader hashed over the walk's
  samples before and after is identical; `index.res` size and phone launch time printed.

### 4.3 Seams baked in the data (kind A)

`tools/bake_structures.py` (Python, before any Godot bake, so `check_roads.py` sees them too) adds a
**seam piece** wherever two level pieces leave a gap a car can fall through: inside one deck group,
deck to approach fill, and between two groups, under 4.5 m apart at levels within 1.2 m, and end to
end at a joint. A seam is an ordinary deck or fill piece (no new reader code), drawn nowhere (the
drawn deck already covers the strip). Then CROSS goes to 0, and after it `STRIP`, `FILL_SEAM` and
`DECK_JOINT_SLACK` are deleted: the per-frame search goes.

### 4.4 Paths and roads carry a level

The bake already tags lane-graph edges with a deck or tunnel (`e_dk`, `e_tn`); it does the same for
roads and paths (98 paths carry a deck today; the rest are read from their position). The walkers
and the road drape read the tag instead of guessing the highest level. LEVEL goes to 0.

Phase 1's PRs: (1) the walk check and its baseline, (2) saved and frozen stores, (3) seams and the
`STRIP` delete, (4) level tags on roads and paths. None changes how the city looks; (3) changes the
car's height only where the walk check lists a fall.

### 4.5 After Astra's review and the first run (2026-12-03)

A second critique (Codex Astra) and PR 1's first run changed these details:

- **The walk check** reports two more kinds: HIDDEN (a fall the height without `STRIP` has and the
  carried `drive_height` hides: what PR 3 must close before `STRIP` goes) and SAG (traffic's 8 m
  centreline samples off its own lane's surface; LEVEL is now only a different level, over 0.5 m),
  and walks named probes at the old crash points both ways. Main's baseline: FALL 2, HIDDEN 1,390
  (333 cells, Most Łazienkowski up to 18 m), LEVEL 60 (4 cells), CROSS 4, HOLE 20,190, SAG 31,136,
  PATHS 0. Both paths in about 85 s.
- **PR 2**: `_deck_any` is saved with `_deck_cells` (else the phone's car loses the decks over it);
  `_rail_state` keeps hydrating `_cut` and `_yard`; `ready_prebuilt` keeps setting `data` and the
  roadworks; `_fine_index` sets its ready flag only after its tables are full; `restore_heights` goes
  only with PATHS = 0 and probes at the cut, the platforms, the sunken floors and the tunnels.
- **PR 3**: a seam is **height only**: it is never drawn and never gets a parapet, guard or collider
  (an ordinary deck piece would grow walls inside a bridge). Seams are made from the final pieces
  (after every Python pass and Godot's footbridge lifts) and need support on both sides at the car's
  level, as `STRIP` does, so two separate ramps are never joined across open air. Each fallback
  (`STRIP`, `FILL_SEAM`, `DECK_JOINT_SLACK`) goes only when its own HIDDEN and PROBE cells are 0, and
  colliders at each repaired place are compared before and after.
- **PR 4**: LEVEL compares the player's height with the lane's own surface, so cross-slope is SAG, not
  a wrong level.

### 4.6 PR 3 as built (2026-12-03)

- **Where:** in Godot, not in `bake_structures.py`: `_make_seams` runs last in `_freeze_heights`, on
  the final pieces (after every Python pass and the footbridge lifts), and its quads are saved in
  `index.res` like every other store (`_seams`, `_seam_cells`; `bake_city` compares them). One
  piece after another on the calling thread, ~22 s for 35,048 quads (runtime path and bake only;
  the phone loads them). Until 2027-01-02 one WorkerThreadPool task a piece, ~7 s, whose workers
  died with signal 11 in `_seam_gather` on CI now and then; the output is the same, float for float.
- **Rule:** a side sample looks out only where another piece's corridor at about its level lies
  within 4.5 m ahead, and needs the ground right past the edge more than 0.5 m under it (the walk's
  FALL is 1 m; Poniatowski's approaches leave slits over 1.1 and 1.75 m drops that `FILL_SEAM` held);
  it joins the first level within 1.2 m that stands clear of that ground. An end sample (evenly
  across its width, both corners) always joins the first level within 1.2 m: deck 14 at Andersa ends
  2 mm short of its approach's fill, a crack no probe step saw and the car read 3 m lower.
  `_drive_level` reads the seams beside the decks (reach `near_y` + 1.2, so a car under a bridge never
  takes one); `ground_height` (starts, untagged walkers) takes them as decks. The build reads the
  levels without the kerbs, so a fresh setup and a stale index's rebuild make the same seams.
- **Round joins:** an approach's corridor now holds the wedge on the outside of a bend (past one
  segment, before the next, within the narrower half width of the vertex) at the vertex's level
  where that stands over 0.5 m above the ground. This was main's last lane fall (Most Poniatowskiego,
  1.3 m at 926.8, -130.2); `check_roads.py` mirrors it.
- **Deleted:** `STRIP` (drive_height is `_drive_level`), `FILL_SEAM` in Godot (Python's `check_roads.Map`
  keeps it: `bake_structures`' walls read that ground, and dropping it would move a wall on the next
  bake), `DECK_JOINT_SLACK` (a joint end is now an end; the joints still mark ramp feet).
- **Walk (runtime, then both paths):** FALL 2 to 0, CROSS 4 to 0, HIDDEN 1,390 to 0 (now always 0:
  `drive_height` is the raw level; the proof is FALL, CROSS and the probes), LEVEL 60 to 48 (4 cells to 2),
  PROBE 42 to 1 (the W-Z tunnel portal, PR 4's), PATHS 0, no new or worse key of any kind. A new probe
  holds Astra's slit (927.6, -132.7). `drive_height` over a gap: 16-46 us a read against 340-950 us
  with the old search.

### 4.7 PR 4 as built (2026-12-04)

The two kinds PR 3 left (LEVEL at Andersa, the W-Z portal probe) were not missing tags but a level
read from the wrong piece and a level that was only drawn:

- **Lanes read their own piece.** A deck group can hold pieces at two levels: Andersa's viaduct by
  Dworzec Gdański (group 5) holds a footway crossing under it at 0.12 m, and `deck_height(dk)` took
  the nearest centreline, so the lanes (`lane_graph.surface`) and the road's guard rails (`city_barriers`)
  read 6.5 m down at one end. `deck_height(g, x, z, lanes)` reads only a group's road and tram pieces
  (every piece if it has none). Every lane group has a road or tram piece; the tram samples are unchanged.
- **Portal lids are levels.** #1019 drew a lid over each tunnel apron's inner part (the height field holds
  the mouth open at the road's height there) but nothing read it: a car on Plac Zamkowy over the W-Z's
  mouth fell 11 m to the tunnel's floor. `_make_lids` adds each lid's 1 m quads to the seam store after
  the seams (`_lid_from` marks the first; a version-2 index gets them on load, HEIGHTS_VERSION 3): the car
  takes them within its step, `ground_height` as the ground, a car down in the tunnel never (the lid
  stays over the mouth's top). The drawn lid and the level are the same triangles (the level runs on to
  the headwall's solid face).
- **Lid edges.** Flat, the lids stood 2-7 m over the dipped grid at 13 of the 14 mouths. Their back and
  sides now come down to the ground past them over 3 m, never under the mouth's top; where an edge still
  stands over 1 m above the ground (over the cut road beside the Trasa Łazienkowska's twin mouths, behind
  the Poniatowski underpass's short lids) it has a concrete parapet, solid (a fascia only where a road's
  clearance is under it), and each headwall gets wing walls over the lid's width past its ends.
- **Walkers.** A ground footway over a lid has its heights carried along it from an end off the lid: a
  walker steps onto a lid within 0.5 m of where it walks and leaves it the same way, else keeps to the
  ground (`pedestrians._carry_lids`). Lamps on a lid stand on it (`street_height`).
- **Walk:** LEVEL 2 cells to 0, PROBE 1 to 0, SAG 1,383 to 1,381 cells, no new or worse key; the walk now
  also follows the lid footways (no walker step the ground does not take; walkers on the W-Z's lid).

What 4.4 planned (tags on every road and path) is not needed for phase 1's kinds: the walk finds no other
lane or footway on a level it should not be. Paths keep their deck group (`dk`); footways under a viaduct
in a road's group are the reason `lanes` exists.

## 5. Phase 2: decided after phase 1, with numbers

Phase 1 leaves kinds B (ramp feet picked by rule), C (drawn vs asked: HOLE and GRADE) and F (a new
place is a new branch). The choices for them are made with phase 1's counts, each as its own short
spec:

- **One owner script.** Move the readers and their stores into `heights.gd` by a re-runnable codemod
  (Codex), keeping `map_builder.gd`'s functions as the public API (no 700-call move). Every reader
  hashed identical before and after; `heights.gd` joins `CITY_INPUTS`. New ground shapes become data
  rows there (kind F).
- **Roads over torn ground.** Not a raster stamp: a road on the ground becomes its own thin level
  (a ribbon with its smoothed profile) with the drawn ground clamped under it, only where GRADE or
  HOLE says the grid tears it; `road_profiles.py`'s 26 spots become the first entries.
- **Ramp feet.** Links (deck end to apron, portal, foot) as data, read by `_drive_level` in place of
  `DECK_FOOT_UP`, only if the walk check still finds ramp-foot falls after the seams.
- **One owner on the Python side.** If wanted, the composition moves to Python (`check_roads.Map`
  as the single source) and Godot loads its result; decided with the bake times.

## 6. The pull requests and who does them

| PR | What | Who | Look or feel change |
| --- | --- | --- | --- |
| 0 | This spec | Opus, Fable critique | none |
| 1 | `check_walk.gd`, the per-key baseline | Opus the rules; **Codex** the walkers, the report and the baseline file | none |
| 2 | every height store saved and eager, the freeze lint, `restore_heights` deleted | Opus | none |
| 3 | seams made at setup in `map_builder.gd` and saved (4.6), then `STRIP`, `FILL_SEAM`, `DECK_JOINT_SLACK` deleted | Opus | car height only where a fall was |
| 4 | lanes read their own road piece; portal lids are levels for cars and walkers, with parapets where an edge stands over the cut (4.7) | Opus | car height only where a fall was; parapets and wing walls at 14 tunnel mouths |
| 5+ | phase 2, each with a short spec | decided then | named then |

Every PR: its change note, merge main often (open PRs on `map_builder.gd`: the flicker #1292, Varso
#1289, the area rebuilds), the re-bake chain, `solids` and `sectorweight` on both city paths, the
walk check, and the audit thread's GO with a green `gate`. Codex output is reviewed by Opus before
it is pushed.

## 7. Risks

- **The walk check is slow or noisy.** Lanes only per PR, 20 m keys, a by-design list for stairs and
  sunken edges; the first PR records today's numbers before anything is fixed.
- **index.res grows** with the saved indexes: printed in PR 2, with the phone's launch time.
- **The prebuilt city goes stale**: any new script the readers use joins `CITY_INPUTS`.
- **A seam changes a place's feel**: only where the walk check showed a fall; `check_drive` and
  `check_lane_drive` before and after; Autopilot rows on the Mac when F says.

## 8. Questions for F

1. Approve phase 1 (four PRs, about 3 days); phase 2 comes back to you with numbers.
2. Codex takes the walk check's walkers, the seam finder and the bake tags (about a third), Opus the
   rules and the core, and reviews everything Codex writes. OK?

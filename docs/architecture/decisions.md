# Decisions: what was chosen, and what was chosen against

Look here before you propose a new pattern, an optimisation or a fix that changes how a system
works. Since 2026-12-06 every technical decision has a record of its own in
[decisions/](decisions/README.md) (context, decision, consequences, guards, when to revisit), and
a pull request that makes one writes it (ADR-0001, `tools/check_decisions.py`). The short rows
further down are the decisions of 2026-11-11 to 2026-11-26; they stay in force. To change a
decision, bring the new fact to F, then write the new record and mark the old one replaced in the
same PR (a short row moves under "Replaced" with one line on why).

## Decision records

<!-- index: one row per file in decisions/, in number order; tools/check_decisions.py keeps it in step -->
| Record | Decision | Area | Date | Status |
| --- | --- | --- | --- | --- |
| [ADR-0001](decisions/0001-decision-records.md) | Technical decisions are recorded as one file each, and a PR that makes one writes it | process | 2026-12-06 | accepted |
| [ADR-0002](decisions/0002-landmark-parts-on-shared-base.md) | Landmark code is flat parts on one shared base, never a deep `extends` chain | platform | 2026-12-06 | accepted |
| [ADR-0003](decisions/0003-auto-image-is-level-scale.md) | Auto draws its level's own image scale; no sharp ×1 start | performance | 2026-12-06 | accepted |
| [ADR-0004](decisions/0004-quality-classes-per-gpu.md) | The starting quality comes from a GPU class table; weak GPUs start Low, unknown Android Medium | performance | 2026-12-04 | accepted |
| [ADR-0005](decisions/0005-worker-never-waits-on-renderer.md) | Code on the sector streamer's worker never calls into the RenderingServer | city | 2026-11-28 | accepted |
| [ADR-0006](decisions/0006-quiet-quit.md) | Sounds are stopped at the quit by one node, `quiet_quit.gd`, owned by sound | audio | 2026-12-06 | accepted |
| [ADR-0007](decisions/0007-game-clock.md) | The game clock runs 30× real time under the real Warsaw sun; stories run at real time | gameplay | 2026-11-19 | accepted |
| [ADR-0008](decisions/0008-one-night-clock.md) | The night has one clock and one table of numbers; layers read, never copy | graphics | 2026-11-30 | accepted |
| [ADR-0009](decisions/0009-3d-tiles-via-cesium.md) | Building shape comes from Photorealistic 3D Tiles through Cesium ion, as reference only | pipeline | 2026-11-28 | accepted |
| [ADR-0010](decisions/0010-models-from-evidence.md) | A building is built from evidence: shape from 3D, a night photo, a street photo per side | pipeline | 2026-12-06 | accepted |
| [ADR-0011](decisions/0011-street-fronts-as-whole-houses.md) | Ordinary houses get fronts as whole houses from data, not slabs laid on the walls | map | 2026-12-06 | accepted |
| [ADR-0012](decisions/0012-merge-gate.md) | A pull request merges on a green `gate` plus the audit thread's GO; threads merge their own | process | 2026-11-12 | accepted |
| [ADR-0013](decisions/0013-per-pr-files-for-bookkeeping.md) | Pull requests add one file each for bookkeeping; a weekly fold edits the big docs | process | 2026-11-12 | accepted |
| [ADR-0014](decisions/0014-safe-deletes.md) | Every folder clear goes through `safe_rm.py`; a hook blocks the rest | tools | 2026-12-04 | accepted |
| [ADR-0015](decisions/0015-performance-ratchets.md) | Performance and size are held by ratchets that fail CI, not by review | performance | 2026-11-30 | accepted |
| [ADR-0016](decisions/0016-crash-crumbs-and-release-smoke.md) | A release crash or hang reports where it was through crumbs; a nightly smoke runs the release engine | platform | 2026-11-30 | accepted |
| [ADR-0017](decisions/0017-walls-panels-default.md) | Walls and fences use the panels look; Android's prebuilt city is baked with the typed look | graphics | 2026-12-05 | accepted |
| [ADR-0018](decisions/0018-heights-one-owner.md) | Ground heights have one owner; every height store is saved, and reading never writes | map | 2026-12-04 | accepted |
| [ADR-0019](decisions/0019-collisions-medium-smashable-fences.md) | Collisions answer Medium by default and fences are smashable | gameplay | 2026-11-16 | accepted |
| [ADR-0020](decisions/0020-railway-network-owns-its-height.md) | The railway is one network that owns its height; the ground follows the track | map | 2026-12-06 | proposed (lands with #1420) |
| [ADR-0021](decisions/0021-living-city-no-director.md) | The living city has no director; each happening's owner keeps its hours on the game clock | city | 2026-12-05 | proposed (lands with #1379) |
| [ADR-0022](decisions/0022-fountain-jet-kit-and-horn-group.md) | Fountains share one jet kit; the horn reaches places through one group; game code never reads a shader global back | city | 2026-12-06 | proposed (lands with #1380) |
| [ADR-0023](decisions/0023-first-language-follows-phone.md) | A player who has not picked a language gets the phone's: Polish on a Polish phone, English on any other | gameplay | 2026-12-07 | proposed (lands with #1425) |
| [ADR-0024](decisions/0024-natural-banks-open.md) | Natural banks have no wall; the water stops the car, sinks it and tows it back | gameplay | 2026-12-05 | proposed (lands with #1376) |
| [ADR-0025](decisions/0025-see-through-gate-every-occluder.md) | The see-through gate opens for every occluder the ghost cuts (roofs and decks) and reaches ahead of the car | graphics | 2026-12-07 | proposed (lands with #1431) |
| [ADR-0026](decisions/0026-heli-easy-flying.md) | The helicopter lifts itself over roofs ahead, brakes harder than it speeds up, and its camera waits under a held stick | gameplay | 2026-12-07 | replaced by ADR-0044 |
| [ADR-0027](decisions/0027-first-win-before-story.md) | A fresh player's first minute is one kebab delivery; HELI, the phone and the story call come after it | gameplay | 2026-12-07 | proposed (lands with #1434) |
| [ADR-0028](decisions/0028-shaders-compile-during-the-build.md) | The city's shader pipelines compile during the build under the title, never all in the first drawn frame | performance | 2026-12-07 | accepted |
| [ADR-0029](decisions/0029-wet-lamp-pools-blend.md) | On wet roads the street lamps' pools blend smooth and their streaks lead; dry nights keep the pixel bands | graphics | 2026-12-08 | proposed (lands with #1441) |
| [ADR-0030](decisions/0030-lit-shop-fronts-from-light-map.md) | Lit shop fronts come from the lamp-light map; chain fronts are one MultiMesh a sector | graphics | 2026-12-08 | proposed (lands with #1443) |
| [ADR-0031](decisions/0031-under-deck-lamps-in-surface-map.md) | The lamps under a viaduct live in the surface map's G byte, read only under a deck | graphics | 2026-12-08 | proposed (lands with #1444) |
| [ADR-0032](decisions/0032-material-ids-through-flat-varyings.md) | A material id decoded with int() reaches the fragment through a flat varying | graphics | 2026-12-08 | proposed (lands with #1446) |
| [ADR-0033](decisions/0033-wet-night-car-lights-dark-road.md) | Wet nights: every car's headlights blend soft on wet asphalt, every car's tail lamps cast short red streaks, and the wet road mirrors mainly in puddles | graphics | 2026-12-10 | proposed (lands with #1448) |
| [ADR-0034](decisions/0034-run-end-how-rearm-scene-hold.md) | A run ends as done, failed, quit or timeout; a run's start or end re-arms its greeting; scenes hold the world's sound | gameplay | 2026-12-10 | accepted |
| [ADR-0035](decisions/0035-auto-live-steps-heat.md) | Auto's level steps down in the session only on a steady low rate, back up after calm minutes, and reads the phone's heat | performance | 2026-12-10 | proposed (lands with #1456) |
| [ADR-0036](decisions/0036-wet-streets-standing-water-lamp-streaks.md) | Wet streets: standing water lives in the surface map, and street lamps' streaks are cards at their mirror points | graphics | 2026-12-10 | proposed (lands with #1460) |
| [ADR-0037](decisions/0037-one-offer-slot.md) | One offer slot: every call, offer and challenge waits its turn in one place and says BIORĘ / NIE TERAZ | gameplay | 2026-12-11 | accepted |
| [ADR-0038](decisions/0038-parody-chain-catalogue.md) | Real brands stay bake-side; the game knows chains only by parody id from one catalogue | pipeline | 2026-12-10 | proposed (lands with #1494) |
| [ADR-0039](decisions/0039-one-chase-stack.md) | Every chasing or racing AI car drives one chase stack, with bounded help read from data | city | 2026-12-12 | proposed (lands with #1551) |
| [ADR-0040](decisions/0040-model-replaces-only-its-zone.md) | A model replaces LoD2 only inside its own zone; a skin house keeps its LoD2 body | map | 2026-12-14 | proposed (lands with #1619) |
| [ADR-0041](decisions/0041-site-keys-never-lost.md) | A modelled site key never leaves the code unless a record says why | pipeline | 2026-12-14 | proposed (lands with #1604) |
| [ADR-0042](decisions/0042-player-car-detail-levels.md) | The player's car has two levels of detail, rich on High and above, swapped only when the car stands still | performance | 2026-12-18 | proposed (lands with #1687) |
| [ADR-0043](decisions/0043-no-anisotropic-repeat-sampler.md) | No texture is sampled anisotropic and repeating at once (the A13's 16 samplers) | graphics | 2026-12-19 | proposed (lands with #1695) |
| [ADR-0044](decisions/0044-heli-steers-by-heading.md) | The helicopter steers by heading | gameplay | 2026-12-20 | accepted |
| [ADR-0045](decisions/0045-signal-heads-bind-by-geometry-last.md) | Traffic-light heads bind to their junction by geometry, in the map's last pass | pipeline | 2026-12-20 | proposed (lands with #1749) |
| [ADR-0046](decisions/0046-floor38-own-quality-profile.md) | Floor 38 (Circle Back) has its own quality profile per tier, separate from the city budget | graphics | 2026-12-20 | proposed (lands with #1757) |
| [ADR-0047](decisions/0047-town-manners-owner.md) | Town drivers' manners live in traffic_manners.gd, with a temperament per driver | city | 2026-12-20 | proposed (lands with #1744) |
| [ADR-0048](decisions/0048-fence-damage-id-not-street-id.md) | A fence's damage id is its own geometry digest, never the street id | city | 2026-12-20 | proposed (lands with #1748) |
| [ADR-0049](decisions/0049-street-furniture-catalogue.md) | Street furniture comes from one catalogue and one factory, with declared head sockets | graphics | 2026-12-21 | proposed (lands with #1806) |
| [ADR-0050](decisions/0050-shared-route-ahead.md) | Street encounters read one route-ahead geometry owner | city | 2026-12-21 | proposed (lands with #1816) |
| [ADR-0051](decisions/0051-glass-ledger-and-glass-mode.md) | One glass profile ledger, and a glass_mode global per tier | graphics | 2026-12-21 | accepted |
| [ADR-0052](decisions/0052-android-backs-up-the-save-only.md) | Android backs up the save and the settings, by an include list | platform | 2026-12-22 | proposed (lands with #1859) |
| [ADR-0053](decisions/0053-culling-tiles.md) | The city is cut into 128 m tiles and 256 m batches, and its meshes share their corners | performance | 2026-12-22 | accepted |
| [ADR-0054](decisions/0054-no-script-rings.md) | Scripts never hold each other's parse trees | performance | 2026-12-27 | proposed (lands with #2228) |
| [ADR-0055](decisions/0055-periodic-tick-turns.md) | Deferrable periodic work takes turns by process frame | performance | 2026-12-31 | accepted |
| [ADR-0056](decisions/0056-old-adreno-copy-follows-the-city.md) | The old Adrenos' shader copies follow the city's data and are proven on a phone | graphics | 2026-12-31 | accepted |
| [ADR-0057](decisions/0057-shaders-ship-translated.md) | Android ships its shaders translated, from a list the game writes itself | platform | 2026-12-31 | accepted |

## In force (short rows, 2026-11-11 to 2026-11-26)

| Decision | Why | Since |
| --- | --- | --- |
| **One composition root, no autoloads of the game's own.** `main.gd` creates and wires every system. | Every dependency is visible in one place, and a check script can build a system with fakes. | the start |
| **References are passed in** as properties and Callables; no script finds another by node path. | A system can be tested alone and moved without breaking a path. | the start |
| **Rules apart from nodes.** Numbers and decisions live in pure scripts with a `check_*.gd` each. | Rules are tested in seconds, without the map. | the start |
| **Cars are cursors on the lane graph; people are instances in one MultiMesh.** No node per car or person. | The phone's frame grows with draw calls, not triangles. | the start |
| **Both city paths give the same city** (runtime build and prebuilt sectors). | The Mac tests the first, the phone ships the second. | the start |
| **The save is one versioned ConfigFile** owned by `wallet.gd`; an older build never overwrites a newer save. | One place to migrate; a tester can move between builds. | save version 2 |
| **A save that can't be read is never written over or deleted.** It is moved aside and the last launch's copy is loaded; a missing file is a fresh start. | Progress is the one thing a tester can't get back. Deleting the file must still reset the game. | TD-8, 2026-11-12 |
| **Testers' builds are not changed to catch errors.** They stay on the release engine and run none of the error trap: no logger, no report button, no note and no log file. Script mistakes are found in debug runs (the checks, Autopilot on the Mac, device runs on F's phone), where the error trap keeps them with their lines; errors are kept for a report, never shown as they come. | F, 2026-11-12: speed for testers comes first, and a tester would not send a report. The release engine hides a script's mistakes anyway (TD-21). | TD-14, 2026-11-12 |
| **A player's launch and a test run start differently.** With no flags (every release build) the boot scene shows the title and loads the game behind it; with flags the game's scene loads at once. `--boot` and the verify step `boot-run` cover the player's way. | A frame going by before the game would move every run's `--quit-after` and `--shots` frame counts, and a test run has no use for the title. | TD-15 |
| **One language on screen; every text is written as a Polish and English pair.** | F, 2026-11-02; English by default since 2026-11-08. | 2026-11-02 |
| **One decision for HUD text** (`messages.gd`) and one for bubbles (`chatter.gd`). | Messages from several systems used to overlap on screen. | PR #652 |
| **Add-ons only where they earn it**: Beehave for the police and authored scenes, Dialogue Manager for branching scenes. | Everything else is cheaper and clearer as plain code. | docs/ADDONS.md |
| **No rubber band in races.** Difficulty comes from each rival's skill. | A race the player can't lose or can't win by driving is not a race. | docs/design/race-ai.md |
| **The police never fine.** Warnings and jokes; every chase ends by itself. | The tone of the game. | docs/design/police.md |
| **Facade elements come from one kit, and the kit grows instead of the landmarks.** Windows, balconies, ledges, cornices, pilasters, columns, pediments, porticos and lanterns are `kit_*` parts of `facade_kit.gd` with fixed proportions; wall, trim, roof and glass colours are `PAL_*` names. A landmark that needs what the kit lacks adds the part or the style to the kit in its own PR, with the part in the sampler and in docs/design/facade-kit.md. | 21 private window helpers and 1,852 one-off colours made neighbours look like different games, and a landmark cost 300 to 400 lines. With fixed proportions the second landmark gets the same look for nothing. | F, 2026-11-13; PR #726 |
| **A refactor of the landmark code is proved, not looked at.** `site_dump.gd` writes every vertex of every site and `site_parity.py` compares before and after: a move of code must give every site bit for bit; a private helper replaced by a kit part must give each triangle a twin of the same colour within 6 cm. | 1,213 sites cannot be checked by shots, and a shot misses the sides nobody looked at. | PR #726 |
| **Every script has one row** in systems.md or city-ai.md, and a workaround is marked `# WORKAROUND(arch)`. | The map of the code can't go stale. | PR #654 |
| **Places: merged per sector, no distance range.** Place scripts hand their static dressing to `places.gd`, which merges it into one mesh per 512 m sector. The review (item 7) asked for a visibility range too; there is none. | The camera is orthographic and sits 500 m back at every play zoom, so a range in metres from the camera cannot tell near from far on screen, and the frustum already culls what is off screen. A 512 m sector mesh puts more triangles in view than the old per-place meshes (at the Patelnia 40,720 before, 58,364 at 512 m, 45,088 at 256 m) and fewer meshes (7 before, 5 at 512 m, 6 at 256 m); `Places.CELL` is the knob. 2026-12-22: turned to 256 m (ADR-0053). | 2026-11-13 |
| **One script per kind of activity, one data file per instance.** The two tours are `tour.gd` with `kino_tour.json` and `dekalog_tour.json`. | They were near copies of 479 and 541 lines. A new tour needs no code, and `check_activity` reads and plays every tour's data. | 2026-11-12 (TD-1) |
| **The card's owner is named after the card is shown** (`hud.own_card(self)`), not by a new parameter of `show_card`. | `show_card`, `show_side_card` and `show_call` and their callers keep their signatures, and a card nobody owns behaves as before, so the activities move to the kit one PR at a time. | 2026-11-12 (TD-16) |
| **An activity that moves to the kit is proved against its old script before the old one is deleted**: both driven with the same inputs, frame by frame, comparing what each puts on the HUD, says and pays. | The words and the timings are copied by hand, and a check written for the new script alone would not see a changed word. | 2026-11-12 (TD-1) |
| **In the kit, "busy" has one meaning: from the offer card to the close of the result card.** A ringing phone is not busy. While a kit activity is busy no side job starts (Łuber, the kebab and trend jobs stand down, as during a tour). | The scripts each had their own: the bar crawl was not busy while its offer or its result card was up, and a kebab delivery could be started in the middle of a crawl. An activity that moves takes the kit's meaning, and its PR names what changed for the player. One exception, set by the script (`offer_busy` off): a job whose request is a card beside the road as the player drives past (the trend job's ACCEPT / SKIP) is busy only from the moment it is taken, as it was before the kit: everything that asks "is a job on?" gets the answer it got then, and a card the player has not answered holds nothing back (Łuber alone waits for the card too, through `jobs.side_busy()`, as before). | 2026-11-12 (TD-1, the bar crawl); the exception 2026-11-13 (the trend job) |
| **An object's type and class are decided in the bake, never at run time.** | Both city paths read the same sector data, so the runtime and prebuilt cities answer a hit the same. | the city objects plan, 3.4 |
| **The car knows classes, not objects.** Its answer to a hit comes from `collide_rules.gd` by the solid class, the angle and the speed. | A new object type never needs a change in `car.gd`. | step 6, 2026-11-14 |
| **Things that yield are data in one system, not physics bodies.** No second physics layer. | A dozen scripts write the car's collision mask as a literal; a second layer would have to survive all of them. | the city objects plan, 3.4 |
| **A look is a palette row.** A retexture or a new fence type is data (`object_palette.json`); code changes only for a new family. | One source for every barrier look; no copy in code. | the city objects plan, 3.4 |
| **No event bus for broken things.** `soft_things` gets two signals and `main.gd` connects them. | Same reason as the event bus below: who talks to whom stays visible. | the city objects plan, 3.4 |
| **The map changes only through stamp-guarded, idempotent post-passes on main's `centrum.json`,** each listed in `tools/check_post_passes.py`. A from-scratch bake is not the way a map change lands (main's map is a chain of such passes; `tools/diff_map.py` lists what a fresh bake still differs in). | A pass that is not idempotent drifts the map on every re-run, and main's map cannot be rebuilt in one bake. It covers the walls plan steps 8b, 9, 10 and 13, and #779. | the bake repro, 2026-11-15 |
| **A new collision answer comes behind a flag with today's answer bit for bit as the default** (`--collide=`, v1), and the default changes in its own PR with the race marks recorded again. | The race bench's marks are measured with the player's car model; a feel change is F's to judge on the phone. | step 6, 2026-11-14 |

## Decided against (second review, 2026-11-12; F can overturn any of these)

| Idea | Why not |
| --- | --- |
| A global event bus or a signal autoload | It hides who talks to whom. Passing references in can be traced and tested. |
| An entity-component system, or a node per car and person | The lane-graph cursor and the shared MultiMesh are already the cheap pattern for a phone. |
| A state machine add-on for activities | The base class (`activity.gd`, TD-1) is under 400 lines with its cards and target; an add-on brings a dependency and an editor workflow agents can't use. |
| A private window, balcony, ledge, cornice, pediment or column helper inside a landmark (`_xx_window`) | It is how the city got 21 kinds of window. `tools/check_facade_kit.py` fails a new one; the 37 that remain are listed there and only leave. |
| Proportions as arguments of a kit part (sill depth, rail height, reveal) | Every landmark would pass its own numbers and the kit would unify nothing. A different proportion is a new named style, decided once, with a look. |
| A new branch in the building shader for an ordinary house's look | House types PR 2a (2026-11-26) draws every ordinary house from one flat `house_facade` and a row of numbers per type (`HOUSE_*` tables, written by `tools/house_zones.py`): a new look is a new row. Landmarks still use their 16 skins; kit parts stay geometry. |
| Moving every landmark to the palette's colours in one PR | Each move changes a look a little; 185 unreviewed look changes at once is how unverified models pile up. A landmark takes palette names when it is next reworked, with its look check. |
| A full localisation system (CSV, gettext) | Two languages, and the pair pattern works: every toast has its English. Look again if a third language is asked for. |
| Splitting `hud.gd` before cards have an owner (TD-16) | It would move the tangle into five files. After TD-16 it splits along owners. |
| The engine's own file logging (`debug/file_logging`) as the crash trail | A release build flushes it only on an error (`core/io/logger.cpp`), so the lines printed before a crash are still in memory and are lost; and nothing in it says a session ended in order. The trap's session file is flushed line by line and stays under 2,000 lines. |
| An error overlay or a toast per error on test builds | The first plan had the errors on the BENCH card. A button in Settings (debug builds) needs no bench run. |
| Betas on the debug engine, or tracked call stacks in release | F, 2026-11-12: testers' builds are not slowed (TD-21 has the numbers). |
| The title's art as the engine's boot splash image | The boot scene (TD-15) shows the real title, with its language buttons and a moving bar, as soon as the engine draws; a still copy would have to be kept in step by hand. Look again if a phone run shows the engine's own start is still long. |
| A new save format (JSON, SQLite) | ConfigFile is fine. The risk is in how the file is written (TD-8). |
| A "planned" owner with no place in tech-debt's order | A rule agents can't follow yet is noise. Name what is built or what is next. |

## Replaced

| Was | Replaced by, and why |
| --- | --- |
| Against: a new facade look in the building shader (the shader was at 502 of 505 Adreno instructions and all 16 skin slots were taken; look again after it is freed) | 2026-11-26, house types PR 2a: one flat `house_facade` freed it to 380, so ordinary houses get new looks as rows ("A new branch in the building shader for an ordinary house's look" above); landmarks still have no new skin slots. |


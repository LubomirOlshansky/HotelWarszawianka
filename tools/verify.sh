#!/bin/zsh
# The Around Warsaw verification set in one run, ending in one PASS / WARN / FAIL table.
#
#   tools/verify.sh            map data, the check scripts and the headless runs (~1-2 min)
#   tools/verify.sh --quick    map data, the check scripts, the plain and prebuilt runs (~30 s)
#   tools/verify.sh --ios      also tools/export_ios.sh and the unsigned xcodebuild. Note:
#                              export_ios.sh splits the map into sectors and rebuilds the
#                              prebuilt city (game/map/sectors/*.scn, index.res, proxies.scn:
#                              with a renderer, so a window opens for a moment).
#   tools/verify.sh --only=steering,plain   just those steps (--list prints the names)
#   tools/verify.sh --roads    the road-loop set (STEPS_ROADS, a few minutes): map data, road rules,
#                              street records, models, smoothing ratchet, drive and stuck spots.
#                              For iterating on a road or marking rule; run --quick once before a PR.
#   tools/verify.sh --logs=DIR              keep the logs there (default build/verify/<time>)
#
# `roads` runs tools/check_roads.py (loop 3a): the road and deck rules C1-C10 over the whole
# map; any finding not in tools/check_roads_allow.json FAILs (loop 3b; C4, C5, C9, C10 were a
# WARN before). `drive` runs game/tools/check_drive.gd (loop 3b): a car and a bus along every
# lane against the colliders, the autopilot over the bridges and tunnels. `drape` runs
# game/tools/check_drape.gd (loop 3b-2): the ground poking through the water, grass and plazas.
# `ground` runs game/tools/check_ground.gd (loop 3d-2a, ~9 min, not in --quick; CI map job since 2026-11-08): no ground left
# under what covers it whole, no hole where it was left out, the ground on the height rule.
# `streets` runs tools/check_streets.py (map review B): poles on the asphalt, zebras off it,
# grass medians on tram tracks (S1, S2, S4 FAIL; S3, medians in a junction, is reported).
# `collisionbench` runs game/tools/check_collision_bench.gd (collision plan PR 2, 2026-12-20): the real car
# and traffic through Książęca at Kruczkowskiego on a fixed tape; fails on no contacts or a NaN recovery.
# `handling` runs game/tools/check_handling.gd (G4, 2026-11-01): Cruise's lane change and corner keep
# the slip under a set value, Sport keeps the old feel, the gas is softer (no map; CI too).
# `grounded` runs game/tools/check_grounded.gd (F 2026-11-04, "too arcade"): the Grounded handling's
# stop from 90 km/h, coast, yaw lag, sideways pull, trail-brake slide, body pitch and roll, and its pull
# the same as Cruise's, with a Cruise / Sport / Grounded table (no map; CI too). `lanedrive-grounded`
# is `lanedrive` driven in Grounded (not in --quick).
# `stats` runs game/tools/check_stats.gd (the beta's play stats, play_stats.gd, docs/STATS.md): the
# send rule (a debug build, --nosave, the setting off or no token send nothing), the white list and
# its slugs, the token file, a LOG run's events and the off switch; no map, no network, ~1 s.
# `colliderules` runs game/tools/check_collide_rules.gd (the city objects plan, step 6): the collision
# answer's table (collide_rules.gd: monotonic in the angle, never more speed out than in, the traffic
# shares), and the real car into a wall at 12 cases with v1 (today's block gives exactly the v1
# table) and mid (the car applies the table); no map, ~1 s.
# `startcircle` runs game/tools/check_start_circle.gd (2026-12-26): a mission's circle in the street starts a chosen
# mission and asks a passing car at any speed from 8 to 200 km/h, once, and never from the air.
# `stopassist` runs game/tools/check_stop_assist.gd (2026-10-31): the car brakes itself into a
# quest's ring from 30-90 km/h and holds for the quest's hold, never touches a car passing or driving
# away, lets BRAKE reverse out; the quests share the ring and "stopped" (no map; CI too).
# `spec` runs tools/check_spec.py (LANDMARKS 0.4): the landmark specs are complete.
# `cityinputs` runs tools/check_map_data.py --inputs (2026-12-01): every script and data file the city
# bake reaches is a city input in both lists, so a change to one makes the prebuilt city stale; no map.
# `pois` runs tools/check_pois.py (content POIs, 2026-10-31): the baked corner shops, metro
# entrances, bike docks, Leżaks and zones (Q1-Q6: none on the carriageway, a crossing, a kerb ramp,
# in anything solid or off the map; the density, the egg zone, the odd shares).
# `solids` runs game/tools/check_solids.gd (the city objects plan, step 1, 2026-11-13): in six sectors
# the collider faces per solid class are the same on the runtime and prebuilt paths and their total is
# the recorded one; every collider body of the city (sectors, edge walls, dressing) carries a known class.
# `railnet` runs game/tools/check_rail_network.gd (the railway rework, 2026-12-06): every track the
# trains use walked every metre (steps, grades, bumps, clearance), the rail layers under the drawn
# ground, the catenary feet, real trains for 20 minutes; per 50 m cell against its baseline (~1 min).
# `cityzfight` runs game/tools/check_city_zfight.gd (PT-82, 2026-12-03): no two OpenStreetMap building
# walls or roofs drawn in one plane (the flicker on the block by Kemal's), eight sectors (~1 min).
# `frontbodies` runs game/tools/check_front_bodies.gd (F 2026-12-14, Emilii Plater 18): every photo-front
# house keeps its LoD2 walls when a modelled block replaces the LoD2 run it shares; skips without lod2.bin.
# `colliders` runs game/tools/check_colliders.gd (the city objects plan, step 4, 2026-11-14): rule R2,
# solid looks solid. In ten sectors every collider is held against what is drawn there (a drawing at
# least 0.3 m tall within 0.5 m in plan), the sites' own drawn heights, and the pocket-wall audit (both
# ends at a drawn face; slits, notches, fairings); the allowed findings are by rule, each with its
# reason (~2 min; `-- --all` the whole map, ~10 min). Since 2026-12-22 also the other way round (kind T,
# drive_through.gd): a car driven from the streets never stands inside a drawn wall, but for the places
# listed in game/tools/drive_through_known.tsv. `through-1` to `through-4` are kind T over every sector
# of the map, a quarter each (every landmark and map change: ci_steps.txt `through`).
# `centralnataxis` runs game/tools/check_centralna_taxis.gd (the Centralna taxi rank, 2026-12-03): bays clear of
# lanes, parked cars and the story drop, both heads push, the settings switch, the PL/EN stop line.
# `softthings` runs game/tools/check_soft_things.gd (the city objects plan, step 7, 2026-11-14): the
# fences and hedges the car smashes through (soft_things.gd) on pure cases (the swept box, the cost per
# panel and its cap, grinding, rule B's repair, the contact log's soft line), then the soft lists of four
# sectors the same on both city paths and `--no-soft`'s restore exact (~1 min).
# `panelstates` runs game/tools/check_panel_states.gd (W6 of the walls look, 2026-11-19): the broken
# panels shown (panel_states.gd) on the stadium's sector built `panels`, both city paths (the prebuilt
# one, or the runtime sector through a .scn when the prebuilt city is another look): a hit sets the right
# pieces (down, torn, stub), still down after the sector leaves and comes back, `repair_near` and
# `reset` put the baked buffer back float for float, soft off writes nothing, a hit's script time
# under 0.1 ms, nothing under `typed` (~30 s).
# `deckxray` runs game/tools/check_deck_xray.gd (GAMEPLAY_PLAN 0.3, 2026-11-03): the car's x-ray is on
# under a bridge or viaduct deck (Trasa Łazienkowska) and off on top of one and on open streets.
# `tunnelcut` runs game/tools/check_tunnel_cut.gd (F, 2026-11-08): in every tunnel the ground that
# hides the car opens (the tunnel cutaway), on the street over a tunnel and on open streets it doesn't.
# `lanedrive` runs game/tools/check_lane_drive.gd (PT-21, 2026-11-04): the real car steered along
# lane-graph routes (the P14 narrow streets both ways, the three Trzy mosty legs), no traffic; a stall,
# an unstick, leaving the route or sinking fails it. About 3.5 min (44 sectors built).
# `arrowdrive` runs game/tools/check_arrow_drive.gd (2026-12-03, the baseline for the road arrow): the real
# car with the gas held, steered only toward the HUD's target arrow (and a shortcut and a stubborn driver),
# over the Tajny klient legs, Rondo ONZ to Kemal's, and the guidance edge cases (an island goal, a tunnel,
# the far carriageway); per run the stalls, wall contacts, unsticks, arrow flips and missed turns, and a
# table of the junctions missed. It measures and gates nothing (local, slow).
# `drivelog` (the city objects plan, step 3, 2026-11-14): route set A driven by check_lane_drive's sloppy
# driver on the prebuilt city with the contact log (--contacts=) and step 7's fences breakable (--soft: the
# game's default since 2026-11-14 is hard), then tools/drive_report.py's table;
# it gates nothing yet (PASS when it ran and every contact has a class).
# `stuckspots` runs game/tools/check_stuck_spots.gd (PT-1, 2026-11-02): the real car with the gas
# held through the playtest's dead-stop spots; none may stall, need an unstick or lose its speed.
# `oldtowndrive` runs game/tools/check_old_town_drive.gd (2026-11-08): the real car drives ten legs
# round the Old Town (Plac Zamkowy, Świętojańska, Rynek, Podwale, the Międzymurze) on fixed
# waypoints and fails on a stall, an unstick or a timeout.
# `stuckoffer` runs game/tools/check_stuck_offer.gd (2026-11-03): the car counts the time spent
# trying to drive in one spot (boxed in, idle, parked, driving on, the tows' reset); no map, CI too.
# `finite` runs game/tools/check_finite.gd (the NaN car, 2026-11-02): every map height, lane and
# junction curve the car and the traffic read is a number, the car's own step stays finite, and a
# NaN written into its stick, steering, pedal or position is dropped or put back (~2 min, map index).
# `heightthreads` runs game/tools/check_height_threads.gd (the NaN car, 2026-11-16): the map's
# heights read on the main thread give the same number while another thread reads heights and
# builds sectors, as the runtime city's streamer does (~40 s, map index).
# `walk` runs the TD-31 height ratchet from both map indexes. Its runtime-only planted-gap
# selftest runs in a separate Godot process so the baseline walk starts with an intact index.
# The intact walk uses the runtime index alone when the prebuilt city is missing.
# `workerbuild` runs game/tools/check_worker_build.gd (the runtime city's hang, 2026-11-28): the
# Palace's sector builds on a second thread while the main thread only waits, as the streamer's
# `_join_worker` does; a build reading a file there (the Palace's glb) used to wait for ever (~40 s).
# `tiers` and `governor` (loop G1): the device tiers and the pixel image's size rule, and the
# frame governor's rules on scripted frames. `shaderbudget` (2026-11-08): every spatial shader
# under the Adreno 6xx driver's control-flow limit (check_shader_budget.gd, source only). `heliview` (GAMEPLAY_PLAN 3.1): the helicopter's framing
# at every height, the view's widening cap and the height cap (check_heli_view.gd, no map).
# Loop MW-1: `places` runs game/tools/check_places.gd: MOJA WARSZAWA's 78 places (Polish +
# English, the 70 characters, the demo box, the brand denylist, reachability as a WARN) and the
# notebook's finding and reward rules on synthetic inputs; it reads only centrum.json (CI too).
# Pipeline review item 7: `placescripts` runs game/tools/check_place_scripts.gd: Places.TABLE's budgets, the merge into one
# mesh per sector and the mesh defects of every place script on the flat stub map (committed centrum.json only, CI too).
# The L-shaped map loop: `edge` runs game/tools/check_edge.gd: the helicopter's clamp along the
# map's outline (random moves, four flights past the inner corner), the rescue spots inside the
# outline, the minimap's mesh over the corner left outside, and (2026-11-22) every job target (orders,
# rides, EV tow, crash scenes) 80 m inside the outline; centrum.json only (CI too).
# `laneworks` runs game/tools/check_lane_works.gd: works that take one lane of a street, and cars and a bus
# merging past them on four real streets.
# The edge roadworks (2026-11-02): `roadworks` runs game/tools/check_edge_roadworks.gd: every road
# leaving the map closed by roadworks, the traffic shut there, rays through the barriers, the budget;
# centrum.json only (CI too). `roadworks-prebuilt` runs game/tools/check_edge_prebuilt.gd: the prebuilt
# city (the phone's) has the closures' meshes, and the real car rammed into each one stops.
# Loop MW-5: `radio` also checks PÓŁNOC FM (its 7 tracks and seams, the hours, reruns, the host,
# the unlocks); `sounds` runs game/tools/check_city_sounds.gd: the city's sounds at the notebook's
# places (the emitters, the hours, the cap of 8, the bells, the 02:00 beat); centrum.json only (CI too).
# Loop MW-6: `eggs` runs game/tools/check_eggs.gd: the 47 egg cards (words, places, rewards), each
# reachable egg's trigger on synthetic inputs (fires with its conditions, not without), the
# waiting ones listed; `tape` runs game/tools/check_tape.gd: KASETA's 20 then cards, the ghosts
# (one draw call, built only within 150 m), the button, the first-play reward and the dither;
# both read only centrum.json (CI too). Loop MW-3: `crowds` runs game/tools/check_crowds.gd: the
# city clock and the Dawn look, the queues, the door, the steps, Plan C, the police's hours, the
# dawn crowd's routes and walkers, the crowd eggs (E03 E04 E10 E14 E15); centrum.json only (CI too).
# Loop MW-2: `parodies` runs game/tools/check_parodies.gd: the stamp card, the detour, the couriers'
# counts, the Frogs' and venues' picks and walls (2D), the Leżaks and metro entrances off the
# lanes, no real brand, the lines and the font, the wall ray on a synthetic facade, the stamps,
# the knock and the two Frogs/Leżak eggs once, the cost; centrum.json only (CI too).
# `chainfronts` checks the chain fronts' data, names, and clearance from the city's existing sites.
# `fuelstations` checks the petrol stations' layouts (game/data/fuel_stations.json) and drives a car box past what they build.
# `chainstores` (chain-shops PR 1) runs tools/chain_stores.py check on the store table; `chainbuild` runs
# game/tools/check_chain_stores.gd: every placed store's front is in its prebuilt sector's one ChainFronts
# mesh (no shadow, shared material, within the triangle cap), the runtime path builds the same,
# and the Blocks streamer still draws each front.
# Loop jobs-2: `jobs2` runs game/tools/check_side_jobs.gd: the courier race (night, 1 in 4, the
# 1.6 × detour rule, the rider's way and speed, a win's +30 zł +30 respect once), the Leżak round-up
# (the pay, the boot of 5, the depots, ten Leżaks on the real map, late, ✕, back by morning), the
# payphone by Plac Konstytucji and E40 once; centrum.json only (CI too).
# Trend job (2026-11-13): `trendjob` runs game/tools/check_trend_job.gd: the trend courier's job on the
# activity kit played headless on stand-ins (no map, no await): the look and what holds it back, the
# request and the run of every kind of order (Na czasie, Limitka, Czwarty, the DESKA call and its
# match, Mlask, Dżemini, the coffee run), the pay's conditions one at a time, which order comes
# first, one order over another, the autopilot to every end, the dice draw for draw (CI too).
# Street races on the kit (2026-11-14): `rivals` runs game/tools/check_rivals.gd: rivals.gd played headless on the real lane graph
# (the real traffic, the real director, the shared stand-ins): a ladder race won, lost and given up, the result card the race's
# own, what holds a challenge back, Janusz's roll-up, a locked rival, Trzy mosty at night (CI too; skipped without the map).
# Łuber on the kit (2026-11-13): `rideplay` runs game/tools/check_ride_play.gd (with --fixed-fps 60 for the
# autopilot's frames): the real Rides on the stand-ins of tools/fakes.gd, played headless: the settings, the
# button and what holds a request back, the request card, the way to the passenger, the ride and its stars,
# the pay, the cancels, the quirks, every kind of passenger, the story passengers, the autopilot, the bare
# rig (no traffic), a save that has driven before and the director; the rides that are made (counted over
# seeded draws), two rides in a row, and the plans (the river, the park, the Frogs turn, the story's place,
# the scan) asked straight on a bigger test city (CI too).
# The deliveries on the kit (2026-11-13): `jobplay` runs game/tools/check_job_play.gd (with --fixed-fps 60 for the
# autopilot's frames): the real jobs.gd on the committed map and the stand-ins of tools/fakes.gd, played headless:
# what setup builds from the map, the places and the pull-in, the order card and its count-down, the drive, the
# heat, the door, the result cards, the craft kebab and the Zagłębie, the słoiki run and its jars, the pointer to
# the next stand, other cards and other jobs, the test flags and the autopilot (CI too).
# Beta values (2026-11-04): `laneassist` runs game/tools/check_lane_assist.gd: the lane assist on
# the real car (a 6° start, a 300 m curve, a deliberate turn, when it must not pull) and the lane's
# direction on the committed map (~10 s).
# Beta values (2026-11-04): `delivery` runs game/tools/check_delivery.gd: the deliveries' minimap
# route from the stands to 60 doors (and from the reverse lane), the heat's words, NASTĘPNE's
# nearest stand and the route's owner rule (the committed centrum.json, headless, ~20 s).
# TD-13 step 4: `targetroute` runs game/tools/check_target_route.gd: the road route to any target
# (target_route.gd) on the real lane graph: one search per goal, a moving goal, another owner's
# route winning, none in the air or far from roads (headless, ~5 s). The road arrow (2026-12-03):
# `roadarrow` runs game/tools/check_road_arrow.gd (the guide point on six simulated drives, ~5 s).
# Loop couriers: `couriers` runs game/tools/check_couriers.gd: the Pędzik couriers waiting at the kebab
# stands at night (1 or 2, none by day, the race's take), the kerb riders on the real lane graph (the
# count in the band, on the kerb line, through the junctions), the swerve / hop on synthetic inputs and
# a car driven at one (never in its footprint), the near miss's line once per 30 s; centrum.json only (CI too).
# F 2026-12-20: `bikeriders` runs game/tools/check_bike_riders.gd: the four mopeds and motorbikes (shares,
# characters, paints, meshes), the car's light answer, real traffic with bikes (under their top speed, no
# body), the swept hit (rear, crossing, alongside, separating, other level, ghost car), the thrown rider
# (up, lands by his lowest point, never under the road, gets up once, gone by LIFE), a wall, the words.
# F's scooter chaos: `kukuryznik` runs game/tools/check_kukuryznik.gd: the Kukuryźnik riders' rules (hours,
# the gang's stands, the mob, the overtake, the wheelie), the mesh, the words, and the real city: riders by
# the rule, walkers leaping, an encounter, an overtake past a car, the mob together, the gang, KEBAB FM.
# Loop MW-4: `life` runs game/tools/check_city_life.gd: the dogs' hours and caps, the horn's rate
# limits, the Wiralek cycle on synthetic dates, the "Na czasie" pay, the Zając, Fat Thursday, the
# life eggs, the meshes and the tick's cost; centrum.json only (CI too). `life-soak` (not in
# --quick, ~3 min) drives the car at the walkers and riders for 10 minutes of play: no overlaps.
# Loop night-buses: `buses` runs game/tools/check_buses.gd: the N sign's hours and mesh, the
# Centralny gatherings on a synthetic clock (rings of 5-8), the bays and stops, the stop figures'
# cap, the horn's rate limit, E23/E24/E25 once each; centrum.json only (CI too).
# Zagłębie Kebabowe (2026-11-02): `zaglebie` runs game/tools/check_zaglebie.gd: the five shops' data,
# signs and words, places on the real lane graph, the pay twists, Szlak Szpili; centrum.json only (CI too).
# The crash scenes (2026-11-01): `crashes` runs game/tools/check_crash_scenes.gd: the police family's
# three shapes in one surface (the ambulance), the `crash_scene` and KEBAB FM lines, spots on the real
# lane graph (main roads, 2+ lanes, no overlaps), the real traffic queueing and going round a scene,
# the timer (first, life, gap); centrum.json only (CI too).
# The road works kit (2026-12-31): `workskit` runs game/tools/check_works_kit.gd: a site keeps inside its lane on
# straight, bent and sloping kerbs, its barriers close it, it goes when cleared, the crew stops for the player (CI too).
# The place scenes (2026-12-23): `placescenes` runs game/tools/check_place_scenes.gd: every scene's file and
# lines, no jumps in its clips, nobody on the road or under a car, the surprise's timing; centrum.json only (CI too).
# Road life (2026-11-23): `roadlife` runs game/tools/check_road_life.gd: the ambulance respect rules
# (road_rules.gd: at fault, the rung floor, blocking, thanks), the taxi check layout on the real lane
# graph and real traffic going round it, an ambulance run past the player (aside, round, blocked) and
# bumps into it; centrum.json only (CI too).
# Bar crawl (2026-11-07): `crawl` runs game/tools/check_bar_crawl.gd: the groups' lines, the routes,
# the call's hours, the clock and the pay, and (since it is an activity of the kit, 2026-11-12) a
# whole crawl played against the shared stand-ins. `crawl-run` (full set only) plays the Klasyczna
# in the whole game with the autopilot: the pickup, three bars, the pay.
# Do świtu (2026-12-24): `dawn` runs game/tools/check_dawn.gd: the vampire game in Smoła (docs/design/
# smola-dawn.md): its bars against the track, four bots, the rules one by one, the words, the flags, the
# touch halves, a whole night drawn inside its draw budget, and the club round it (it starts by itself, pays
# once a visit, the room comes back); no map (CI too). `dawn-run` (full set only) plays a night in the
# whole game: --dawn --dawn-bot=perfect, its `dawn: paid 120` line.
# THE TAPCZAN phase 2 (2026-11-24): `tapczan` runs game/tools/check_tapczan.gd: data/tapczan.json's
# words (pairs, no brand), the beer pong rules (racks, aim, bounce, rim, balls back, re-rack, drinks
# and sway, Pani Gienia's late skill) and 300 seeded games, the tipsy fade and pull, the room's mesh,
# the door's ring and WEJDŹ pill on the kit with stand-ins. `tapczan-run` (full set only) plays it
# in the whole game: in, a pint, a self-playing game, out to the tipsy drive.
# Vipkac (2026-12-03, the 2026-11-11 build ported onto the kit): `vipkac` runs game/tools/check_vipkac.gd:
# the words (dialogue.json group vipkac, every tag the scripts ask for), the pay and result rules, both
# questlines played through the kit and the director with stand-ins (the call clock and gate, Pani
# Bożena's call, the swap card, late and fast runs, the ✕, the drop's committee and the queue held and let
# go), a finished questline that never phones again but replays from QUESTS, and main.gd's wiring.
# `vipkac-run` (full set only) plays the shopper in the whole game with the autopilot.
# Open Space Grand Prix (2026-11-30 grey box; 2026-12-03 PR 2a "the race", critique-2 of chair-race.md):
# `chairrace` runs game/tools/check_chair_race.gd's quick run: the words and the bank's one name (C9), the
# two tracks (C2), the bend table and each brain alone (BT), determinism (C1), the start (C8), the walls
# (C7), no input (C6), the bands B1 (laps alone), B2 (the ace's skill budget), B3 (never-lift, the
# wall-rider), B10, two cells of B4 (gentle and ETAT decent, failing 10 points outside), no rubber band
# (RB), the rhythm paying on the stride (RH), no lap-1 queue at the kitchen (KQ), races to the end (C4), the view (C11), the camera (C13) and the activity on the kit with the
# league ladder (K); PR 2b (2026-12-03): the items and hazards on synthetic states (C10), the digests (DG:
# 2a's races to the bit with them off), items fair (B8) and hazards fair (B9), every band with them on;
# races on the worker threads, ~115 s on four cores. The gate for a change to chair_sim.gd or
# chair_race.json is `-- --full` (four leagues at 100 seeds, items on and off paired, ~15 min).
# `chairs-run` (full set only) plays one race in the whole game with the decent script, its
# `chairs: race` line. `chairs-door` (PR 3a, full set only, ~3 min) on the prebuilt city: the car put on
# the Spire's staff-door ring (--chairs=door:bot), the `chairs: probe` line, the pill, the lobby, a race
# by the decent script, its `chairs: pay:` line, LIFT DOWN and the goodbye. PR 3b (full set only):
# `chairs-night` plays an after-hours visit in the whole game (--chairs=lobby:bot:night: the lobby's AFTER
# HOURS, five laps alone with the ghost recording, its `chairs: after hours:` line with the medal, the
# goodbye); `chairs-invite` counts the office's pong game at the join and waits for the COTAM note's
# `chairs: invite:` line (--chairs=invite).
# Bokiem na Narodowym (2026-11-27; the steered car since 2026-12-26, docs/plans/2026-12-26-drift-rebuild.md): `drift` runs
# game/tools/check_drift.gd: the line (L) and the stadium round it (V: the bowl, the crowd, the words, the budget).
# `drift-free` runs game/tools/check_drift_free.gd: the car (the feel as ranges, the walls, the points, the thumbs, a
# visit), a few seconds; `drift-tracks-a` and `-b` run it with --tracks= on two tracks each: random driving, laps with a
# person's delay, every star reachable, none for driving blind, the handbrake needed on Agrafka, ~1 to 2 min a step.
# `drift-free-run` (full set only) drives a practice lap in the whole game (--drift=free:bot, the prebuilt
# city) and waits for its `drift: run over` line.
# `drift-event` runs game/tools/check_drift_event.gd: the final's tandem (T: Hrabia's recorded laps, waiting, not driving
# into you, touches, PREZENT!, the finals by skill), the cut (Q) and the event on stand-ins (E1-E7: the gate, the call and
# the ring, the pay, the never-again rule, the rematch, ✕, the chase, the words; W the warm-up), ~60 s.
# `drift-quest` (full set only) plays the whole quest in the game: --drift=quest:bot --prebuilt (the phone's
# path; on the runtime build the teleport to the gate hangs the sector streamer, see the change note), its `quest over` line.
# Sekretny rave (2026-11-06): `rave` runs game/tools/check_rave.gd: the cone, booth and club-room meshes,
# LEKTI's, Mati's, the door's and the club's lines (no brand), the rave clock, the door's three
# questions, the lights' poses, the spots and Smoła on the real lane graph; centrum.json only (CI too).
# Bitok po 200 (2026-12-11, replaced Dym u Senatorka): `shisha` runs game/tools/check_shisha.gd:
# data/shisha.json's scenes, taps and jars (both languages, under 90 characters, no brand), the
# votes, the door quiz, the BTC ticker and the pay, the mini-game's hearts, coal and draw, the
# lounge's one-surface mesh, Stas's kerb at Browary and the door on Emilii Plater found on the
# real lane graph, the hidden spot (stop by Stas and he leans in), and nights played against the
# shared stand-ins; centrum.json only (CI too).
# `shisha-run` (full set only) plays a night in the whole game with the autopilot: Stas's call,
# the pickup, the lounge playing itself, the drop-off, the pay.
# Kieślowski tour (2026-11-07): `dekalog` runs game/tools/check_dekalog_tour.gd: Claire's pickup and
# six Dekalog stops stand on drivable roads near their real places, the call, legs, shots, hits, the
# last question and the pay (docs/design/dekalog-tour.md); since the activity kit it drives tour.gd
# with data/dekalog_tour.json.
# Fixed step (2026-12-06): `fixedfps` runs tools/check_fixed_fps.py --selftest (every check run here with
# --fixed-fps 60 calls Fakes.require_fixed_fps in _initialize) and check_handling and check_street_meet without
# the flag (each must stop and name it, not fail as a game bug).
# Nocny spot (2026-11-06): `meet` runs game/tools/check_street_meet.gd: the club's five cars and the
# donut marks (one surface each), every line (no brand, no film names), the night clock, the race's pay
# and the shift grades, the drag's times (perfect < Tadek < ok, lazy loses, nitro wins), both meets and
# the Zieleniecka strip on the real lane graph; centrum.json only (CI too).
# Cinema tour (2026-11-07): `kinotour` runs game/tools/check_kino_tour.gd: the stops on drivable roads by
# their cinemas, the call, the pickup, the pitches, the shots, the scratches on the reel and the pay;
# since the activity kit it drives tour.gd with data/kino_tour.json.
# Arcade padel (2026-11-08): `padel` runs game/tools/check_padel.gd: the shot solver, 24 whole matches
# with the human on autopilot (they end, no stuck rally, real rallies, both pairs win, smashes and
# glass), an idle human loses 0:2, a tapping one hits, the net / glass / double-bounce rules, the
# lines in Polish and English; no map (CI too).
# 3D padel (2026-12-17): `padeldoor` runs game/tools/check_padel_door.gd: the choice of pixel or 3D, one
# result a visit, an open match back in its own mode, ten visits that leave nothing behind. `padel3dsim`
# (rules, glass, seeded matches), `padel3dathletes` (feet, reach), `padel3dcamera` (the measured anchors),
# `padel3dbudget`, `padel3dcontrols`, `padel3dmenus` and `padel3dflow` (a whole evening tapped through) run
# game/tools/check_padel3d_*.gd; no map (CI too). `padel3dbalance` runs the fast competitive matrix; `padel3dbalance-quickfull` and `-storyfull` (nightly) play every match of their mode and hold the bands.
# Boat race (2026-11-06): `boatrace` runs game/tools/check_boat_race.gd: the course from water.bin
# (every ring in open water, in order, the finish last), the boat's pull, turn and banks, a whole race
# with the four boats driven by the rivals' driver (all finish or drop out, the careful one with no
# miss, times spread), three misses -> ODPADASZ -> JESZCZE RAZ / WYJDŹ, the rivals' lines; water.bin only (CI too).
# Car <-> helicopter switch (2026-12-03): `heliswitch` runs game/tools/check_heli_switch.gd: take-off and landing times, soft touch.
# Easy flying (2026-12-07): `helihandling` runs game/tools/check_heli_handling.gd: the lift over a tower (no dead stop, loaded too),
# the stop, turn and reversal times, a sink onto a low roof and a hover by a tower left alone, the camera holding under a held stick.
# Dead electric cars (2026-11-06): `evtow` runs game/tools/check_ev_tow.gd: the TESŁO's meshes, Bartek's
# and the stranded drivers' lines (no brand), the sling's pendulum, hook and pay rules, the chargers and
# car spots on the real lane graph; centrum.json only (CI too).
# The shared rope (2026-12-23): `sling` runs game/tools/check_sling.gd: swing, colours, churn, walls and the
# rope that lowers the load over a mission's ring only, with the real helicopter; no map.
# The flying cow (2026-12-23): `cowlift` runs game/tools/check_cow_lift.gd: the words, the pay, the beach and
# the bar's kerb lane, and whole flights of the run on the fakes; centrum.json only (CI too).
# Loudspeakers for the rave (2026-12-26): `speakerlift` runs game/tools/check_speaker_lift.gd: the words, the pay, both places,
# whole flights on the fakes with the music and its bass, and the police scene to its end, tapped, skipped and left alone.
# The late striker (2026-12-23): `strikerlift` runs game/tools/check_striker_lift.gd: the words and their lengths, the
# clock and the pay, the sofa's place on the club's deck, the match laid along the stadium, and whole flights.
# City-life satire #1, loud cars (2026-11-02): `loud` runs game/tools/check_loud_cars.gd: the taxis'
# family (four shapes, one surface: the supercar), the Browary meet clear of buildings and roads, the
# car_meet / loud_driver / KEBAB FM lines and the rev sound, the real traffic's loud cars (never over
# the cap), the revs and the radio line once; centrum.json only (CI too).
# Long-haul lorries (2026-12-23): `lorries` runs game/tools/check_lorries.gd: the lorry is the buses' fourth
# shape (one surface, no draw call), the hauliers' names and the shader's counts, the lorry roads on the
# real graph, 90 s of real traffic (on their roads, never over the cap, the trailer folds without a jump,
# nothing inside a tractor or trailer), the two-box body; centrum.json only (CI too).
# Crazy drivers (2026-11-05): `crazy` runs game/tools/check_crazy_drivers.gd: the taxis' family (four
# shapes: the Pasatini), the crazy_taxi / crazy_courier / crazy_pasatini / KEBAB FM lines (no real
# marque), 60 s of real traffic through the centre (crazy drivers in racer mode on the lanes, never over
# the cap or two Pasatinis, faster than town cars), the cut-in horn and one line; centrum.json only (CI too).
# PT-55 (2026-11-16): `trafficbodies` runs game/tools/check_traffic_bodies.gd: 90 s of real traffic round
# the player's car standing at Książęca x Kruczkowskiego (17 cars within 40 m): the 12 collision bodies
# are always the 12 nearest cars', each where its car is, and a car keeps its body while it stays among
# them; centrum.json only (CI too).
# The vintage-tram loop: `oldtram` runs game/tools/check_old_tram.gd: the old set's window (weekends
# 09-19, Live Jun-Sep) and one run an hour, the follow count and its reset, the look's draw-call
# budget (2 car meshes, no node added), a run on the real tracks finding E39 once; centrum.json only
# (CI too).
# The University guards' cart (2026-11-15): `campus` runs game/tools/check_campus.gd: the ring round
# the campus lawn and the kiosk stop, `blocked` and `speed_at`, the one-surface look, a run that laps,
# is held by a parked car (the guard's line) and hides far from the view, the uw_guard and students lines.
# The tram fleet (2026-11-06): `tramfleet` runs game/tools/check_tram_fleet.gd: the four looks' meshes
# (one surface, size, vertex cap), the eight trams carrying FLEET's looks (never more car meshes than
# three), the vintage swap on an old pair and back, a minute of running; centrum.json only (CI too).
# The railway (docs/design/railway.md T1): `trains` runs game/tools/check_trains.gd: the track graph's
# ways in and out (the map's edges, both tunnel mouths), the cars' meshes (one surface, 400 tris), 40
# simulated minutes: trains come and go, stop at Ochota, Powiśle and Stadion (the long-distance kind
# never), never two on one track piece; centrum.json only (CI too). `railsignals` runs
# game/tools/check_rail_signals.gd (the railway audit, 2026-11-07): the light signals at the
# platforms' ends and the tunnel mouths, each clear of every track; needs map/index.json.
# Packs (docs/design/packs.md): `packs` runs game/tools/check_packs.gd: the clubs' and raves' hours on
# synthetic clocks, the formation, the out-and-back loops on a grid and on the real footways and
# cycle paths, the meshes' budgets, the lines (no real brand), a node drawing the packs only near
# the view and its cost, the big guys with tiny dogs; centrum.json only (CI too).
# Kawowy rajd (docs/design/coffee-run.md): `coffeerun` runs game/tools/check_coffee_run.gd: no real
# brand in the run's words, the Polish lines ≤ 70, the dock and café doors real map points near a
# road, the stops close and the clock fair, the pay, the bike's speed cap and meshes; centrum.json
# only (CI too). `coffee` plays the whole run with the autopilot (--trend-job=9): Zuzia's call, the
# ROWERILO dock, the four stamps, the bike back and the BLIK.
# Kibice (docs/design/city-life-satire.md 7): `fans` runs game/tools/check_fans.gd: the match
# evenings, the chant's jump and the smoke, the three groups' room on the real pavements (off the
# roads, out of the buildings), the meshes' budgets, the lines (no brand, no club, no rivals), a
# node drawing the fans only near the stadium, the horn starting a chant; centrum.json only (CI too).
# The garage loop: `garage` runs game/tools/check_garage.gd: Warsztat u Mirka's paints and rules,
# buying and switching (10 seeded walks), the save, the car's paint, Mirek's lines, E01 and E21
# once; no map at all (CI too).
# Tech-debt TD-14: `errortrap` runs game/tools/check_error_trap.gd: the error trap (error_trap.gd)
# fed by hand: an error seen again only counts, the trail of printed lines, the report, the session
# file and its mark (a file without it is a session that closed by itself), the Settings' RAPORT
# button; no map (CI too).
# Tech-debt TD-15: `boot` runs game/tools/check_boot.gd: the boot scene (boot.gd) with a stand-in
# for the game's scene: which launch is a player's, the title up within two frames and taken over,
# a run with flags straight into the game, and the list of scripts the first frame waits for; no
# map (CI too). `boot-run` is the whole game started that way, on the prebuilt city (the one run
# with the title up while the map's index loads on threads: TD-22's line, see `problems`).
# Tech-debt TD-1 (with TD-2 and TD-16): `activity` runs game/tools/check_activity.gd: the activity
# kit's base class (activity.gd: phases, the call's clock, its own cards, the target, the ✕, the
# end), the director (activities.gd: one at a time), the real HUD's card owner, and every
# data/*_tour.json (the keys tour.gd reads, both languages, and the tour played from the call to
# the pay); no map (CI too).
# Loop 3h slice 1: `save` runs game/tools/check_save.gd: save v2 (a version-1 fixture built in the
# check migrates keeping every section, a backup of the old file, the round trip, a newer file never
# overwritten, --nosave writes nothing, settings.cfg's version; save and resume: the [session] spot,
# NOWA GRA's wipe and its save.prev.cfg copy, the title's KONTYNUUJ / NOWA GRA / TAK / NIE); `districts` runs
# game/tools/check_districts.gd: the districts' data, coverage and ties, discovery, the "?" marks,
# completion and the full map's fog; neither needs a map (CI too). Loop 3h slice 2: `syrenki` runs
# game/tools/check_syrenki.gd: the 20 Syrenki's data and words, a find, the reward ladder (the paints
# "scale" at 5 and "silver" at 20, 150 zł at 10, once each), the save round trip and the districts'
# completion; no map (CI too). Loop 3h slice 3: `ladder` runs game/tools/check_ladder.gd: the rival
# ladder's order, thresholds and pace, the gating and the locked prompt's words, the refusal and
# final lines, the save (round trip, a v2/v1 file without [ladder], --nosave writes nothing,
# --ladder=N) and, from the committed centrum.json's lane graph, the final "Trzy mosty"'s three
# bridges (east, west, east), its legs and its start and finish (CI too). Human rivals (2026-11-05):
# Smarter police (2026-12-22): `sirenway` runs game/tools/check_siren_way.gd: with real traffic a chaser with
# its lights on gets past the town's cars on narrow streets and avenues, touches none, and turns round after a
# player who went back on the other side; `turngaps` holds game/data/turn_gaps.json (tools/bake_turn_gaps.py)
# against the committed centrum.json.
# `racecuts` runs game/tools/check_race_cuts.gd: the racers' shortcuts (game/data/race_cuts.json from
# tools/race_cuts.py) snap to the lane graph, knowledge per rival, the routing with them never longer,
# 60 races driven with traffic.gd's own cut choice all arrive and some take a cut, the rivals' human
# lines (CI too, map part skipped without centrum.json). Racer AI step 5 (2026-11-13): `racelinks`
# runs game/tools/check_race_links.gd: the race links through yards and car parks
# (game/data/race_links.json from tools/race_links.sh) all proven or refused by the player's car, the
# proven ones loaded, each one's curve on its points, knowledge by `yards` and `narrow`, each worth
# taking and the routing never longer (no city; CI too); `racelinks-drive` drives the player's car
# over every proven link in the prebuilt city (check_lane_drive.gd --links --prebuilt): a wall, a
# fence or a post since put in a link's way fails it (about a minute). The racer AI rebuild (2026-11-09,
# docs/design/race-ai.md): `racebench` runs game/tools/check_race_bench.gd: the race bench's quick
# matrix (the prototype race Powiśle to Plac Trzech Krzyży with Janusz z Paszatem on the committed
# centrum.json's lane graph: clear roads, Busy traffic, a blocked street and a crash against the test
# players, three forced routes, one race twice; the real traffic.gd and rivals.gd's own race code, no
# city, under a minute) and its pass marks against game/data/race_bench.json: a mark recorded as a
# pass that fails is a FAIL, one recorded as a fail that passes is a WARN until it is recorded
# (tools/race_bench.sh --write; the full matrix, ~4 min: tools/race_bench.sh), one recorded as
# unsteady (it turns with the draw of the traffic) is shown and not held (CI too). Step 3 of the rebuild:
# `rally` runs game/tools/check_rally.gd (2026-12-25): the rally stage laid, driven, left in every way.
# `boarrush` runs game/tools/check_boar_rush.gd (2026-12-26): the boar round-up caught, called, timed, left in every way.
# `toiletrun` runs game/tools/check_toilet_run.gd (2026-12-26): the portable toilets' load, their run back, the end, every way out.
# `nighttour` runs game/tools/check_night_tour.gd (2026-12-26): Latarnik's rainy night drive, its three tasks, and the player's own
# weather, colours, station and sound back after every way out (centrum.json only).
# `closedrace` runs game/tools/check_closed_race.gd (2026-12-22): the closed courses on the lane graph
# (the lap's length, no street that leads in or out left open, a barrier on each, the graph as it was
# afterwards), the ruler of laps and gates, and races of 3 and 7 rivals in Low traffic, all home.
# `filmstreet` runs game/tools/check_film_street.gd (2026-12-26): every street-level place for reel takes builds.
# `bustours` runs game/tools/check_bus_tours.gd (2026-12-25): the sightseeing bus's words, ways and three whole
# tours, a careless one, a lost one and one given up at every stage; `busroutes` runs tools/bake_bus_routes.py
# --check (data/bus_routes.json is what the map and data/bus_tours.json give).
# `wedding` runs game/tools/check_wedding.gd (2026-12-23): the wedding quest's convoy legs on the lane
# graph, and five drives with a slow, an average, a stopping, a lost and a vanished driver; `weddingquest`
# runs game/tools/check_wedding_quest.gd (2026-12-24): the whole quest on the kit, closed and given up at every stop. Then
# `raceplanner` runs game/tools/check_race_planner.gd: the route planner (race_planner.gd) and
# traffic.gd's part of it on the same lane graph and bench: the traffic's delay by street (none without
# traffic, in proportion to it, most where there is no way past), a plan by arrival time (Mike's quicker
# than Janusz's, the town's traffic in it by what the racer knows, a shut street once and the way round
# it, the search in slices the same as at once), Słoik's wrong turns (4 to 15 s, never the way back),
# hairpins at the U-turn's speed, one finish line for both cars (the roads through a finish's circle,
# the plan, the metres and the minimap's line ending where such a road enters it, the player's car home
# there in any lane and not short of it, past it, beside the road or on another level, Trzy mosty's
# last leg to its circle), and eleven races: the plan's clock against the race as driven, a wall in
# a one-way street (backs out) and in a two-way street (turns round in it), the player's car stopped in
# the only lane, out of the town's cars in Busy traffic (the delay owed is paid, with no step in the
# speed), behind the slow test player on two lanes (a lane held: she moves over and is past), and the
# first race to the Palace home at its circle; about 8 s (CI too, skipped without centrum.json).
# Kebabulo's race back (F's playtest 2026-12-03): `kebabulorace` runs game/tools/check_kebabulo_race.gd:
# the Palm to Kemal's with Kebabulo added as tajny_klient.gd adds him, on clear roads, Low and Busy
# traffic: home from either carriageway of Aleje Jerozolimskie, a racer's profile, no U-turn at
# Żelazna, no long stand in a queue, under the race's time limits; about 25 s.
# Step 4a of the rebuild: `raceline` runs game/tools/check_race_line.gd: the racing line
# (race_line.gd) over the whole committed lane graph without a race: its constants repeat
# traffic.gd's, every stretch between two long streets in every lane stays in its lane and in its
# junction's room with its metres rising (the steps back and tight arcs the map's own curves give
# are counted on purpose), a way of several stretches joins without a step or a kink, a car beside
# its line moves without a step, and the speeds never pass a point faster than its turn allows,
# are braked for in time, in the order of the racers' grip, a mistake within the car's own grip;
# about 15 s (CI too, skipped without centrum.json).
# Loop 3h slice 4: `first10`
# runs game/tools/check_first10.gd: the guide's beats and windows, who gets the guide, synthetic
# players through the director's rules (first hour step 3: the choice card, one intro per First
# step not done yet, a beat waiting for a job, a rider, the friends' wait), the First steps'
# rewards, the first race at her own pace in a 1-D race, the words; `endcard` runs
# game/tools/check_end_card.gd: the end card's trigger on fixture wallets (final + 9 jobs no, + 10
# yes, seen no), the card and its button, the save's [intro]; neither needs a map (CI too).
# `first10-run` (not in --quick, ~12 min) is the headless replay: --first10 --autopilot plays the
# first 10 minutes on the real city (the stand, the guided order, RACE on the choice card,
# Janusz's race, the trap, the rescue call, the helicopter, a ride, Powiśle, the garage) and
# passes on `first10: OK`. The first-10
# polish: `cassettes` runs game/tools/check_cassettes.gd: the mixtapes on roofs (cassettes.json), the
# helicopter's pickup rule, a pickup's card, respect and PÓŁNOC FM track, the save; no map (CI too).
# The opening flyover: `opening` runs game/tools/check_opening.gd: the first launch's camera flight
# (camera_shots.gd `open_view`) is short, starts on the Palace, ends exactly on the follow view and
# moves smoothly frame to frame; no map (CI too).
# Smooth roads (2026-11-05): `smooth` runs tools/road_smooth.py --check (the map is smoothed: the
# width steps at the joins tapered, the lane lines stitched; its steps and jogs never grow).
# Lane drops (2026-11-14): `tapers` runs tools/lane_tapers.py --check (two lanes become one along a
# real-life taper, about 1:15; the lane drops steeper than 1:5 away from junctions never grow).
# Road layers (2026-12-23): `roadlayers` runs tools/road_layers.py --check (no tram bed or grass strip over the
# asphalt, no white line along a kerb, no lane line that jogs at a lane change, no kerb tail across the road,
# no kerb standing inside the asphalt of a widening road).
# Lane lines (2026-12-24): `lanelines` runs tools/lane_lines.py --check (every lane change went through the
# pass; the lines broken off beside their own continuation there never grow).
# Lane changes (RT-4, 2026-11-15): `lanechanges` runs tools/lane_changes.py --check (the continuation
# links that move a lane over steeper than 1:6, where a street gains, loses or moves a lane between two
# of its ways, never grow; the pass that stretches them is parked until traffic drives long links, TD-27).
# Street objects (2026-11-07): `objects` runs tools/object_fixes.py --check (the map's lamps, signals,
# benches, bins, racks, columns, shelters, parked cars and barriers carry no artifact object_audit.py
# fixes by itself: inside a wall, in a carriageway, under a deck, doubles, stubs, stair slabs, paths
# walled off; 2026-11-08: no scanned tree in the water or on the asphalt, no fence or hedge in the
# water; the CHECK rules are only counted).
# Corner rules (north-east corner, 2026-12-03): `cornerrules` runs tools/corner_rules_test.py (the scratch bake's
# crossing, kerb, street-parking and surface rules on a fixture, and with the switch off no new key or field).
# Courtyards: `yardfinder` runs tools/yard_finder.py --selftest (closed, U-shaped and gated yards found; light wells
# and street space left out).
# Graft proof (north-east corner, 2026-12-03): `graftproof` runs tools/graft_proof.py --selftest (the tool that
# proves a graft left every old map element at its index and every old raster pixel outside the re-bake windows
# unchanged must still catch planted faults: an edge swap, a moved old coordinate, an unlisted append, an append
# outside the corner, a changed protected pixel, a removal, a stub without a reason).
# Re-bake guard (2026-11-14): `postpasses` runs tools/check_post_passes.py (road_fixes, lane_tapers, zamek_ramps,
# object_fixes, road_profiles, lane_links and parked_thin each leave the committed map unchanged: a pass that is not
# idempotent drifts it on every re-run).
# Karowa (2026-12-22): `karowaroad` runs tools/karowa_road.py --check (both roads at their surveyed widths, no
# lamp or tree in the roadway, and the viaduct's kerbs and the shader's setts on the same numbers).
# Karowa's park (2026-12-22): `karowapark` runs tools/karowa_park.py --check (no rubber playground, at least 20 parked
# cars along upper Karowa and none in its lanes, no tree in the street).
# Signal bindings (SF-01): `signalbindings` runs the synthetic reconciliation fixtures.
# Walkers on the road (Widok, 2026-11-26): `footroad` runs tools/check_foot_on_road.py (the metres of
# footway along a kerb whose walkers reach the carriageway, off any crossing, over the whole map: at
# most the count recorded in the script).
# Parked rows (the city objects plan, step 8b, 2026-11-15): `parkedthin` runs tools/parked_thin.py --check
# (the map is thinned, and over the whole map no parked car's box reaches into a lane, none within 1 m
# of a lane stands within 15 m of a junction, and no two pinched cars stand in neighbouring bays of a row).
# Stairs across the city (2026-11-07): `stairs` runs tools/stairs.py --check (the map's flights carry
# their OSM tags: step count, width, handrails, ramps; map_builder.gd builds the stone flights from them)
# and tools/barrier_tags.py --check (walls, fences and hedges carry their mapped heights, materials and
# fence types, and the Old Town's city walls are on the map).
# Main's road bugs (2026-11-07): `fixes` runs tools/road_fixes.py --check (the map is fixed: no lane
# line or arrow in a junction's mouth, no dot zebras; 2026-11-08: no street split whose legs fan out
# from the wide street's middle beyond the split_* ratchets; its ratchets never grow).
# Dworzec Centralny's car park ramp (F, 2026-11-08): `centralnyramp` runs tools/centralny_ramp.py
# --check (the service tunnel under Aleja Jana Pawła II is a drive: its tunnel, portal and frame, the
# way out from the portal, no garage door across it; no map beyond centrum.json, CI too).
# Walls look W8 (2026-11-20): `barriergates` runs tools/barrier_gates.py --selftest (the gate rules on
# synthetic lines) and --check (the map carries the gates its rules give: gaps where a path or a
# service drive crosses a fence, wall or hedge, gate posts at the openings the bake cut; no map beyond
# centrum.json, CI too).
# PT-63 (2026-12-03): `graftgraph` runs tools/graft_graph.py --selftest (the graph-only splice's rules on a
# synthetic graph: kept indices, trims, splits with their stop lines and portals, service edges, drift, scc; no map).
# City objects plan step 5 (2026-11-14): `objecttypes` runs tools/object_types.py --selftest (the
# barrier type rules on synthetic lines, the OSM reader in both formats, its copies of the wall
# builder's hand lists against city_barriers.gd; no map, CI too).
# `zebras` runs game/tools/check_zebras.gd (2026-11-26): zebra bars at least 3.6 m (map_builder.gd
# `_zebra_bar`; the bake's 2.2 m footway default is not a crossing's width), on the committed map.
# Grodzka's ramp by the Royal Castle (F, 2026-11-13): `zamekramps` runs tools/zamek_ramps.py --check
# (the slip road past Pałac pod Blachą up to the W-Z tunnel is one smooth climb: no pit fills or their
# walls on it, one ground profile; no map beyond centrum.json, CI too).
# Party-wall fronts (F, 2026-11-22): `photofronts` runs tools/photo_fronts_party.py --check (no photo
# street front in game/data/photo_fronts.json faces straight into a neighbour 8 m or taller: a front
# on a shared wall stood over the roofs of Krakowskie Przedmieście as a free slab; no map beyond
# centrum.json, CI too).
# The LIM - Oxford Tower footbridge (F, 2026-12-03): `limbridge` runs tools/lim_bridge.py --check (the
# footbridge over Nowogrodzka and the gallery along Oxford Tower level at the gallery's height, not pinned
# to the ground at its ends, on columns clear of the lanes, one flight up, the three car parks surfaced;
# the deck's height over the ground and the road needs terrain.json from the map pack).
# `railcovers` checks the bridge covers and samples Zawiszy's terrain and drive heights at 1 m
# intervals with the railway cutting loaded (needs terrain.json from the map pack).
# The obelisk's semicircle north of the Palace (F, 2026-11-17): `defiladobelisk` runs
# tools/defilad_obelisk.py --check (no mapped wall loop, service ramp, zebra or garage door left on it;
# no map beyond centrum.json, CI too).
# Bridge cycle paths (2026-11-08): `cyclehang` runs tools/cycle_hang.py --check (Most Łazienkowski's
# cycle bridges hang 4 m under the road deck, as on F's photos, and come down to their ramps; needs
# terrain.json from the map pack).
# Kładka Abakanowicz (F, 2026-11-20): `kladka` runs tools/kladka.py --check (the footbridge's deck
# pieces tagged, its seating bays, the living street's asphalt hidden, 7 supports with the Warsaw
# meridian between the second and third from Praga; no map beyond centrum.json, CI too).
# Streets under open buildings (2026-12-23): `openpassages` runs tools/open_passages.py --check (the
# stretch OSM maps as a building passage has its road and both lane directions where the model is open).
# Port Czerniakowski's footbridge (2026-11-08): `portbridge` runs tools/port_bridge.py --check (the
# mouth's bridge by Majami Wawa is one flat railed deck joining the boulevard's paths, the finished
# construction lot north-west of it has no site fences).
# The car park south of Varso (F, 2026-12-03): `varsolot` runs tools/varso_lot.py --check (its lots
# and the nose-in strips by the WKD slot are asphalt with their bays painted, the railway land round
# them is not gravel; no map beyond centrum.json, CI too).
# The Plac Konstytucji car park (F, 2026-12-14): `mdmground` runs tools/mdm_ground.py --check (the
# island's asphalt and angled bays are on the map, its cars in road_objects.json match the pass and
# stand on the island, off its aisles and the entrance, none overlapping; no map beyond centrum.json).
# Thin towers (2026-11-07): `heights` runs tools/building_heights.py --check (no small building at
# the old 14 m height guess: kiosks and lift housings stood up as thin towers).
# Tram stops (2026-11-07): `tramstops` runs tools/tram_stops.py --check (the tram islands are 0.3 m
# high, not a train's 0.9 m, and have their boarding edge; no map beyond centrum.json, CI too).
# Operation Unslop (2026-11-05): `streetpass` runs tools/street_pass.py --check (the street records in
# docs/streets/ may never get worse), `models` runs tools/model_library.py --check (every model a
# street record names is in the library or on its wanted list), `overrides` runs
# game/tools/check_object_overrides.gd (every id in game/data/road_objects.json names a barrier).
# Fence answers (2026-12-21): `barriertiers` runs tools/barrier_tiers.py --check, a fresh plan against the
# committed fv2 answers. It needs terrain.json, which `postpasses`' quick shard lacks, so it is a smoke step.
#
# W2 of the walls look (2026-11-15): `barrierlook` runs game/tools/check_barrier_look.gd (the palette's
# barrier_look is the default the checks were measured in, panels since the switch-on of 2026-12-05; every barrier type on the map has a `looks` row; the typed drawing's
# triangles and colliders per draw kind on a flat synthetic map; the alt colours stable). W4
# (2026-11-16): and the panels look (no triangles, the typed colliders and soft lines, the pieces
# and their panel indices; the whole map's pieces); `panelrule` runs game/tools/check_panel_rule.gd
# (the panels' pixel rule at 5, 10, 17 and 26 cm a pixel: bars 2.5 px apart and 1 px wide; the
# shader's numbers; the rows texture; the seed's alt colour).
# Road design (2026-11-06): `design` runs tools/road_design.py --check-all (every area applied to the
# map, docs/roads/AREA.json, still builds with no problems: kerbs closed, lanes inside, crossings fit;
# footways and cycle tracks continuous: every path end the new asphalt cut is on a crossing of its kind).
# Street details (2026-11-01): `streetdetails` runs tools/check_street_details.py (the baked props along
# the main line against the map: stale file, blocked spots, budget, kiosk spacing); `streetmesh` runs
# game/tools/check_street_details.gd (every kind builds as one surface, a cell's triangle budget); CI too.
# Ratusz Arsenał (2026-11-07): `ratuszhub` runs game/tools/check_ratusz_hub.gd (the hub's canopies, tower and
# railings against the committed map, its one mesh's budget, the station's entrance forms, tram passengers); CI too.
# Park details (2026-11-01): `parkdetails` runs tools/check_park_details.py (the baked park pieces against the map: stale file,
# blocked spots, budget); `parkmesh` runs game/tools/check_park_details.gd (every kind builds as one surface); CI too.
# Monuments (2026-11-02): `monuments` runs tools/check_monuments.py (the OSM monuments and wall plaques against
# the map: stale file, blocked spots, plaques on walls, hand-built monuments left alone); `monumentmesh` runs
# game/tools/check_monuments.gd (every kind builds as one surface, a cell's triangle budget with the park pieces); CI too.
# The Złote Tarasy 3D corner screen (2026-11-05, an L on Skylight's corner since 2026-11-11): `tarasyscreen` runs game/tools/check_tarasy_screen.gd (one surface, two flat faces at a corner, 22-30 m, on the wall, 10-27 m up).
# The Warsaw Spire (2026-11-06): `spiremotion` runs game/tools/check_spire_motion.gd (the crown's ticker and the plaza jets: one surface each, the ticker on the crown's ring, the jets in the water, the shaders load).
# Park Fontann's evening show (2026-12-04): `fountainshow` runs game/tools/check_fountain_show.gd (the show's data, its track, played through without jumps, the start rule).
# Bus stops (G8/G9, 2026-11-01): `stops` runs tools/check_stops.py (every bus-road shelter on the kerb and
# turned to the road, benches facing the walk, none in a building or the water, cafe sets on a shopfront;
# the stops' zigzags and yellow kerb lines from tools/bus_stops.py current and in place, 2026-11-07).
# The main line (2026-10-31): `mainline` runs game/tools/check_main_line.gd: main_line.gd's step from
# the facts in each chapter (the guide, the ladder, the final, the jobs to the end card), its words
# and the ladder's pacing (the side quests' respect to the final); no map (CI too).
# The chatter budget (docs/GAMEPLAY_PLAN.md 0.2, 2026-11-03): `chatter` runs game/tools/check_chatter.gd:
# 60 s pinned with traffic and people near gives no city line (quest lines still show), at most 2
# bubbles and a gap between new ones, one reaction in 20 s, the setting's gaps, the ride's merged
# star toast; no map (CI too). The message director (docs/design/hud-messages.md, 2026-11-11): `messages`
# runs game/tools/check_messages.gd: the rules by context, the queue, the call spacing, F's night race
# replayed, the toast wait, the compact quest card, the challenge button, the road ahead; no map (CI too).
# `tajny` runs game/tools/check_tajny.gd (F 2026-11-26, the Tajny klient opening): Kebabulo's grade and
# roast, when the opening is due, KEBAB U KEMALA's line, every line and time it asks for; no map (CI too).
# `tajny-run` (local, slow) plays it headless with --tajny --autopilot from the call to the CO DALEJ? card.
# `opening-drive` (smoke, slow; local until 20 Dec: the first minutes now break a pull request, not a night) plays the production first delivery on the prebuilt city and answers the ring at road speed.
# `opening-play` (smokelong, slow) plays the same minutes as a new player does: tools/opening_play.py, touches only, from the title.
# `kebabstand` runs game/tools/check_kebab_stand.gd (the Tajny klient's 2D stand, phase 2): the stands'
# menus, the pour (dry, good, jacket, auto-pour), an order to the end, the words and the buttons' fit,
# and the view playing a whole order by itself.
# `palmtasting` runs game/tools/check_palm_tasting.gd (the Tajny klient's tasting at the Palm as
# Zbyszek's livestream, phase 3): the beats in order, the taps and the held-× skip, the chat and the
# viewers, the words and the chat's fit, and the view playing it through by itself.
# `kemalwindow` runs game/tools/check_kemal_window.gd (SZYBA, the Tajny klient's payoff at Kemal's window):
# the beats for both endings, the tap, the skip, the queue, the words' and the receipt's fit at the
# narrowest screen, and the view playing both endings by itself within its rect budget.
# `callcards` runs game/tools/check_call_cards.gd (F 2026-11-24, a call that rang unseen): every call,
# offer and quiz card is on screen with any controls, nitro, status line and talk; no map (CI too).
# `streaming` runs game/tools/check_streaming.gd
# (loop 3c) WITH a renderer (a window opens for a minute or two): every sector built from its
# file is the whole city, vertex for vertex; 10 spots rendered with --monolithic and with the
# prebuilt sectors streamed differ in at most 0.5 % of their pixels; a 3-minute soak over every
# sector misses no sector the car or the view needs (the 15-minute soak: README "Sectors and
# streaming"); loop 3d-2b: and two fast passes (the helicopter at its highest, the car at 45 m/s)
# miss none either; the loading fix (2026-10-31): five more (the helicopter low with turns, a car to
# helicopter switch, the start, looks at far targets, jumps): no proxy close up (~13 min in all).
# Loop 3g-1 (police, docs/design/police.md section 15): `police` runs game/tools/check_police.gd
# (P11 lines and flow, P12 the state machine with synthetic inputs); `police-runs` the scripted
# game runs P1-P7 on the prebuilt city (the lizak, the trap stop, an escape, caught, the three
# caps, the start grace, the cooldown), each judged by its `police:` lines, the złoty the same
# before and after, then (loop 3g-2) part two's runs: the escort, the guards, the clamp, the
# first contact, the kebab's frozen heat, a race's escape; `police-soak` P13, the autopilot roaming Busy traffic with the police on at
# once (NW_SOAK_MINUTES of play, default 3; the full soak is 10: NW_SOAK_MINUTES=10
# tools/verify.sh --only=police-soak, ~70 s).
# Every game run is headless, passes --nosave and quits by itself (--quit-after; Godot also
# gets --fixed-fps 60 so a run covers the same game time on any Mac and its outcome repeats).
# A run passes when Godot exits 0 and prints no ERROR / WARNING lines; autopilot runs also
# report their outcome (WARN if the job, race or rescue hadn't finished when the run ended).
# Nothing here writes the save or settings or talks to a phone; the only download is the map pack
# (tools/setup_map.sh, when game/map has no lod2/terrain files; NW_MAP_PACK=off skips it).
# What it can't check: screenshots (tools/shots.sh, then look), the bench, the phone.
#
# Exit code: 0 when nothing FAILED (WARN is allowed), 1 otherwise, 2 for a usage error.

emulate -L zsh
setopt pipe_fail
zmodload zsh/datetime

ROOT=${0:A:h:h}
# A project's cloud thread doesn't run .claude/settings.json's hooks: turn the push check on as a git hook.
if [[ $CLAUDE_CODE_REMOTE == true && -z $CI && -z "$(git -C $ROOT config core.hooksPath)" ]]; then
	git -C $ROOT config core.hooksPath tools/githooks || true
fi
GAME=$ROOT/game
GODOT=${GODOT:-godot}
# The steps and the --quick set come from tools/ci_steps.txt: one line per step (its name, its CI
# group, `slow` for a step --quick leaves out), sorted by name, and the steps run in that order.
# A new check adds its line there and its case below; these lists are no longer edited, so two
# pull requests that each add a check don't meet on one line (2026-11-12, TD-18).
STEPS_ALL=()
STEPS_QUICK=()
while read -r step_name step_group step_flag; do
	[[ -z $step_name || $step_name == \#* ]] && continue
	STEPS_ALL+=($step_name)
	[[ $step_flag == slow ]] || STEPS_QUICK+=($step_name)
done < $ROOT/tools/ci_steps.txt
if (( ${#STEPS_ALL} == 0 )); then
	print -r -- "FAIL: no steps read from $ROOT/tools/ci_steps.txt"; exit 1
fi
# Operation Unslop review (2026-11-05): the road loop ran the whole --quick (~100 steps, most start
# the game) after every tweak. --roads keeps only the steps a road rule can break; steps not in
# STEPS_ALL on this branch (e.g. `smooth` before the smooth-roads PR) are skipped. Every step that runs a
# road or lane tool belongs here (tools/ci_tier.py --selftest fails when one is left out).
STEPS_ROADS=(map roads streetrows lanelines streets streetdetails streetpass design models overrides smooth fixes centralnyramp centralnataxis zamekramps photofronts objecttypes cyclehang openpassages portbridge varsolot mdmground objects tramstops drive stuckspots
	roadlayers roadprofiles roadtruth lanechanges tapers karowaroad footroad)
# Loop 3g-1: minutes of play in the police soak (P13; the full one is 10).
SOAK_MINUTES=${NW_SOAK_MINUTES:-3}
# Longest a single step may take, in seconds, before it is stopped (macOS has no `timeout`).
STEP_LIMIT=${NW_STEP_LIMIT:-900}

# A fresh clone or worktree has no game/.godot class cache yet: every script step then fails
# with "Could not find type PhantomCameraHost" (or hangs). Import once first (~3 s).
if [[ ! -f $GAME/.godot/global_script_class_cache.cfg ]]; then
	print "verify: importing the project first (no game/.godot yet)"
	$GODOT --headless --path $GAME --import > /dev/null 2>&1
fi

want=()
quick=0
roadset=0
ios=0
logs=""
for arg in "$@"; do
	case $arg in
		--quick) quick=1 ;;
		--roads) roadset=1 ;;
		--ios) ios=1 ;;
		--logs=*) logs=${arg#--logs=} ;;
		--only=*) want=(${(s:,:)${arg#--only=}}) ;;
		--list) print -r -- "steps: ${STEPS_ALL[*]} ios"; exit 0 ;;
		-h|--help) sed -n '2,25p' $0; exit 0 ;;
		*) print -r -- "unknown option $arg (try --help)"; exit 2 ;;
	esac
done
if (( ${#want} == 0 )); then
	if (( roadset )); then want=(${STEPS_ROADS:*STEPS_ALL})
	elif (( quick )); then want=($STEPS_QUICK); else want=($STEPS_ALL); fi
	(( ios )) && want+=(ios)
fi
for s in $want; do
	if (( ! ${STEPS_ALL[(Ie)$s]} )) && [[ $s != ios ]]; then
		print -r -- "unknown step '$s' (try --list)"; exit 2
	fi
done

if ! command -v $GODOT > /dev/null; then
	print -r -- "FAIL: '$GODOT' not found (Godot 4.7.2; set GODOT=/path/to/godot)"; exit 1
fi
[[ -z $logs ]] && logs=$ROOT/build/verify/$(strftime %Y%m%d-%H%M%S $EPOCHSECONDS)
mkdir -p $logs || exit 1

# Another Godot running (a bench, screenshots, another agent) makes this run slower and
# disturbs its frame times: say so, don't wait. (pgrep -x matches the process name only,
# so it never matches this script's own command line.)
others=$(pgrep -x Godot | wc -l | tr -d ' ')

rows=()
fails=0
warns=0
passes=0

# row RESULT NAME SECONDS DETAIL
row() {
	local res=$1 name=$2 secs=$3 detail=$4
	case $res in
		PASS) (( passes++ )) ;;
		WARN) (( warns++ )) ;;
		*) (( fails++ )) ;;
	esac
	rows+=("$(printf '%-24s %-5s %5ss  %s' "$name" "$res" "$secs" "$detail")")
	printf '%-24s %-5s %5ss  %s\n' "$name" "$res" "$secs" "$detail"
	# A run the engine aborted (a signal: exit 132-139): say what its crash handler wrote.
	[[ $res == FAIL && $detail =~ '^exit 13[2-9][,:].*\(([^()]*\.log)\)$' ]] && crash_report $match[1]
	return 0
}

# crash_report LOG: the engine's crash report, into the job output. The error line a row shows first
# is often only the handler itself failing on a worker thread ("propagate_notification"), and the
# step logs are artifacts.
crash_report() {
	print -u2 -- "[crash] ${1:t}: the crash handler's report:"
	sed -nE '/Program crashed|Dumping the backtrace/,/END OF GDSCRIPT/p' $1 | head -60 >&2
	grep -qE 'Program crashed|Dumping the backtrace' $1 || { print -u2 -- "no backtrace; the log's last lines:"; tail -15 $1 >&2 }
}

# limited SECONDS CMD...: run CMD, stop it after SECONDS (exit code 142 = stopped).
limited() {
	local secs=$1; shift
	perl -e 'alarm shift; exec @ARGV or die "cannot run $ARGV[0]: $!\n"' $secs "$@"
}

# problems LOG: the ERROR / WARNING lines Godot printed (push_error, push_warning, script
# errors, engine errors), one per line.
# WORKAROUND(arch): one line of the engine's own is let through, in the one step that asks for
# it, see tech-debt TD-22.
# A threaded load (`ResourceLoader.load_threaded_request`) of a file with dependencies leaves the
# engine's load tokens behind, and at exit it prints "WARNING: N ObjectDB instances were leaked at
# exit". The title on the prebuilt city loads the map's index that way (main.gd `_start_preloads`),
# so a step that plays that title sets ENGINE_TOKENS=N, the count measured for the index's files:
# there that line with a count up to N is not a problem. A bigger count (something else was left
# behind) and every other line still fail the step. Everywhere else ENGINE_TOKENS is 0.
ENGINE_TOKENS=0
TOKENS_LINE='^WARNING: [0-9]+ ObjectDB instances were leaked at exit'
problems() {
	grep -E '^(ERROR|WARNING|SCRIPT ERROR|SCRIPT WARNING|USER ERROR|USER WARNING|Parse Error)' $1 \
		| awk -v max=$ENGINE_TOKENS -v line="$TOKENS_LINE" '$0 ~ line && $2 + 0 <= max { next } { print }'
}

# tokens LOG: the count in the engine's exit line when `problems` let it through, else nothing.
tokens() {
	(( ENGINE_TOKENS > 0 )) || return 0
	grep -E -m1 "$TOKENS_LINE" $1 | awk -v max=$ENGINE_TOKENS '$2 + 0 <= max { print $2 + 0 }'
}

# check NAME OKLINE GODOTARGS...: a SceneTree check script that prints an OK line.
check() {
	local name=$1 okline=$2; shift 2
	local logf=$logs/$name.log t0=$EPOCHREALTIME code
	( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . "$@" ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local last=$(grep -E "$okline" $logf | tail -1)
	if (( code == 142 )); then
		row FAIL $name $secs "stopped after ${STEP_LIMIT}s: $logf"
	elif [[ -n $last ]] && grep -qE "${okline}.*OK" <<< $last && (( code == 0 && np == 0 )); then
		# Loop radio-playlists: a "<name>: WARN ..." line before the OK line makes the row a WARN.
		local warn=$(grep -m1 -E "^${name}: WARN" $logf)
		if [[ -n $warn ]]; then
			row WARN $name $secs "${warn[1,140]}"
		elif (( secs * 3 >= STEP_LIMIT * 2 )); then
			# Time budget (2026-12-18, meshq ran 890 s of 900): a step past two thirds of its limit fails on a
			# slower runner or the next merge; split it (tools/ci_tier.py STEP_SECONDS, QUICK_PARTS).
			row WARN $name $secs "took ${secs}s of the ${STEP_LIMIT}s step limit: split it ($last[1,60])"
		else
			row PASS $name $secs "$last"
		fi
	else
		grep '^FAIL: ' "$logf" >&2 || true
		local first=$(problems $logf | head -1)
		[[ -z $first ]] && first=${last:-"no result line"}
		row FAIL $name $secs "exit $code, $np error/warning lines: ${first[1,140]} ($logf)"
	fi
}

# shown NAME OKLINE GODOTARGS...: like check, with a renderer (loop 3c: pixels and meshes' data).
# The dummy audio driver: a Linux runner has no sound card, and ALSA's failed open is an ERROR
# line that failed the step before its own result (the nightly, 2026-11-30); no check listens.
shown() {
	local name=$1 okline=$2; shift 2
	local logf=$logs/$name.log t0=$EPOCHREALTIME code
	( cd $GAME && limited $STEP_LIMIT $GODOT --path . --resolution 1280x720 --audio-driver Dummy "$@" ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local last=$(grep -E "$okline" $logf | tail -1)
	if (( code == 142 )); then
		row FAIL $name $secs "stopped after ${STEP_LIMIT}s: $logf"
	elif [[ -n $last ]] && grep -qE "${okline}.*OK" <<< $last && (( code == 0 && np == 0 )); then
		row PASS $name $secs "$last"
	else
		local first=$(problems $logf | head -1)
		[[ -z $first ]] && first=$(grep -m1 'PROBLEM' $logf)
		[[ -z $first ]] && first=${last:-"no result line"}
		row FAIL $name $secs "exit $code, $np error/warning lines: ${first[1,140]} ($logf)"
	fi
}

# stuck_kill PID LOG: SIGSEGV first so the engine's crash handler prints the C++ and GDScript
# backtraces of where the run is stuck into LOG, then (after up to 15 s: the handler symbolizes
# the frames) SIGKILL if it is still there. The job log gets the first C++ frames and the whole
# GDScript block, because the step logs are artifacts and the job output is what a reader sees.
stuck_kill() {
	local pid=$1 logf=$2 i
	kill -SEGV $pid 2>/dev/null
	for i in {1..15}; do kill -0 $pid 2>/dev/null || break; sleep 1; done
	kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null
	print -u2 -- "[watch] backtrace of the killed run (${logf:t}):"
	{
		grep -E -A8 'Program crashed|Dumping the backtrace' $logf | head -14
		sed -n '/GDScript backtrace/,/END OF GDSCRIPT/p' $logf | head -24
	} >&2
	grep -qE 'GDScript backtrace|Dumping the backtrace' $logf || print -u2 -- "[watch] no backtrace in the log (the process may have died before the handler ran)"
}

# watched LIMIT OKRE GRACE LOG CMD...: run CMD (stdout+stderr to LOG) under a LIMIT-second cap like
# `limited`, and once a line matching OKRE shows in LOG, give it GRACE seconds to exit. Sets
# WATCH_OK_AT / WATCH_EXIT_AT (seconds from the start; OK_AT is -1 if the line never came) and
# returns the exit code (a timeout or hang is killed with SIGSEGV first, see stuck_kill), 142 when LIMIT ran out, 144 when the process was still alive GRACE seconds
# after the OK line (an exit hang on a slow runner, not a game failure: it is killed and reported alone).
WATCH_OK_AT=-1
WATCH_EXIT_AT=-1
watched() {
	local limit=$1 okre=$2 grace=$3 logf=$4; shift 4
	local t0=$EPOCHREALTIME pid code now
	WATCH_OK_AT=-1
	WATCH_EXIT_AT=-1
	"$@" > $logf 2>&1 &
	pid=$!
	while kill -0 $pid 2>/dev/null; do
		now=$(( EPOCHREALTIME - t0 ))
		if (( WATCH_OK_AT < 0 )) && grep -qE "$okre" $logf; then
			WATCH_OK_AT=$now
			print -u2 -- "[watch] $(date -u +%H:%M:%S) OK line after $(printf '%.0f' $now) s"
		fi
		if (( now > limit )); then
			stuck_kill $pid $logf
			WATCH_EXIT_AT=$(( EPOCHREALTIME - t0 ))
			return 142
		fi
		if (( WATCH_OK_AT >= 0 && now - WATCH_OK_AT > grace )); then
			stuck_kill $pid $logf
			WATCH_EXIT_AT=$(( EPOCHREALTIME - t0 ))
			print -u2 -- "[watch] $(date -u +%H:%M:%S) still alive ${grace} s after the OK line: killed"
			return 144
		fi
		sleep 1
	done
	wait $pid; code=$?
	WATCH_EXIT_AT=$(( EPOCHREALTIME - t0 ))
	if (( WATCH_OK_AT < 0 )) && grep -qE "$okre" $logf; then WATCH_OK_AT=$WATCH_EXIT_AT; fi
	print -u2 -- "[watch] $(date -u +%H:%M:%S) exited ($code) after $(printf '%.0f' $WATCH_EXIT_AT) s"
	return $code
}

# game NAME FRAMES OUTCOME GAMEARGS...: a headless game run with --nosave that quits after
# FRAMES frames; OUTCOME is a regex for the line that says the activity finished ("" = none).
game() {
	local name=$1 frames=$2 outcome=$3; shift 3
	local logf=$logs/run_$name.log t0=$EPOCHREALTIME code watchnote=""
	if [[ -n $GAME_GRACE && -n $outcome ]]; then
		# GAME_GRACE=N: the outcome line's time and the exit's time are logged, and a process still
		# alive N s after the outcome line is killed and reported as an exit hang, not a game failure.
		watched $STEP_LIMIT "$outcome" $GAME_GRACE $logf zsh -c 'cd "$1" && shift && exec "$@"' _ $GAME \
			$GODOT --headless --path . --fixed-fps 60 --quit-after $frames -- --nosave --notitle "$@"
		code=$?
		watchnote=" [outcome line at $(printf '%.0f' $WATCH_OK_AT) s, exit at $(printf '%.0f' $WATCH_EXIT_AT) s]"
		if (( code == 144 )); then
			row FAIL "run: $name" $(printf '%.0f' $WATCH_EXIT_AT) "EXIT HANG, not a game failure: outcome line at $(printf '%.0f' $WATCH_OK_AT) s, process still alive ${GAME_GRACE} s later, killed ($logf)"
			return
		fi
	else
		( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --quit-after $frames \
			-- --nosave --notitle "$@" ) > $logf 2>&1
		code=$?
	fi
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local built=$(grep -m1 '^city built in' $logf)
	local label="run: $name"
	local known=$(tokens $logf)
	[[ -n $known ]] && known=" (the engine's $known load tokens at exit: TD-22)"
	if (( code == 142 )); then
		row FAIL "$label" $secs "stopped after ${STEP_LIMIT}s ($logf)"
	elif (( code != 0 || np > 0 )); then
		local first=$(problems $logf | head -1)
		row FAIL "$label" $secs "exit $code, $np error/warning lines: ${${first:-crash, see log}[1,140]} ($logf)"
	elif [[ -z $built ]]; then
		row FAIL "$label" $secs "no 'city built' line: the city never finished building ($logf)"
	elif [[ -n $outcome ]]; then
		local fin=$(grep -E -m1 "$outcome" $logf)
		if [[ -n $fin ]]; then
			row PASS "$label" $secs "0 errors$known · ${fin[1,110]}$watchnote"
		else
			# STRICT_OUTCOME=1: a run that must reach its outcome fails instead of warning (2026-12-12,
			# Codex review platform #5: the nightly Bitok replay stayed green without the payout).
			if [[ -n ${STRICT_OUTCOME:-} ]]; then
				row FAIL "$label" $secs "0 errors$known, but no '$outcome' line in $frames frames ($(( frames / 60 )) s of play)"
			else
				row WARN "$label" $secs "0 errors$known, but no '$outcome' line in $frames frames ($(( frames / 60 )) s of play)"
			fi
		fi
	else
		row PASS "$label" $secs "0 errors$known · ${built[1,110]}"
	fi
}

# Loop 3g-1: one police run (prebuilt city, --police-log); its log is $RUN_LOG and the caller
# judges its lines. P_FAIL collects what went wrong, P_NOTE what each run showed.
P_FAIL=()
P_NOTE=()
police_run() {
	local tag=$1 frames=$2; shift 2
	local logf=$logs/police_$tag.log code
	( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --quit-after $frames \
		-- --nosave --notitle --prebuilt --police-log "$@" ) > $logf 2>&1
	code=$?
	local np=$(problems $logf | wc -l | tr -d ' ')
	if (( code != 0 || np > 0 )); then
		P_FAIL+=("$tag: exit $code, $np error/warning lines: $(problems $logf | head -1 | cut -c1-100)")
	fi
	# The police never change the złoty: every "wallet A zł → B zł" line has A = B, except for the
	# First steps' pay (first_steps.gd STEP_ZL, 50 per tick, a fresh save ticks as the run drives):
	# B - A may be a multiple of 50 (never a loss, never an odd sum). Anything else is the police's.
	local bad=$(grep -E '^police: wallet [0-9]+ zł → [0-9]+ zł' $logf | awk '{ d = $6 - $3; if (d < 0 || d % 50 != 0) print }' | head -1)
	[[ -n $bad ]] && P_FAIL+=("$tag: the złoty changed: $bad")
	RUN_LOG=$logf
}

# frame_of PATTERN LOG: the frame of the first `police:` line matching PATTERN (-1 if none).
frame_of() {
	local line=$(grep -E -m1 "$1" $2)
	[[ -z $line ]] && { print -- -1; return; }
	print -- ${${line##*\(frame }%%,*}
}

# expect TAG PATTERN LOG [NOTE]: the run printed a line matching PATTERN.
expect() {
	if grep -qE "$2" $3; then
		[[ -n $4 ]] && P_NOTE+=("$1 $4")
	else
		P_FAIL+=("$1: no line matching '$2' ($3)")
	fi
}

police_runs() {
	local t0=$EPOCHREALTIME f a b l
	P_FAIL=()
	P_NOTE=()
	# P1: the lizak within 0.4 s of the radar's 40 m (≥ 28 m before the officer at ~30 m/s), and
	# koguty 1 at most 1 s after passing the officer by 30 m (≤ 60 m past).
	police_run p1 900 --trap=2 --pedal=gas --police-now; f=$RUN_LOG
	expect P1 '^police: lizak \(trap 2, [0-9]+ km/h in 50, (2[89]|3[0-9]|40)\.[0-9] m before' $f "lizak"
	expect P1 '^police: L1 \(lizak ignored, [3-5][0-9]\.[0-9] m past' $f "L1"
	# P2: stopped by the officer: the pull-over (trap), the caution ≤ 10 s later, no chase.
	police_run p2 1500 --trap=2 --pedal=gas --police-auto=stop --police-now; f=$RUN_LOG
	expect P2 '^police: stopped 1?[0-9]\.[0-9] m from the officer' $f "stopped"
	a=$(frame_of '^police: pull-over trap' $f); b=$(frame_of '^police: caution n=1' $f)
	(( a > 0 && b > a && b - a <= 600 )) && P_NOTE+=("P2 caution $(printf '%.1f' $(( (b - a) / 60.0 )))s") || P_FAIL+=("P2: pull-over at frame $a, caution at $b ($f)")
	grep -qE '^police: L1' $f && P_FAIL+=("P2: a chase started ($f)")
	# P3: an escape, +15 respect: ≤ 30 s after the start from one car, ≤ 45 s when a passing patrol saw the
	# player and joined (2026-12-23: a car that sees you ends the search; design/chases-and-living-street.md's
	# escape times for one police light and for two).
	police_run p3 3000 --police=1 --police-auto=escape; f=$RUN_LOG
	if grep -qE '^police: (unit [0-9]+ joins the search|L2 \(second unit)' $f; then
		expect P3 '^police: escaped after ([0-9]|[123][0-9]|4[0-4])\.[0-9] s' $f "escaped (two cars)"
	else
		expect P3 '^police: escaped after ([0-9]|[12][0-9]|30)\.[0-9] s' $f "escaped"
	fi
	expect P3 '^wallet: \+15 respect' $f "+15"
	# P4: stopped by the chaser: the pull-over ≤ 2.5 s later, the caution ≤ 10 s after it. The
	# patterns are read by check_police.gd's "P4 lines" case too, against the lines police.gd logs
	# (PT-75 renamed "stopped by unit" to "stopping by unit" and P4 went red for two days).
	police_run p4 1300 --police=1 --police-auto=stop; f=$RUN_LOG
	a=$(frame_of '^police: stopping by unit' $f); b=$(frame_of '^police: pull-over' $f); l=$(frame_of '^police: caution' $f)
	(( a > 0 && b >= a && b - a <= 150 && l > b && l - b <= 600 )) && P_NOTE+=("P4 pull-over $(printf '%.1f' $(( (b - a) / 60.0 )))s, caution $(printf '%.1f' $(( (l - b) / 60.0 )))s") \
		|| P_FAIL+=("P4: stopped at frame $a, pull-over $b, caution $l ($f)")
	# P5: the hidden backstop (first-hour step 2), 120 s ± 0.5 s at any level (no other traffic:
	# no second unit raises the level); the chasers tire at 30 s and the held car stays near.
	police_run p5_1 7500 --police=1 --police-auto=hold --traffic=empty; f=$RUN_LOG
	expect P5 '^police: end of shift after (119\.[5-9]|120\.[0-5]) s \(L1\)' $f "120s L1"
	police_run p5_3 7500 --police=3 --police-auto=hold --traffic=empty; f=$RUN_LOG
	expect P5 '^police: end of shift after (119\.[5-9]|120\.[0-5]) s \(L3\)' $f "120s L3"
	# P6: the start grace: speeding through the trap gives nothing (before 60 s), never a chase.
	police_run p6 900 --trap=2 --pedal=gas; f=$RUN_LOG
	expect P6 '^police: trap 2: .*\(grace\)' $f "grace"
	grep -qE '^police: (L1|lizak)' $f && P_FAIL+=("P6: a lizak or a chase in the grace ($f)")
	# P7: two cooldown warnings 60 s apart, then a ram against a patrol placed for the test.
	police_run p7 7800 --police=1 --police-auto=stop --police-offence=4000:speed,7600:speed,7700:ram-patrol; f=$RUN_LOG
	a=$(grep -cE '^police: warn speed( \(unit [0-9]+\))? \(cooldown\)' $f)
	(( a == 2 )) && P_NOTE+=("P7 2 warnings") || P_FAIL+=("P7: $a 'warn speed (cooldown)' lines, want 2 ($f)")
	expect P7 '^police: L1 \(ram\) unit [0-9]+ \(frame 7700,' $f "ram→L1"
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	if (( ${#P_FAIL} == 0 )); then
		row PASS "run: police P1-P7" $secs "0 errors · ${(j:, :)P_NOTE}"
	else
		row FAIL "run: police P1-P7" $secs "${P_FAIL[1][1,150]} (+$(( ${#P_FAIL} - 1 )) more)"
		print -rl -- "  ${^P_FAIL}"
	fi
	police_runs2
}

# Loop 3g-2 (police, part two): the escort on rescue 9 (joins +10 s, leads 12-26 m ahead), the
# guards (the whistle and the 3 s run, no chase; the talk on stopping by one), the clamp (on 10 s
# after the countdown, off 10 s later or at once on Przepraszam), the first contact (the routine
# check), the kebab's heat frozen on the card, a race's escape marked +20 %. Same judging as P1-P7.
police_runs2() {
	local t0=$EPOCHREALTIME f
	P_FAIL=()
	P_NOTE=()
	# (--traffic=none: "empty" still keeps 6 town cars, and one between the player and the escort
	# held the test driver back; police.gd ESCORT_BETWEEN covers that case in play.)
	police_run e1 2400 --mission=9 --escort --police-auto=follow --traffic=none; f=$RUN_LOG
	expect E1 '^police: escort joined \(unit [0-9]+, .*rescue clock \+10 s' $f "joined +10s"
	expect E1 '^police: escort status: lead, (1[2-9]|2[0-6]) m ahead' $f "leads"
	police_run g1 1500 --guards --zone-cap; f=$RUN_LOG
	expect G1 '^guard: whistle \(post ' $f "whistle"
	expect G1 '^guard: gave up ' $f "run 3s"
	grep -qE '^guard: guard car following' $f && P_NOTE+=("G1 car follows")
	grep -qE '^police: (L1|L2|L3|warn)' $f && P_FAIL+=("G1: the police reacted to the guards' zone ($f)")
	police_run g2 1500 --guards=talk; f=$RUN_LOG
	expect G2 '^police: guard talk done' $f "talk"
	police_run c1 1500 --clamp; f=$RUN_LOG
	expect C1 '^guard: clamp on \(10\.0 s' $f "on"
	expect C1 '^guard: clamp off \(10 s\)' $f "off 10s"
	police_run c2 900 --clamp=sorry; f=$RUN_LOG
	expect C2 '^guard: clamp off \(sorry' $f "sorry"
	police_run f1 1500 --first-contact --pedal=gas --police-auto=stop; f=$RUN_LOG
	expect F1 '^police: first contact done \(routine check\)' $f "routine"
	grep -qE '^police: L1' $f && P_FAIL+=("F1: a chase started ($f)")
	police_run k1 900 --kebab=1 --pullover=kebab --police-auto=stop; f=$RUN_LOG
	expect K1 '^police: kebab heat frozen' $f "frozen"
	expect K1 '^police: kebab heat runs again' $f "runs again"
	police_run r1 3000 --race=1 --police=1 --police-auto=escape; f=$RUN_LOG
	expect R1 '^police: race marked \+20 %' $f "+20%"
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	if (( ${#P_FAIL} == 0 )); then
		row PASS "run: police part two" $secs "0 errors · ${(j:, :)P_NOTE}"
	else
		row FAIL "run: police part two" $secs "${P_FAIL[1][1,150]} (+$(( ${#P_FAIL} - 1 )) more)"
		print -rl -- "  ${^P_FAIL}"
	fi
}

# Loop 3g-1, P13: the autopilot roams Busy traffic with the police on from the start (runtime
# city), --police=1 so a chase runs (a chaser 40 m behind at frame 60). Passes with no errors, at least one chase, every chase that started ended (one may still run at the end),
# the złoty unchanged, the car never within 20 % of a screen edge in a chase (B4), the police
# cars within 1.5 m of their road's lanes (outside the span, so a lane change mid-chase counts as on the road).
police_soak() {
	local t0=$EPOCHREALTIME frames=$(( SOAK_MINUTES * 3600 )) logf=$logs/run_police-soak.log code
	( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --quit-after $frames \
		-- --nosave --notitle --autopilot --traffic=busy --police-now --police-log --police=1 ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local end=$(grep -m1 -E '^police: wallet [0-9]+ zł → [0-9]+ zł \(end' $logf)
	local label="run: police soak ${SOAK_MINUTES} min"
	if (( code != 0 || np > 0 )); then
		row FAIL "$label" $secs "exit $code, $np error/warning lines: $(problems $logf | head -1 | cut -c1-100) ($logf)"
		return
	fi
	if [[ -z $end ]]; then
		row FAIL "$label" $secs "no end line ($logf)"
		return
	fi
	local zl0=${${end#police: wallet }%% zł*} zl1=${${end#*→ }%% zł*}
	local started=${${end#*chases }%% started*} ended=${${end#*started, }%% ended*}
	local running=0
	[[ $end == *"1 running"* ]] && running=1
	local b4=${${end#*edge }%%;*} lanes=${${end#*lanes worst }%% m*}
	# The First steps pay 50 zł a tick (first_steps.gd STEP_ZL): a gain in whole 50s is theirs.
	if (( zl1 < zl0 || (zl1 - zl0) % 50 != 0 )); then
		row FAIL "$label" $secs "the złoty changed: $zl0 → $zl1 ($logf)"
	elif (( started < 1 )); then
		# PT-75 (Autopilot 2026-12-01): the autopilot drives too well to start a chase by itself, so the
		# soak passed with 0 chases and proved nothing about them; --police=1 starts one at frame 60, the chaser 40 m behind.
		row FAIL "$label" $secs "no chase started: the soak tests no chase ($logf)"
	elif (( started != ended + running )); then
		row FAIL "$label" $secs "$started chases started, $ended ended ($logf)"
	elif (( b4 < 0.2 )); then
		row FAIL "$label" $secs "B4: the car came within $b4 of a screen edge in a chase ($logf)"
	elif (( lanes > 1.5 )); then
		row FAIL "$label" $secs "a police car $lanes m off its lane ($logf)"
	else
		row PASS "$label" $secs "0 errors · $started chases ($ended ended), wallet $zl0 zł → $zl1 zł, B4 ≥ $b4, lanes ≤ $lanes m"
	fi
}

# F 2026-11-24 ("10 minutes and no calls"): NW_CALLS_SOAK_MINUTES of play (default 15) with nobody
# pressing anything; a friend must ring (`friend call: X rings`, activities.gd) though the rescue call
# waits on its button unanswered.
calls_soak() {
	local mins=${NW_CALLS_SOAK_MINUTES:-15}
	local t0=$EPOCHREALTIME frames=$(( mins * 3600 )) logf=$logs/run_calls-soak.log code
	( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --quit-after $frames \
		-- --nosave --notitle ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local n=$(grep -c '^friend call: ' $logf) w=$(grep -c '^rescue call ringing' $logf)
	local label="run: calls soak $mins min"
	if (( code != 0 || np > 0 )); then
		row FAIL "$label" $secs "exit $code, $np error/warning lines: $(problems $logf | head -1 | cut -c1-100) ($logf)"
	elif (( w == 0 || n == 0 )); then
		row FAIL "$label" $secs "$n friends' calls, $w rescue calls ($logf)"
	else
		row PASS "$label" $secs "$n friends' calls, $w rescue calls"
	fi
}

# Loop MW-4 (vision 5's acceptance): the car driven at the dog walkers and riders for
# NW_LIFE_SOAK_MINUTES of play (default 10) on a Friday dusk; passes with no errors, some met and
# no dog, walker or rider ever inside the car's footprint (`life: soak done ... overlaps 0`).
life_soak() {
	local mins=${NW_LIFE_SOAK_MINUTES:-10}
	local t0=$EPOCHREALTIME frames=$(( mins * 3600 )) logf=$logs/run_life-soak.log code
	( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --quit-after $frames \
		-- --nosave --notitle --life-soak ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local end=$(grep -m1 '^life: soak done' $logf)
	local label="run: life soak $mins min"
	if (( code != 0 || np > 0 )); then
		row FAIL "$label" $secs "exit $code, $np error/warning lines: $(problems $logf | head -1 | cut -c1-100) ($logf)"
	elif [[ -z $end ]]; then
		row FAIL "$label" $secs "no 'life: soak done' line ($logf)"
	elif [[ $end != *"overlaps 0 "* ]]; then
		row FAIL "$label" $secs "${end[1,140]} ($logf)"
	elif [[ $end == *"dogs met 0 "* ]]; then
		row WARN "$label" $secs "met no dog: ${end[1,120]}"
	else
		row PASS "$label" $secs "0 errors · ${end[7,130]}"
	fi
}

# Loop 2d-1 x 3g-1: ride 8 with a pull-over at frame 1500; passes with no errors, exactly one
# `ride: stars 4.0 (police −1.0)` line and the pull-over done.
ride_police() {
	local logf=$logs/run_ride-police.log t0=$EPOCHREALTIME code
	( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --quit-after 2400 \
		-- --nosave --notitle --prebuilt --ride=8 --passenger=believer --ride-quirk=river --autopilot --parody-log \
		--police-log --pullover=generic --pullover-frame=1500 ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	local np=$(problems $logf | wc -l | tr -d ' ')
	local stars=$(grep -c -- '(police −' $logf)
	local one=$(grep -m1 '^ride: stars 4\.0 (police −1\.0)' $logf)
	if (( code == 0 && np == 0 && stars == 1 )) && [[ -n $one ]] && grep -q '^police: pull-over done' $logf; then
		row PASS "run: ride-police" $secs "0 errors · $one, once"
	else
		row FAIL "run: ride-police" $secs "exit $code, $np error lines, $stars police star lines, '${one:-none}' ($logf)"
	fi
}

run_ios() {
	local t0=$EPOCHREALTIME logf=$logs/ios.log code
	( limited $STEP_LIMIT $ROOT/tools/export_ios.sh && cd $ROOT && limited $STEP_LIMIT xcodebuild \
		-project build/ios/NocnaWarszawa.xcodeproj -scheme NocnaWarszawa \
		-destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build ) > $logf 2>&1
	code=$?
	local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
	if (( code == 0 )) && grep -q 'BUILD SUCCEEDED' $logf; then
		row PASS "ios export + build" $secs "BUILD SUCCEEDED (unsigned, generic iOS); sectors rebuilt"
	else
		local first=$(grep -m1 -E 'error:|BUILD FAILED|ERROR' $logf)
		row FAIL "ios export + build" $secs "exit $code: ${${first:-see log}[1,140]} ($logf)"
	fi
}

print -r -- "Around Warsaw verify · $(strftime '%Y-%m-%d %H:%M' $EPOCHSECONDS) · $($GODOT --version 2>/dev/null | tail -1) · logs $logs"
(( others > 0 )) && print -r -- "note: $others other Godot process(es) running: timings here are slower, and a bench running beside this is disturbed"
print -r -- ""

# Loop 3d-1: the sector split and the prebuilt sectors are derived and not committed (a fresh
# clone has none): make them first when they are missing (tools/setup_map.sh, ~20 s, a window
# opens). Stale ones (made from other inputs) stay a WARN of the map step, as before.
# The prebuilt bake needs a window: on Linux with no display (a cloud container) it runs under
# xvfb-run when there is one; with neither, the steps that need the prebuilt city are skipped as a
# WARN instead of failing on files that were never made (2026-11-02).
# tools/ci_lanes.py starts this script once per step, several at a time, on files that are ready (or, for the
# quick steps, not needed): NW_NO_SETUP=1, or each of them would bake the same city into the same folder.
no_prebuilt=0
if [[ -z ${NW_NO_SETUP:-} ]] && ! python3 -I $ROOT/tools/check_map_data.py --fresh > $logs/setup_map.log 2>&1 && grep -q 'missing' $logs/setup_map.log; then
	print -r -- "note: $(head -1 $logs/setup_map.log); running tools/setup_map.sh (a window opens)"
	local -a wrap=()
	if [[ $OSTYPE == linux* && -z $DISPLAY && -z $WAYLAND_DISPLAY ]]; then
		if (( $+commands[xvfb-run] )); then
			wrap=(xvfb-run -a -s "-screen 0 1280x720x24")
		else
			no_prebuilt=1
			print -r -- "note: no display and no xvfb-run: the prebuilt city can't be baked here, its steps are skipped (install xvfb)"
		fi
	fi
	if (( no_prebuilt )); then
		python3 -I $ROOT/tools/bake_sectors.py >> $logs/setup_map.log 2>&1 \
			|| print -r -- "note: tools/bake_sectors.py failed ($logs/setup_map.log): the game runs below will fail"
	elif ! $wrap $ROOT/tools/setup_map.sh >> $logs/setup_map.log 2>&1; then
		print -r -- "note: tools/setup_map.sh failed ($logs/setup_map.log): the game runs below will fail"
	fi
fi
## skip_prebuilt NAME: true (and a WARN row) when the prebuilt city could not be baked here.
# A new player's first minutes with touches only, both quests of the first choice (tools/opening_play.py),
# side by side: from the title, in the view from behind, with the player's own collisions and fences.
opening_play() {
	local pick t0=$EPOCHREALTIME
	local -a pids picks=(story boars)
	for pick in $picks; do
		# playtest.py gives each game its own user data folder.
		GODOT=$(command -v $GODOT) OPENING_GODOT_LOG="$logs/opening-play-$pick-godot.log" \
			limited $STEP_LIMIT python3 -I tools/opening_play.py --pick=$pick > "$logs/opening-play-$pick.log" 2>&1 &
		pids+=($!)
	done
	local i code detail_log engine_log
	for i in {1..$#picks}; do
		pick=$picks[$i] code=0
		wait $pids[$i] || code=$?
		local secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
		detail_log="$logs/opening-play-$pick.log"
		local line=$(grep -m1 '^opening-play: ' "$detail_log")
		if (( code == 0 )) && [[ $line == 'opening-play: OK '* ]]; then
			row PASS "opening-play $pick" $secs "${line#opening-play: OK }"
		else
			engine_log="$logs/opening-play-$pick-godot.log"
			if (( code >= 132 && code <= 139 )) && [[ -f $engine_log ]]; then
				detail_log=$engine_log
			fi
			row FAIL "opening-play $pick" $secs "exit $code: ${line:-no verdict line} ($detail_log)"
		fi
	done
}

skip_prebuilt() {
	(( no_prebuilt )) || return 1
	row WARN "$1" 0 "skipped: no display to bake the prebuilt city (install xvfb, or run on the Mac)"
	return 0
}

for s in $want; do
	case $s in
		map)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_map_data.py > $logs/map.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			stale=$(grep '^WARN' $logs/map.log | head -1)
			if (( code != 0 )); then
				row FAIL "map data" $secs "$(grep -m1 '^FAIL' $logs/map.log) ($logs/map.log)"
			elif [[ -n $stale ]]; then
				row WARN "map data" $secs "counts OK; ${stale[1,150]}"
			else
				row PASS "map data" $secs "trees3d, pois, graph, palm as expected, over the sectors too; the prebuilt sectors up to date"
			fi ;;
		# Loop 3a: roads, decks, tunnels and the lane graph over the whole map (C1-C10, docs/DEMO.md 4.5).
		roads)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_roads.py --png=$logs/check_roads.png \
				--json=$logs/check_roads.json > $logs/roads.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_roads counts:' $logs/roads.log)
			counts=${counts#check_roads counts: }
			case $code in
				0) row PASS "roads" $secs "check_roads: OK · not allowed/found: $counts" ;;
				*) row FAIL "roads" $secs "$(grep -m1 '^check_roads:' $logs/roads.log) · $counts ($logs/roads.log)" ;;
			esac ;;
		# Map review B (2026-10-29): the streets at grade (poles on the asphalt, zebras off it,
		# grass medians on tram tracks; tools/check_streets.py S1-S4).
		streets)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_streets.py > $logs/streets.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_streets counts:' $logs/streets.log)
			counts=${counts#check_streets counts: }
			case $code in
				0) row PASS "streets" $secs "check_streets: OK · $counts" ;;
				*) row FAIL "streets" $secs "$(grep -m1 '^check_streets:' $logs/streets.log) · $counts ($logs/streets.log)" ;;
			esac ;;
		# Architecture docs (2026-11-11): every game script is named in docs/architecture/systems.md
		# or city-ai.md, and the pages' links resolve (tools/check_architecture.py; no map). Since
		# 2026-11-15 also the boundaries at zero and the ratchets (tech-debt.md), and its selftest
		# (each rule broken once on a copy); an exact ratchet under its number is a WARN row (the
		# change that lowered it writes the new number).
		# Since 2026-11-30 also the worker rule (no load/surface_get_arrays/get_image/get_faces in
		# sector build code outside game/tools/worker_main_thread.json) and the save's two ratchets.
		architecture)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_architecture.py > $logs/architecture.log 2>&1
			code=$?
			if (( code == 0 )); then
				python3 -I $ROOT/tools/check_architecture.py --selftest >> $logs/architecture.log 2>&1
				code=$?
			fi
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_architecture counts:' $logs/architecture.log)
			counts=${counts#check_architecture counts: }
			awarn=$(grep -m1 '^check_architecture: WARN' $logs/architecture.log)
			case $code in
				0) if [[ -n $awarn ]]; then
						row WARN "architecture" $secs "${awarn[1,160]}"
					else
						row PASS "architecture" $secs "check_architecture: OK · $counts"
					fi ;;
				*) row FAIL "architecture" $secs "$(grep -E '^check_architecture( selftest)?:' $logs/architecture.log | head -1) · $counts ($logs/architecture.log)" ;;
			esac ;;
		# Safe deletes (2026-12-04, after a scratch script's rmtree got `../` and deleted the Mac's
		# Developer folder): no bare rmtree / `rm -r` in tools/, the guard_delete hook wired, and
		# tools/safe_rm.py's refusals on a throwaway tree (tools/check_safe_delete.py; no map; CI too).
		safedelete)
			t0=$EPOCHREALTIME
			{ python3 -I $ROOT/tools/check_safe_delete.py && python3 -I $ROOT/tools/hooks/guard_godot.py --selftest \
				&& python3 -I $ROOT/tools/prepush.py --selftest \
				&& python3 -I $ROOT/tools/mac_cleanup.py --selftest; } > $logs/safedelete.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "safedelete" $secs "check_safe_delete: OK" ;;
				*) row FAIL "safedelete" $secs "$(grep -m1 -E '^(check_safe_delete|guard_godot selftest|prepush selftest|mac_cleanup selftest): FAIL|^(check_safe_delete|guard_godot selftest):' $logs/safedelete.log) ($logs/safedelete.log)" ;;
			esac ;;
		# Decision records (F, 2026-12-06, ADR-0001): every record in docs/architecture/decisions/ is well
		# formed and has its row in decisions.md's index (no map; CI also runs --changed on every PR).
		decisions)
			t0=$EPOCHREALTIME
			{ python3 -I $ROOT/tools/check_decisions.py && python3 -I $ROOT/tools/check_decisions.py --selftest; } > $logs/decisions.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "decisions" $secs "$(grep -m1 '^check_decisions: OK' $logs/decisions.log)" ;;
				*) row FAIL "decisions" $secs "$(grep -m1 '^check_decisions:' $logs/decisions.log) ($logs/decisions.log)" ;;
			esac ;;
		# The model tracker (F, 2026-12-03): every landmark site (listed live by export_sites.gd), queue
		# row, next-100 row and spec has a row in tools/model_tracker.py's table (map data only, ~10 s).
		tracker)
			t0=$EPOCHREALTIME
			# And the viewer's WebGL2 port of building.gdshader (glslang, ~1 s): it broke on 16 Dec and only the
			# nightly deploy showed it, red for 4 days (week review, 20 Dec).
			{ python3 -I $ROOT/tools/check_model_tracker.py \
				&& GODOT=$GODOT python3 -I $ROOT/tools/model_tracker.py --check \
				&& python3 -I $ROOT/tools/model_tracker.py --shader; } > $logs/tracker.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "tracker" $secs "$(grep -m1 '^tracker:' $logs/tracker.log)" ;;
				*) row FAIL "tracker" $secs "$(grep -m1 -A1 -E '^(tracker( viewer)?|viewer shader):' $logs/tracker.log | tr '\n' ' ') ($logs/tracker.log)" ;;
			esac ;;
		# Per-PR rows for the phone check and the questions (2026-12-03): docs/phone-check/ and docs/questions/
		# are well formed, phone-check ids unique (also against docs/PHONE-CHECK.md), the fold works (no map; CI too).
		prlists)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/pr_lists.py --check > $logs/prlists.log 2>&1
			code=$?
			if (( code == 0 )); then
				python3 -I $ROOT/tools/pr_lists.py --selftest >> $logs/prlists.log 2>&1
				code=$?
			fi
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "prlists" $secs "pr_lists: OK" ;;
				*) row FAIL "prlists" $secs "$(grep -m1 -E '^pr_lists( selftest)?:' $logs/prlists.log) ($logs/prlists.log)" ;;
			esac ;;
		# Phone bench floor (iPhone 11 slowdown, 2026-12-06): the selftest everywhere; on the Mac
		# the newest device bench log (build/device/*/*.log, tools/device_run.sh --bench) against
		# its phone's floor in tools/phone_bench.json. Nothing compared the phone with itself before,
		# so its Auto bench fell from 60 to 35 fps over five weeks unseen.
		phonebench)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_phone_bench.py --selftest > $logs/phonebench.log 2>&1
			code=$?
			if (( code == 0 )); then
				python3 -I $ROOT/tools/check_phone_bench.py --latest >> $logs/phonebench.log 2>&1
				code=$?
			fi
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "phonebench" $secs "$(grep '^check_phone_bench:' $logs/phonebench.log | tail -1)" ;;
				*) row FAIL "phonebench" $secs "$(grep -m1 -E '^(FAIL|check_phone_bench:.*(problems|under))' $logs/phonebench.log) ($logs/phonebench.log)" ;;
			esac ;;
		# Block eaves (2026-11-19): street_blocks/index.json's `eaves`, the walls' tops a kept LoD2
		# roof is lifted to (map_builder _lift_block_roof), match the block models (no map).
		blockeaves)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/block_eaves.py --check > $logs/blockeaves.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "blockeaves" $secs "block_eaves: OK" ;;
				*) row FAIL "blockeaves" $secs "$(grep -m1 '^block_eaves:' $logs/blockeaves.log) ($logs/blockeaves.log)" ;;
			esac ;;
		# Sector weight ratchet (architecture audit PR-E, 2026-11-30): each prebuilt sector's nodes,
		# pieces and bytes (game/map/sectors/weights.json, written by bake_city.gd) against
		# tools/sector_weight.json; a sector over +10 % fails, a lighter one is a note to record.
		sectorweight)
			t0=$EPOCHREALTIME
			if skip_prebuilt "sector weight"; then continue; fi
			python3 -I $ROOT/tools/check_sector_weight.py > $logs/sectorweight.log 2>&1
			code=$?
			if (( code == 0 )); then
				python3 -I $ROOT/tools/check_sector_weight.py --selftest >> $logs/sectorweight.log 2>&1
				code=$?
			fi
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_sector_weight counts:' $logs/sectorweight.log)
			counts=${counts#check_sector_weight counts: }
			case $code in
				0) if grep -q '^note:' $logs/sectorweight.log; then
						row WARN "sector weight" $secs "$(grep -m1 '^check_sector_weight:' $logs/sectorweight.log) · ${counts[1,120]}"
					else
						row PASS "sector weight" $secs "check_sector_weight: OK · ${counts[1,120]}"
					fi ;;
				*) row FAIL "sector weight" $secs "$(grep -m1 -E '^check_sector_weight( selftest)?:' $logs/sectorweight.log) ($logs/sectorweight.log)" ;;
			esac ;;
		# Reference-photo store (2026-11-13): tools/refs_store.py builds a fake store, inventory and repo
		# in a temp dir and exercises index, gaps, pull, push, aliases and conflicts (no map, no photos).
		refs-store)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/refs_store.py --selftest > $logs/refs-store.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "refs-store" $secs "refs_store: OK" ;;
				*) row FAIL "refs-store" $secs "$(grep -m1 '^refs_store:' $logs/refs-store.log) ($logs/refs-store.log)" ;;
			esac ;;
		# Still-shot reels (F 2026-12-24, a bus on a street without buses): which vehicles may use each street
		# of the picture, one-ways and sides (tools/reel_traffic.py, the cards in tools/reel_streets/).
		reeltraffic)
			t0=$EPOCHREALTIME
			{ python3 -I $ROOT/tools/reel_traffic.py --selftest && python3 -I $ROOT/tools/reel_traffic.py; } > $logs/reeltraffic.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "reel traffic" $secs "reel_traffic: OK" ;;
				*) row FAIL "reel traffic" $secs "$(grep -m1 -vE 'selftest OK' $logs/reeltraffic.log) ($logs/reeltraffic.log)" ;;
			esac ;;
		# The gate before F sees a reel (2026-12-26): its own test, with a car that is taken away in the picture.
		reelcheck)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/reel_check.py --selftest > $logs/reelcheck.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "reel check" $secs "reel_check: OK" ;;
				*) row FAIL "reel check" $secs "$(tail -1 $logs/reelcheck.log) ($logs/reelcheck.log)" ;;
			esac ;;
		# Map north (2026-10-31): nothing of the map where the map isn't (its bounds without the
		# corner left `outside`), every sector on the map (tools/check_outline.py O1-O5; O6, dead
		# ends on the extension's edge, reported).
		outline)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_outline.py > $logs/outline.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_outline counts:' $logs/outline.log)
			counts=${counts#check_outline counts: }
			case $code in
				0) row PASS "outline" $secs "check_outline: OK · $counts" ;;
				*) row FAIL "outline" $secs "$(grep -m1 '^check_outline:' $logs/outline.log | tail -1) · $counts ($logs/outline.log)" ;;
			esac ;;
		# Content POIs (2026-10-31): the street pois of tools/bake_street_pois.py (corner shops, metro
		# entrances, bike docks, the Leżaks and their zones): Q1-Q6 of tools/check_pois.py over the whole
		# map (no scooter on a carriageway, crossing or kerb ramp, in anything solid, off the map; ~4 s).
		pois)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_pois.py > $logs/pois.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_pois counts:' $logs/pois.log)
			counts=${counts#check_pois counts: }
			case $code in
				0) row PASS "pois" $secs "check_pois: OK · $counts" ;;
				*) row FAIL "pois" $secs "$(grep '^check_pois: ' $logs/pois.log | tail -1) · $counts ($logs/pois.log)" ;;
			esac ;;
		# Chain stores (chain-shops plan PR 1, 2026-12-20): tools/chain_stores.py check: every store of the
		# chains built into the city has one row of game/data/chain_stores.json (placed or skipped with a
		# reason), typed unique ids, fronts on their host's outline facing out, no two overlapping (~2 s).
		chainstores)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/chain_stores.py check > $logs/chainstores.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "chainstores" $secs "$(grep '^chain_stores: ' $logs/chainstores.log | head -1)" ;;
				*) row FAIL "chainstores" $secs "$(grep '^chain_stores: ' $logs/chainstores.log | tail -1) ($logs/chainstores.log)" ;;
			esac ;;
		streetdetails)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_street_details.py > $logs/streetdetails.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_street_details counts:' $logs/streetdetails.log)
			counts=${counts#check_street_details counts: }
			case $code in
				0) row PASS "streetdetails" $secs "check_street_details: OK · $counts" ;;
				*) row FAIL "streetdetails" $secs "$(grep '^check_street_details: ' $logs/streetdetails.log | tail -1) · $counts ($logs/streetdetails.log)" ;;
			esac ;;
		# The kit's emitted footprints, baked evidence and any surveyed wall backing.
		# Build its normal Places batches with the switch on and off to check draws and memory.
		streetkit)
			check streetkit '^check_street_kit:' --script res://tools/check_street_kit.gd --quit-after 3600 -- --nosave ;;
		portbridge)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/port_bridge.py --check > $logs/portbridge.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "portbridge" $secs "$(grep '^port_bridge: ' $logs/portbridge.log | tail -1)" ;;
				*) row FAIL "portbridge" $secs "$(grep '^port_bridge: ' $logs/portbridge.log | tail -2 | head -1) ($logs/portbridge.log)" ;;
			esac ;;
		varsolot)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/varso_lot.py --check > $logs/varsolot.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "varsolot" $secs "$(grep '^varso_lot: ' $logs/varsolot.log | tail -1)" ;;
				*) row FAIL "varsolot" $secs "$(grep '^varso_lot: ' $logs/varsolot.log | tail -1) ($logs/varsolot.log)" ;;
			esac ;;
		mdmground)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/mdm_ground.py --check > $logs/mdmground.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "mdmground" $secs "$(grep '^mdm_ground: ' $logs/mdmground.log | tail -1)" ;;
				*) row FAIL "mdmground" $secs "$(grep '^mdm_ground: ' $logs/mdmground.log | tail -1) ($logs/mdmground.log)" ;;
			esac ;;
		cyclehang)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/cycle_hang.py --check > $logs/cyclehang.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "cyclehang" $secs "$(grep '^cycle_hang: ' $logs/cyclehang.log | tail -1)" ;;
				*) row FAIL "cyclehang" $secs "$(grep '^cycle_hang: ' $logs/cyclehang.log | tail -1) ($logs/cyclehang.log)" ;;
			esac ;;
		centralnyramp)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/centralny_ramp.py --check > $logs/centralnyramp.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "centralnyramp" $secs "$(grep '^centralny_ramp: ' $logs/centralnyramp.log | tail -1)" ;;
				*) row FAIL "centralnyramp" $secs "$(grep '^centralny_ramp: ' $logs/centralnyramp.log | tail -1) ($logs/centralnyramp.log)" ;;
			esac ;;
		codexreview)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_codex_review.py > $logs/codexreview.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "codexreview" $secs "check_codex_review: OK" ;;
				*) row FAIL "codexreview" $secs "$(grep -m1 '^check_codex_review:' $logs/codexreview.log) ($logs/codexreview.log)" ;;
			esac ;;
		photofronts)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/photo_fronts_party.py --check > $logs/photofronts.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "photofronts" $secs "$(grep '^photo_fronts_party: ' $logs/photofronts.log | tail -1)" ;;
				*) row FAIL "photofronts" $secs "$(grep '^photo_fronts_party: ' $logs/photofronts.log | tail -1) ($logs/photofronts.log)" ;;
			esac ;;
		zamekramps)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/zamek_ramps.py --check > $logs/zamekramps.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "zamekramps" $secs "$(grep '^zamek_ramps: ' $logs/zamekramps.log | tail -1)" ;;
				*) row FAIL "zamekramps" $secs "$(grep '^zamek_ramps: ' $logs/zamekramps.log | tail -1) ($logs/zamekramps.log)" ;;
			esac ;;
		kladka)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/kladka.py --check > $logs/kladka.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "kladka" $secs "$(grep '^kladka: ' $logs/kladka.log | tail -1)" ;;
				*) row FAIL "kladka" $secs "$(grep '^kladka: ' $logs/kladka.log | tail -1) ($logs/kladka.log)" ;;
			esac ;;
		openpassages)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/open_passages.py --selftest > $logs/openpassages.log 2>&1 \
				&& python3 -I $ROOT/tools/open_passages.py --check >> $logs/openpassages.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "openpassages" $secs "$(grep '^open_passages: ' $logs/openpassages.log | tail -1)" ;;
				*) row FAIL "openpassages" $secs "$(grep '^open_passages' $logs/openpassages.log | tail -1) ($logs/openpassages.log)" ;;
			esac ;;
		limbridge)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/lim_bridge.py --check > $logs/limbridge.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "limbridge" $secs "$(grep '^lim_bridge: ' $logs/limbridge.log | tail -1)" ;;
				*) row FAIL "limbridge" $secs "$(grep '^lim_bridge: ' $logs/limbridge.log | tail -1) ($logs/limbridge.log)" ;;
			esac ;;
		defiladobelisk)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/defilad_obelisk.py --check > $logs/defiladobelisk.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "defiladobelisk" $secs "$(grep '^defilad_obelisk: ' $logs/defiladobelisk.log | tail -1)" ;;
				*) row FAIL "defiladobelisk" $secs "$(grep '^defilad_obelisk: ' $logs/defiladobelisk.log | tail -1) ($logs/defiladobelisk.log)" ;;
			esac ;;
		karowaroad)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/karowa_road.py --check > $logs/karowaroad.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "karowaroad" $secs "$(grep '^karowa_road: ' $logs/karowaroad.log | tail -1)" ;;
				*) row FAIL "karowaroad" $secs "$(grep '^karowa_road: ' $logs/karowaroad.log | tail -1) ($logs/karowaroad.log)" ;;
			esac ;;
		karowapark)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/karowa_park.py --check > $logs/karowapark.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "karowapark" $secs "$(grep '^karowa_park: ' $logs/karowapark.log | tail -1)" ;;
				*) row FAIL "karowapark" $secs "$(grep '^karowa_park: ' $logs/karowapark.log | tail -1) ($logs/karowapark.log)" ;;
			esac ;;
		roadprofiles)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/road_profiles.py --check > $logs/roadprofiles.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "roadprofiles" $secs "$(grep '^road_profiles: ' $logs/roadprofiles.log | tail -1)" ;;
				*) row FAIL "roadprofiles" $secs "$(grep '^road_profiles: ' $logs/roadprofiles.log | tail -1) ($logs/roadprofiles.log)" ;;
			esac ;;
		railcovers)
			t0=$EPOCHREALTIME
			GODOT=$GODOT python3 -I $ROOT/tools/rail_covers.py --check > $logs/railcovers.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "railcovers" $secs "$(grep '^rail_covers: ' $logs/railcovers.log | tail -1)" ;;
				*) row FAIL "railcovers" $secs "$(grep '^rail_covers: ' $logs/railcovers.log | tail -1) ($logs/railcovers.log)" ;;
			esac ;;
		fixes)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/road_fixes.py --check > $logs/fixes.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "fixes" $secs "$(grep '^road_fixes: ' $logs/fixes.log | tail -1)" ;;
				*) row FAIL "fixes" $secs "$(grep '^road_fixes: ' $logs/fixes.log | tail -1) ($logs/fixes.log)" ;;
			esac ;;
		roadtruth)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/road_truth.py --check > $logs/roadtruth.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "roadtruth" $secs "$(grep '^road_truth counts: ' $logs/roadtruth.log | tail -1)" ;;
				*) row FAIL "roadtruth" $secs "$(grep '^road_truth: ' $logs/roadtruth.log | tail -1) ($logs/roadtruth.log)" ;;
			esac ;;
		smooth)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/road_smooth.py --check > $logs/smooth.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "smooth" $secs "$(grep '^road_smooth: ' $logs/smooth.log | tail -1)" ;;
				*) row FAIL "smooth" $secs "$(grep '^road_smooth: ' $logs/smooth.log | tail -1) ($logs/smooth.log)" ;;
			esac ;;
		lanechanges)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/lane_changes.py --check > $logs/lanechanges.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "lanechanges" $secs "$(grep '^lane_changes: ' $logs/lanechanges.log | tail -1)" ;;
				*) row FAIL "lanechanges" $secs "$(grep '^lane_changes: ' $logs/lanechanges.log | tail -1) ($logs/lanechanges.log)" ;;
			esac ;;
		tapers)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/lane_tapers.py --check > $logs/tapers.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "tapers" $secs "$(grep '^lane_tapers: ' $logs/tapers.log | tail -1)" ;;
				*) row FAIL "tapers" $secs "$(grep '^lane_tapers: ' $logs/tapers.log | tail -1) ($logs/tapers.log)" ;;
			esac ;;
		busroutes)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/bake_bus_routes.py --check > $logs/busroutes.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "busroutes" $secs "$(grep '^bus routes: ' $logs/busroutes.log | tail -1)" ;;
				*) row FAIL "busroutes" $secs "$(grep '^bus routes: ' $logs/busroutes.log | tail -1) ($logs/busroutes.log)" ;;
			esac ;;
		roadlayers)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/road_layers.py --check > $logs/roadlayers.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "roadlayers" $secs "$(grep '^road_layers: ' $logs/roadlayers.log | tail -1)" ;;
				*) row FAIL "roadlayers" $secs "$(grep '^road_layers: ' $logs/roadlayers.log | tail -1) ($logs/roadlayers.log)" ;;
			esac ;;
		lanelines)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/lane_lines.py --check > $logs/lanelines.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "lanelines" $secs "$(grep '^lane_lines: ' $logs/lanelines.log | tail -1)" ;;
				*) row FAIL "lanelines" $secs "$(grep '^lane_lines: ' $logs/lanelines.log | tail -1) ($logs/lanelines.log)" ;;
			esac ;;
		heights)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/building_heights.py --check > $logs/heights.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "heights" $secs "$(grep '^building_heights: ' $logs/heights.log | tail -1)" ;;
				*) row FAIL "heights" $secs "$(grep '^building_heights: ' $logs/heights.log | tail -1) ($logs/heights.log)" ;;
			esac ;;
		tramstops)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/tram_stops.py --check > $logs/tramstops.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "tramstops" $secs "$(grep '^tramstops: ' $logs/tramstops.log | tail -1)" ;;
				*) row FAIL "tramstops" $secs "$(grep '^tramstops: ' $logs/tramstops.log | head -1) ($logs/tramstops.log)" ;;
			esac ;;
		barriergates)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/barrier_gates.py --selftest > $logs/barriergates.log 2>&1 && \
				python3 -I $ROOT/tools/barrier_gates.py --check >> $logs/barriergates.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "barriergates" $secs "$(grep '^barrier_gates: [0-9]' $logs/barriergates.log | tail -1)" ;;
				*) row FAIL "barriergates" $secs "$(grep -m1 'FAIL' $logs/barriergates.log) ($logs/barriergates.log)" ;;
			esac ;;
		barriertiers)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/barrier_tiers.py --check > $logs/barriertiers.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "barriertiers" $secs "$(grep '^barrier_tiers: ' $logs/barriertiers.log | tail -1)" ;;
				*) row FAIL "barriertiers" $secs "$(grep '^barrier_tiers: ' $logs/barriertiers.log | tail -1) ($logs/barriertiers.log)" ;;
			esac ;;
		# Powiśle's bollards still fit its roads and zebras (tools/bake_powisle_bollards.py).
		powislebollards)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/bake_powisle_bollards.py --check > $logs/powislebollards.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "powislebollards" $secs "$(grep '^powisle_bollards: OK' $logs/powislebollards.log | tail -1)" ;;
				*) row FAIL "powislebollards" $secs "$(grep -m1 'powisle_bollards' $logs/powislebollards.log) ($logs/powislebollards.log)" ;;
			esac ;;
		graftgraph)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/graft_graph.py --selftest > $logs/graftgraph.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "graftgraph" $secs "$(grep '^graft_graph selftest' $logs/graftgraph.log | tail -1)" ;;
				*) row FAIL "graftgraph" $secs "$(grep -m1 'FAIL' $logs/graftgraph.log) ($logs/graftgraph.log)" ;;
			esac ;;
		objecttypes)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/object_types.py --selftest > $logs/objecttypes.log 2>&1 && \
				python3 -I $ROOT/tools/barrier_tiers.py --selftest >> $logs/objecttypes.log 2>&1 && \
				python3 -I $ROOT/tools/fence_pass.py --selftest >> $logs/objecttypes.log 2>&1 && \
				python3 -I $ROOT/tools/fence_pass.py --check >> $logs/objecttypes.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "objecttypes" $secs "$(grep -E '^(object_types selftest|barrier_tiers|fence_pass): ' $logs/objecttypes.log | paste -sd ' ' -)" ;;
				*) row FAIL "objecttypes" $secs "$(tail -2 $logs/objecttypes.log | tr '\n' ' ') ($logs/objecttypes.log)" ;;
			esac ;;
		objects)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/object_fixes.py --check > $logs/objects.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "objects" $secs "$(grep '^object_fixes: ' $logs/objects.log | tail -1)" ;;
				*) row FAIL "objects" $secs "$(grep '^object_fixes: ' $logs/objects.log | tail -1) ($logs/objects.log)" ;;
			esac ;;
		parkedthin)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/parked_thin.py --check > $logs/parkedthin.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "parkedthin" $secs "$(grep '^parked_thin: ' $logs/parkedthin.log | tail -1)" ;;
				*) row FAIL "parkedthin" $secs "$(grep '^parked_thin: ' $logs/parkedthin.log | tail -1) ($logs/parkedthin.log)" ;;
			esac ;;
		footroad)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_foot_on_road.py > $logs/footroad.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "footroad" $secs "$(grep '^check_foot_on_road: ' $logs/footroad.log | tail -1)" ;;
				*) row FAIL "footroad" $secs "$(grep '^check_foot_on_road: ' $logs/footroad.log | tail -1) ($logs/footroad.log)" ;;
			esac ;;
		cornerrules)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/corner_rules_test.py > $logs/cornerrules.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "cornerrules" $secs "$(grep '^corner_rules: ' $logs/cornerrules.log | tail -1)" ;;
				*) row FAIL "cornerrules" $secs "$(tail -2 $logs/cornerrules.log | tr '\n' ' ') ($logs/cornerrules.log)" ;;
			esac ;;
		graftproof)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/graft_proof.py --selftest > $logs/graftproof.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "graftproof" $secs "$(grep '^graft_proof selftest: ' $logs/graftproof.log | tail -1)" ;;
				*) row FAIL "graftproof" $secs "$(grep -E 'MISSED|FAILS|selftest' $logs/graftproof.log | tr '\n' ' ') ($logs/graftproof.log)" ;;
			esac ;;
		yardfinder)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/yard_finder.py --selftest > $logs/yardfinder.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "yardfinder" $secs "$(grep '^yard_finder selftest: ' $logs/yardfinder.log | tail -1)" ;;
				*) row FAIL "yardfinder" $secs "$(tail -2 $logs/yardfinder.log | tr '\n' ' ') ($logs/yardfinder.log)" ;;
			esac ;;
		postpasses)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_post_passes.py > $logs/postpasses.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "postpasses" $secs "$(grep '^check_post_passes: ' $logs/postpasses.log | tail -1)" ;;
				*) row FAIL "postpasses" $secs "$(grep -v '^ ' $logs/postpasses.log | tail -2 | tr '\n' ' ') ($logs/postpasses.log)" ;;
			esac ;;
		signalbindings)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/signal_bindings.py --selftest > $logs/signalbindings.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "signalbindings" $secs "$(tail -1 $logs/signalbindings.log)" ;;
				*) row FAIL "signalbindings" $secs "$(tail -1 $logs/signalbindings.log) ($logs/signalbindings.log)" ;;
			esac ;;
		stairs)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/stairs.py --check > $logs/stairs.log 2>&1 && \
				python3 -I $ROOT/tools/barrier_tags.py --check >> $logs/stairs.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "stairs" $secs "$(grep '^stairs: ' $logs/stairs.log | tail -1) · $(grep '^barrier_tags: ' $logs/stairs.log | tail -1)" ;;
				*) row FAIL "stairs" $secs "$(grep '^stairs: ' $logs/stairs.log | tail -1) ($logs/stairs.log)" ;;
			esac ;;
		streetpass)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/street_pass.py --check > $logs/streetpass.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "streetpass" $secs "$(grep '^street_pass: ' $logs/streetpass.log | tail -1)" ;;
				*) row FAIL "streetpass" $secs "$(grep '^street_pass: ' $logs/streetpass.log | tail -1) ($logs/streetpass.log)" ;;
			esac ;;
		design)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/road_design.py --check-all > $logs/design.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "design" $secs "$(grep '^road_design: ' $logs/design.log | tail -1)" ;;
				*) row FAIL "design" $secs "$(grep '^road_design: ' $logs/design.log | tail -1) ($logs/design.log)" ;;
			esac ;;
		models)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/model_library.py --check > $logs/models.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^model_library counts:' $logs/models.log)
			counts=${counts#model_library counts: }
			case $code in
				0) row PASS "models" $secs "model_library: OK · $counts" ;;
				*) row FAIL "models" $secs "$(grep '^model_library: ' $logs/models.log | tail -1) ($logs/models.log)" ;;
			esac ;;
		parkdetails)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_park_details.py > $logs/parkdetails.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "parkdetails" $secs "$(tail -1 $logs/parkdetails.log)" ;;
				*) row FAIL "parkdetails" $secs "$(tail -1 $logs/parkdetails.log) ($logs/parkdetails.log)" ;;
			esac ;;
		parkmesh) check parkmesh '^park_details:' --script res://tools/check_park_details.gd ;;
		overrides) check overrides '^check_object_overrides:' --script res://tools/check_object_overrides.gd ;;
		barrierrules) check barrierrules '^check_barrier_rules:' --script res://tools/check_barrier_rules.gd ;;
		barrierlook) check barrierlook '^check_barrier_look:' --script res://tools/check_barrier_look.gd ;;
		streetads) check streetads '^check_street_ads:' --script res://tools/check_street_ads.gd ;;
		barrierpaths) skip_prebuilt barrierpaths || check barrierpaths '^check_barrier_look:' --script res://tools/check_barrier_look.gd -- --paths ;;
		panelrule) check panelrule '^check_panel_rule:' --script res://tools/check_panel_rule.gd ;;
		monuments)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_monuments.py > $logs/monuments.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "monuments" $secs "$(tail -1 $logs/monuments.log)" ;;
				*) row FAIL "monuments" $secs "$(tail -1 $logs/monuments.log) ($logs/monuments.log)" ;;
			esac ;;
		monumentmesh) check monumentmesh '^monuments:' --script res://tools/check_monuments.gd ;;
		tarasyscreen) check tarasyscreen '^tarasy_screen:' --script res://tools/check_tarasy_screen.gd ;;
		fountainshow) check fountainshow '^check_fountain_show:' --script res://tools/check_fountain_show.gd ;;
		spiremotion) check spiremotion '^spire_motion:' --script res://tools/check_spire_motion.gd ;;
		stops)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_stops.py > $logs/stops.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_stops counts:' $logs/stops.log)
			counts=${counts#check_stops counts: }
			case $code in
				0) row PASS "stops" $secs "check_stops: OK · $counts" ;;
				*) row FAIL "stops" $secs "$(grep '^check_stops: ' $logs/stops.log | tail -1) · $counts ($logs/stops.log)" ;;
			esac ;;
		streetmesh) check streetmesh '^street_details:' --script res://tools/check_street_details.gd ;;
		ratuszhub) check ratuszhub '^ratusz_hub:' --script res://tools/check_ratusz_hub.gd ;;
		# The facade kit's ratchet (2026-11-13): no new private window, balcony, ledge, cornice,
		# pediment or column helper in landmarks.gd, and the kit's parts and palette match
		# docs/design/facade-kit.md (tools/check_facade_kit.py; no map, ~0.1 s).
		facadekit)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_facade_kit.py > $logs/facadekit.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_facade_kit counts:' $logs/facadekit.log)
			counts=${counts#check_facade_kit counts: }
			case $code in
				0) row PASS "facadekit" $secs "check_facade_kit: OK · $counts" ;;
				*) row FAIL "facadekit" $secs "$(grep '^check_facade_kit: ' $logs/facadekit.log | tail -1) · $counts ($logs/facadekit.log)" ;;
			esac ;;
		# The UI kit's ratchet (2026-11-19, docs/design/ui-kit.md): the UI scripts' own colour literals
		# only fall, and the kit keeps the tokens the doc names (tools/check_ui_kit.py; no map, ~0.1 s).
		uikit)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_ui_kit.py > $logs/uikit.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_ui_kit counts:' $logs/uikit.log)
			counts=${counts#check_ui_kit counts: }
			case $code in
				0) row PASS "uikit" $secs "check_ui_kit: OK · $counts" ;;
				*) row FAIL "uikit" $secs "$(grep '^check_ui_kit: ' $logs/uikit.log | tail -1) · $counts ($logs/uikit.log)" ;;
			esac ;;
		# The prebuilt city's inputs (2026-12-01): bake_city.gd's reach is all listed (~0.2 s, no map).
		cityinputs)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_map_data.py --inputs > $logs/cityinputs.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "cityinputs" $secs "$(grep -m1 '^check_map_data: OK' $logs/cityinputs.log)" ;;
				*) row FAIL "cityinputs" $secs "$(grep -m1 '^check_map_data: FAIL' $logs/cityinputs.log | cut -c1-200) ($logs/cityinputs.log)" ;;
			esac ;;
		# Photo-ground pilot: protected geometry, inner rings and held-out precision.
		groundclasses)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_ground_classes.py --selftest > $logs/groundclasses.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "groundclasses" $secs "$(grep -m1 '^check_ground_classes: OK' $logs/groundclasses.log)" ;;
				*) row FAIL "groundclasses" $secs "$(grep -m1 '^check_ground_classes: FAIL' $logs/groundclasses.log | cut -c1-200) ($logs/groundclasses.log)" ;;
			esac ;;
		# The empty ground (F, 2026-12-03): bare ground (layer -1) is grey pavement, not the old flat
		# beige, near and far alike, wet in the rain (tools/check_ground.py; ~0.1 s).
		groundlook)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_ground.py --selftest > $logs/groundlook.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "groundlook" $secs "check_ground: OK" ;;
				*) row FAIL "groundlook" $secs "$(grep -m1 'check_ground: FAIL\|Error' $logs/groundlook.log | cut -c1-200) ($logs/groundlook.log)" ;;
			esac ;;
		# Landmark specs (LANDMARKS 0.4): every docs/landmarks/specs/*.md has all eight sections, a
		# detail level, a triangle budget and a filled parts table (tools/check_spec.py; ~0.1 s).
		spec)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_spec.py --selftest > $logs/spec.log 2>&1 && python3 -I $ROOT/tools/check_spec.py >> $logs/spec.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_spec counts:' $logs/spec.log)
			counts=${counts#check_spec counts: }
			case $code in
				0) row PASS "spec" $secs "check_spec: OK · $counts" ;;
				*) row FAIL "spec" $secs "$(grep '^check_spec: ' $logs/spec.log | tail -1) · $counts ($logs/spec.log)" ;;
			esac ;;
		# Map north: the LoD2 models and the OSM blocks never both (L1), never neither (L2), at most
		# the counts recorded in tools/check_lod2.py (not in --quick: ~35 s; needs lod2.json).
		lod2)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_lod2.py --quiet > $logs/lod2.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_lod2 counts:' $logs/lod2.log)
			counts=${counts#check_lod2 counts: }
			case $code in
				0) row PASS "lod2" $secs "$(grep -m1 -E '^check_lod2: (OK|no )' $logs/lod2.log) · $counts" ;;
				*) row FAIL "lod2" $secs "$(grep -m1 '^check_lod2: ' $logs/lod2.log | tail -1) · $counts ($logs/lod2.log)" ;;
			esac ;;
		# Courtyards (2026-11-03): game/data/courts.json is what tools/bake_courts.py makes from
		# today's lod2.bin and centrum.json (the courts landmarks.gd cuts out of its models; ~75 s).
		courts)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/bake_courts.py --check > $logs/courts.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "courts" $secs "$(grep -m1 '^courts: ' $logs/courts.log)" ;;
				*) row FAIL "courts" $secs "$(grep -m1 '^courts: ' $logs/courts.log) ($logs/courts.log)" ;;
			esac ;;
		# Loop 3b-2: the bare ground poking through the areas laid on it (water, grass, plazas, sand).
		drape) check drape '^check_drape:' --script res://tools/check_drape.gd ;;
		# Loop 3d-2a: the ground left out under the layers that cover it, no holes, on the heights.
		ground) STEP_LIMIT=$(( STEP_LIMIT > 1500 ? STEP_LIMIT : 1500 )) check ground '^check_ground:' --script res://tools/check_ground.gd ;;
		# Empty ground PR 2: the baked grid, bare-ground coverage and large surface parking lots.
		groundmix)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_ground_mix.py > $logs/groundmix.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_ground_mix counts:' $logs/groundmix.log)
			case $code in
				0) row PASS groundmix $secs "${counts#check_ground_mix counts: }" ;;
				*) row FAIL groundmix $secs "$(grep -m1 '^check_ground_mix: FAIL' $logs/groundmix.log) ($logs/groundmix.log)" ;;
			esac ;;
		groundmix-slice) check groundmix-slice '^check_ground_mix:' --script res://tools/check_ground_mix.gd ;;
		# Empty ground PR 3: the OSM lots left after overlap checks, and the cars in their bays.
		lots)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_lots.py > $logs/lots.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_lots counts:' $logs/lots.log)
			case $code in
				0) row PASS lots $secs "${counts#check_lots counts: }" ;;
				*) row FAIL lots $secs "$(grep -m1 '^check_lots: FAIL' $logs/lots.log) ($logs/lots.log)" ;;
			esac ;;
		treepaths)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_tree_paths.py > $logs/treepaths.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			counts=$(grep -m1 '^check_tree_paths counts:' $logs/treepaths.log)
			case $code in
				0) row PASS treepaths $secs "${counts#check_tree_paths counts: }" ;;
				*) row FAIL treepaths $secs "$(grep -m1 '^check_tree_paths: FAIL' $logs/treepaths.log) ($logs/treepaths.log)" ;;
			esac ;;
		# Loop 3b: every lane for a car and a bus against the colliders; the autopilot over the
		# bridges and tunnels (height jumps). The runtime city (the prebuilt one: --prebuilt).
		drive) check drive '^check_drive:' --script res://tools/check_drive.gd ;;
		drive-prebuilt) skip_prebuilt drive-prebuilt || check drive-prebuilt '^check_drive:' --script res://tools/check_drive.gd -- --prebuilt ;;
		# The city objects plan, step 3 (docs/design/drivable-city-build.md item 1): route set A (~99 km)
		# driven by the sloppy driver on the prebuilt city with its contact log, then the drive report
		# (tools/drive_report.py: contacts per km by class, dead stops, unsticks, tows, the ten worst
		# streets). It gates nothing yet (item 10 makes it a ratchet on tools/drive_baseline.json):
		# PASS when the drive and the report ran and no contact lacks a class (~3 min).
		drivelog)
			skip_prebuilt drivelog && continue
			t0=$EPOCHREALTIME
			( cd $GAME && limited $STEP_LIMIT $GODOT --headless --path . --fixed-fps 60 --script res://tools/check_lane_drive.gd \
				-- --prebuilt --set=A --driver=sloppy --soft --contacts=$logs/drivelog.tsv ) > $logs/drivelog.log 2>&1
			code=$?
			python3 -I $ROOT/tools/drive_report.py "sloppy=$logs/drivelog.tsv" >> $logs/drivelog.log 2>&1
			rep=$?
			(( code == 0 )) && code=$rep
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			np=$(problems $logs/drivelog.log | wc -l | tr -d ' ')
			counts=$(grep -m1 '^== sloppy:' $logs/drivelog.log)
			counts=${${counts#== sloppy: }[1,160]}
			if (( code == 142 )); then
				row FAIL drivelog $secs "stopped after ${STEP_LIMIT}s: $logs/drivelog.log"
			elif (( code == 0 && np == 0 )) && grep -q '^check_lane_drive: OK' $logs/drivelog.log && grep -q ', 0 unknown)$' $logs/drivelog.log; then
				row PASS drivelog $secs "$counts"
			else
				row FAIL drivelog $secs "exit $code, $np error/warning lines: $(problems $logs/drivelog.log | head -1 | cut -c1-120) ($logs/drivelog.log)"
			fi ;;
		# PT bug log (docs/PLAYTEST.md): the real car through the spots a playtest found it stopping
		# dead (PT-1: Marszałkowska's Centrum tram stop); the sectors round them, both city paths.
		# The city objects plan, step 1: every collider face has its solid class (solidity.gd), the same
		# faces per class in the runtime and prebuilt sectors, every city body classed.
		solids) skip_prebuilt solids || check solids '^solids:' --script res://tools/check_solids.gd ;;
		colliders) check colliders '^check_colliders:' --script res://tools/check_colliders.gd ;;
		# Kind T (a drawn wall a car drives through) over the whole map, in quarters: `colliders` has it for
		# its own sectors only.
		through-1) check through-1 '^check_colliders:' --script res://tools/check_colliders.gd -- --through --part=1/4 ;;
		through-2) check through-2 '^check_colliders:' --script res://tools/check_colliders.gd -- --through --part=2/4 ;;
		through-3) check through-3 '^check_colliders:' --script res://tools/check_colliders.gd -- --through --part=3/4 ;;
		through-4) check through-4 '^check_colliders:' --script res://tools/check_colliders.gd -- --through --part=4/4 ;;
		# PT-82: no two OpenStreetMap building faces in one plane (the flicker by Kemal's): a stepped
		# block by hand, then eight sectors built on the runtime path (~1 min; `-- --all` ~10 min).
		cityzfight) check cityzfight '^check_city_zfight:' --script res://tools/check_city_zfight.gd ;;
		railnet) check railnet '^check_rail_network: ' --script res://tools/check_rail_network.gd ;;
		centralnataxis) skip_prebuilt centralnataxis || check centralnataxis '^check_centralna_taxis:' --script res://tools/check_centralna_taxis.gd ;;
		# Roadside posts: sweep, restoration, six-body pool, city rows and physics timing.
		roadposts) check roadposts '^check_road_posts:' --quit-after 18000 --script res://tools/check_road_posts.gd -- --nosave ;;
		# No tree in a house: every drawn crown and trunk against the built sectors' walls (~2.5 min).
		proproom) skip_prebuilt proproom || check proproom '^check_prop_room:' --quit-after 60000 --script res://tools/check_prop_room.gd -- --nosave ;;
		treeroom) skip_prebuilt treeroom || check treeroom '^check_tree_room:' --quit-after 60000 --script res://tools/check_tree_room.gd -- --nosave ;;
		softthings) skip_prebuilt softthings || check softthings '^check_soft_things:' --script res://tools/check_soft_things.gd ;;
		panelstates) check panelstates '^check_panel_states:' --script res://tools/check_panel_states.gd ;;
		deckxray) check deckxray '^check_deck_xray:' --script res://tools/check_deck_xray.gd ;;
		tunnelcut) check tunnelcut '^check_tunnel_cut:' --script res://tools/check_tunnel_cut.gd ;;
		# F (2026-12-03, by Varso): the WKD's slot down in its cutting with walls and two mouths, the
		# street and the car park round it at their height, the slot's OSM fences off its floor.
		railcut) check railcut '^check_rail_cut:' --script res://tools/check_rail_cut.gd ;;
		# F (2026-12-11, the Bella Wiślana deck "hangs straight down into the water"): the waterfront
		# railings stand on a quay's flat top, not half way down the grid's slope (SUNKEN `raise`).
		quaywalls) check quaywalls '^check_quay_walls:' --script res://tools/check_quay_walls.gd ;;
		# F (2026-12-20, Kino Muranów "the cinema doors are buried"): a site's own floors put the ground at its
		# doors' sill with no mound or step at their edges, and the site alone builds the flights it claims.
		floorlevel) check floorlevel '^check_floor_level:' --script res://tools/check_floor_level.gd ;;
		# Wall dress must still sit against its surveyed backing and fit the city's triangle budget.
		blankwalls) skip_prebuilt blankwalls || check blankwalls '^check_blank_walls:' --quit-after 600 --script res://tools/check_blank_walls.gd -- --nosave ;;
		siteground) check siteground '^check_site_ground:' --script res://tools/check_site_ground.gd ;;
		# Entrance finder regression fixtures, independent of current city defects and map assets.
		entrances) check entrances '^check_entrances:' --script res://tools/check_entrances.gd --quit-after 120 -- --nosave --gate ;;
		lanedrive) check lanedrive '^check_lane_drive:' --fixed-fps 60 --quit-after 200000 --script res://tools/check_lane_drive.gd -- --nosave ;;
		lanedrive-grounded) check lanedrive-grounded '^check_lane_drive:' --fixed-fps 60 --script res://tools/check_lane_drive.gd -- --handling=grounded ;;
		stuckspots) check stuckspots '^check_stuck_spots:' --fixed-fps 60 --script res://tools/check_stuck_spots.gd ;;
		stuckspots-prebuilt) skip_prebuilt stuckspots-prebuilt || check stuckspots-prebuilt '^check_stuck_spots:' --fixed-fps 60 --script res://tools/check_stuck_spots.gd -- --prebuilt ;;
		oldtowndrive) check oldtowndrive '^check_old_town_drive:' --fixed-fps 60 --script res://tools/check_old_town_drive.gd ;;
		finite) check finite '^check_finite:' --fixed-fps 60 --script res://tools/check_finite.gd ;;
		heightthreads) check heightthreads '^check_height_threads:' --script res://tools/check_height_threads.gd ;;
		walk)
			check walk-selftest '^check_walk:' --script res://tools/check_walk.gd -- --path=runtime --plant-gap
			if (( no_prebuilt )) || [[ ! -f $GAME/map/index.res ]]; then
				check walk '^check_walk:' --script res://tools/check_walk.gd -- --path=runtime
			else
				check walk '^check_walk:' --script res://tools/check_walk.gd
			fi ;;
		workerbuild) check workerbuild '^check_worker_build:' --script res://tools/check_worker_build.gd ;;
		chainbuild) check chainbuild '^check_chain_stores:' --quit-after 60000 --script res://tools/check_chain_stores.gd -- --nosave ;;
		steering) check steering 'check_steering:' --fixed-fps 60 --script res://tools/check_steering.gd ;;
		colliderules) check colliderules '^check_collide_rules:' --fixed-fps 60 --script res://tools/check_collide_rules.gd ;;
		stats) check stats '^check_stats:' --script res://tools/check_stats.gd ;;
		laneassist) check laneassist '^check_lane_assist:' --fixed-fps 60 --script res://tools/check_lane_assist.gd ;;
		# G14's "later" (2026-11-03): trying to drive and going nowhere for 8 s offers the tow.
		stuckoffer) check stuckoffer '^check_stuck_offer:' --fixed-fps 60 --script res://tools/check_stuck_offer.gd ;;
		# The quest stop assist: the car brakes itself into a quest's ring and holds for the hold.
		handling) check handling '^check_handling:' --fixed-fps 60 --script res://tools/check_handling.gd ;;
		grounded) check grounded '^check_grounded:' --fixed-fps 60 --script res://tools/check_grounded.gd ;;
		startcircle) check startcircle '^start_circle:' --script res://tools/check_start_circle.gd ;;
		stopassist) check stopassist '^check_stop_assist:' --fixed-fps 60 --script res://tools/check_stop_assist.gd ;;
		# G12: the car and heli quest lines (quest_lines.gd) and G10's START RIDE reach.
		questlines) check questlines '^check_quest_lines:' --script res://tools/check_quest_lines.gd ;;
		# 2026-11-17 (F's QUESTS screen): the tabs and items quest_book.gd builds from the facts, the
		# words of every key, the icons and the beta card's tiles (pure, no map, ~1 s).
		questbook) check questbook '^check_quest_book:' --script res://tools/check_quest_book.gd ;;
		# 2026-11-26 (the phone with jobs): phone_rules.gd's apps, jobs and one card for made-up facts, the
		# words of every key, and phone_hub.gd's card (buttons of 44 pt, presses handed back; pure, ~1 s).
		phonehub) check phonehub '^check_phone_hub:' --script res://tools/check_phone_hub.gd ;;
		# Wątki (2026-11-07): the questlines' hours, starts, map badges, quest focus, the WĄTKI tab and
		# the friend walking up in person (story_quests.gd; no map, CI too).
		stories) check stories '^check_story_quests:' --script res://tools/check_story_quests.gd ;;
		settings) check settings '^settings:' --script res://tools/check_settings.gd ;;
		# DEMO 3j: no testing flags in a release build; the credits and licences page (no map; CI too).
		credits) check credits '^check_credits:' --script res://tools/check_credits.gd ;;
		# In-game feedback (feedback.gd, F 2026-11-21): the payload, the message and email checks (no map, no network; CI too).
		feedback) check feedback '^check_feedback:' --script res://tools/check_feedback.gd ;;
		# 2026-11-02: the language choice (lang.gd): one language on every screen, in Polish and in English.
		language) check language '^check_language:' --script res://tools/check_language.gd ;;
		# Loop G1: model id -> tier, the pixel image at the phones' sizes; the governor's rules.
		tiers) check tiers '^check_tiers:' --script res://tools/check_tiers.gd ;;
		trees) check trees '^check_trees:' --script res://tools/check_trees.gd ;;
		governor) check governor '^check_governor:' --script res://tools/check_governor.gd ;;
		# 2026-12-04 quality audit: Auto's step down saved, taken on resume and at a cold launch, manual kept.
		qualitykeep) check qualitykeep '^check_quality_keep:' --script res://tools/check_quality_keep.gd ;;
		# F 2026-11-15: the colour looks (grades.gd) against time_of_day.gd's base looks.
		grades) check grades '^check_grades:' --script res://tools/check_grades.gd ;;
		# 2026-11-08: the Adreno 6xx driver's shader size limit (gpu_quirks.gd); source only, CI too.
		# The night clock (night build plan 1, B4): the lit shares by the hour and the weekday, no window rule without it (no map; CI too).
		# F's night reel 2026-12-07: wet bridge decks, one deck decode, no puddles or mirrors under or on a deck (source only; CI too).
		decksurface) check decksurface '^check_deck_surface:' --script res://tools/check_deck_surface.gd ;;
		# F 2026-12-10: wet-night tail streaks on every car, not only the player's (source + mesh; CI too).
		tailstreaks) check tailstreaks '^check_tail_streaks:' --script res://tools/check_tail_streaks.gd ;;
		wetstreaks) check wetstreaks '^check_wet_streaks:' --script res://tools/check_wet_streaks.gd ;;
		# The street lenses' wheel water: dry, stop, sky, snow and road gates, caps and interpolated births.
		wheelspray) check wheelspray '^check_wheel_spray:' --quit-after 600 --script res://tools/check_wheel_spray.gd -- --nosave ;;
		# The two cabin panes: metre fit and opaque depth, timed rubber contact, dry and camera handoffs.
		windscreen) check windscreen '^check_windscreen:' --quit-after 60000 --script res://tools/check_windscreen.gd -- --nosave ;;
		# Both parts check their reel sites. The first part also runs the clock, kit and crown checks.
		nightkit1) check nightkit1 '^check_night_kit:' --quit-after 60000 --script res://tools/check_night_kit.gd -- --nosave --part=1/2 ;;
		nightkit2) check nightkit2 '^check_night_kit:' --quit-after 60000 --script res://tools/check_night_kit.gd -- --nosave --part=2/2 ;;
		# Night system audit PR 1 (docs/architecture/night.md): the night layers' copies of the clock's numbers agree with it, one writer of the globals, exceptions listed (no map; CI too).
		nightsync) check nightsync '^check_night_sync:' --script res://tools/check_night_sync.gd ;;
		shaderbudget) check shaderbudget '^check_shader_budget:' --script res://tools/check_shader_budget.gd ;;
		# The castle's street-level shot (2026-12-08): a material id decoded with int() comes through a flat varying, or a perspective camera speckles it (source only; CI too).
		shaderids)
			if python3 -I "$ROOT/tools/glass_profiles.py" --check; then
				check shaderids '^check_shader_ids:' --script res://tools/check_shader_ids.gd -- --selftest
			else
				row FAIL shaderids 0 "glass profile ledger or generated constants are stale"
			fi ;;
		heliview) check heliview '^check_heli_view:' --script res://tools/check_heli_view.gd ;;
		# Loop 2e: the HUD at phone size: 44 pt controls, 11 / 13 pt text, the safe area, no overlaps.
		hud) check hud '^check_hud:' --script res://tools/check_hud.gd ;;
		places) check places '^check_places:' --script res://tools/check_places.gd ;;
		# Pipeline review item 7 (2026-11-13): the place scripts and their owner (places.gd): budgets, own parts,
		# one mesh per sector, every place script in the table, no hand hook in main.gd, mesh defects (ratchet).
		placescripts) check placescripts '^check_place_scripts:' --script res://tools/check_place_scripts.gd ;;
		edge) check edge '^check_edge:' --script res://tools/check_edge.gd ;;
		# The edge roadworks (2026-11-02): every road leaving the map closed, traffic stopped there, solid.
		roadworks) check roadworks '^check_edge_roadworks:' --script res://tools/check_edge_roadworks.gd ;;
		laneworks) check laneworks '^check_lane_works:' --script res://tools/check_lane_works.gd -- --nosave ;;
		roadworks-prebuilt) skip_prebuilt roadworks-prebuilt || check roadworks-prebuilt '^check_edge_prebuilt:' --fixed-fps 60 --script res://tools/check_edge_prebuilt.gd ;;
		# Loop MW-6: the egg cards and their triggers; KASETA's then cards and ghosts.
		eggs) check eggs '^check_eggs:' --script res://tools/check_eggs.gd ;;
		# 2026-11-10: Plac Zamkowy's tourists and pigeons (plac_zamkowy_life.gd) on a stub map: builds, sleeps far away, flushes and lands (no map files; CI too).
		placzamkowy) check placzamkowy '^check_plac_zamkowy:' --script res://tools/check_plac_zamkowy.gd ;;
		tape) check tape '^check_tape:' --script res://tools/check_tape.gd ;;
		# Loop MW-3: the night and the river's crowds, their rules on synthetic clocks, the crowd eggs.
		crowds) check crowds '^check_crowds:' --script res://tools/check_crowds.gd ;;
		# 11 listopada (event_day.gd): the hours, the zone, the barrier lines, the date gate.
		eventday) check eventday '^check_event_day:' --script res://tools/check_event_day.gd ;;
		# Loop MW-2: the storefronts and parodies (Frogs, venues, Leżaks, metro, stamps, eggs).
		parodies) check parodies '^check_parodies:' --script res://tools/check_parodies.gd ;;
		chainfronts) check chainfronts '^check_chain_fronts:' --script res://tools/check_chain_fronts.gd ;;
		# Surveyed ground floors on drawn walls, with the same triangles in the packed sector.
		streetrows)
			if ! python3 -I $ROOT/tools/check_street_rows.py > $logs/streetrows-data.log 2>&1; then
				row FAIL streetrows 0 "survey data ($logs/streetrows-data.log)"
				continue
			fi
			local -a packed=()
			[[ -f $GAME/map/index.res ]] && packed=(--prebuilt --all)
			check streetrows '^check_street_rows:' --script res://tools/check_street_rows.gd --quit-after 1200 -- --nosave "${packed[@]}"
			;;
		# Petrol stations (2026-12-22): every modelled station's layout, its built colliders and its car routes.
		fuelstations) check fuelstations '^check_fuel_stations:' --script res://tools/check_fuel_stations.gd ;;
		# Loop jobs-2: the courier race, the Leżak round-up, the payphone and E40.
		jobs2) check jobs2 '^check_side_jobs:' --script res://tools/check_side_jobs.gd ;;
		# Trend job (2026-11-13): the trend courier's job on the activity kit, played.
		trendjob) check trendjob '^check_trend_job:' --script res://tools/check_trend_job.gd ;;
		# DEMO 6.3: the second słoiki station (Dworzec Gdański) and the Łazienki peacock rescue.
		rescues) check rescues '^check_rescues:' --script res://tools/check_rescues.gd ;;
		# The missions port (M0, 2026-11-14): the rescue line played on fakes.gd and a small city (the
		# countdown and its holds, the ring, the offer, a rescue by car and by helicopter, the pay, the ends,
		# the calls by kind, the escort, the keys); its digest is the record the port is held to.
		rescueplay) check rescueplay '^check_rescue_play:' --script res://tools/check_rescue_play.gd ;;
		# Loop couriers: the waiting couriers, the kerb riders, the dodge, the near miss's line.
		couriers) check couriers '^check_couriers:' --script res://tools/check_couriers.gd ;;
		kukuryznik) check kukuryznik '^check_kukuryznik:' --script res://tools/check_kukuryznik.gd ;;
		bikeriders) check bikeriders '^check_bike_riders:' --script res://tools/check_bike_riders.gd ;;
		# Beta values: the deliveries' route, the heat's words, NASTĘPNE.
		delivery) check delivery '^check_delivery:' --script res://tools/check_delivery.gd ;;
		# The deliveries played on the activity kit (the committed map, fake HUD, the autopilot over the engine's frames).
		jobplay) check jobplay '^check_job_play:' --fixed-fps 60 --script res://tools/check_job_play.gd ;;
		# Loop MW-4: everyday life and trends: dogs, riders, runners, Kolka, the Wiralek cycle, the
		# "Na czasie" pay, the Zając, Fat Thursday, the life eggs (E16 E18-E20 E27-E30).
		life) check life '^check_city_life:' --script res://tools/check_city_life.gd ;;
		buses) check buses '^check_buses:' --script res://tools/check_buses.gd ;;
		# The crash scenes: the ambulance in the police family, the lines, the spots on the real
		# graph, the traffic going round a scene, the timer.
		# Zagłębie Kebabowe (docs/design/zaglebie-kebabowe.md): the five shops, their words, places on the
		# real lane graph, the pay twists and Szlak Szpili.
		zaglebie) check zaglebie '^check_zaglebie:' --script res://tools/check_zaglebie.gd ;;
		workskit) check workskit '^check_works_kit:' --script res://tools/check_works_kit.gd ;;
		crashes) check crashes '^check_crash_scenes:' --script res://tools/check_crash_scenes.gd ;;
		# The place scenes: their files, clips, the car through them, when a surprise may come, the pavement they take.
		placescenes) check placescenes '^check_place_scenes:' --script res://tools/check_place_scenes.gd ;;
		# Street skits: clip, car and escape footprints, bilingual cues, time windows, reuse and rollback.
		streetskits) check streetskits '^check_street_skits:' --quit-after 4200 --fixed-fps 60 --script res://tools/check_street_skits.gd -- --nosave ;;
		daring) check daring '^check_daring:' --script res://tools/check_daring.gd ;;
		roadlife) check roadlife '^check_road_life:' --script res://tools/check_road_life.gd ;;
		# Sekretny rave: LEKTI's lines, the door's questions, the rigs and the club's room, the spots on the real graph.
		rave) check rave '^check_rave:' --script res://tools/check_rave.gd ;;
		# Bitok po 200: the shisha night's lines, votes, door quiz, ticker, pay, the mini-game's rules, the lounge mesh, the places on the real graph.
		shisha) check shisha '^check_shisha:' --script res://tools/check_shisha.gd ;;
		padel) check padel '^check_padel:' --quit-after 60000 --script res://tools/check_padel.gd -- --nosave ;;
		# TD-22 covers the padel worker’s 11 original dependency tokens plus 10 signs, 2 shaders and 34 audio clips.
		padeldoor) ENGINE_TOKENS=57 check padeldoor '^padel door:' --quit-after 60000 --script res://tools/check_padel_door.gd -- --nosave ;;
		padel3dathletes) check padel3dathletes '^padel3d athletes:' --quit-after 60000 --script res://tools/check_padel3d_athletes.gd -- --nosave ;;
		padel3dbalance) check padel3dbalance '^padel3d balance:' --quit-after 12000 --script res://tools/check_padel3d_balance.gd -- --nosave ;;
		padel3dbalance-quickfull) STEP_LIMIT=$(( STEP_LIMIT > 3600 ? STEP_LIMIT : 3600 )) check padel3dbalance-quickfull '^padel3d balance:' --quit-after 400000 --script res://tools/check_padel3d_balance.gd -- --nosave --extended --mode=quick ;;
		padel3dbalance-storyfull) STEP_LIMIT=$(( STEP_LIMIT > 3600 ? STEP_LIMIT : 3600 )) check padel3dbalance-storyfull '^padel3d balance:' --quit-after 400000 --script res://tools/check_padel3d_balance.gd -- --nosave --extended --mode=story ;;
		padel3dbudget) check padel3dbudget '^padel3d budget:' --quit-after 30000 --script res://tools/check_padel3d_budget.gd -- --nosave ;;
		padel3dcamera) check padel3dcamera '^padel3d camera:' --quit-after 60000 --script res://tools/check_padel3d_camera.gd -- --nosave ;;
		padel3dcontrols) check padel3dcontrols '^padel3d controls:' --quit-after 60000 --script res://tools/check_padel3d_controls.gd -- --nosave ;;
		padel3dflow) check padel3dflow '^padel3d flow:' --fixed-fps 30 --quit-after 60000 --script res://tools/check_padel3d_flow.gd -- --nosave ;;
		padel3dmenus) check padel3dmenus '^padel3d menus:' --quit-after 60000 --script res://tools/check_padel3d_menus.gd -- --nosave ;;
		padel3dsim) check padel3dsim '^padel3d sim:' --quit-after 60000 --script res://tools/check_padel3d_sim.gd -- --nosave ;;
		# Nocny spot: the club's cars, lines, clock, pay, the drag's times, the meets and the strip on the real graph.
		# Fixed step (2026-12-06): every check run here with --fixed-fps 60 calls Fakes.require_fixed_fps
		# in _initialize (tools/check_fixed_fps.py and its selftest), and two of them, one driven by
		# _physics_process and one by awaited frames, run WITHOUT the flag and must stop naming it.
		fixedfps)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/check_fixed_fps.py --selftest > $logs/fixedfps.log 2>&1
			code=$?
			local ff_bad=""
			for ff in check_handling check_street_meet; do
				( cd $GAME && limited 120 $GODOT --headless --path . --script res://tools/$ff.gd ) > $logs/fixedfps_$ff.log 2>&1
				grep -q "^$ff: FAIL needs the engine flag --fixed-fps 60" $logs/fixedfps_$ff.log || ff_bad="$ff_bad $ff"
			done
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			if (( code != 0 )); then
				row FAIL fixedfps $secs "$(grep -m1 -E '^ *F[0-9]|selftest|problems' $logs/fixedfps.log) ($logs/fixedfps.log)"
			elif [[ -n $ff_bad ]]; then
				row FAIL fixedfps $secs "run without --fixed-fps 60, did not name the flag:$ff_bad ($logs/fixedfps_*.log)"
			else
				row PASS fixedfps $secs "$(grep -m1 '^check_fixed_fps:' $logs/fixedfps.log) · 2 runs without the flag stopped"
			fi ;;
		meet) check meet '^check_street_meet:' --fixed-fps 60 --script res://tools/check_street_meet.gd ;;
		# Boat race: the course in open water, the boat, a whole race, the three-miss rule, the lines.
		# Free camera (--cam=X,Y,Z): the flag's text and the view it gives.
		# Site turntable (tools/turntable.sh): the cameras' maths for a site and the sheet's tiling; no renderer.
		turntable) check turntable '^check_turntable:' --script res://tools/check_turntable.gd ;;
		furniture)
			if python3 -I $ROOT/tools/check_furniture.py > $logs/furniture_catalogue.log 2>&1; then
				check furniture '^check_furniture:' --script res://tools/check_furniture.gd --quit-after 600 -- --nosave
			else
				row FAIL furniture 0 "$(head -1 $logs/furniture_catalogue.log)"
			fi ;;
		freecam) check freecam '^check_free_cam:' --script res://tools/check_free_cam.gd ;;
		ghostgate) check ghostgate '^check_ghost_gate:' --script res://tools/check_ghost_gate.gd ;;
		# The rising chase (camera rework 2026-12-05): the angle's curve, the sight rule, rates, Obraz's row, old saves, main.gd's wiring.
		camera) check camera '^check_camera:' --script res://tools/check_camera.gd ;;
		# Fitted cabins at both detail levels: night emission, wide roof, door coverage and steering rim.
		cabin) check cabin '^check_cabin:' --script res://tools/check_cabin.gd --quit-after 3600 -- --nosave ;;
		# Car balance (camera rework PR 4): launch, reach, knee, engine stages, pinned classes, sight at top and in nitro.
		carbalance) check carbalance '^check_car_balance:' --script res://tools/check_car_balance.gd ;;
		riverrace)
			if python3 -I "$ROOT/tools/river_course.py" --check > "$logs/riverrace-course.log" 2>&1; then
				check riverrace '^check_river_race:' --script res://tools/check_river_race.gd --quit-after 1200 -- --nosave
			else
				row FAIL riverrace 0 "course validation failed ($logs/riverrace-course.log)"
			fi
			;;

		boatrace) check boatrace '^check_boat_race:' --script res://tools/check_boat_race.gd ;;
		dekalog) check dekalog '^check_dekalog_tour:' --script res://tools/check_dekalog_tour.gd ;;
		kinotour) check kinotour '^check_kino_tour:' --script res://tools/check_kino_tour.gd ;;
		# The offer pacer's numbers (data/pacing.json): sane, every one asked, each script's value the file's.
		pacing) check pacing '^check_pacing:' --script res://tools/check_pacing.gd ;;
		# The command-line flags' one owner (TD-4 a): dev_flags.gd sets them, main.gd reads flags.NAME.
		devflags) check devflags '^check_dev_flags:' --script res://tools/check_dev_flags.gd ;;
		# Bar crawl: the groups' lines (no brand), the routes' stops on the map, the hours, clock and pay.
		crawl) check crawl '^check_bar_crawl:' --script res://tools/check_bar_crawl.gd ;;
		# THE TAPCZAN, phase 2: the words, the beer pong rules and 300 seeded games, the tipsy fade, the
		# room's mesh, the door's ring and WEJDŹ pill, the pint, the stake, WYJDŹ.
		tajny) check tajny '^check_tajny:' --script res://tools/check_tajny.gd -- --nosave ;;
		kebabstand) check kebabstand '^check_kebab_stand:' --script res://tools/check_kebab_stand.gd -- --nosave ;;
		palmtasting) check palmtasting '^check_palm_tasting:' --script res://tools/check_palm_tasting.gd -- --nosave ;;
		kemalwindow) check kemalwindow '^check_kemal_window:' --script res://tools/check_kemal_window.gd -- --nosave ;;
		tapczan) check tapczan '^check_tapczan:' --script res://tools/check_tapczan.gd ;;
		# Vipkac's two questlines on the kit: the words, the rules, both runs with stand-ins, the queue, the wiring.
		vipkac) check vipkac '^check_vipkac:' --script res://tools/check_vipkac.gd ;;
		chairrace) check chairrace '^chair_race:' --script res://tools/check_chair_race.gd ;;
		# Circle Back, the 3D floor (2026-12-17): the race replays the original's seven probes tick for tick
		# from tools/fixtures/chair3d/probes.json and its stated outcomes (nitro, kick, panel); no map.
		# The clock: the same stamped actions at 30/60/120 fps, uneven and dropped frames and a pause give one race.
		chair3dclock) check chair3dclock '^chair3d clock:' --quit-after 30000 --script res://tools/check_chair3d_clock.gd -- --nosave ;;
		chair3dsim) check chair3dsim '^chair3d sim:' --quit-after 30000 --script res://tools/check_chair3d_sim.gd -- --nosave ;;
		# The gate (floor 38 only from High up, never preloaded), one visit from the lobby menu against the
		# host's contracts (started once at GO, finished once before the card, closed once) and the rig on
		# every employee and chair.
		chair3dflow) check chair3dflow '^check_chair3d_flow:' --fixed-fps 60 --script res://tools/check_chair3d_flow.gd -- --nosave ;;
		# The pack on lap two: three test pilots × Standard and Two challengers on the first four of the
		# original's 16 paired seeds (tools/fixtures/chair3d/paired-cups.csv); the group means within a
		# small margin. All 16 seeds by hand: check_chair3d_pack.gd -- --nosave (about 4 min).
		chair3dpack)
			guard_arg=
			for arg in --rules=challenge --level=rookie --duel=2 --policy=unknown --suite=unknown --seeds=0 --case=absent; do
				guard_log=$logs/chair3dpack-args.log
				( cd $GAME && limited 60 $GODOT --headless --path . --quit-after 300 \
					--script res://tools/check_chair3d_pack.gd -- --nosave "$arg" ) > $guard_log 2>&1
				guard_code=$?
				if (( guard_code != 1 )) || ! grep -q '^chair3d pack: FAIL ' $guard_log; then
					guard_arg=$arg
					break
				fi
			done
			if [[ -n $guard_arg ]]; then
				row FAIL chair3dpack 0 "argument guard failed for $guard_arg ($guard_log)"
			else
				check chair3dpack '^chair3d pack:' --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --seeds=4
			fi ;;
		# One four-seed v2 smoke for each level and pilot, plus paired Drift challengers.
		chair3dpackv2) check chair3dpackv2 '^chair3d pack:' --quit-after 30000 --script res://tools/check_chair3d_pack.gd -- --nosave --rules=v2 --level=all ;;
		drift) check drift '^check_drift:' --script res://tools/check_drift.gd ;;
		drift-free) check drift-free '^check_drift_free:' --fixed-fps 60 --script res://tools/check_drift_free.gd ;;
		drift-tracks-a) check drift-tracks-a '^check_drift_free:' --fixed-fps 60 --script res://tools/check_drift_free.gd -- --tracks=patelnia,osemka ;;
		drift-tracks-b) check drift-tracks-b '^check_drift_free:' --fixed-fps 60 --script res://tools/check_drift_free.gd -- --tracks=agrafka,wisla ;;
		drift-event) check drift-event '^check_drift_event:' --fixed-fps 60 --script res://tools/check_drift_event.gd ;;
		# Do świtu: the vampire game in Smoła, its track, look and words, and the club round it.
		dawn) check dawn '^check_dawn:' --script res://tools/check_dawn.gd ;;
		# Dead electric cars: the TESŁO, the lines, the sling, the chargers on the real graph.
		# The shared rope under the helicopter, and the flying cow that hangs on it.
		sling) check sling '^check_sling:' --script res://tools/check_sling.gd ;;
		# The quests' pixel-art scenes (pixel_scene.gd): the pictures unpack, the words are there in both languages, the
		# game waits under them and comes back, a tap skips, a pedal held into one lets go.
		pixelscenes) check pixelscenes '^check_pixel_scenes:' --script res://tools/check_pixel_scenes.gd -- --nosave ;;
		cowlift) check cowlift '^check_cow_lift:' --script res://tools/check_cow_lift.gd -- --nosave ;;
		speakerlift) check speakerlift '^check_speaker_lift:' --script res://tools/check_speaker_lift.gd -- --nosave ;;
		strikerlift) check strikerlift '^check_striker_lift:' --script res://tools/check_striker_lift.gd -- --nosave ;;
		evtow) check evtow '^check_ev_tow:' --script res://tools/check_ev_tow.gd ;;
		# The car <-> helicopter switch stays quick (take-off, landing times, soft touch).
		helihandling) check helihandling '^check_heli_handling:' --script res://tools/check_heli_handling.gd ;;
		heliswitch) check heliswitch '^check_heli_switch:' --script res://tools/check_heli_switch.gd ;;
		# City-life satire #1: the loud cars and the Browary meet.
		loud) check loud '^check_loud_cars:' --script res://tools/check_loud_cars.gd ;;
		# Long-haul lorries: the mesh, the names, the roads, real traffic with them.
		lorries) check lorries '^check_lorries:' --script res://tools/check_lorries.gd ;;
		# Crazy drivers: Szkoda taxis, Szprynter couriers, the Pasatini.
		crazy) check crazy '^check_crazy_drivers:' --script res://tools/check_crazy_drivers.gd ;;
		oldtram) check oldtram '^check_old_tram:' --script res://tools/check_old_tram.gd ;;
		# The University guards' cart (F 2026-11-15): its ring, its rules, its look, a held run, the words.
		campus) check campus '^check_campus:' --script res://tools/check_campus.gd ;;
		# The tram fleet: the newest tram, the old pairs and today's, on the real tracks.
		tramfleet) check tramfleet '^check_tram_fleet:' --script res://tools/check_tram_fleet.gd ;;
		# The gravel and green track profiles in the ground surface, including their end ramps.
		trambeds) check trambeds '^check_tram_beds:' --quit-after 120 --script res://tools/check_tram_beds.gd -- --nosave ;;
		# The railway (docs/design/railway.md T1): the trains on the rail tracks.
		trains) check trains '^check_trains:' --script res://tools/check_trains.gd ;;
		# Random rain showers (weather.gd, F 2026-12-05): the envelope, the gaps, the hold, the modes, the flags.
		showers) check showers '^check_showers:' --script res://tools/check_showers.gd ;;
		# Wawa-life step 1 (docs/design/wawa-life.md): KEBAB FM's "what is on in the city now": the facts, the lines, the host's memory.
		citynow) check citynow '^check_city_now:' --script res://tools/check_city_now.gd ;;
		# The packing of the baked city's files, and no vertex data its materials don't read (2026-12-27).
		citypack) check citypack '^check_city_pack:' --quit-after 600 --script res://tools/check_city_pack.gd -- --nosave ;;
		# The streamer's kept sector list picks what a full scan picks, on a synthetic drive (ADR-0055's pull request, 2026-12-31).
		streampick) check streampick '^check_streaming:' --quit-after 1000 --script res://tools/check_streaming.gd -- --nosave --only=oracle ;;
		citytangents) skip_prebuilt citytangents || check citytangents '^check_streaming:' --script res://tools/check_streaming.gd -- --only=tangents ;;
		# Wild boar families (dziki.gd, 2026-12-20): the rules, the owner on a fake park, the dog slots, the data.
		dziki) check dziki '^check_dziki:' --script res://tools/check_dziki.gd ;;
		# Collision plan PR 2: a collision-enabled junction drive (fixed tape, seed); prints car and body us/tick and the hit-frame p99.
		collisionbench) check collisionbench '^check_collision_bench:' --fixed-fps 60 --quit-after 20000 --script res://tools/check_collision_bench.gd -- --nosave ;;
		# Smarter police (2026-12-22): the town's cars let a chaser past, and it turns round after a player who does.
		sirenway) check sirenway '^check_siren_way:' --script res://tools/check_siren_way.gd ;;
		# The places it may cross the middle of an avenue at fit the committed map (~4 s, no Godot).
		turngaps)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/bake_turn_gaps.py --check > $logs/turngaps.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "turngaps" $secs "$(grep -m1 '^bake_turn_gaps: OK' $logs/turngaps.log)" ;;
				*) row FAIL "turngaps" $secs "$(tail -1 $logs/turngaps.log | cut -c1-200) ($logs/turngaps.log)" ;;
			esac ;;
		# PT-55: the collision bodies go to the cars nearest the player, and stay with them.
		# Cars that come out of driveways (docs/design/parking-cars.md): every stored place still fits the
		# map (after a re-bake: `python3 -I tools/parking_moves.py`), then the rules on a test street.
		parkingmoves)
			t0=$EPOCHREALTIME
			if python3 -I $ROOT/tools/parking_moves.py --check > $logs/parkingmoves-map.log 2>&1; then
				check parkingmoves '^check_parking_moves:' --script res://tools/check_parking_moves.gd
			else
				row FAIL parkingmoves $(printf '%.0f' $(( EPOCHREALTIME - t0 ))) "$(tail -1 $logs/parkingmoves-map.log) ($logs/parkingmoves-map.log)"
			fi ;;
		# The same paths swept through the prebuilt city's colliders (what the map data doesn't know).
		parkingclear) skip_prebuilt parkingclear || check parkingclear '^parking_survey:' --script res://tools/parking_survey.gd -- --check ;;
		trafficbodies) check trafficbodies '^check_traffic_bodies:' --script res://tools/check_traffic_bodies.gd ;;
		# PR #1555: the same check with the sector split, so its ramp, bridge and tram-deck level cases run (smoke).
		trafficlevels) [[ -f $GAME/map/index.res ]] || { row FAIL trafficlevels 0 "no game/map/index.res: run tools/setup_map.sh"; continue }; check trafficlevels '^check_traffic_bodies:' --script res://tools/check_traffic_bodies.gd ;;
		# The flight home from the Palm (first_flight.gd, F 2026-12-24 and 26): every kind of thumb, over the city's own roofs.
		firstflight) [[ -f $GAME/map/index.res ]] || { row FAIL firstflight 0 "no game/map/index.res: run tools/setup_map.sh"; continue }; check firstflight '^check_first_flight:' --script res://tools/check_first_flight.gd -- --nosave ;;
		# Sound engine plan step 5: traffic you can hear (traffic_sounds.gd): who is heard, fades, jumps, Doppler, cost.
		trafficsounds) check trafficsounds '^traffic_sounds:' --script res://tools/check_traffic_sounds.gd ;;
		# The railway audit (2026-11-07): the light signals at the platforms' ends and the tunnel mouths.
		railsignals) check railsignals '^check_rail_signals:' --script res://tools/check_rail_signals.gd ;;
		# Packs: running clubs, cycling packs, coffee raves, the big guys with tiny dogs.
		packs) check packs '^check_packs:' --script res://tools/check_packs.gd ;;
		# Kibice: the friendly fans by Stadion Leguminy on match evenings.
		fans) check fans '^check_fans:' --script res://tools/check_fans.gd ;;
		# Kawowy rajd: Zuzia's coffee run on a ROWERILO bike (the data, the places, the bike).
		coffeerun) check coffeerun '^check_coffee_run:' --script res://tools/check_coffee_run.gd ;;
		# Wellness circles (docs/design/city-life-satire.md): sound healing, techno yoga, the 40+ club, park kung-fu.
		wellness) check wellness '^check_wellness:' --script res://tools/check_wellness.gd ;;
		tamka) check tamka '^check_tamka:' --script res://tools/check_tamka.gd ;;
		garage) check garage '^check_garage:' --script res://tools/check_garage.gd ;;
		save) check save '^check_save:' --script res://tools/check_save.gd ;;
		errortrap) check errortrap '^check_error_trap:' --script res://tools/check_error_trap.gd ;;
		boot) check boot '^check_boot:' --script res://tools/check_boot.gd ;;
		# TD-11: the checks' shared stand-ins (game/tools/fakes.gd): each function takes what the game's own
		# does, no script under game/tools writes a private stand-in for the HUD, the dialogue or the
		# bubbles, and the stand-ins remember what they are given (no map; CI too).
		fakes) check fakes '^check_fakes:' --script res://tools/check_fakes.gd ;;
		# TD-20: the pause's one owner (pause_reasons.gd): the reasons on a real tree, and no other
		# script writes the tree's pause (no map; CI too).
		pause) check pause '^check_pause:' --script res://tools/check_pause.gd ;;
		activity) check activity '^check_activity:' --script res://tools/check_activity.gd ;;
		# 2026-12-06 (the Android crash at launch, #1348): loading landmarks.gd's parts, then main.tscn,
		# stays under its memory budgets (check_load_memory.gd): no script chain or preload hub big
		# enough to hold every parse tree at once again. No map.
		loadmemory) check loadmemory '^check_load_memory:' --script res://tools/check_load_memory.gd ;;
		# 2026-12-03: the arrow-follower baseline (check_arrow_drive.gd): the real car steered only by the
		# HUD's target arrow (follower, shortcut, stubborn drivers) over the story's and the guidance
		# edge cases' legs on the prebuilt city; a measurement (WARN lines do not fail it), PASS when it ran.
		arrowdrive) skip_prebuilt arrowdrive || STEP_LIMIT=$(( STEP_LIMIT > 3600 ? STEP_LIMIT : 3600 )) check arrowdrive '^check_arrow_drive:' --fixed-fps 60 --script res://tools/check_arrow_drive.gd -- --nosave --prebuilt ;;
		districts) check districts '^check_districts:' --script res://tools/check_districts.gd ;;
		streetrecords) check streetrecords '^check_street_records:' --quit-after 1800 --fixed-fps 60 --script res://tools/check_street_records.gd -- --nosave ;;
		syrenki) check syrenki '^syrenki:' --script res://tools/check_syrenki.gd ;;
		cassettes) check cassettes '^cassettes:' --script res://tools/check_cassettes.gd ;;
		zebras) check zebras '^check_zebras:' --script res://tools/check_zebras.gd ;;
		ladder) check ladder '^ladder:' --script res://tools/check_ladder.gd ;;
		racecuts) check racecuts '^race_cuts:' --script res://tools/check_race_cuts.gd ;;
		racelinks) check racelinks '^race_links:' --script res://tools/check_race_links.gd ;;
		racelinks-drive) skip_prebuilt racelinks-drive || check racelinks-drive '^check_lane_drive:' --fixed-fps 60 --script res://tools/check_lane_drive.gd -- --links --prebuilt ;;
		raceline) check raceline '^race_line:' --script res://tools/check_race_line.gd ;;
		racebench) check racebench '^check_race_bench:' --quit-after 200000 --script res://tools/check_race_bench.gd -- --nosave ;;
		realcarbench) check realcarbench '^check_race_bench:' --fixed-fps 60 --quit-after 140000 --script res://tools/check_race_bench.gd -- --nosave --real-car --guard --collide=mid2 ;;
		# Kebabulo's race back to Kemal's (F 2026-12-03): a racer's profile, home from either carriageway, no U-turn, no long stand.
		kebabulorace) check kebabulorace '^check_kebabulo_race:' --script res://tools/check_kebabulo_race.gd ;;
		wedding) check wedding '^check_wedding:' --script res://tools/check_wedding.gd ;;
		weddingquest) check weddingquest '^check_wedding_quest:' --script res://tools/check_wedding_quest.gd -- --nosave ;;
		bustours) check bustours '^check_bus_tours:' --script res://tools/check_bus_tours.gd -- --nosave ;;
		rally) check rally '^check_rally:' --script res://tools/check_rally.gd ;;
		boarrush) check boarrush '^check_boar_rush:' --script res://tools/check_boar_rush.gd ;;
		nighttour) check nighttour '^check_night_tour:' --script res://tools/check_night_tour.gd ;;
		toiletrun) check toiletrun '^check_toilet_run:' --script res://tools/check_toilet_run.gd ;;
		closedrace) check closedrace '^check_closed_race:' --script res://tools/check_closed_race.gd ;;
		filmstreet) check filmstreet '^check_film_street:' --script res://tools/check_film_street.gd ;;
		raceplanner) check raceplanner '^check_race_planner:' --script res://tools/check_race_planner.gd ;;
		# The street races on the activity kit (2026-11-14): the real rivals.gd played headless on the real lane graph.
		rivals) check rivals '^check_rivals:' --quit-after 200000 --script res://tools/check_rivals.gd -- --nosave ;;
		# Racer AI step 6a: a rival's lights and its own numbers; the result card's report and picture.
		racesignals) check racesignals '^race_signals:' --script res://tools/check_race_signals.gd ;;
		racereport) check racereport '^race_report:' --script res://tools/check_race_report.gd ;;
		first10) check first10 '^check_first10:' --script res://tools/check_first10.gd ;;
		mainline) check mainline '^main_line:' --script res://tools/check_main_line.gd ;;
		chatter) check chatter '^check_chatter:' --script res://tools/check_chatter.gd ;;
		# 2026-11-16 (F's map ask): the full map's track (the save's key, resolving it again) and the "?"
		# marks' rules (map_track.gd), with the registry's UNKNOWN layer (headless, ~1 s).
		maptrack) check maptrack '^check_map_track:' --script res://tools/check_map_track.gd ;;
		markers) check markers '^check_map_markers:' --script res://tools/check_map_markers.gd ;;
		targetroute) check targetroute '^check_target_route:' --script res://tools/check_target_route.gd ;;
		# The road arrow (F 2026-12-03): target_route.gd's guide point on six drives of the real lane graph
		# (Rondo ONZ to Kemal, the Palm to Kemal and to Klub DESKA; follower, shortcut and stubborn drivers):
		# arrival, arrow flips, re-plans, the guide near the lanes and off the buildings, the turn hints (headless, ~5 s).
		roadarrow) check roadarrow '^check_road_arrow:' --script res://tools/check_road_arrow.gd ;;
		# 2026-11-23: the Autopilot hunts' road route (playtest_route.gd): where on the road, three drives by
		# road from the PT-60 spot, the rc entry points on a stand-in Main (headless, ~10 s).
		playtestroute) check playtestroute '^check_playtest_route:' --script res://tools/check_playtest_route.gd ;;
		callcards) check callcards '^check_call_cards:' --script res://tools/check_call_cards.gd -- --nosave ;;
		messages) check messages '^check_messages:' --script res://tools/check_messages.gd ;;
		# The time owner (game_time.gd, F 2026-11-19): hours, the night friends by day, the clock's jump.
		gametime) check gametime '^check_game_time:' --script res://tools/check_game_time.gd ;;
		# The story Doba w Warszawie (story_arc.gd) and the napkin LISTA (napkin.gd), F 2026-11-26.
		storyarc) check storyarc '^check_story_arc:' --script res://tools/check_story_arc.gd ;;
		storypins) check storypins '^check_story_pins:' --script res://tools/check_story_pins.gd ;;
		# 2026-12-03: the story's driving goals (Tajny klient's legs, the tours' stops) lie on a drivable lane, in play, routable.
		storygoals) check storygoals '^check_story_goals:' --script res://tools/check_story_goals.gd -- --nosave ;;
		napkin) check napkin '^check_napkin:' --script res://tools/check_napkin.gd ;;
		# Promo Mode (promo_mode.gd, F 2026-11-20): the clock's -15 / +15, the car and free cameras, the
		# saved shots and COPY's flags (no map; CI too).
		promo) check promo '^check_promo:' --script res://tools/check_promo.gd ;;
		endcard) check endcard '^end_card:' --script res://tools/check_end_card.gd ;;
		# First hour step 6: the hints in play, the loading tips, the spotlight (no map).
		hints) check hints '^check_hints:' --script res://tools/check_hints.gd ;;
		opening) check opening '^opening:' --script res://tools/check_opening.gd ;;
		life-soak) life_soak ;;
		calls-soak) calls_soak ;;
		# Loop 2d-1: Łuber's star and pay tables, the streak and the cancel rules, its lines.
		rides) check rides '^check_rides:' --script res://tools/check_rides.gd ;;
		# Łuber played on the activity kit (fake HUD, small city, the autopilot over the engine's own frames).
		rideplay) check rideplay '^check_ride_play:' --fixed-fps 60 --script res://tools/check_ride_play.gd ;;
		cost) check cost '^check_cost_cuts:' --script res://tools/check_cost_cuts.gd ;;
		# The Old Town's dormers and chimneys (scripts/old_town_roofs.gd): on the slope, outward, small.
		oldtownroofs) check oldtownroofs '^check_old_town_roofs:' --script res://tools/check_old_town_roofs.gd ;;
		# The roofs lane (scripts/roof_dress.gd): parapets on outer edges only, tenement chimneys, the budget.
		roofdress) check roofdress '^check_roof_dress:' --script res://tools/check_roof_dress.gd ;;
		# house types (docs/design/house-types.md): zones, palettes, rules, photo-front scores
		housetypes) check housetypes '^check_house_types:' --script res://tools/check_house_types.gd ;;
		# the checked-in house_types.json matches tools/house_zones.py and the wall-role bake
		housezones)
			t0=$EPOCHREALTIME
			python3 -I $ROOT/tools/house_zones.py --check > $logs/housezones.log 2>&1
			code=$?
			secs=$(printf '%.0f' $(( EPOCHREALTIME - t0 )))
			case $code in
				0) row PASS "housezones" $secs "house_zones: OK" ;;
				*) row FAIL "housezones" $secs "$(tail -1 $logs/housezones.log) ($logs/housezones.log)" ;;
			esac ;;
		# Dobra and Tamka's tenement trim (scripts/tenement_trim.gd): cornice, string course, shop fronts, on the wall, within budget.
		tenementtrim) check tenementtrim '^check_tenement_trim:' --script res://tools/check_tenement_trim.gd ;;
		# RF4 (scripts/osm_roofs.gd): pitched roofs for small OSM-only houses: shapes, cover, what stays flat.
		osmroofs) check osmroofs '^check_osm_roofs:' --script res://tools/check_osm_roofs.gd ;;
		landmarks) check landmarks '^landmark check:' --script res://tools/check_landmarks.gd ;;
		# Night plan C1 (2026-11-29): red aviation lamps on every tower of 55 m or more, once each (headless, map).
		aviation) check aviation '^check_aviation:' --script res://tools/check_aviation.gd ;;
		# The museum and Plac loop: Muzeum Narodowe, Hotel Europejski and the Tomb from centrum.json
		# alone (found, what they replace, triangles, one material, cards; no terrain or sectors).
		sites) check sites '^check_sites:' --script res://tools/check_sites.gd ;;
		# Hotel Metropol's METROPOLKA (srodmiescie.gd): on the real outline's street face, a lit light box
		# behind the letters, the letters inside its face (F, 2026-11-19: "fixed so many times").
		metropol) check metropol '^check_metropol:' --script res://tools/check_metropol.gd ;;
		palacelights) check palacelights '^check_palace_lights:' --script res://tools/check_palace_lights.gd ;;
		# The landmark mesh check runs every sixth site per part, with Jarmark in part 2.
		# Parts 1 and 6 carry the kit sampler, cabins and extra era sites.
		meshq1) check meshq1 '^check_mesh_quality:' --quit-after 60000 --script res://tools/check_mesh_quality.gd -- --nosave --part=1/6 ;;
		meshq2) check meshq2 '^check_mesh_quality:' --quit-after 60000 --script res://tools/check_mesh_quality.gd -- --nosave --part=2/6 ;;
		meshq3) check meshq3 '^check_mesh_quality:' --quit-after 60000 --script res://tools/check_mesh_quality.gd -- --nosave --part=3/6 ;;
		meshq4) check meshq4 '^check_mesh_quality:' --quit-after 60000 --script res://tools/check_mesh_quality.gd -- --nosave --part=4/6 ;;
		meshq5) check meshq5 '^check_mesh_quality:' --quit-after 60000 --script res://tools/check_mesh_quality.gd -- --nosave --part=5/6 ;;
		meshq6) check meshq6 '^check_mesh_quality:' --quit-after 60000 --script res://tools/check_mesh_quality.gd -- --nosave --part=6/6 ;;
		# The street-fronts integrity gate (F, 2026-12-05): every house of game/data/street_fronts closed
		# (no gap at the eaves or in a wall, seen level, from above and from below), its roof shut, nothing
		# sticking out, no z-fight or floating part, inside its budget; a selftest proves each probe sees.
		fronts1) check fronts1 '^fronts:' --quit-after 60000 --script res://tools/check_fronts.gd -- --nosave --part=1/3 ;;
		fronts2) check fronts2 '^fronts:' --quit-after 60000 --script res://tools/check_fronts.gd -- --nosave --part=2/3 ;;
		fronts3) check fronts3 '^fronts:' --quit-after 60000 --script res://tools/check_fronts.gd -- --nosave --part=3/3 ;;
		frontbodies) check frontbodies '^check_front_bodies:' --script res://tools/check_front_bodies.gd ;;
		sfx) check sfx '^sfx:' --script res://tools/check_sfx.gd ;;
		# TD-5: the sound mixer (sfx.gd DUCKS): ducks stack, fade, end on time; nobody else sets a level.
		mixer) check mixer '^mixer:' --script res://tools/check_mixer.gd ;;
		# v1.0 juice: crash sparks and dust (crash_fx.gd), the buzzes' floor and switch (haptics.gd).
		juice) check juice '^check_juice:' --script res://tools/check_juice.gd ;;
		# The gamepad loop: Xbox / PlayStation / MFi pads (gamepad.gd) on synthetic joypad events.
		gamepad) check gamepad '^check_gamepad:' --script res://tools/check_gamepad.gd ;;
		radio) check radio '^radio:' --script res://tools/check_radio.gd ;;
		sounds) check sounds '^city_sounds:' --script res://tools/check_city_sounds.gd ;;
		# Loop 10a: where a car can get into the water (whole map), and the game's tow decisions.
		water) check water '^check_water:' --script res://tools/check_water.gd ;;
		water-prebuilt) skip_prebuilt water-prebuilt || check water-prebuilt '^check_water:' --script res://tools/check_water.gd -- --prebuilt ;;
		# 2026-11-14: a sector is the same whatever was built before it (forward order, reverse order and a clean builder, three runs side by side).
		sectororder) STEP_LIMIT=$(( STEP_LIMIT > 1500 ? STEP_LIMIT : 1500 )) shown sectororder '^check_sector_order:' --script res://tools/check_sector_order.gd ;;
		# 2027-01-01: nothing is lost where two sectors meet (five sectors against their neighbours), and the
		# landmarks read no map key the streamed city doesn't hand them. Needs the split, no renderer.
		sectorseams) check sectorseams '^check_sector_seams:' --script res://tools/check_sector_seams.gd ;;
		# Loop 3c: the sectors are the whole city (meshes, pixels at 10 spots), streaming misses nothing.
		# The loading fix (2026-10-31): seven passes now, ~13 min: at least 25 min before it's stopped.
		# The quit fix (CI's firstlife EXIT HANG, 2026-11-27): a quit while the streamer's worker builds a
		# runtime sector stops the build at its next step instead of waiting it out (~70 s, headless).
		streamquit) check streamquit '^check_stream_quit:' --script res://tools/check_stream_quit.gd ;;
		streamrace) skip_prebuilt streamrace || check streamrace '^check_stream_race:' --fixed-fps 60 --quit-after 20000 --script res://tools/check_stream_race.gd -- --nosave ;;
		streaming) STEP_LIMIT=$(( STEP_LIMIT > 1500 ? STEP_LIMIT : 1500 )) shown streaming '^check_streaming:' --script res://tools/check_streaming.gd -- --keep=$logs/streaming ;;
		# Build 19's gate (2026-12-06): a quit leaves no sound behind (quiet_quit.gd): looping sounds
		# play up to the quit and the leak WARNING / "still in use" ERROR after the OK line fail it.
		quietquit) check quietquit '^check_quiet_quit:' --script res://tools/check_quiet_quit.gd ;;
		# Loop 3g-1: the police's lines, flow and state machine (P11, P12), the runs P1-P7, the soak P13.
		police) check police '^check_police:' --script res://tools/check_police.gd ;;
		police-runs) police_runs ;;
		police-soak) police_soak ;;
		plain) game plain 600 "" ;;
		heli) game heli 6000 '^rescue (done|failed):' --mission=1 --heli --autopilot ;;
		race) game race 8000 '^race (won|lost):' --race=0 --autopilot ;;
		# Loop 3h slice 3: the final "Trzy mosty" from its last bridge (the whole race is ~14 min of play).
		# Kawowy rajd: the whole coffee run with the autopilot, ~60 s of play.
		coffee) game coffee 6000 '^trend job: coffee run done in' --trend-job=9 --autopilot ;;
		trzy-mosty) game trzy-mosty 9000 '^trzy mosty (won|lost):' --trzy-mosty=3 --autopilot ;;
		# Loop 3h slice 4: the first 10 minutes replayed (the director quits after the garage, ~575 s).
		first10-run) STEP_LIMIT=$(( STEP_LIMIT > 1500 ? STEP_LIMIT : 1500 )) game first10-run 48000 '^first10: OK' --first10 --autopilot ;;
		opening-play) skip_prebuilt "opening-play" || opening_play ;;
		opening-drive) skip_prebuilt "run: opening-drive" || STRICT_OUTCOME=1 game opening-drive 15000 '^opening-drive: OK' --prebuilt --opening-drive ;;
		# Loop 3d-1: 15000 frames: on the demo map order 0 goes 1,023 m by road (Oboźna 1) and is
		# delivered at 219.8 s of play (9000 frames = 150 s ended it on the way). Content POIs
		# (2026-10-31): 11 places' addresses joined the address list, so the order's shuffle picks
		# Emiliana Konopczyńskiego 3, 1,266 m by road: 21000 frames (350 s of play).
		kebab) game kebab 21000 '^kebab delivered:' --kebab=0 --autopilot ;;
		# Loop 2d-1: a Łuber ride by the app's route: a passenger 34 m off the pin, a GPS believer,
		# the river quirk (its waypoint on dry land, the `ride: quirk river` line says how far from
		# the water), the stars and the pay (`ride: pay`, the wallet before and after).
		# Loop 3d-1: 30000 frames: on the demo map (east edge 21.056) the river quirk's legs run
		# 1.7-1.8 km by road and the pay came after 20000 frames (333 s of play).
		ride) game ride 30000 '^ride: pay' --ride=8 --passenger=believer --ride-quirk=river --autopilot --parody-log ;;
		# Tech-debt TD-1: an activity of the kit from its start to its pay in the whole game, with
		# the real HUD (the cards' owner), dialogue, wallet, beacon and arrow: the cinema tour. The
		# autopilot presses the cards and slides the car to each stop; in the cloud the pay came
		# 157 s into the tour (about 10,100 frames with its four cards).
		tour-run) game tour 14000 '^kino: done:' --kino-tour=auto --kino-log --autopilot ;;
		# The bar crawl, the kit's third activity, the same way: the call, the pickup at the kerb,
		# the Klasyczna's three bars with their stays, the pay. In the cloud the group was at the
		# last bar 2 min 38 s after boarding (about 12,000 frames with the call and the pickup).
		crawl-run) game crawl 20000 '^crawl: end: made it, 3/3 bars' --crawl-call --crawl-log --crawl-route=klasyczna --autopilot ;;
		# THE TAPCZAN in the whole game: straight in, a pint, a self-playing beer pong game, out to the tipsy drive.
		tajny-run) game tajny-run 19000 '^tajny klient: beat done' --tajny --autopilot ;;
		tapczan-run) game tapczan 12000 '^tapczan: out: won' --tapczan=pong --tapczan-log ;;
		# Vipkac's personal shopper in the whole game with the autopilot: the door, Pani Bożena's call, the swap, the Szeraton.
		vipkac-run) game vipkac 20000 '^vipkac_shop: shop done' --vipkac=shop --vipkac-log --autopilot ;;
		chairs-run) skip_prebuilt "run: chairs" || game chairs 9000 '^chairs: race ' --chairs=gp:bot --chairs-log --prebuilt ;;
		chairs-night) skip_prebuilt "run: chairs-night" || game chairs-night 12000 '^chairs: after hours: ' --chairs=lobby:bot:night --chairs-log --prebuilt ;;
		chairs-invite) skip_prebuilt "run: chairs-invite" || game chairs-invite 3000 '^chairs: invite: ' --chairs=invite --chairs-log --prebuilt ;;
		chairs-door) skip_prebuilt "run: chairs-door" || game chairs-door 12000 '^chairs: pay: ' --chairs=door:bot --chairs-log --prebuilt ;;
		drift-free-run) skip_prebuilt "run: drift-free" || game drift-free 4500 '^drift: run over' --drift=free:bot --prebuilt ;;
		drift-quest) skip_prebuilt "run: drift-quest" || game drift-quest 30000 '^drift: quest over: won' --drift=quest:bot --prebuilt ;;
		dawn-run) game dawn 12000 '^dawn: paid 120' --dawn --dawn-bot=perfect --dawn-log ;;
		shisha-run) STRICT_OUTCOME=1 game shisha 30000 '^shisha: done: smoke' --shisha-call --shisha-log --autopilot ;;
		# Loop 2d-1 x 3g-1: a pull-over 25 s into that ride takes exactly one star (police.gd calls
		# rides.on_pulled_over() when the conversation ends), on the prebuilt city.
		ride-police) ride_police ;;
		# Loop 10a: into the river from the boulevard by Most Poniatowskiego with a delivery on:
		# the splash, the sinking, then the tow onto a lane on dry land within 2.1 s, the job still running.
		# 2026-12-05 (F: drown at a beach and come back): off the Poniatówka sand by Falka with the
		# collision on all the way (a natural bank has no wall), the car sinks out of sight and the
		# tow puts it back on dry land; a wall on the bank again never reaches the water (no line).
		beach) game beach 420 '^water: towed after 2[.][0-9]+ s .* dry; .*; under 100 %' --drive-into-water=1138,-390,wade ;;
		splash) game splash 420 '^water: towed after [0-2][.][0-9]+ s .* m from a lane, dry; job on' \
			--drive-into-water=1015,-85 --kebab=0 ;;
		# The driving-feel loop: the car rams the back of a traffic car in the real city and must
		# get past it within 10 s (the hit, the shove and the time are in the line).
		ram) skip_prebuilt "run: ram" || game ram 1000 '^ram test: past it' --ram-test --no-police --prebuilt ;;
		teleport) skip_prebuilt "run: teleport" || game teleport 3000 '^teleport test: OK' --teleport-test --no-police --prebuilt ;;
		# First scene items 6-7: at the start, after 15 s of play: walkers on Marszałkowska's busy
		# pavements, people at the start's furniture, a tram's bell as it passes, the square's bed.
		firstlife) GAME_GRACE=60 game firstlife 1200 '^first life: OK' --first-life --at=-961.6,95 --heading=339.8 ;;
		rain) game rain-night 600 "" --weather=rain --time=night ;;
		prebuilt) skip_prebuilt "run: prebuilt-night" || game prebuilt-night 600 "" --prebuilt --time=night ;;
		# Tech-debt TD-15: the game started as a player starts it (boot.gd: the title up, the game's
		# scene loaded on a thread behind it, the same title taken over), on the prebuilt city as on
		# the phone. Every other run has flags and so loads the game at once. The line it waits for
		# is main.gd's when that title goes. 8000 frames: with no display every frame spent waiting
		# for a thread under the title waits 8 ms (boot.gd `wait_frame`), so the scripts' load takes
		# about 850 frames in the cloud, the map's two big files about 35 and the start's sectors up
		# to 8 s more; without that wait the run spent all its frames before the files were in.
		# ENGINE_TOKENS: the engine's exit line for the index's threaded load (see `problems`); 23 is
		# its count for the index's 12 files (W4 of the walls look added the panels' material and its
		# shader: 19 before, 21 after; the switch to panels, 2026-12-05, the wall marks' material and
		# its shader, which only a panels bake puts in the index: a classic bake still leaves 21), a
		# count to change only with them.
		boot-run) skip_prebuilt "run: boot" || ENGINE_TOKENS=23 game boot 8000 "^boot: the boot scene's title stayed up" --boot --prebuilt --title-choice=continue ;;
		# TD-20: the real game on the prebuilt city, through the real input: the garage card with the
		# full map over it stays paused when the map closes; each card alone pauses and lets go.
		pause-run) skip_prebuilt pause-run || check pause-run '^check_pause:' --fixed-fps 60 --script res://tools/check_pause.gd -- --nosave --notitle --prebuilt --garage ;;
		# Architecture audit 2026-12-22, step 4: the real HUD, phone and activity director together, every
		# running activity (and every moment between) against every offer; two parts run side by side in CI.
		offerpairs-runs) skip_prebuilt offerpairs-runs || check offerpairs-runs '^offer_pairs:' --fixed-fps 30 --script res://tools/check_offer_pairs.gd -- --nosave --notitle --prebuilt --wedding-quest=on --pairs-part=runs ;;
		offerpairs-moments) skip_prebuilt offerpairs-moments || check offerpairs-moments '^offer_pairs:' --fixed-fps 30 --script res://tools/check_offer_pairs.gd -- --nosave --notitle --prebuilt --wedding-quest=on --pairs-part=moments ;;
		classic) game classic 600 "" --controls=classic ;;
		ios) run_ios ;;
	esac
done

print -r -- ""
print -r -- "check                    result   time  detail"
print -r -l -- $rows
total=$(( passes + warns + fails ))
if (( fails > 0 )); then
	print -r -- "RESULT: FAIL ($fails failed, $warns warned, $passes passed of $total)"
else
	print -r -- "RESULT: PASS ($passes passed, $warns warned of $total)"
fi
missing="screenshots (tools/shots.sh, then look at them), the bench before/after"
(( ${want[(Ie)ios]} )) || missing+=", the iOS build (--ios)"
print -r -- "Not covered: $missing, the phone."
(( fails == 0 ))

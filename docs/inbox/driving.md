# Inbox: Driving, traffic, races, police, the helicopter and boats

Lines the change notes found and did not fix, folded on 2026-11-30 from `docs/changes/` (one line each: the
note's date, its pull request, the line). Sorted into lanes by keyword, so a line can sit in the wrong
lane: move it. A lane's thread takes from here: fix it (its change note says `fixed:`), move it to
`docs/BACKLOG.md` as an item, or strike it as stale (`~~line~~ stale, date`). Rules: `docs/inbox/README.md`.

## Open (81)

- 2026-11-12 (#677): 13 activities still carry their own state machine (`roundup_job`, `courier_race`, `shisha`, `bar_crawl`, `missions`, `ev_tow`, `rave`, `jobs`, `boat_race`, `rides`, `trend_job`, `rivals`, `street_meet`); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-12 (#678): 12 activities still carry their own state machine (`shisha`, `ev_tow`, `rave`, `missions`, `boat_race`, `rivals`, `street_meet`, and the jobs family: `jobs` with `courier_race` and `roundup_job`, `rides`, `trend_job`); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-12 (#687): the boat race's first rings are not up during the 3-2-1, they appear at START! (`_update_rings` runs before the grid's stage is set and not during the countdown); left as it was in this move, the old script did the same
- 2026-11-12 (#687): 7 activities still carry their own state machine (the jobs family: `jobs` with `courier_race` and `roundup_job`, `rides`, `trend_job`; `rivals`; `missions` last, with the offer pacer); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-12 (#682): 10 activities still carry their own state machine (`rave`, `missions`, `boat_race`, `rivals`, `street_meet`, and the jobs family: `jobs` with `courier_race` and `roundup_job`, `rides`, `trend_job`); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-12 (#685): the club's ring keeps the pin's cyan after the first race (the ring by the drag's start, and the first ring of the next night), while the arrow is the club's red again; left as it was in this move, the old script did the same
- 2026-11-12 (#685): 8 activities still carry their own state machine (`boat_race`; the jobs family: `jobs` with `courier_race` and `roundup_job`, `rides`, `trend_job`; `rivals`; `missions` last, with the offer pacer); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-12 (#675): lanedrive-grounded (about 4 min) is still local only; it could join the full set once the runtime city is built once per shard
- 2026-11-12 (#684): reword "In Busy traffic a rival drives through 3 to 14 cars a race and is stopped dead by the game 2 to 11 times: its brakes stop at 10 m/s² (`traffic.gd` `_drive`) (steps 4a, 4b)": after step 4a it is up to 11 cars a race and up to 9 dead stops (150 cars in the 110 races for 152, 80 s inside one for 114 s), the line's speeds are braked for with the rival's own brakes, and the brakes behind another car still stop at 10 m/s² (step 4b)
- 2026-11-12 (#683): 9 activities still carry their own state machine (`missions`, `boat_race`, `rivals`, `street_meet`, and the jobs family: `jobs` with `courier_race` and `roundup_job`, `rides`, `trend_job`); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-12 (#681): 11 activities still carry their own state machine (`ev_tow`, `rave`, `missions`, `boat_race`, `rivals`, `street_meet`, and the jobs family: `jobs` with `courier_race` and `roundup_job`, `rides`, `trend_job`); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-13 (#737): noted: "Racer AI rebuild": 6b-1 done, 6b-2 and 6b-3 left
- 2026-11-13 (#709): the free camera is orthographic like the game's; an eye-level perspective camera is not built (nothing asked for it yet)
- 2026-11-13 (#723): `rivals.gd` still asks `jobs.busy()` and `jobs.ride_offered()` for every side job, and it cannot change while the racer-AI rebuild has it: main.gd hands it a stand-in with those two answers (`JobsForRivals`, marked `WORKAROUND(arch)`, tech-debt TD-1). It goes when `rivals` moves to the kit
- 2026-11-13 (#723): 2 activities still carry their own state machine (`rivals`, once the racer-AI rebuild has left it; `missions` last, with the offer pacer); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-13 (#695): 4 hops the player's car could not prove (3 with no street into them or no way on in the drive, 1 touched something fixed on Berka Joselewicza)
- 2026-11-13 (#691): the night club's pack race (street_meet.gd) has no race links (step 6b)
- 2026-11-13 (#691): a race difficulty option (F, 2026-11-13: "maybe later"): an easier / harder setting for the rivals' pace and passing in traffic, built on the skill profiles (ladder.gd), never a rubber band; after step 6a's tuning
- 2026-11-13 (#710): a race difficulty option (F, 2026-11-13: "would be fine to add a difficulty option later"): easier or harder by the rivals' skill profiles (`ladder.gd`), never by a rival that waits for the player; after step 6a, with tech-debt TD-12 (the difficulty layer)
- 2026-11-13 (#710): the pack race, Trzy mosty's field and the police have no lights and no result report (step 6b)
- 2026-11-13 (#710): no street race is in Praga yet, so Seba's home district never shows (step 6b or a new race)
- 2026-11-13 (#710): Independence in traffic still fails: 37 % for the worst pair over its draws and 63 % in one race (Pani Halina's first race from Leszczyńska in Busy traffic behind a player who never moves); 31 and 47 % on main's run. Probably her home shortcuts changed which streets she queues in (not traced); the fix is still the delay by street and light (step 4b's found line)
- 2026-11-13 (#692): 4 activities still carry their own state machine (`jobs` with `courier_race`; `rivals`; `missions` last, with the offer pacer); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-13 (#688): 6 activities still carry their own state machine (`trend_job`, `rides`, `jobs` with `courier_race`; `rivals`; `missions` last, with the offer pacer); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-13 (#735): 56 private fake classes in 31 checks remain for the next groups (23 `FakeMap` and 3 `StubMap`; then radio, sounds, traffic and the rest)
- 2026-11-13 (#739): 39 private fake classes in 18 scripts under `game/tools` (16 of 121 checks) remain for group 3 (the builders' stub map first, then the radio, the sounds, the walkers and the rest); 20 of them are in the racer work's scripts
- 2026-11-13 (#690): a call that cannot ring (the phone is busy, the caller is too near) still puts its next try the whole cool-down away: the look sets the DESKA's, Mrożulo's and Zuzia's next time before it asks. The old script did the same; kept
- 2026-11-13 (#690): 5 activities still carry their own state machine (`rides`, `jobs` with `courier_race`; `rivals`; `missions` last, with the offer pacer); each moves to the kit in its own pull request (tech-debt TD-1)
- 2026-11-14 (#760): a T-boned traffic car slides off its line harder with v2 (`shove_side` up to 0.8) but does not spin: traffic.gd has no yaw of its own for a hit car
- 2026-11-14 (#740): noted: "Racer AI rebuild": 6b-2 done, 6b-3 left
- 2026-11-14 (#744): the M key and the pad's A do not press a street race's result card (no activity of the kit takes them for it, and the rescue line they fall through to is paused under the race): only a tap closes it; as before the move, kept
- 2026-11-14 (#777): `soft_things.gd` (#776) writes the car's velocity itself, against the city objects plan's rule that the car applies a returned cost; no `WORKAROUND(arch)` mark and no tech-debt row yet
- 2026-11-14 (#777): the police soak and the race marks run only locally; the soak's dice come from the clock (one run in six fails on main)
- 2026-11-15 (#786): the light garden's projection does not react to the car or walkers yet (the real one has motion sensors)
- 2026-11-15 (#852): the one map list (first-hour onboarding plan) can group its rows by each mark's new `group`; the rivals have their own layer for it, drawn nowhere yet
- 2026-11-16 (#908): Mike uses the car's whole top speed, so the ladder could only be compressed from below; a Hard difficulty (never a rubber band) would need a car faster than the player's, which the rule "nobody over the player's car" forbids
- 2026-11-16 (#910): the "?" marks exist only for the garage and the BUW cassette; the ride, race, rescue call and police first steps have no fixed place (QUESTIONS 2026-11-16, seven defaults)
- 2026-11-16 (#911): the game clock still reads 14:00 after the morning flight (buses, crowds, clubs and the radio's hours read it); a morning clock for the first session would be its own change
- 2026-11-16 (#872): the rivals are names, not faces, in the Rivals row; portraits (PixelLab) would read faster
- 2026-11-16 (#872): the RIVAL marker layer (TD-13 step 2) is still drawn nowhere; the six on the map itself is a follow-up
- 2026-11-17 (#924): PostHog (project 351865, EU) marks every beta event `$virt_is_bot=true` and `$virt_traffic_type="Automation"`, so any bot-filtered view shows 0 players. Likely cause: the posthog-godot SDK's user agent (unconfirmed). To investigate later, not fix now: confirm the cause, then set a normal user agent or override the property in the SDK call, and check the dashboard filters
- 2026-11-17 (#924): the events `heli_landed`, `garage`, `save_problem` and `stats_off` never appear in PostHog data. To check later whether they are wired and fired, or only defined
- 2026-11-17 (#921): the m-courier-race and lore-notebook screenshots still show PÓŁNOC FM and 12/72 in their HUD; re-shoot them with the new set
- 2026-11-17 (#920): the top-down camera's feel on the phone (zoom with speed, Point steering) waits for PHONE-CHECK 7d
- 2026-11-19 (#954): the street races have one GO and no countdown (F's #948); the drag's lights and the boat race keep their 3, 2, 1 beeps. Levels are set by file loudness only: by ear on the phone (PHONE-CHECK 15r)
- 2026-11-19 (#935): the real pergola follows the round end's curve; ours is a straight 5 m grid inside it, which reads the same from the game's camera
- 2026-11-19 (#955): police could react to the Kukuryźnik Mob (a "znowu oni" bubble from a patrol nearby)
- 2026-11-19 (#940): the traffic sounds' levels, pitch bend and loop seams are judged only by ear on the phone (QUESTIONS 2026-11-19)
- 2026-11-19 (#947): engine sound, later and not a priority (F, 2026-11-19): a livelier, more arcade engine (V6 or V8, game feel over realism); the recorded small four-cylinder takes did not sound like an engine to F; V6 and V8 takes (idle, mid, high, two each) are waiting in the project files (sound-car/engines-v6-v8) with the rest of the car takes (sound-car/); tyre roll, wet tyres and the collision sounds could also improve
- 2026-11-19 (#952): added: UI kit steps 1b to 4 (Theme on the root, HUD, map and quests, garage/end card/title/club/police)
- 2026-11-20 (#987): first start asks the player for a name and an avatar (F 2026-11-20): the name and a picked or generated avatar show on the start screen and in the game, and become the player's profile for the future online leaderboard (the leaderboard is already in the backlog under the taxi rework). A generated avatar could use the same pixel-portrait style as the speaker portraits (an ElevenLabs trial gave a matching 256 px bust, one generation about 190 credits). A name and avatar sent to an online leaderboard is personal data, so the privacy page and the store answers must change in the same PR. Every ElevenLabs avatar generation needs F's yes first (it spends credits).
- 2026-11-20 (#981): players with a saved view keep their own zoom; only fresh saves and Settings resets start at 65 m
- 2026-11-20 (#963): main.gd hands the easter eggs (`eggs.setup`) a dictionary with `jobs`, `weather`, `missions`, `rivals` and `tod` in it, which eggs.gd never reads (it reads `hud`, `bubbles`, `dialogue`, `wallet`, `map`, `graph`, `car` and `traffic`). b8 keeps the dictionary as it was, so a later change can trim it
- 2026-11-21 (#991): under the panels look a hoarding carries no banner (its sheets are panel pieces that fall flat when the car breaks them); showing banners there needs panel_states.gd to lay the banner down with its panel
- 2026-11-22 (#1012): R1 leftovers from the plan's 0a: a fast police unit from class A, classes for the drag rivals, pay rising with the class, the class badge on the garage card and MOJE AUTO
- 2026-11-22 (#1012): the garage plan (docs/design/garage-and-cars.md): eight parody cars to buy (200-2,400 zł) with their own feel, four parts per car in three levels, a tap nitro with bottles refilled by near misses and drifts, a 3D car viewer, a MOJE AUTO screen on the map, the workshop and car lot at Twarda and Emilii Plater; phases P0-P5 wait on F's approval
- 2026-11-22 (#1012): the drift quest plan (docs/design/drift-narodowy.md): Darek's call, a Pro-Am drift night inside the National Stadium as its own scene, two tracks, the drift technique (handbrake, assist, transitions, smoke), scoring with zones and judges, tandems with recorded rivals, the Bawarka 3.2 Drift as the prize, drift lore and memes; phases D0-D3 wait on F
- 2026-11-23 (#1017): activity_end says how="done" for a race given up with ✕; chase_end fires for pull-overs with no chase
- 2026-11-23 (#1090): the sobriety check is a drink-driving reference next to THE TAPCZAN's beer; it is on the age-rating revisit list (docs/store/release.md) for before the public release
- 2026-11-24 (#1047): the komis car lot beside the workshop (garage plan section 7)
- 2026-11-24 (#1043): phone check owed, four angle buttons at 375 pt and driving from straight above
- 2026-11-25 (#1067): a run that finishes lost (a lost boat race) also counts as played; a later idea is to count only wins
- 2026-11-25 (#1068): the traffic islands on the right, left and top of Rondo Dmowskiego have no grass
- 2026-11-26 (#1097): the plan's 3D-to-pixels viewfinder transition is a block wipe for now; the camera ease over the roundabout before it is still ahead
- 2026-11-26 (#1111): eggs.gd still treats a removed car's cell as taken (harmless: a prop just avoids an empty spot)
- 2026-11-26 (#1119): name clashes to settle in text: TESŁO's Bartek against the rival Bulwar Bartek; three Zbyszeks
- 2026-11-27 (#1131): street_meet.gd's smoke has the same material as the stadium's had before its fix (alpha, render_priority 0), and the post-process quad paints such puffs over (beacon.gd, heli.gd); check it in a shot and give it render_priority 1
- 2026-11-27 (#1131): (fixed, PR review) the hidden HUD took touches in the stadium, the stadium kept processing after a visit, the car smoked under the result card, the DEV entry ignored the director
- 2026-11-27 (#1158): fixed (review): a parked leader skipped run 2 (Hrabia capped behind a stopped car scored nothing; parking won 13 of 16): past 1.5 s at a crawl he drives his solo lap; T4b holds it
- 2026-11-27 (#1158): fixed (review): a chase was all or nothing (a held touch fired a second KONTAKT a second later and dropped the whole pile): a touch pushes the chaser back to 0.5 m under the leader's speed, the next counts only after the cars were apart, and the second and later cost half the pile; no KONTAKT in Hrabia's over-hold or a second after the leader brakes hard
- 2026-11-27 (#1158): fixed (review): a won quest came back after a reload (its name and Darek's pitch were read before the save), the consolation money paid on every loss and every WYJDŹ (now once ever), the win paid only on ODBIERZ (now on the result card), ✕ on the drive silenced Darek for the session, BANKED over the result card, PONÓW shown in the final, the warm-up's unscored pile number
- 2026-11-27 (#1141): adds: the top two cars need respect (wallet.respect: the Porsza 340, the Mruczelago 640, the ladder's Seba and Mike rungs); nothing in the shop is class S, so the Trzy mosty final stays the hardest race
- 2026-11-27 (#1141): Polonez-style "sturdy in crashes" is not built (the plan cut weight per car); the Bolonez and the Kadilak are heavy only in their steering
- 2026-11-27 (#1126): after a clean getaway no cordon car chases, by design (nobody was boxed in); the three patrol cars of the raid still chase at koguty 2
- 2026-11-28 (#1182): Tajny klient's result (gold for winning the Porsza race) waits for #1105 to land, since it changes tajny_klient.gd
- 2026-11-28 (#1190): ŁUBER's and the job stands' drive-by request cards are not held for the opening (they come from where you drive, not a phone); the hold covers phone calls only
- 2026-11-29 (#1205): no friend model stands at the place, so the bubble shows beside the slow car; a friend figure there is for later
- 2026-11-29 (#1207): the card shows whatever the hour, because the last chapter in order (the boat race) is the dawn one already; a chapter finished last at another hour still gets the dawn words
- 2026-11-29 (#1195): plan v3's lines "Taras Pałacu" (helicopter) and "Jarmark" are not on napkin.json yet; it holds F's 14 from 2026-11-26
- 2026-11-29 (#1201): the TESŁO (chapter 3) has no start place, so it gets no star; the helicopter hint for it (fix-plan v2) is still to do
- 2026-11-29 (#1210): added: hints.gd hint `tesla` (tips.json words, the HELI chip's ring), shown once: in free driving while chapter 3 is the story's next and the player has never flown, or while Bartek's run waits for the helicopter on the ground (ev_tow.gd `needs_heli`, `story_next`)

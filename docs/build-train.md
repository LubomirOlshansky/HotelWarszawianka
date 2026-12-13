# The build train

Moved out of docs/WORKFLOW.md on 2026-12-13 (unchanged). Origin: 2026-11-15, docs/design/tech-plans-review-2.md section 8.

Every plan ends a stage with "F looks on the phone", so the build has a beat of its own:

1. **When.** A build is cut when `docs/PHONE-CHECK.md` has 15 open lines or three days have
   passed since the last build, whichever comes first. The coordinator names the commit.
   The daily Codex review's accepted sha must cover that commit with no open S1 in its log
   (skill `codex` section 6); if it does not, run it on the gap first.
2. **The build gate at that commit**, on the Mac (one thread's run): every `local` step of
   `tools/ci_steps.txt` (no pull request runs them: the autopilot runs, the soaks, the streaming
   walk, the race marks, the sector order; the nightly runs them on Linux too, and its last
   summary goes into the build's note next to the Mac's run), `tools/verify.sh --ios`, the bench on both city paths
   against the last build's numbers, and one 60-second run of the build exported with the release
   template (what TestFlight ships), launched with no flags: the title, the city, no error (TD-21:
   only that template shows how a release build answers a script error; added with TD-4 a2, #798).
   When `lane_graph.gd`, `traffic.gd`, `race_*.gd` or the map's lane links (`tools/lane_links.py`)
   changed since the last build, also the full racer bench, `tools/race_bench.sh` (about 4 min),
   against the Mac marks in `game/data/race_bench.json` (#762; added after RT-2, #841). When `foliage.gdshader` or the trees in `map_builder.gd` changed since the last build, also the bench
   framed on Pole Mokotowskie (`--at=950,-850 --heading=60 --size=150`, by day, shadows on, High and Low) against
   the last build (owed by the trees PR #857: park triangles 0.70 M to 1.09 M, the Mac frame time not measured yet). Every build also gets one rival race smoke run with the game's own flag (`godot --path game --quit-after 7200 -- --race=6 --nosave`, about two minutes, Bulwar Bartek put just ahead: the race starts, the finish card shows) and one REWANŻ run (lose that race, press REWANŻ on the card: both cars back on the start line and a fresh countdown); added with The Six, #862. When the build's marketing version (`application/short_version` in `game/export_presets.cfg`) moves, `config/version` in `game/project.godot` moves with it in the same commit: the pause card shows that one under its title ("v0.1", the DEV page's seven taps) and nothing syncs the two (#875). Each step's result goes into the build's note. A red step
   is fixed, or its feature is switched off for this build; the build does not wait for a
   redesign.
3. **F's yes** for each upload, as before. Then one sitting with `docs/PHONE-CHECK.md`, top to
   bottom; answered lines leave the page.
4. **No default a player feels changes between builds** without a line on that page.
5. **At each build the Waiting list of `docs/QUESTIONS.md` is triaged**: an entry older than
   two builds whose default is built and blocks nothing moves to Answered as "default stands".

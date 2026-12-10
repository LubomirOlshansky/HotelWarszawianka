# Godot add-ons (moved out of CLAUDE.md, 2026-10-31)

Pre-approved (the user, 2026-10-30): install without asking, one at a time, free only, and
name it in the PR. Prefer GDScript-only
add-ons under MIT or CC0; a native GDExtension needs iOS binaries (most don't ship them), so
check it on the phone before relying on it. Each goes in `game/addons/<name>/` with its
licence file kept, gets a CREDITS.md line (name, author, licence, URL, version), and must keep
the performance budgets. **Installed:** Debug Draw (HardPixel, v1.1.0, loop 3a; GDScript only,
loaded only with `--debug-roads`); Phantom Camera (Ramokz, v0.11.0.3, the camera loop; it runs
the fly-in and target-look tweens only, the follow camera is `follow_camera.gd`; its editor plugin
is off); beehave (bitbrain, v2.9.3, loop 3g-1; the police units' behaviour trees, ticked by
hand at 5 Hz; editor plugin off, no autoloads: `police/police_tree.gd` has a lean `_ready`; one
local line in `debug/debugger_messages.gd`, no messages without a debugger); Dialogue Manager
(Nathan Hoad, v4.1.0, loop 3g-1; the pull-over's flow, `dialogue/police.dialogue` compiled at
runtime by `police.gd`; editor plugin off, so no import plugin and no autoload). Autopilot (ramenvr/autopilot, release v1.0.0-c84203c of 2026-11-19 (Autopilot-Godot.zip, 1.6 MB, sha256 56ad876e, from github.com/ramenvr/autopilot), addons/autopilot, 2.0 MB, Apache-2.0; first added 2026-11-02, updated 2026-11-06 (v1.0.0-753232a, from 848084e) 2026-11-14 (to v1.0.0-1cb2383: the release's files with CRLF made LF, `agent_service/` left out, so the CLI comes from the same release; stray ui/history.gd.uid gone) and 2026-11-24 (to v1.0.0-c84203c, the latest release, the one the Mac hunts of 2026-11-23 ran on; same way, lib/trace.gd new; upstream main is 2 README commits past it); the free-play playtester, skill
`autopilot-playtest`; GDScript only; **off in git**: `tools/autopilot.sh on|off` turns the editor
plugin and its `AutopilotPlaytest` autoload on for a Mac run; excluded from every export and the
export scripts refuse to run while it is on). PostHog (PostHog, posthog-godot v0.1.4 of 2026, from github.com/PostHog/posthog-godot, addons/posthog, 136 KB, MIT, added 2026-11-15; the beta's anonymous play stats, docs/STATS.md; GDScript only; marked experimental upstream, real iOS/Android devices not yet verified by PostHog; editor plugin and autoload **off**: `play_stats.gd` makes the one instance, only in a release build with the setting on and the token file, so CI, benches and `--nosave` runs never start it). **Our own, not an add-on:**
`addons/nw_android_export/` (an editor plugin, on; it only marks Vulkan required in the Android
export's manifest; docs/archive/DEVELOPMENT-full.md "Android (Google Play)"). Candidates when a loop
needs them: Folder Import Rules, Lente photo mode, the In-app Review and Share plugins.

Taxi ride stories (2026-11-07): Dialogue Manager not used, because the story is three lines said while driving (bubbles at distance marks, the chatter budget) and one two-button side card that times out; the police balloon is a stopped-car scene. Beehave not used (no agent behaviour).
Zagłębie Kebabowe (2026-11-02): Dialogue Manager not used, because the craft shop's only choice is a two-button job card and the rest are single vendor lines (JSON bags); Beehave not used.

Default (2026-12-10): neither add-on outside the police and authored branching scenes; read the two sections below only when a new behaviour picks between 4+ states or a scene has player choices. (They were the skills `beehave-trees` and `dialogue-scenes` until 2026-12-10.)


## Beehave: when and how

**Decide.**

Use Beehave only when ALL hold:
- the agent chooses between **4 or more behaviours** by conditions (patrol, chase, search, give up ...), not a linear script;
- **few instances at once** (about 10 or fewer ticking); it must not be a crowd;
- it can tick at **5 Hz**, not every frame.

Do NOT use it for: traffic, buses, trams, pedestrians, crowds (data-oriented loops, the phone's
frame grows with node count); race and job flows (`rivals.gd`, `jobs.gd`: linear state
machines with tested gates); anything per frame. A 2 to 3 state machine stays an `enum` and
`match`. Rewriting working code to Beehave needs a player-visible reason; "cleaner" is not one.

**Build (the pattern that exists).**

- Tree root: `scripts/police/police_tree.gd` (lean `BeehaveTree`: no editor plugin, no
  autoloads, `set_physics_process(false)`). Copy it; never enable the add-on's plugin.
- Leaves: `scripts/police/bt/` (`is_phase`, `is_role`, `is_pull_over` conditions; `unit_action`
  action). Add a small leaf rather than a big one; conditions read the unit, actions move the
  unit's car through the traffic API.
- The owner (`police.gd`) ticks the trees by hand at 5 Hz, only for units near the player
  (guards: 6 nearest within 150 m). Escalation and game rules stay in the owner, not in leaves.
- No new draw calls, no per-frame work; add a `spent_usec` timer and report bench before/after.
- A check in `game/tools/check_*.gd` (see `check_police.gd`) and its line in `tools/verify.sh`.
- New add-on file edits: keep the single local line in `debug/debugger_messages.gd`;
  note the change in docs/ADDONS.md.

Reference: docs/ADDONS.md, archive "The add-ons" (grep `beehave`), `/mnt/project-files/addons/beehave-dialogue-manager.md` if present.



## Dialogue Manager: when and how

**Decide.**

Use Dialogue Manager when the text is an **authored scene**: several lines in order, with
**player replies that change what happens** (a caution, a fine-free outcome, a job accepted).
Examples: the police pull-over (done), Halina's first call, the final's set-piece.

Do NOT use it for: radio host, driver shouts, bubbles, signs, job and mission card text, crowd
barks. Those are random single lines from `data/dialogue.json` through `dialogue.gd line()`
(no-repeat bags, notes like `{"only": "roof"}`), which suit them better. A scene with one line and
no choice is just a `line()` call.

**Build (the pattern that exists).**

- **Flow only** in `game/dialogue/<scene>.dialogue` (titles `~ name`, `=> END`, `- reply => next`,
  `$> talk.done_x()` mutations). **Words** in `game/data/dialogue.json` (Polish + English, warsaw-tone
  skill), picked by `{{talk.say("group", "tag")}}`.
- A small state object like `scripts/police/police_talk.gd` (`RefCounted`, `say()` returns the Polish
  and keeps the English for the balloon; callbacks for outcomes) is passed as `extra_game_states`.
- Compile at runtime while the city builds, as `police.gd` does; the editor plugin stays off (no
  import plugin, no autoload); clear the resource's reference cycle at exit like `police.gd`.
- Keep files small (a 30-line file compiles in about 70 ms); several small files beat one big one.
- Every Polish line has its English; no brands except parodies (warsaw-tone).
- A check that walks the scene and the outcomes (see `check_police.gd`), added to `tools/verify.sh`.
  Note the change in docs/ADDONS.md.

Reference: docs/ADDONS.md, archive "The add-ons" (grep `Dialogue Manager`).


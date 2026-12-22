# Rivals: easier or harder, the player's choice (built 2026-12-04)

ROADMAP "Race difficulty option (F, 2026-11-13, later): easier / harder rivals by skill, after step
6a" (racer AI step 6a is in). A player setting, not TD-12's soft skill estimate (that stays a tech
wave on hold): the player picks, nothing measures them. (Opus planned, Fable critiqued, Opus built;
this page is the cut after the critique.)

## 1. Before

- Each rival's skill is fixed numbers (`ladder.gd` RUNGS: `share` of the road's racing speed,
  `race_accel`, `brake`, `lat` the corner pull), Halina 1 pip to Mike 6.
- The one thing that follows the player is the easier rematch: `Ladder.ease_of(losses)`, 5 % slower
  per race lost in a row, at most 15 %, `Ladder.eased(stats, ease)` (share and lat, floor SHARE_MIN
  0.58). It changes between races, never during one. No rubber band (F); only `effort_of` by the gap
  and the capped catch-up.
- The same kindness, by its own count, holds for the night race (`wallet.count_meet_race`: a place off
  the podium adds one, a win clears it) and the Bokiem final (`drift_bot.gd` `hrabia_needle`: his needle
  2.5° shallower per final lost in a row, 33° at least).

## 2. The setting

**GRA → "Rywale · Race rivals": LUZIK · NORMALNIE · OSTRO (EASIER · NORMAL · HARDER)**, a steps row
beside the traffic's (one row, so GRA does not grow and shrink the panel: check_hud), default NORMALNIE, saved in settings.cfg `[game] rivals` (0, 1, 2), out-of-range
values clamp. PRZYWRÓĆ DOMYŚLNE puts it back. Read at each race's start; a change counts from the
next race.

## 3. What it changes

- **EASIER** (`Ladder.race_ease`): an ease of 0.12 on top of the rematch's, the sum at most
  EASE_TOP 0.20, never under SHARE_MIN (share) or LAT_MIN 7 m/s² (corner pull, town traffic's own).
  And no catch-up (`Ladder.at_level`: `catch` 1.0): the critique showed the catch-up (1 + 0.6 ×
  (1 − 3 × ease)) would still put a 12 % slower rival on the player's tail, which reads as a rubber
  band.
- **HARDER** (`Ladder.at_level`): the racer's clean day, not more speed. Half the mistakes, 10 % more
  pull off the line and braking, up to the ladder's best (13.5 / 13.0 m/s², far under the car's).
  The share and the corner pull are never raised: the critique showed a raised grip passes the car's
  19 m/s² once traffic.gd's corner effort (× 1.15) is on, and that capping it would flatten the top
  of the ladder (Zbyszek level with Mike). The catch-up is unchanged; the rematch's kindness stays.
- Which races: the six rivals and the final (rivals.gd `_tuning` / `_new_session`), the street
  meet's club (street_meet.gd). Not the guided first race against Halina (no level at all: the
  tutorial is the same for everyone), not HARDER on her gentle day (EASIER still applies), not
  Kebabulo's opening race (the story's), not the crazy drivers (no race), not the boat, drift or
  chair races (no racers on Ladder profiles).
- Pay, stakes and respect do not change (parked: docs/questions/2026-12-04-rivals-level-pay.md).

## 4. Owners

- Setting: settings.gd (`rivals`, `player_defaults`), settings_panel.gd (`RIVALS`, a `_steps` row beside the traffic in
  GRA's second column), main.gd `_on_setting` / `_settings_state` (net zero lines:
  the `tajny` arm became one line like `ghost`).
- Rule: ladder.gd (`level_of`, `race_ease`, `at_level`, `eased`'s LAT_MIN). rivals.gd and
  street_meet.gd copy `ctx.settings` in `install` and read the level at the race's start. No new
  script, no saved value outside settings.cfg, no new flag (the race bench takes `ease` in its spec).
- Words: no diacritics on purpose (the "Polish literals" ratchet): Luzik, Normalnie, Ostro.
- Beehave / Dialogue Manager: not used (no new behaviour; numbers on existing racers).

## 5. Checks

- check_ladder `_levels`: `level_of`, `race_ease` (rematch adds, EASE_TOP, the first race takes no
  level), `at_level` (gentle day no HARDER), every rung, the final and the club on both levels through
  `_skill` (the car's limits), EASIER never faster and with no catch-up, HARDER never a higher share
  or grip and the grip × GRIP_EFFORT_MOST under the car's, the six in order.
- check_settings: the default, `player_defaults`, the round trip, a bad value clamped.
- check_rivals and check_street_meet pass unchanged (NORMAL is the old race).

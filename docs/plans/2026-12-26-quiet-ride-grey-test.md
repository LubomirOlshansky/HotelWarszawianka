# Quiet ride, part 1 (the grey test): where it stands

**On hold.** F paused the Drive mission on 2026-12-26, before any game code was written. This note keeps the
design worked out from the code, so that the build can start from here. The plan itself is
`2026-12-26-quiet-ride.md`. Nothing below has been built, run or measured; line numbers are from 9051e0c.

## New files

- `game/scripts/quiet_ride.gd`: the activity, modelled on `boar_rush.gd` (lent car, own state put back at every ending).
- `game/scripts/night_watch.gd`: patrols, what they notice, cones, radio, small lamps at the screen's edge.
- `game/scripts/quiet_garage.gd`: the bare level -2 with one guard. `game/data/quiet_ride.json`: course and beats.
- `game/tools/check_quiet_ride.gd`, modelled on `check_boar_rush.gd`; flag `--quiet-ride=go|bot|minus2|0`; two DEV buttons.

## Course

- Meeting 1, lit, lights on: Prosta westbound from the Norblin gate (-2192, 207) to Wronia, about 390 m.
- Meeting 2, dark: Wronia north to about (-2611, 80), about 218 m.
- Meeting 3, a choice back to the gate: Wronia south and Łucka east, dark, about 590 m, two patrols; or Prosta west,
  the roundabout and Prosta east, lit, about 957 m, one patrol. This turns the plan's "short avenue, long yards" round:
  Łucka east of Wronia is one-way east, and the dark way is the shorter one on the map.
- Lamps on the map: Prosta and the roundabout are densely lit; Łucka and Wronia north are dark.

## Rules

| | Lights on | Lights off |
|---|---|---|
| Under a lamp (nearest under about 25 m) | not noticed | seen from 30 m |
| In the dark (over about 30 m) | seen from 45 m | seen from 8 m |

- Over 50 km/h, a hit or a red light is heard from 45 m all round. A cone fills in 1 s, then a chase starts.
- The drawn cone and the sight test use the same cut rays (24 per cone, about 10 a second), so what is drawn is what sees.
- Rating from 5,00: seen -0,20, a bump -0,10, a chase -0,50. The view is 46 m through `close_shot`.
- The gas is on or off in the classic controls, so holding under 50 may be hard: try a soft stop near 48 km/h.

## Hooks in existing code

- `main.gd:5918` sets `car.lights` every frame: it has to obey a new `car.dark`.
- `car.gd` `BORROWED` needs an id of its own for the lent Kadilak, because players can own "kadilak".
- `hud.gd` `set_horn`: an icon kind for the LIGHTS button.
- `police_unit.gd`: a role "watch" (no siren, 25 km/h, ordinary driver). `police.gd`: `watch_to_chaser`, a quick catch
  without the talk, shorter sight of a dark car on a dark street. This part needs the audit's GO and an A56 number.
- `wet_streaks.gd` `lamp_over` can say whether a lamp is near; pass it through the context.
- Also: `main.gd:1923` (list of activities), `main.gd:5283` and `settings_panel.gd` (DEV), `dev_flags.gd`,
  `check_offer_pairs.gd` lines 54 and 370, `verify.sh`, `ci_steps.txt`.

## Open

- A room far from the city unloads the streets behind the player, who has to come back to them loaded.
- After a chase the patrols must be laid again out of view.

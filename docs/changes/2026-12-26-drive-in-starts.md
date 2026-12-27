- Missions start the moment you drive into their circle, with no braking: pick one on the map or the phone and it begins at any speed. The circles are bigger too.
- Drive through a circle by chance and its offer comes up by itself; say no or drive on, and it leaves you alone for a while.
- Friends and kebab stands you picked on the map also count from further away and at any speed.
- An offer that comes up while you drive keeps off the gas and the brake: with no room for all its words it shows only its title and buttons until you stop.

## Backlog
- fixed: the Karowa rally's offer lay over both pedals, so braking or the gas took it (found by playing this change)
- fixed: a mission picked on the map stays there, and can be taken off, right up to its circle; before, its pin went 25 m short while the start stayed armed (code review PM-01)
- fixed: a circle only driven through shows no offer while a kebab order is on its way (code review PM-02)
- found: the timed boar round-up (DEV only, `boar_rush.gd`) still asks the player to stop in its 5 m circle and press a button; its own thread moves it to `circle_tick`
- found: with an offer up, the helicopter button does nothing and says nothing
- fixed: the bus tour, the races, the pub and the office door asked the player to stop in a small circle and press a button (F, 2026-12-26)

## Evidence

The rule and its numbers are in `game/scripts/start_circle.gd`; the owner is `GameCtx.starts`, asked through `activity.gd` `circle_tick`.

| Start | Before: drawn, counted, speed | Now |
| --- | --- | --- |
| Bus tour | 5.5 m, 9 m, under 6 km/h and a button | 8 m, any speed |
| Races and the rally | 2.8 m, 7 m, under 6 km/h and a button | 8 m, any speed |
| Pub, office door | 2.2 m, 11 m, under 6 km/h and a button | 8 m, any speed |
| Kebab stand or jars picked on the map | 7 m, under 29 km/h | 13 m, any speed |
| Friend picked on the map | 30 m, under 22 km/h | 30 m, any speed |
| Friend driven past | 30 m, under 22 km/h | the same, and the drawn 15 m at any speed |

A kebab stand that was not picked keeps its speed: its order begins with no card first, so the speed is what keeps a passing car out.

`hud.gd` `brief_card` is the short form of the card; `check_call_cards` `_start_cards` holds every start's card, in both languages and both control schemes on four screens, clear of the pedals and the car at 50 km/h.

Checks: `check_start_circle` (new, step `startcircle`), and the bus, race, pub, office, friends and offer-pairs checks follow the new rule.

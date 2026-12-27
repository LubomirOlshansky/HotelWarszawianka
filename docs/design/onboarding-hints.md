# Onboarding: hints, the spotlight and the loading tips

First hour step 6 (the first-hour spec, section 6, accepted by F on 2026-11-15; the Fable
critique's defaults, F 2026-11-15 21:02 UTC). The lane file for this step: what was built, the
numbers to tune on the phone, and what is left.

## The rules (George Fan's)

Eight words at most, in the game's one language. The game never pauses for a hint. A hint shows
only to a player who has not done the thing, once (the ring's twice). Never in a race, a chase or
a scripted moment (the message director's CHASE and FOCUS contexts), nor while a card is up.

## The hints in play (`hints.gd`)

| id | words (en) | where the ring is | shows when | goes when |
| --- | --- | --- | --- | --- |
| stop | Slow down and stop in the ring | over the car | into a job's ring faster than 4.5 m/s (~16 km/h), the first two times | the car stands, or leaves the ring |
| reverse | Hold BRAKE to reverse | the brake | 3 s trying to drive in one spot (car.gd `stalled`), before the tow offer at 8 s | the car moves |
| minimap | Tap the map: all of Warsaw | the minimap | free driving after the first pay or after 60 s of it (`drive_s`), 20 s after another hint, the full map never opened; twice at most | the map opens |
| heli | Roof? Take the helicopter | HELI | a rescue only the helicopter reaches, by car | take-off |
| tesla | TESŁO from the sky: here's HELI | HELI | story chapter 3 (Bartek's TESŁO) is next and the player has never flown, in free driving; or his run waits for the helicopter on the ground | take-off |
| climb | Hold: up and down | the up pad | the first flight | the up or down pad (or key) is used |
| land | Land by the person | over the helicopter | flying within 120 m of a roof rescue's person | the pick-up |

Each hint stays 7 s at most. What was shown and two things done (the full map opened, a flight)
are in the save's [intro] section as `hint_<id>`, `hint_map`, `hint_flown`.

Left to other steps: "what next" (step
3's guide), the rival's name tag and RACE button (step 5, built), the tow when stuck (built
before, G14: POMOC DROGOWA on the context button at 8 s).

## The map's coach marks (map guidance, 2026-11-16)

"The list glows" is replaced by what F's playtest of build 11 asked for: a way to see that the
list scrolls and what the map can do. No tabs (the Fable critique), no rotating tip chip.

- **The cue.** A bottom fade and a small ▼ on the list's scroll while there is more under the
  fold (hidden at the end); a row is cut at the fold so it reads as scrollable. `rects()` has it
  as "more".
- **The NEXT card.** Pinned gold above the scroll: "First steps n/7" and the nearest step (tappable
  like its row) while steps are left; after 7/7 the main line's next step (the next rival, the
  respect to earn, the final) as words, tappable when it has a place. No map star (FIRST_JOB_ONLY).
- **Rivals** fold to one row, "RYWALE n/6 ›", under Around town; a tap opens the six chips.
- **Coach marks** `map_list` (scroll the list), `map_hold` (hold a spot to jump), `map_pin` (tap a
  place to pin it), eight words at most (tips.json `hints`), one at a time, each shown once (the
  save's [intro] `hint_map_list`, `hint_map_hold`, `hint_map_pin`; no wallet version change), each
  gone when the player does the thing or after 9 s. `hints.gd` `decide_map` / `map_tick` decide,
  `full_map.gd` draws them as a small card (the game is paused under the map, so hud.gd's spotlight
  is not used). The "?" left of ≡ plays all three again without touching the save. `--map-coach`
  shows them as if never seen.
- **The minimap hint** also fires after 60 s of free driving with no pay yet, twice at most.

## The spotlight (`hud.gd` `spotlight`)

One pulsing ring and its words, drawn on the pad canvas like the ghost finger: no node of its own,
nothing drawn when no hint is up. Targets: the minimap, HELI, the helicopter's up pad, the brake,
or the car (words over it, no ring). The words go on the side of the screen's middle and keep in
the safe area; their room is taken from the bubbles while they are up.

## The loading tips (`title.gd`, `data/tips.json`)

One line under the prompt, a new one every 4 s while the city builds; the last stays under TAP TO
DRIVE. Sixteen tips, twelve words at most, four Warsaw jokes to twelve game facts. A tip has the
`tag` of what it tells about; main.gd hands the title the tags this save has done
(`Hints.done_tags`: a job delivered, a rival raced, the map opened, a flight) and those tips go
last. The same list is DŹWIĘK → PORADY in Settings, so a tip that flashed by is not lost.

## The DEV page (`settings_panel.gd` `_dev_page`)

The Fable critique's beta settings: testers keep their preferences, our A/B switches move out of
their way so every tester drives the same car. Seven taps on the version under the settings
card's title (each within 1.5 s) open the DEV page; once open in a run, one tap does. On it:
the follow camera, handling and the lane assist; the 20 km/h zones, collisions and smashable
fences; the city's chattiness, the performance overlay and TEST. Experimental quality shows on
Obraz only once DEV was opened. The keys are the same as before, so saved values carry over.
The version is project.godot's `application/config/version` ("0.1", as the export's short
version).

## Tuning on the phone (PHONE-CHECK 10e, 10f)

- 4.5 m/s for "stop in the ring": too eager, or too late to matter?
- 3 s for "reverse": before the player gives up, after a normal three-point turn?
- The ring's pulse and the words at phone size, over a sunny street and at night.
- Four seconds a tip: enough to read twice?

## The choice card as a hook (F's playtest, 2026-11-16; Fable's spec)

The first-hour "What now?" card was flat words with three equal buttons. It is now Janusz z Paszatem asking.

- **Flow.** The choice beat (first10.gd `_fire("choice")`) calls `rivals.call_first("Janusz z Paszatem", false)`: no
  prompt, she rolls up, stops behind the car, held, and says her "call" line. The card shows when she has
  stopped, after `CHOICE_HALINA_WAIT` (12 s), or at once if `call_first` fails. START RACE goes straight to
  `rivals.first_start()` (the race to the Palm: no flash back, no second "Tap or L to race" prompt). The ✕,
  RIDES, FLY or no answer in `CHOICE_LIFE` (30 s) call `first_decline()`: her parting line, no 25 s cooldown,
  so the later race intro still works. Pacing: `choice_after` 60 -> 20 s, `choice_latest` 240 -> 150 s.
- **Layout.** 440 pt, top centre as before. Left: her face (`Portraits.badge`, 72 pt, her colour #86d3b0; the
  initial on a disc until `portraits/pani_halina.png` exists, PR #899). Right: the title, one taunt line, one
  reward line. Below: three buttons one under the other (`show_card(..., stacked)`); button 0 is the lead
  (`hud.set_card_lead(0)`: gold fill, 1.4 x taller), buttons 1 and 2 plain. Indexes and the ✕ (3) unchanged.
- **Numbers are the game's.** Reward `Ladder.RUNGS[0]["stake"]` (60 zł) and `Ladder.WIN_GAIN` (100 respect);
  the distance is `rivals.first_route_m()` (by the lanes, `graph.remaining`, rounded to 0.1 km, never a
  straight line); the ride chip's "from" is `ride_rules.gd` BASE (15 zł). The FLY chip says a mixtape on the BUW
  roof, not a rescue. The words are dialogue.json's `first_steps` group (`choice_title`, `choice_body`,
  `choice_race`, `choice_ride`, `choice_fly`); `First10.choice_words(km)` fills the numbers.
- **After the race.** Janusz's first win adds a button "NASTĘPNY: SŁOIK · 90 zł" (the next rung's name and
  stake from `Ladder.RUNGS`) that calls `rivals.call_out(i)`; the count "Rywale 1/6" stays on the card. The race
  tick's toast names Mirek's garage, and the garage intro now follows the race (`INTROS`).
- **Add-ons.** Beehave and Dialogue Manager not used: one card, one step, no branching scene.
- To tune on the phone: PHONE-CHECK 3e to 3h.

# Open Space Grand Prix: the office-chair race at the Spire (concept A)

Written 2026-11-30 by the game-designer, from F's ask (a reel of an office-chair kart racer; "a game
like this, in the bank's office at Rondo Daszyńskiego"). The four concepts and why this one is first:
`office-chair-race/concepts.md` on the project mount. **Status (2026-11-30): PR 1, the grey box, is
built, as changed by the critique of 2026-11-30 (`office-chair-race/critique.md` on the mount);
section 12a says what was built where it differs from sections 3 to 6 and 11. PR 2 and 3 are still
spec: section 13 (2026-12-03) is their plan and wins over sections 2 to 9 where they differ.** Numbers marked *guess* are first values with the way to tune them. We take the genre idea only (chairs as karts in an office); no name, character,
level or look of the reel's game.

The player's minute: stop at the Spire's canopy, GO IN, the guard waves you to floor 45, six chairs
on a grid between the trading desks, three laps round the lift core in about a minute, a payslip.

## 0. Constants that must be easy to change

| Constant | Where it lives | Value |
| --- | --- | --- |
| The parody bank's name | `game/data/chair_race.json` `"bank": [pl, en]`, and nowhere else | `["Goldmen Snacks", "Goldmen Snacks"]` (F, 2026-11-30) |
| The race's name | the same file, `ui.title` | `OPEN SPACE GRAND PRIX` (both languages: the English is the corpo joke) |

Every line that names the bank carries the token `{bank}`; `chair_race.gd` replaces it when it reads
a line (dialogue.gd already does this for `{t}`). The Polish lines keep the token in the nominative
("Biuro: {bank}"), so a new name needs no grammar fix. Check C9 fails on the literal name outside
the constant. The real bank's name is on `game/data/brand_denylist.json` `names` (PR 1, critique 12).

## 1. What exists and what this plugs into

| Need | Owner (docs/architecture/extending.md) | Notes |
| --- | --- | --- |
| The activity | the Activity kit: `chair_race.gd extends activity.gd`, no call, `start()` from the pill, `rescue_calls = RescueCalls.HOLD`, `_can_abort()` false inside | the shape of `tapczan.gd` |
| Being "inside" | the venue owner `venues.gd` (`add("chairs", inside, view, "foot")`), not a hand-OR in main.gd (TD-39) | no 3D room: `view` returns false, the city's 3D is off |
| The game | `chair_sim.gd` (pure rules, 60 Hz) and `chair_match.gd` (the pixel canvas, touch, sound), the shape of `pong_sim.gd` + `pong_match.gd`; drawn through `pixel_kit.gd` | city 3D off through `GameCtx.city_drawn` |
| Words | spoken lines in `game/data/dialogue.json` groups `chair_*` (section 9); labels, tuning, track and bots in `game/data/chair_race.json` (as `tapczan.json`, `dawn.json`) | none in code |
| Money, records | `wallet.pay(zl, respect, "chair_gp")`, `wallet.spend`, `wallet.record`, `wallet.keep` (section 7) | no new section, no VERSION bump |
| Sounds, haptics | `hud.cue`, rows in `Sfx.SHOTS`, `Access.buzz`; the radio ducked by a `Sfx.DUCKS` row | no private player |
| Flags | `dev_flags.gd` (section 10), the DEV page button | |
| QUESTS, map | `quest_book.gd` `JOB_KINDS` row `chairs`; `hud.markers.put_all("chairs", ...)` SERVICE layer | PR 3 |

Add-ons: **Beehave not used** (a bot is one steering function and six numbers, no choice between
behaviours). **Dialogue Manager not used** (single lines; the lobby has two buttons, no replies that
change the outcome).

## 2. The way in: the Spire's lobby (PR 3)

### What the code and data say

- **The tower** (`landmarks/skyline.gd` `_spire`, spec `docs/landmarks/specs/spire.md`): the mapped
  outline is x -2743..-2698, z 171..232, the entrance and the mirrored canopy at the **north** end.
  The lobby ring is the outline scaled 0.9 x `SpireMotion.ring(base, 10)`; its north tip is at about
  **(-2720, 177)** (computed from `K_FOOT` 0.80, not measured in a run).
- **Solid:** only the lobby ring (`_collide(foot)`) and the two wings (`_collide(p)`).
- **Drawn but not solid in the landmark script:** the canopy (16 m out to the north, its four legs),
  the paved half disc 52 x 22 m north of the lobby, its 11 bollards (at 25 x 21 m, about z 156), the
  pools' granite kerbs, the islands and the trees (`_prism` / `_beam` only, no `_solid`). So nothing
  of the landmark's own stops a car on the paving in front of the door.
- **The office crowd** already walks to the tower: `crowds.gd` `OFFICE_ENDS` has `office_spire` at
  (-2700, 195), the tower's east side, not the north door.
- **Not found: the nearest lane.** `game/map/centrum.json` in this checkout is one line of over
  3 MB, which the tools of this session cannot open, so where the lane graph passes the plaza and
  whether map-side kerbs or barriers ring it is **not measured**. Do not read a street name off this
  document.

### What to build

Constants in `chair_race.gd` (the way `tapczan.gd` holds `FRONT_A`, `DOOR_U`, `RING_V`):

| Name | Value | Meaning |
| --- | --- | --- |
| `DOOR` | `Vector2(-2720.0, 177.0)` | the lobby's north tip (re-read it from the site's foot ring at the join) |
| `RING_OUT` | 25.0 m *guess* | the ring's distance north of the door: just outside the bollard row |
| `MARK_R`, `PILL_R`, `STOP_KMH` | 120 m, 11 m, 6 km/h | THE TAPCZAN's values |

First task of PR 3, before any other code: a probe run with the car placed at the ring
(`--chairs=door`) that logs `graph.in_play(ring)`, the distance from the ring to the nearest lane
point and whether the autopilot's car reaches the ring from that lane. Then one of two:

1. **The car reaches the paving** (default if the probe says so): the ring stays at `DOOR` +
   north x `RING_OUT`, an amber ring under the canopy's front, seen from the street.
2. **It does not** (a map kerb or barrier): the ring moves to the nearest lane point that passes
   `graph.in_play`, and `set_mark` keeps a second ring at the door so the player sees where it leads.
   If that point is more than 60 m from the door, stop and ask (the door would read as another
   building's).

### The flow inside (all on the pixel canvas; no 3D lobby room)

1. **GO IN** (the pill, car stopped within `PILL_R`): HUD aside, the car's process off, the city's
   3D off, the radio ducked.
2. **LOBBY** (one still pixel scene): Pan Zenek at the desk under the bank's mark, the lifts behind
   him. His line from `chair_guard` (`hello`; `friday` on a Friday; `broke` when the wallet is under
   the buy-in). Buttons: **RACE · 20 zł** and **LEAVE**.
3. **The lift** (1.2 s: the floor counter runs 0 to 45) and **the grid**: one rival's line from
   `chair_grid`, the printer's three LEDs count down.
4. **The race** (section 4).
5. **The payslip** (section 7): REMATCH (the buy-in again) or LIFT DOWN. LEAVE and LIFT DOWN end the
   run: `chair_guard` `bye_won` / `bye_lost`, back at the car.

**Hours:** open at any hour (default; see Open Questions). On a Friday (`time_of_day` weekday 5)
the pay doubles. The canvas takes the clock for its window band only: day, dusk, night skyline.

**The invite** (PR 3, optional for the door to work): after any pong game against the open-space
crew at THE TAPCZAN (`tapczan.json` rival `office`), once a save (`wallet.keep.chair_invited`), a
COTAM message from the crew with a line from `chair_invite`, and the Spire's mark appears on the map.
Without the invite the door works anyway.

## 3. The floor and the track

Floor 45, one plate, idealised from the tower's widest plan (45 x 61 m). Frame: **u** along the
tower's long axis (drawn left to right), **v** across (drawn top to bottom), metres.

- **Plate:** the octagon (10,0) (50,0) (60,10) (60,34) (50,44) (10,44) (0,34) (0,10). The top edge
  is the window wall (the view over Wola is drawn above it).
- **Core** (lifts, stairs, the server room): the rectangle u 20..40, v 14..30. Lift doors on its
  west face (u 20, v 18..26). The server room's door on its south face at u 30.
- **Direction:** clockwise on screen. Start and finish line at u 22 on the top straight.

Centre line (a closed Catmull-Rom spline through these points; 133 m by the polyline, *the check
measures the spline*):

| # | (u, v) | Half-width | Stretch |
| --- | --- | --- | --- |
| W0 | (14, 6) | 2.5 | **Window straight**: 32 m, flat out. Trading desks along its inner side, the crowd at them |
| W1 | (30, 6) | 2.5 | |
| W2 | (46, 6) | 2.5 | |
| W3 | (51, 7.5) | 2.0 | **Kitchen**: an S, out to the east wall and back past the cake table |
| W4 | (55.5, 12) | 2.0 | |
| W5 | (56, 17) | 2.0 | |
| W6 | (52, 22) | 2.0 | |
| W7 | (51.5, 27) | 2.0 | |
| W8 | (48, 31.5) | 2.0 | |
| W9 | (43, 32.5) | 2.0 | **Glass row**: a 27 m corridor between the core and the meeting rooms |
| W10 | (30, 32.5) | 2.0 | |
| W11 | (16, 32.5) | 2.0 | |
| W12 | (9, 30) | 2.25 | **Lift lobby sweep**: a wide 180° past the lift doors and the printers |
| W13 | (6, 24) | 2.25 | |
| W14 | (6, 15) | 2.25 | |
| W15 | (9, 9) | 2.25 | |

Rules the track must keep (check C2): closed; 125 to 145 m; no centre-line radius under 3.0 m; half
the width at least 1.8 m; the two walls never cross. Gameplay-dev may move a point by up to 1.5 m to
pass them and says which.

**Walls:** the centre line offset by the half-width on each side, as two closed polylines of
segments. That is the whole collision set of the grey box. PR 2 dresses those lines as desks,
partitions, counters and glass.

**Grid:** two columns of three, 1.2 m apart across, rows 2 m apart, the first row 3 m behind the
line. The player starts sixth.

## 4. The play

- **Laps:** 3. About 20 s a lap, 60 to 65 s a race.
- **Goal:** first wins; the top three are paid.
- **The chair rolls by itself** at `ROLL`. Nobody can stall on the track.
- **Touch** (zones in screen points of the safe area, measured by the check as `dawn_match.gd`
  `zones()` is):
  - left 45 %: a sliding steer, the car's own default (settings `PADS_SLIDER`). The point the thumb
    lands on is the middle; 44 pt to a side is full lock, 6 pt of dead zone.
  - right 40 %: **KICK**, held. It pushes to `KICK` speed and drains the COFFEE bar.
  - the item disc above the kick zone (PR 2).
  - the ✕ top right (a native disc): leaves at once, counts as not finished.
  - each finger keeps the zone it pressed in.
- **Keys** (the Mac and the checks): A / D or the arrows steer, Space kick, E item, Esc the ✕.
- **HUD on the canvas:** place `P4/6`, `LAP 2/3`, the COFFEE bar, the race clock, the item slot
  (PR 2). The minimap (PR 2) is the green fire-evacuation plan of the floor with six dots.
- **Start:** the printer's LEDs, three steps of 0.8 s, then GO. A kick that starts within 0.15 s
  after GO is a clean start (+1.5 m/s for 1 s). A kick held at GO, or pressed before it, is a false
  start: the chair stalls 0.6 s.
- **End:** the race ends for everyone 15 s after the winner; whoever is still out is placed by
  distance. A hard cap at 120 s.
- **Camera:** 16 canvas px to the metre (*guess*; 14 to 20 on the phone): about 29 x 13.5 m in view,
  a chair 11 px wide. It leads the chair by 0.45 s of its velocity, smoothed, clamped to the plate.
- **Feedback:** `hud.cue` at GO, each lap, the last lap, the finish (win or fail); `Access.buzz` on
  GO, a wall hit, a spin, the finish; the chair's sprite swivels with its spin.

## 5. Tuning table (`chair_race.json` `"tune"`)

All *guess*; each row says what to watch when tuning.

| Key | Value | Watch |
| --- | --- | --- |
| `roll` | 6.0 m/s | every bend must be drivable at this speed without lifting |
| `kick` | 8.5 m/s | the kitchen must need a lift; the window straight must not |
| `accel_roll`, `accel_kick` | 5.0, 9.0 m/s² | the kick must be felt within a quarter of a second |
| `coast` | 3.0 m/s² | how fast the speed falls back to `roll` after a kick |
| `turn` | 150 °/s at or under `roll`; times `roll / speed` above | turning circle 2.3 m at roll, 4.6 m at kick |
| `grip` | 6.0 /s | how fast the travel follows the nose; lower is more slide |
| `coffee_drain`, `coffee_refill` | 0.25 /s, 0.08 /s | a full bar is 4 s of kick, 12.5 s to refill |
| `radius` | 0.38 m | the chair's circle |
| `wall_keep` | 0.60 of speed (0.95 for a scrape under 1 m/s into the wall) | a wall must cost a place, not the race |
| `wall_bounce` | 0.3 | |
| `spin_normal` | 3.0 m/s into the wall | above it the chair spins |
| `spin_s`, `spin_speed` | 0.8 s, 2.0 m/s | no steering for that long |
| `chair_bounce`, `chair_keep` | 0.5, 0.9 | chair against chair: a shove, never a spin |
| `count_step`, `clean_window`, `clean_boost`, `clean_s`, `false_stall` | 0.8 s, 0.15 s, 1.5 m/s, 1.0 s, 0.6 s | |
| `laps`, `finish_grace`, `race_cap` | 3, 15 s, 120 s | |
| ~~`rubber`~~ | deleted (critique 1) | every chair has the same top speed; bots differ by skill only |

## 6. Rivals, items, hazards

### The five bots (`chair_race.json` `"bots"`; invented types, no real person)

A bot steers at a point on the centre line 4 m + 0.35 s of its speed ahead, shifted to its side of
the track; it kicks while the bend ahead allows (`safe = 0.92 x sqrt(radius x 15.7)` m/s, from the
turn rule above) and it has coffee. `pace` scales its speed caps. `mistake` is the chance, per bend,
of lifting 0.3 s late. All of it runs on the race's seed.

| id | Name (PL / EN) | pace | mistake | side | Own rule |
| --- | --- | --- | --- | --- | --- |
| `olek` | Stażysta Olek / Olek the intern | 1.02 | 0.30 | any | kicks whenever he has coffee; uses an item the moment he has it |
| `bozena` | Pani Bożena z Płac / Pani Bożena, Payroll | 0.93 | 0.00 | middle | never kicks in a bend, never spins |
| `brajan` | Brajan z Compliance / Brajan, Compliance | 0.96 | 0.05 | covers the chair behind (0.8) | never takes the shortcut, never sends Reply All |
| `aga` | Aga z IT / Aga, IT | 0.98 | 0.10 | inside | takes the shortcut (PR 2); keeps her item for the last lap |
| `marek` | Dyrektor Marek / Marek, the director | 1.08 straight, 0.88 in bends | 0.10 | outside | every 20 to 30 s he takes a call and coasts 1.2 s |

(The intern is not Kuba: THE TAPCZAN's barman has that name.) Later, three leagues scale every
pace: STAŻ 0.92, ETAT 1.00, ZARZĄD 1.06. PR 1 ships ETAT only.

### Items (PR 2)

Picked up from in-trays, three across the track at u 30 on the window straight, u 30 in the glass
row and at W13; each comes back after 4 s. One slot. The back of the field draws more espresso and
Reply All, the leader more notes and Out of Office (the weights per place in the data, summing to 1).

| Item | Effect |
| --- | --- |
| Double espresso | +3.5 m/s over the cap for 1.6 s |
| Reply All | every chair ahead within 40 m of track: speed cap x 0.6 for 1.2 s; envelopes over the screen of a player who is hit, never over the middle third |
| Sticky notes | drops a 1.2 m patch behind; the first chair over it: cap x 0.5 for 1.0 s; a patch lives 20 s, six at most |
| Out of Office | 4 s: Reply All, notes, paper and shoves do nothing to you. Walls still do |

Coffee cups on the racing line (five a lap, +0.25 of the bar) pay for a good line.

### Hazards and set pieces (PR 2)

| What | Where | Rule |
| --- | --- | --- |
| Wet-floor sign, ficus, bin | kitchen entry, W9, W15 | soft: knocked away for the lap, speed x 0.7, no spin |
| Printer paper | W14 to W15, sheets from the printer every few seconds | grip 1.5 for 0.8 s |
| The cake table | kitchen, inside of W6 | solid, 1.6 x 0.8 m; the first hit of a race: cream, cap x 0.6 for 1.5 s, the kitchen crowd hangs its heads for the rest of the race |
| Someone out of the lift | walks (18, 22) to (3, 15) at 1.2 m/s every 14 to 22 s; the lift dings and its light blinks 1.5 s before | never hit: they hop back with a line, the chair that reached them drops to 0.3 of its speed for 0.5 s |
| The robot vacuum | across the glass row | soft, as the sign |
| The shortcut | from W6 through the meeting room SALA PRAGA to W8 | the door is open on some laps (a green lamp seen from 12 m); a table to dodge inside; saves about 4 m |
| The 16:55 release | lap 3: smoke from the server room's door over u 26..34 of the glass row | looks only; the rules do not change |

## 7. Money and respect

What the game pays today (read from the code and data, 2026-11-30):

| Activity | Pay | Source |
| --- | --- | --- |
| Beer pong win | the rival's stake, 80 / 120 / 150 zł, +5 respect; a loss costs no money | `tapczan.json` rivals, `tapczan.gd` `_on_pong` |
| A night of Do świtu | 0 / 30 / 60 / 120 zł and 5 / 15 / 30 / 50 respect by tier, once a visit | `dawn.json` `tips`, `respect` |
| Boat race by place | 150+40, 60+15, 25+5, 0 | `boat_race.gd` `PAY` |
| A rival's race | stake 60 to 300 zł; +100 respect the first win, +20 a rematch | `ladder.gd` `RUNGS`, `WIN_GAIN`, `REMATCH_GAIN` |
| The rave's door | 50 zł to go in | `rave.gd` `ENTRY` |

A chair race is one minute, so it must pay less per race than pong (about three minutes):

| | zł | respect |
| --- | --- | --- |
| Buy-in ("the coffee fund", `wallet.spend`) | -20 | |
| 1st | 80 | 10 (a save's first win: 40) |
| 2nd | 40 | 5 |
| 3rd | 20 | 0 |
| 4th to 6th, not finished, the ✕ | 0 | 0 |
| Friday | the zł doubled, shown as the payslip's "discretionary bonus" | unchanged |

A win nets 60 zł in about 90 s with the screens round it; a perfect player earns about as fast as at
pong, an average one breaks even. *Guess*: tune `pay` in the data after the grey box shows how
often a new player makes the podium (aim: third or better in half of the first five races).

- **Short of money:** under 20 zł the first race of a visit is on the firm (`chair_guard` `broke`),
  as the pub's first glass is; after that the RACE button is greyed with the price.
- **Kept:** `wallet.record("chair_gp_lap", s)` and `wallet.record("chair_gp", s)` (best lap, best
  race), `wallet.keep.chair_races`, `chair_wins`, `chair_invited`. A case each in `check_save.gd`.
- **Pay kind** `"chair_gp"`: it counts in `jobs` like `"pong"`. Gameplay-dev checks what
  `wallet.jobs_done()` gates; if a one-minute race would open it too cheaply, the kind joins
  `NOT_JOBS` beside `race` and `courier`.
- **The payslip** (the result card): BASE (the place's pay), DISCRETIONARY BONUS (0 zł; the base
  again on a Friday), COFFEE FUND (-20 zł), "DEDUCTED: ONE FICUS · 0 zł (this time)" when a ficus
  fell, TOTAL, best lap, one line from `chair_result`.

## 8. The look and the cost on the phone

- **PR 1 (grey box):** flat rects only: a grey floor, dark walls, the core, the line, six coloured
  chairs with a nose mark, the HUD. No more than 400 rects.
- **PR 2:** padel's, pong's and Smoła's pixel look through `pixel_kit.gd`: carpet tiles, desks
  with screens, partitions, the glass rooms, the kitchen, colleagues at their desks who throw their
  arms up as the leader passes, the window band with Wola's skyline by the clock. No more than 1,500
  untextured rects (`check_dawn.gd`'s ceiling); `Kit.rects` read by the check.
- **Cost:** while it plays the city's 3D is off, so the frame is one canvas of about 467 x 216 px and
  one small native Control. The sim: six chairs at 60 Hz, each tested against the wall segments near
  its place on the line only; nothing allocated in a tick but the events. Idle: one distance test
  four times a second and the ring within 120 m, as THE TAPCZAN. No light, material, shader or mesh
  is added to the city, so no bench is owed; PR 3 adds one map marker.
- **Art from PixelLab** (mine, PR 3): the QUESTS icon and the map icon (a swivel chair), under ten
  generations. No text, brand or person in them.
- **Only the phone can show:** whether the sliding steer suits a chair this twitchy, whether an
  11 px chair reads at arm's length, the touch latency.

## 9. Lines (ready for `game/data/dialogue.json`; not added yet)

`[Polish, English, notes]`, the file's format. `{bank}` is the token of section 0. On screen the game
shows the English today; the pairs stay complete. None repeats the `office` group's jokes (the
email-meeting, the quick sync, ASAP, the KPI lines).

```json
"chair_guard": [
  ["Przepustka? Nie ma. Wyścig krzeseł? Czwarta winda, 45. piętro.", "A pass? No pass. Chair race? Lift four, floor 45.", {"only": "hello"}],
  ["Ja nic nie widziałem. Ja od dwudziestu lat nic nie widzę.", "I saw nothing. I've been seeing nothing for twenty years.", {"only": "hello"}],
  ["Tylko nie windą towarową. Tam jeździ zarząd. Hulajnogami.", "Not the goods lift. That one's for the board. They ride scooters in it.", {"only": "hello"}],
  ["Piątek. Premie razy dwa, rozsądek przez dwa.", "Friday. Double the bonus, half the sense.", {"only": "friday"}],
  ["Zrzutka na kawę to 20 zł. Dziś stawia firma. Dziś.", "The coffee fund is 20 zł. Today the firm pays. Today.", {"only": "broke"}],
  ["I jak, premia jest? To jutro też nic nie widziałem.", "Well, got a bonus? Then I saw nothing tomorrow either.", {"only": "bye_won"}],
  ["Głowa do góry. W windzie i tak nikt nie patrzy w oczy.", "Chin up. Nobody makes eye contact in a lift anyway.", {"only": "bye_lost"}]
],
"chair_invite": [
  ["Biuro: {bank}, 45. piętro. Nic nie bierz. Krzesła mamy.", "The office: {bank}, floor 45. Bring nothing. We have chairs."],
  ["Rzucasz dobrze. A jeździsz? Na krześle. Obrotowym.", "You throw well. Can you drive? A chair. A swivel one."]
],
"chair_grid": [
  ["Mam sześć kaw i zero hamulców. Olek, stażysta. Miło mi.", "Six coffees, zero brakes. Olek, the intern. Hi.", {"who": "olek"}],
  ["Jadę jak lista płac. Powoli i co do grosza.", "I drive like payroll. Slowly, and to the last grosz.", {"who": "bozena"}],
  ["Ten wyścig nie ma zgody Compliance. Notuję. I jadę.", "This race isn't approved by Compliance. Noted. I'm racing.", {"who": "brajan"}],
  ["Zrestartuj krzesło. Nie pomogło? To nie krzesło.", "Restart the chair. Didn't help? Then it's not the chair.", {"who": "aga"}],
  ["Krzesło za sześć tysięcy. Lędźwie mają własny budżet.", "A six-thousand-złoty chair. The lumbar support has its own budget.", {"who": "marek"}],
  ["Falstart. HR już pisze notatkę.", "False start. HR is already writing it up.", {"only": "false_start"}]
],
"chair_race": [
  ["Drugie okrążenie. Brajan blokuje zgodnie z procedurą.", "Lap two. Brajan is blocking by the book.", {"only": "lap2"}],
  ["16:55. IT wrzuciło wdrożenie. Serwerownia robi mgłę.", "16:55. IT just shipped a release. The server room is making fog.", {"only": "lap3"}],
  ["To był tort na czterdziestkę Jadzi. Czterdziestka została.", "That was the cake for Jadzia's fortieth. The fortieth remains.", {"only": "cake"}],
  ["„Przepraszam, ja tylko do ksero!”", "\"Sorry, just going to the copier!\"", {"only": "lift"}],
  ["Drukarka wypluła raport kwartalny. Na tor.", "The printer just filed the quarterly report. Onto the track.", {"only": "paper"}],
  ["ODPOWIEDZ WSZYSTKIM. Sześćset osób dziękuje za informację.", "REPLY ALL. Six hundred people thank you for the update.", {"only": "reply_all"}],
  ["Karteczka „PILNE”. Przykleiła się do kółek.", "A sticky note saying URGENT. Stuck to the wheels.", {"only": "notes"}],
  ["Autoresponder: „Wracam, jak wygram.”", "Auto-reply: \"Back when I've won.\"", {"only": "ooo"}],
  ["Podwójne espresso. Trzęsą się ręce. I krzesło.", "Double espresso. Hands shaking. Chair too.", {"only": "espresso"}],
  ["Fikus przeżył. Chyba.", "The ficus survived. Probably.", {"only": "soft"}],
  ["HR przypomina: krzesło służy do siedzenia. Zasadniczo.", "HR reminds you: a chair is for sitting. In principle.", {"only": "spin"}]
],
"chair_crowd": [
  ["Dawaj, dawaj! Raport poczeka do jutra!", "Go, go! The report can wait till tomorrow!"],
  ["Stawiam owocowy czwartek, że nie wejdzie w zakręt.", "I bet my Fruit Thursday he won't make the bend."],
  ["Nagrywam. Na kanał #po-godzinach.", "Filming this. For the #after-hours channel."],
  ["Ciszej, mam calla! ...Dobra, wyciszyłem się. DAWAJ!", "Quiet, I'm on a call! ...OK, I'm muted. GO!"],
  ["To jest integracja. Tak to wpiszemy w budżet.", "This is team building. That's how we'll book it."],
  ["Kto wygra, nie robi slajdów do końca kwartału.", "Winner makes no slides till the end of the quarter."]
],
"chair_result": [
  ["Pracownik miesiąca. Zdjęcie zawiśnie w kuchni, przy mikrofali.", "Employee of the Month. Your photo goes up in the kitchen, by the microwave.", {"only": "p1"}],
  ["Podium. Premia uznaniowa: uznano, że mała.", "Podium. A discretionary bonus: at their discretion, small.", {"only": "p23"}],
  ["Poza podium. Feedback dostaniesz na piśmie. Kiedyś.", "Off the podium. You'll get feedback in writing. Someday.", {"only": "p46"}],
  ["Brak mety. W systemie: urlop na żądanie.", "Did not finish. In the system: leave on demand.", {"only": "dnf"}]
]
```

Counts: guard 7, invite 2, grid 6, race 11, crowd 6, result 4: **36 pairs**. Labels for
`chair_race.json` `"ui"` (PR 1 needs the first eight):

| Key | Polish | English |
| --- | --- | --- |
| `title` | OPEN SPACE GRAND PRIX | OPEN SPACE GRAND PRIX |
| `place` | M. %d/6 | P%d/6 |
| `lap` | OKR. %d/3 | LAP %d/3 |
| `coffee` | KAWA | COFFEE |
| `go` | START! | GO! |
| `last_lap` | OSTATNIE OKRĄŻENIE | LAST LAP |
| `finish` | META | FINISH |
| `dev_button` | KRZESŁA | CHAIRS |
| `enter` | WEJDŹ | GO IN |
| `race_btn` | JEDŹ · %d zł | RACE · %d zł |
| `race_free` | JEDŹ · na koszt firmy | RACE · on the firm |
| `leave` | WYJDŹ | LEAVE |
| `rematch` | REWANŻ · %d zł | REMATCH · %d zł |
| `lift_down` | WINDĄ W DÓŁ | LIFT DOWN |
| `slip_title` | PASEK WYPŁATY | PAYSLIP |
| `slip_base` | PODSTAWA | BASE |
| `slip_bonus` | PREMIA UZNANIOWA | DISCRETIONARY BONUS |
| `slip_fund` | ZRZUTKA NA KAWĘ | COFFEE FUND |
| `slip_ficus` | POTRĄCENIE: FIKUS · 0 zł (tym razem) | DEDUCTED: ONE FICUS · 0 zł (this time) |
| `slip_total` | RAZEM | TOTAL |
| `best_lap` | NAJLEPSZE OKRĄŻENIE %s | BEST LAP %s |
| `quest_title` | Open Space Grand Prix · {bank} | Open Space Grand Prix · {bank} |

## 10. Flags (`dev_flags.gd` `parse_with`; release builds ignore them)

| Flag | Does | From |
| --- | --- | --- |
| `--chairs=0` | the activity does not join | PR 1 |
| `--chairs=gp` | straight to the grid 1.5 s after the join; the player drives | PR 1 |
| `--chairs=gp:bot` | the same with the reference bot on the player's chair (shots, the run step, the autopilot) | PR 1 |
| `--chairs=gp:seed:N` (may follow `:bot`) | the race's seed | PR 1 |
| `--chairs=lobby` | straight to the lobby screen | PR 3 |
| `--chairs=door` | the car placed at the ring, stopped (the pill's shot, the probe of section 2) | PR 3 |
| `--chairs-log` | lines `chairs: ...`: the join, the pill, each lap with its time and place, the finish, the pay with the wallet before and after | PR 1 |

Each is noted in the archive's flags table; `wants_harness()` reads none of them (no harness code).

## 11. `game/tools/check_chair_race.gd` (prints `chair_race: OK`; verify step `chairrace`)

Pure and headless: it builds a `chair_sim.gd` from the data, with stand-ins from `game/tools/fakes.gd`.

| # | Check | Passes when | From |
| --- | --- | --- | --- |
| C1 | The same race twice | the same seed and inputs give the same state after every tick, for 3 seeds | PR 1 |
| C2 | The track | closed; 125 to 145 m along the spline; no radius under 3.0 m; half-width at least 1.8 m; the walls do not cross; every grid slot is on the track | PR 1 |
| C3 | The pace | the reference bot (pace 1.00, no mistakes) alone laps in 18 to 23 s and finishes 3 laps in 56 to 68 s | PR 1 |
| C4 | 100 seeded races of six, the reference bot on the player's chair | every chair finishes inside 110 s; no chair's distance stands still for 4 s; no chair is ever outside the walls (0.05 m); no NaN | PR 1 |
| C5 | The field | in those 100 the player's chair is third or better in 35 to 75; each named bot wins at least 2 and at most 45; Bożena never spins | PR 1 |
| C6 | A lazy player | a bot that steers but never kicks finishes inside 85 s and is fourth to sixth in at least 80 of 100; a chair with no input at all never leaves the walls and the race ends at the cap | PR 1 |
| C7 | Walls | 10,000 random chairs near a wall at up to 12 m/s: none outside after a tick; a spin exactly when the speed into the wall is over `spin_normal` | PR 1 |
| C8 | The start | a kick inside the clean window gives the boost; a kick held at GO or before it gives the stall | PR 1 |
| C9 | The data | every `ui` pair and every `chair_*` line has both languages; no entry of `brand_denylist.json`; `bank` is set and its value appears nowhere else in the data | PR 1 (ui), PR 3 (lines) |
| C10 | Items | each item's effect and length as section 6; Out of Office stops Reply All, notes and paper; six patches at most; a tray is back after 4 s; the weights of each place sum to 1 | PR 2 |
| C11 | The view's budget | `Kit.rects` at the grid, mid-race and the payslip: at most 400 (PR 1), 1,500 (PR 2); the touch zones do not overlap and stay inside the safe area on a 19.5:9 and a 4:3 screen | PR 1 |
| C12 | The pay | `ChairSim.pay(place, friday, first_win)` gives section 7's table; not finished pays 0; the buy-in is not returned | PR 3 |

## 12. PR 1: the grey box

**For:** F holds it on the phone and says whether a chair is fun to steer. Nothing else is decided
before that.

**In:**

1. `game/scripts/chair_sim.gd`: the rules of sections 3 to 5 and the bots of section 6. Pure
   (`RefCounted`, no nodes, no engine time), 60 Hz, seeded; inputs per chair a tick: `steer` -1..1,
   `kick`, `item`; the view drains `events`.
2. `game/data/chair_race.json`: `_about`, `bank`, `ui` (the first eight labels), `track`, `tune`,
   `bots`, `pay` (unused until PR 3).
3. `game/scripts/chair_match.gd`: the canvas (the SubViewport and the accumulator of
   `pong_match.gd`), flat rects, the HUD, the touch zones and keys, `hud.cue` and `Access.buzz`.
4. `game/scripts/chair_race.gd`: the activity. In PR 1 it starts only from a flag or the DEV page's
   CHAIRS button; the run is one race, then a plain result card (place, time, best lap; AGAIN / BACK).
   City 3D off and back on, the car's process off and back on, the HUD aside, the venue owner joined.
5. `dev_flags.gd`: `chairs_flag`, `chairs_log`. The DEV page button. One `_join` line in main.gd.
6. `game/tools/check_chair_race.gd` with C1 to C8, C9 for the `ui` labels, and C11; the `chairrace` step in
   `tools/verify.sh`.
7. Rows in `docs/architecture/systems.md` for the three scripts, the flags in the archive's table,
   the change note.

**Out** (PR 2 and 3): the pixel art, the crowd, items, hazards, the shortcut, coffee cups, the
minimap, sounds of its own, the door at the Spire, Pan Zenek and the lobby, the buy-in and the pay,
QUESTS, the map mark, the invite, the lines of section 9.

**Done when:**

- `tools/verify.sh --only=chairrace,architecture,fakes,devflags` is green, and the full set stays
  green (definition of done: full; it is gameplay).
- `godot --path game -- --chairs=gp:bot --chairs-log --nosave --quit-after N` logs three laps and a
  finish for six chairs, and the city is drawn again after it.
- Two phone-size shots (the grid, mid-race in the kitchen) are in the PR.
- The PR says: owners used (the Activity kit, the venue owner, `pixel_kit.gd`, `dev_flags.gd`),
  Beehave and Dialogue Manager not used and why, the measured lap time and track length, and what
  only the phone can show (section 8).

## 12a. What PR 1 built (2026-11-30, after the critique)

- **Equal chairs.** No `rubber`, no `pace`: every chair has the same numbers. A bot is five skill
  numbers (`corner`, `line`, `rhythm`, `react`, `mistake`; Olek also `early`, his false start); a
  league moves the skills only (`gentle` for a session's races until the first win, then `etat`).
- **Two feels** (`chair_race.json` `feels`, `--chairs=gp:feel:kick|roll`): `kick` (the default) is
  a free swivel and grip; a press kicks, stronger inside a 0.08 s window of the 0.45 s stride; a held
  thumb kicks by itself every 0.52 s at 0.8. `roll` is section 5's model with the COFFEE bar.
- **Two steerings** (`:steer:slide|point`): the slider of section 4, or the chair turns to where the
  left thumb points from where it landed; both feed the same steer input.
- **Two tracks** (`:track:tour|oval`), written in the data as a turtle path of straights and arcs
  (exact radii) instead of section 3's spline: the tour 131.5 m, 3 laps, six bends of 3.5 m (the
  kitchen S and the core's corners) and two of 10 m (the lift lobby); the oval 42.4 m, 7 laps, two
  3.25 m hairpins and two chevron pads. The plate and core are section 3's.
- **Walls** (critique 7): a hit over 1 m/s keeps 0.6 with a bounce and locks the kick 0.3 s; over
  4 m/s into the wall the chair spins 0.6 s, comes out nose along the track and is immune for 1 s;
  under 1 m/s it scrapes (a deceleration). A wall-rider never wins.
- **The start** (critique 8): a press within 0.10 s of GO is PERFECT (+3 m/s fading), within 0.20 s
  GOOD (+1.5); pressed and let go earlier is TOO EARLY (0.3 s wheel-spin); a thumb resting through the
  lights starts normally (no stall).
- **The view**: the static floor baked once into a texture; at most 300 rects a frame for the movers
  and the HUD (words drawn as cached textures, `pixel_kit.gd` `stamp`); the card drawn once and held.
  The camera is a pure function: look-ahead of 1.3 s or more, the chair kept out of the thumbs'
  shadows, clamped to the plate; `:zoom:N` 12 to 20 px a metre.
- **The card** at the player's own finish: the gap to the chair ahead (or behind, when first), the
  laps with the best in gold, AGAIN under the right thumb (one tap to a 0.5 s-step countdown), BACK.
- **The log** (`--chairs-log`): one `chairs: race ...` line a race for F's phone session.
- **The check** (`check_chair_race.gd`): C1 to C4, C6 to C9, C11, C13 (the camera), K (the activity on
  the kit), the four scripted players' win/podium table (critique 3.4) and the never-lift and
  pass-Brajan probes; the tuning targets the first numbers miss are printed as WARN, not failed.
- **Measured** (first numbers, all *guess* until F's session): laps alone in the kick feel, ace 16.6 s,
  decent 17.8 s, clumsy 19.1 s, hold-only 20.0 s; in races of six (100 seeds, ETAT) the ace wins
  79 %, the decent script makes the podium 10 %. In the kick feel a bend costs by the slide, not the
  wall, so a never-lift player is as fast as the decent one: lifting does not matter yet (WARN).

## 13. Finishing plan (PR 2 and PR 3)

Written 2026-12-03 from F's "complete the chair game": a finished, balanced race the player reaches in
the real game. F has not held PR 1, so PHONE-CHECK 15zzchairs is decided here (13.1) and stays open for
F to overturn. Nothing here was run: every number is a start value, the bands of 13.2 are what the
build must hit. Where this section differs from sections 2 to 12a, this section wins.

### 13.1 Decided defaults (the game ships these; the other side stays a DEV switch, not dressed)

| Question (15zzchairs) | Default | Why |
| --- | --- | --- |
| Feel | `kick`, rhythm window 0.10 s (was 0.08) | one thumb, two depths; ±0.10 s is a fair "good" with touch and audio delay. `roll` is frozen: no items, no retune |
| Steering | `slide` | the city car's own pad, so the hand already knows it; `point` waits for F's session |
| Track | `tour`, rebuilt (13.2 A4) | four stretches that differ, room for the hazards, a sense of speed; the oval stays grey |
| Size | zoom 16, the chair's sprite 16 x 20 px over its 12 px circle | the mockup's big riders without losing look-ahead |
| Spin, walls | as PR 1 (0.6 s spin over 4 m/s into the wall) | the retune makes walls matter first; judge after |

### 13.2 PR 2 "Make it a game" (PHONE-CHECK 15zzchairs2)

**A. The retune.** Why PR 1's numbers fail, from the code: (1) nothing caps cornering: the travel
follows the nose at `grip` whatever the speed, so a bend scrubs the same fast or slow, and `bend_acc`
is only the bots' planning number; (2) a 90° bend of 3.5 m in a 4 m corridor has a racing line of
about 10 m radius (r + 5.8 x the free half-width) and the kitchen's 45° kinks are no bend: the lap is
an oval; (3) a held thumb cruises at 7.1 m/s against 7.9 for perfect taps (mean = roll + dv /
(drag x period), and `top` clips every in-time kick), which is the 20.0 and 16.6 s laps measured: the
ace loses nothing in the bends; (4) a bot has no hand (`lag` 0), so five aces start ahead of the
scripted player.

| # | Change (`chair_sim.gd`, `chair_race.json`) | Start value |
| --- | --- | --- |
| A1 | **The grip limit is real.** In `_kick_step` the travel turns towards the nose by at most `bend_acc / speed` rad/s (the smaller of that and the `grip` lerp); over it the chair runs wide into the wall rule. `scrub` stays: a slide is the brake | `bend_acc` 7.0 (6 to 9) |
| A2 | **Hold is the slow, safe gear.** A held thumb kicks less often and weaker, and not at all while the slip is over 20° | `hold_every` 0.70, `hold_gain` 0.55 (cruise 5.8 m/s against 7.9 in time); `top` 9.0 and `drag` 1.3 stay; `rhythm_window` 0.10 |
| A3 | **A brain's bend speed follows its line, not the centre line:** per bend (touching arcs of one sign are one bend of angle θ) `r_line = r + use x free x (1 + cos θ/2) / (1 - cos θ/2)`, at most 4 r; `use` 0.5, the `racing` script 0.9; `corner` is the share of that limit | hairpin 5.2 m/s, the 90° bends 6.9 to 7.5 |
| A4 | **The tour gets a kitchen.** The four kinks become an omega round the cake's table (a round table at (54.25, 19), the hairpin's inside). Path from (16, 6, 0): `s 31.5 /2.5`, `a 3.5 +90 /2.0`, `s 3 /1.7`, `a 3.25 -90 /1.7`, `a 3.25 +180 /1.7`, `a 3.25 -90 /1.7`, `s 3 /1.7`, `a 3.5 +90 /2.0`, `s 31.5 /2.0`, `a 10 +90 /2.25`, `s 6 /2.25`, `a 10 +90 /2.25` | closes by hand sum; 137.8 m; pads at s 12 and s 102.3 (lat -1.3) |
| A5 | **A bot is a hand too:** each row gains `lag`. ETAT rows (corner, line, rhythm, react, lag, mistake): Olek 1.12, 0.50, 0.85, 0.12, 0.06, 0.30 · Aga 1.00, 0.20, 0.75, 0.25, 0.06, 0.08 · Marek 0.92, 0.35, 0.85, 0.35, 0.10, 0.10 · Brajan 0.94, 0.20, 0.60, 0.30, 0.10, 0.05 · Bożena 0.90, 0.10, 0.50, 0.45, 0.12, 0 | leagues: gentle -0.10, -0.25 rhythm, +0.35 react, +0.05 lag · staz -0.06, -0.15, +0.20, +0.03 · zarzad +0.05, +0.15, mistakes x 0.5, -0.03 lag |
| A6 | **Slipstream** (the visible catch-up, the same for every chair): 1.5 to 6 m behind a chair and within 1.0 m of its line, after 0.5 s: `drag` x 0.75 and `top` + 0.3 (about +6 %). Three streaks behind the chair show it | worth about 0.25 s on the window straight |

Levers in this order: A1 and A2 until B1 and B3 pass alone; the omega's half-width down to 1.6 before
`bend_acc` moves again; bots' `rhythm`, then `corner`, for B5; `lag` and `react` for B4's gentle
column; A6 and Brajan's line for B6. Never: a number per chair, or anything that reads the gap to the
player (the 2 % test stays). Bands in `check_chair_race.gd` (fixed seeds, so they fail, not WARN; the
tour, the kick feel, **items and hazards on**):

| Band | Passes when |
| --- | --- |
| B1 laps alone (s) | hold 23 to 25.5, clumsy 21 to 23, decent 19 to 21, ace 17 to 19; ace at least 1.2 under decent; hold at most one wall a lap, no spin |
| B2 skill budget (ace alone, one skill taken away) | rhythm at 60 %: 0.4 s a lap or more; the centre line for the racing line: 0.4; both pads missed: 0.3; a late start for a perfect one: 0.25 s a race |
| B3 lifting | never-lift: 2 or more wall contacts a lap and 0.6 s a lap behind decent; the wall-rider sixth in 90 % |
| B4 the table, win % (podium %) | **gentle:** decent 60 to 80, clumsy 20 to 45 (55+), hold (20 to 50), ace 90+ · **STAŻ:** decent 45 to 65, clumsy (40 to 65), hold (under 25), ace 85+ · **ETAT:** decent 20 to 40 (55 to 75), clumsy (15 to 35), hold fifth or sixth in 70 %+, ace 65 to 85 · **ZARZĄD:** decent under 10 (20 to 40), ace 35 to 55 |
| B5 bots alone, each league | spread of the medians 5 to 9 s; nobody over 50 % wins; three bots at 10 % or more; Bożena on the podium 20 %+ and never spun; the best bot's median 1.5 s or more behind the ace's |
| B6 a race, not a queue | decent from behind Brajan passes within a lap in 80 %; the player's place changes 4 or more times a race (median, decent, ETAT) |
| B7 close | decent's median winning margin in gentle 0.5 to 2.5 s; in ETAT 40 %+ of decent's races end under 1.0 s from the next place |
| B8 items fair | decent's ETAT win share moves 10 points at most with items off; the leader at the end of lap 2 wins 55 %+ (bots alone); 3 item hits a chair a race at most in 95 %; a Reply All costs 0.8 s at most (mean); 8 to 14 pickups a race |
| B9 hazards fair | every moving hazard's tell comes 1.2 s or more before a chair at `top` reaches it; hazards cost the ace 0.5 s a race at most, clumsy 2.5 s |
| B10 length | decent's median race 58 to 66 s; AGAIN to GO 5 s at most; C13 on the tour 95 %+ (fails), the oval printed only |

`verify.sh` runs gentle and ETAT at 40 seeds, inside 60 s; `-- --full` runs the four leagues at 100
seeds and its table goes into the PR. B5's "three bots at 10 %" replaces the critique's "nobody under
5 %", which cannot hold beside a 5 s spread.

**B. The look** (the mockup, on the tour; new script `chair_art.gd`, all through `pixel_kit.gd` pens
and tokens, at most six new tokens there: CARPET, CARPET_L, BOTTLE, SKY_DAY, SKY_DUSK, SKY_NIGHT).

- **Baked once a race start** (one textured rect, about 1216 x 704 px, 3.4 MB; the bake's ms on the Mac
  goes in the PR): navy carpet tiles (APRON, JEANS seams), the track a shade lighter with the wall
  line itself as white tape (LINE) and a low partition behind it (critique 12: the drawn edge is the
  wall); the window wall along the top with mullions (STEEL) and, above it and 8 m past both ends,
  **Wola from 180 m up**: flat roofs with window dots, the roundabout's ring and tram lines, the sky by
  `ctx.hour` (day, dusk, night); two rows of trading desks between the window straight and the core
  (WOOD tops, COBALT_L screens, CONCRETE partitions, notes and mugs); the **lift core** (STEEL, CHROME
  doors on its west face, the counter showing 45, the bank's mark on its north face: a gold pretzel on
  BOTTLE with `{bank}` in the 5x7 font, no blue square, no serif box); the kitchen bay west of the omega
  (counter, espresso machine, fridge, stools, the round table with the cake); glass rooms along the
  south (signs SALA / PRAGA, SALA / WOLA, SALA / MOKOTÓW); printers and a ficus in the lift lobby; the
  checkered line; posters, Polish capitals, four lines of eight: `PRACUJ / MĄDRZE / JEDŹ / BOKIEM`
  ("Work smart, drive sideways") and `BEZ KAWY / NIE MA / KWARTAŁU` ("No coffee, no quarter").
- **Movers, at most 600 rects a frame with the HUD (C11):** six chairs with riders, eight headings and
  a kick frame (the spin cycles the headings), castor spray over 20° of slip, a gold streak on a boost;
  the player orange (US) with a white outline and a chevron, each rival's chair back in its colour
  with its tag; riders in white shirts with one mark each (Olek a lanyard, Bożena a cardigan, Brajan a
  folder, Aga a headset, Marek a gold tie). **The crowd:** 21 coworkers baked seated in three bands
  (desks 12, kitchen 5, glass rooms 4); arms up for 1.2 s as the leader or the player passes within
  8 m, 12 animated at most; the kitchen band hangs its heads after the cake. Chevron pads blink at
  4 Hz. A gold arrow over the chair that finished just ahead of you last race.
- **HUD:** place large top left with the lap under it, the clock top centre, the evacuation-plan
  minimap (44 x 32 px, six dots) left of the ✕, the item disc (a new zone of `zones()`, 56 pt, above
  KICK; key E), a ring by the KICK zone that closes as the stride comes back (the rhythm's tell), the
  callout strip bottom centre between the thumbs: two rows of 26 characters at most (C9 checks it).

**C. Items** (a row of three in-trays across the glass row at s 78.7; every s here is metres after
the line, as the pads'. Nobody holds one before second 12; a tray is back 14 s after it is taken; one
slot, a full slot leaves the tray).

| Item | Effect (kick feel) | League | Fair rule |
| --- | --- | --- | --- |
| Double espresso | `_boost` +3.0 m/s fading over 1.6 s | all | |
| Sticky notes | a 1.2 m patch behind you; the first other chair over it: `top` and kicks x 0.5 for 1.0 s; 20 s, six at most | ETAT up | not your own for 2 s; bright, seen 10 m ahead |
| Out of Office | 4 s: Reply All, notes, paper, the cake's cream and a shove's cost do nothing; walls still do | ETAT up | |
| Reply All | a 0.7 s tell (the `ping` cue, an envelope over each target), then the two chairs ahead within 20 m: `top` and kicks x 0.6 for 1.2 s | ZARZĄD | never a chair in Out of Office; twice a race a chair at most |

Any hit gives 3 s in which no item hits that chair again. Draws by place, the same for every chair
(P1: notes 0.5, Out of Office 0.5 · P2 and P3: espresso 0.4, notes 0.3, Out of Office 0.2, Reply All
0.1 · P4 to P6: espresso 0.55, Reply All 0.30, notes 0.10, Out of Office 0.05; an item the league lacks
drops out and the rest is rescaled). Bots: Olek uses his at once, Aga keeps hers for the last lap,
Brajan never sends Reply All (he gets notes), Bożena answers a ping with Out of Office, Marek uses his
on the window straight. Cut: the COFFEE bar and the cups in the kick feel (the pads do that job).

**D. Hazards**, by lap so the lap changes while the track does not; one moving hazard in view at most.

| Lap | What | Rule and tell |
| --- | --- | --- |
| all | a wet-floor sign (s 32.5, the kitchen's entry), two ficuses (s 66; s 108 on the inside, opposite the pad) | soft: speed x 0.7 once, gone for the race, no spin; "DEDUCTED: ONE FICUS" on the card. Lap 1 has nothing else |
| all | the cake | no new collider: the first hit over `hit_v` on the omega's inner wall within 2 m of its apex is the cake: cream, `top` x 0.6 for 1.5 s, once a race |
| 2, 3 | printer paper on the outer half of the lift lobby's 6 m straight (s 110 to 116) | `grip` x 0.5 for 0.8 s; sheets fly from the printer 1.5 s before they land |
| 2, 3 | one person out of the lift a lap, across the lane at s 113 | `lift_ding` and an arrow at the view's edge 1.5 s before; never hit: they hop back, the chair drops to 0.3 of its speed for 0.5 s |
| 3 | 16:55: fog over the glass row, u 26 to 34 | looks only, drawn **under** the chairs, alpha 0.35 at most |

Bots' own rules arrive with their tells: Brajan covers the chair behind (one move a straight, his tag
blinks), Marek's call (a phone bubble 0.5 s before he coasts 1.2 s, every 20 to 30 s). Cut from the
finish: the SALA PRAGA shortcut (a second path through the walls is a new track model), the vacuum, the
bin. Aga takes the inside line instead.

**E. Lines** (mine; into `dialogue.json` in PR 2; the long forms of section 9 stay for the lift and the
card). `chair_race`, two rows of 26 at most, replacing section 9's eleven:

| `only` | Polish | English |
| --- | --- | --- |
| `lap2` | BRAJAN BLOKUJE. / ZGODNIE Z PROCEDURĄ. | BRAJAN IS BLOCKING. / BY THE BOOK. |
| `lap3` | 16:55. IT WDRAŻA. / SERWEROWNIA ROBI MGŁĘ. | 16:55. IT SHIPS A RELEASE. / THE SERVER ROOM MAKES FOG. |
| `cake` | TO BYŁ TORT JADZI. / CZTERDZIESTKA ZOSTAŁA. | THAT WAS JADZIA'S CAKE. / THE FORTIETH REMAINS. |
| `lift` | „JA TYLKO DO KSERO!” | "JUST TO THE COPIER!" |
| `paper` | RAPORT KWARTALNY. / PROSTO NA TOR. | THE QUARTERLY REPORT. / FILED ON THE TRACK. |
| `reply_all` | ODPOWIEDZ WSZYSTKIM. / 600 OSÓB DZIĘKUJE. | REPLY ALL. / 600 PEOPLE SAY THANKS. |
| `notes` | KARTECZKA „PILNE”. / NA KÓŁKACH. | A NOTE: URGENT. / ON YOUR WHEELS. |
| `ooo` | AUTORESPONDER: / „WRACAM, JAK WYGRAM.” | AUTO-REPLY: / "BACK WHEN I'VE WON." |
| `espresso` | PODWÓJNE ESPRESSO. / TRZĘSIE SIĘ I KRZESŁO. | DOUBLE ESPRESSO. / THE CHAIR SHAKES TOO. |
| `soft` | FIKUS PRZEŻYŁ. CHYBA. | THE FICUS LIVED. PROBABLY. |
| `spin` | HR PRZYPOMINA: NA KRZEŚLE / SIĘ SIEDZI. ZASADNICZO. | HR REMINDS YOU: A CHAIR / IS FOR SITTING. MOSTLY. |

`chair_crowd` (a bubble over a desk in view, 20 characters at most, one every 6 s, never in the
callout strip): DAWAJ, DAWAJ! / GO, GO! · RAPORT POCZEKA! / THE REPORT CAN WAIT! · NAGRYWAM! / FILMING
THIS! · MAM CALLA! ...DAWAJ! / ON A CALL! ...GO! · TO JEST INTEGRACJA! / IT'S TEAM BUILDING!
`chair_pass` (new; a named bot passes you or is passed): Olek „Sorki!!” / "Sorry!!" · Bożena „Bez
pośpiechu.” / "No rush." · Brajan „Odnotowano.” / "Noted." · Marek „Oddzwonię.” / "I'll call back." ·
Aga „To był lag.” / "That was lag." The grid's line shows under the first countdown only.

**F. Sound and haptics** (existing rows of `Sfx.SHOTS` and cues only; one new `Sfx.DUCKS` row `chairs`
with the pub's values): kick `thump_soft` (pitch 1.15 in time) · wall `pong_rim` · spin
`scooter_clatter` · pad and espresso `nitro_whoosh` (pitch 1.0, 1.3) · tray `pong_cup` · Reply All `ping`
then `stamp` · notes `scribble`, hit `pong_bounce` at 0.7 · Out of Office `watch_beep` · lift
`lift_ding`, `door_swish` · paper `scribble` at 0.8 · cake `thump_hard` and `crowd_eee` · the lead taken,
a win `crowd_cheer` · last lap `cafe_bell` · card `stamp`. Cues: `count`, `go`, `checkpoint` (a lap),
`tick` (in time), `win`, `fail`. `Access.buzz(ms, strength)`: 12, 0.3 in time and on a pickup · 25, 0.6
a wall, an item hit · 40, 1.0 a spin, the cake · 20, 0.5 twice at the finish.

**G. The card and the log.** At the player's own finish, in its final layout (PR 3 fills the money
rows): the headline is the gap ("P2 · 0.4 S BEHIND OLEK") or the record (`REKORD −%s S` / `RECORD −%s
S`); one line of what cost most, from the sim's counts: `ŚCIANY: %d × 0,8 S` / `WALLS: %d × 0.8 S`,
`START: +%s S`, `KOPNIAKI POZA RYTMEM: %d %%` / `KICKS OUT OF TIME: %d%%`, `SKRZYNKA: %d TRAFIEŃ` /
`INBOX: %d HITS`; the laps, the best gold; AGAIN under the right thumb (one tap, 3 x 0.5 s), BACK. The
log's `chairs: race` line gains `league= items=used/hit hazards= cost= tow_s=`.

**Files:** `chair_sim.gd`, `chair_match.gd`, `chair_race.gd` (flag parts `:items:0`, `:hazards:0`,
`:freeze:T` for shots; the duck), new `chair_art.gd` (a row in `systems.md`), `pixel_kit.gd` (tokens),
`sfx.gd` (the duck row), `chair_race.json`, `dialogue.json`, `check_chair_race.gd`, the archive's flags
table, the change note, the PHONE-CHECK row. **Owners:** `pixel_kit.gd`, `Sfx.SHOTS` / `DUCKS` and
`hud.cue`, `Access.buzz`, `dialogue.json`, `dev_flags.gd`; the Activity kit and the venue owner
unchanged. Beehave and Dialogue Manager not used (a bot's rule is one branch; no replies). **Checks:**
B1 to B10; C10 (each item's effect and length, the shield, six patches, the tray's 14 s, weights sum to
1, the 3 s rule); C9 on the `chair_*` groups (both languages, row lengths, the denylist, no literal
bank name); C11 at 600 rects with the item zone; C1 and C4 with items and hazards on. **Change note:**
"The office-chair race is a real race now: a pixel-art floor 45 with cheering coworkers, espresso and
Reply All, a birthday cake to steer round, and rivals you beat by driving better. Still on the DEV
page." **Shots:** grid, the omega, lap 3's fog, the card. **Cost:** the city's 3D is off; one bake a
race, 600 rects, a handful of patches: no bench owed; the canvas's frame time on the Mac before and
after. **Only the phone:** the 0.10 s window with real touch and audio delay; whether 16 x 20 px riders
read at arm's length; the item disc beside a real thumb; the slider in the omega; the fog on a dim
screen; buzz strengths and levels over the ducked radio.

### 13.3 PR 3 "Into the city" (PHONE-CHECK 15zzchairs3)

**The door, measured** (`game/map/index.json` `roads`, read 2026-12-03 by pattern search, not a run).
The canopy's door at (-2720, 177) has **no drivable lane within 60 m**: north of it are footways
only. The nearest lanes: a two-way service drive 4.5 m wide along the tower's south end, (-2729.8,
244.5) to (-2694.7, 234.6), then round to Łucka at (-2685.4, 247.8), 62 m from the canopy but about
10 m from the tower's south tip; Łucka itself (7 m, two lanes), where Łuber already drops for the Spire at
(-2708, 254); a 3 m service lane ending at (-2685.2, 115.9), 70 m north-east; Towarowa's carriageway
80 m west, past a cycle path. So the way in is **the staff door on the south side**, which is also
the joke: clients use the front, chairs come in the back.

| Name | Value | Meaning |
| --- | --- | --- |
| `RING` | `Vector2(-2712.5, 237.6)` | on the service drive's north edge (2 m off its centre line) |
| `DOOR` | `Vector2(-2720.5, 232.0)` | the outline's south tip; re-read from the site's foot ring at the join |
| `MARK_R`, `PILL_R`, `STOP_KMH` | 120 m, 11 m, 6 km/h | THE TAPCZAN's |

First task, a ten-minute probe (`--chairs=door`, the car placed at `RING`): log `graph.in_play(RING)`
(expected true: about 420 m inside the bounds' west side), the distance to the nearest lane node in the connected
graph (expected under 3 m), any solid between the ring and the tower, and whether the autopilot's car
reaches it from Łucka. If it fails: the ring on Łucka's north kerb at (-2708, 251.5) with `set_mark`
at `DOOR`. No new geometry (the ring is the door, as at the pub), so no bench is owed.

**The flow** (new view script `chair_lobby.gd`: still pixel screens on the race's canvas, no 3D room).
GO IN (pill) → **lobby**: Pan Zenek at the back desk under the bank's mark, his line, the league chips
(locked ones grey), the day's bonus count ("PREMIE DZIŚ 2/3" / "BONUSES TODAY 2/3"), your chair (tap:
the skins), buttons RACE, AFTER HOURS, LEAVE → **the lift** (1.2 s, the counter runs to 45, the rival's
grid line; skipped on a rematch) → the race → **the payslip** (13.2 G's card with the money rows):
REMATCH (free, one tap) or LIFT DOWN → Zenek's goodbye → the car.

**Pay** (the critique's item 15, in `chair_race.json` `pay`; `ChairSim.pay(place, paid_today,
first_of_day, league_first)` is pure and checked). The coffee fund, 20 zł through `wallet.spend`, **once
a visit**, on the firm whenever the wallet is under 20 zł; rematches are free. The first **three paid
races of a day** pay 60 / 30 / 10 zł and 10 / 5 / 0 respect through `wallet.pay(zl, respect,
"chair_gp")`; after that the slip reads „BUDŻET PREMIOWY: WYCZERPANY” / "BONUS BUDGET: SPENT" and pays
0 while records and leagues still count. The first win in each league: +150 zł and +40 respect, once.
`chair_gp` joins `wallet.gd` `NOT_JOBS` (a one-minute race is not a finished job). The day is the
device's date, as the police notebook's `cautions_day`; nothing is lost by staying away.
**The double:** not Friday. `time_of_day.gd` `look_clock` makes every fixed look a Friday and Live the
real weekday, so a Friday rule would pay double always or one day in seven. The **day's first paid
race** pays its złoty twice, the slip's PREMIA UZNANIOWA / DISCRETIONARY BONUS. Expected: a decent
hand in ETAT about 80 zł a day, a perfect one 220 zł at most; pong pays 80 to 150 zł a win.

**Kept, all in `wallet.gd`** (the owner for anything saved; no new section, no `VERSION` bump, a case
each in `check_save.gd`): `wallet.record("chair_gp_lap", s, 0.01)` and `"chair_gp_<league>"`:
`record` snaps to 0.1 s today, too coarse for "REKORD −0,12 S", so it gains an optional third
argument, the step (default 0.1; `fakes.gd`'s wallet in the same change). In `wallet.keep`:
`chair_races`, `chair_wins`, `chair_league` (the highest open), `chair_first_<league>`,
`chair_lost_<league>` (losses in a row, the pattern of `ladder.gd` `LOST_KEY` and `ease_of`: each takes
`corner` 0.02 and gives `react` 0.05, three at most, a win clears it, never inside a race),
`chair_day` and `chair_paid`, `chair_invited`, `chair_skin` and `chair_skins`, `chair_beat_aga`, and
**the ghost** `chair_ghost`: the best lap at 10 Hz, three bytes a sample (u and v to 0.25 m, the
heading), about 0.6 kB, kept as a base64 String. Never a second save file.

**Leagues and unlocks.** STAŻ / INTERNSHIP (open; the gentle profile until `chair_wins` is 1, saved
now) → ETAT / FULL-TIME (a podium in STAŻ) → ZARZĄD / THE BOARD (a win in ETAT). Items open by league
(13.2 C). Skins change the sprite and the kick's pitch, nothing else: the office chair (start) · Aga's
gaming chair (beat her three times) · the 6,000 zł chair (win ZARZĄD) · the kitchen stool (a win with
no wall touch) · the conference chair (a first win in all three). **PO GODZINACH / AFTER HOURS** (open
after the first win): the floor at night, alone, no items or hazards, lap after lap against a pale
outline of your best lap, the gap shown at the line; no pay; ✕ to leave. If the PR runs long this is
the first thing to split off.

**The invite.** `tapczan.gd` `_on_pong` sets `wallet.keep["tapczan_office_played"]` after a game
against `office` (its one line). `chair_race.gd`'s idle tick sees it, and once a save
(`chair_invited`), when the player is back in the car and the kit's gate is free, shows a COTAM side
card (`show_side_card`, the messenger's green) with a line of `chair_invite`: SHOW ON MAP / OK. Its
wait is `pacing.json` `chairs` `invite_after` [20, 40] s (`check_pacing`). The map mark appears with
the invite, or the first time the car comes within `MARK_R` of the ring: the door always works.

**QUESTS and the map.** `quest_book.gd`: `chairs` in `JOB_KINDS`, `JOB_COUNT` `"chair_gp"`, `ICONS`
`"chair"` with `game/art/quest_icons/chair.png` (mine, PixelLab, ten generations at most, a swivel
chair, no text, brand or person; it lands in the same PR); words `job_chairs` „Wyścig krzeseł” / "Chair
race" and `job_chairs_about` „Open Space Grand Prix na 45. piętrze. Wejście służbowe od Łuckiej.” /
"Open Space Grand Prix on floor 45. Staff door, off Łucka."; `quest_entry()` as the pub's. The mark:
`hud.markers.put_all("chairs", [...])` on the SERVICE layer with a new `MapIcons.POI_CHAIR`, drawn
where `POI_MUG` is. **New guard lines** (`chair_guard`; `friday` is retagged `first` and loses
"Piątek"): `door` „Głównym wejściem wchodzą klienci. Krzesła wchodzą tędy.” / "Clients use the front
door. Chairs come in this way." · `first` „Pierwszy wyścig dnia. Premia razy dwa, rozsądek przez dwa.”
/ "First race of the day. Double the bonus, half the sense." · `spent` „Budżet premiowy wyczerpany.
Jeździsz dla chwały. I dla Jadzi.” / "The bonus budget is spent. You race for glory. And for Jadzia."
· `league` „Awans. Nowa wizytówka, ta sama pensja.” / "A promotion. New business card, same salary."
**The denylist:** the real name is on `brand_denylist.json` since PR 1; C9 now reads the `chair_*` and
`quest_book` words too; the bank's name stays inside (lobby, slip), never on the Spire's map card.

**Files:** `chair_race.gd`, new `chair_lobby.gd` (a row in `systems.md`), `chair_sim.gd` (`pay`, the
ghost's samples), `chair_match.gd` (the ghost, skins), `wallet.gd`, `tapczan.gd` (one line),
`quest_book.gd`, `map_icons.gd` with `hud.gd` and `full_map.gd`'s icon cases, `pacing.json`,
`dialogue.json`, `chair_race.json`, the icon and its provenance, `fakes.gd`, `check_chair_race.gd`,
`check_save.gd`, the flags table (`--chairs=door`, `lobby`, `slip:P`, `invite`), the change note, the
PHONE-CHECK row. **Owners:** the Activity kit (`set_mark`, the pill, `show_side_card`), the venue owner,
`wallet.gd`, the offer pacer, `quest_book.gd`, `map_markers.gd`, `dialogue.json`, `dev_flags.gd`.
Dialogue Manager not used (the lobby's buttons are a menu, no reply changes an outcome). **Checks:**
C12 (the pay table: the cap, the double, the league bonus, broke, no finish pays 0); K walks door →
lobby → race → slip → wallet → LIFT DOWN, a fourth race at 0 zł, a broke visit; the league gates and
the losses' ease; the ghost's round trip under 1 kB; `check_save`, `check_pacing`, `check_edge` E4 on
`RING`. **Change note:** "Park at the Spire's staff door off Łucka, ride to floor 45 and race office
chairs: three leagues, payslips, chair skins, and a ghost of your best lap after hours." **Cost
idle:** one distance test four times a second, the ring within 120 m, one map marker. **Only the
phone:** whether the ring on the service drive is found from Łucka; the lobby's text size; the pill
beside the tower; the skins at arm's length.

### 13.4 After PR 3 (not in the finish)

The quarterly cup (three states of the one floor), today's target, the SALA PRAGA shortcut, the
vacuum, an "auto-kick only" comfort setting, left-handed zones, Last Lift, the 3D floor.

### 13.5 Open questions with defaults (for docs/QUESTIONS.md)

1. **15zzchairs, decided without the phone** (13.1): kick at 0.10 s, slider, the tour, zoom 16 with
   16 x 20 px riders, the spin kept. F's session can flip any of them; the switches stay on DEV.
2. **The tour is rebuilt and the oval is not dressed.** Alternative: the oval as STAŻ's own track, the
   mockup's whole-loop picture, at the cost of a second floor to draw and balance.
3. **The door is the staff door on the south side**, because no lane comes within 60 m of the canopy.
   Alternative: a ring on the paving under the canopy, reached by driving across the square.
4. **The double is the day's first paid race, not Friday**, because the fixed looks are always
   Friday. Alternative: Friday in Live only.
5. **"A day" for the three paid races is the device's date.** Alternative: a visit.
6. **The pay:** fund once a visit, 60 / 30 / 10 zł three times a day, 150 zł a league's first win,
   not a finished job. Alternative: section 7's 20 zł a race and 80 / 40 / 20.
7. **Bots' win floor:** three bots at 10 % and Bożena on the podium 20 %, in place of "nobody under 5 %".
8. **Cut:** the shortcut, the vacuum, the bin, the COFFEE bar and cups in the kick feel; the `roll`
   feel frozen. Say if any of them is the point.
9. **The ghost is the best lap** (0.6 kB in `wallet.keep`). Alternative: the best race (about 4 kB).
10. **Skins:** five, by the rules in 13.3. **Posters:** the two in 13.2 B. **Brajan** and **the bank's
    name off the map card:** kept as the critique's defaults.
11. **A signpost at the staff door** (a `place.gd` row, about 120 triangles, a bench owed). Default:
    none, the ring alone.

### 13.6 What 2a built (2026-12-03, "the race"; PHONE-CHECK 15zzchairs2)

PR 2a of critique-2's split: the race's rules, data, bots, track and checks; the grey look stays; no
items or hazards (2b), no dress (2c). Every number below is measured by `check_chair_race.gd -- --full`
(100 seeds a cell, the tour, the kick feel); the quick run in `verify.sh` is 40 seeds, about 50 s.

**The rules (`chair_sim.gd`).** A1 the grip limit is real: the travel turns at most `bend_acc / speed`
(7.0 m/s²), over it the chair runs wide. Kick-turning is kept as the advanced technique (critique-2 item
2 (a)): a kick pushes along the nose, so a kick with the seat turned into a bend turns the travel too;
`kick_turn` 0 (a tune key) counts only the part along the travel, for the B2 row. `kick_dv` 1.66 so the
in-time peak fits under `top` 9.0 (item 3). The held thumb kicks every 0.60 s at 0.90 and never over
20° of slip: a 6.4 m/s cruise (item 4). The slipstream acts on kicks only: x1.15 and `top` +0.6, never
in a braking zone, drag untouched (item 5; 13.2 A6 said x1.08 and +0.3, raised so a faster chair from
the back gets by). Separate random streams: the race (grid), one per brain, items and hazards (item 10).
A contact is one episode (`CONTACT_GAP` 0.3 s: a bounce off and back in one bend counts once).

**The brains.** `track()` builds the bend table; `plan()` a least-curvature line inside `use` of the
room (out-in-out, a weave through the omega) and its limit from the curvature of that very path; a
brain follows that path with its travel, predicting its own hand `lag`, and kicks while under `corner`
of the cap, which coasts down to every bend ahead. One `mistake` roll a bend of the table (item 15),
acted on from 2 m before the bend, and paid by one contact (the hand takes its line again once the
wall is found). A pass goes 1.3 m wide (`PASS_W`) and starts only on a straight (a pass begun into a
braking zone put the passer on a line it had not planned: it tucks in and takes the wake), unless it is
already alongside. The bend table the check prints, the steered path's least radius and planned limit:

| Bend | s (m) | Angle | Centre r | Bots (`use` 0.5) | Ace (`use` 0.75) |
| --- | --- | --- | --- | --- | --- |
| 0 lift lobby | 18.3 to 33.5 | +88° | 10.00 | 11.31 m, 8.90 m/s | 11.05 m, 8.80 m/s |
| 1 lift lobby | 40.0 to 55.3 | +88° | 10.00 | 11.04 m, 8.79 | 10.96 m, 8.76 |
| 2 kitchen in | 87.1 to 92.6 | +89° | 3.50 | 3.94 m, 5.25 | 4.15 m, 5.39 |
| 3 omega | 95.6 to 100.6 | -86° | 3.25 | 3.82 m, 5.17 | 3.95 m, 5.26 |
| 4 omega's hairpin | 100.8 to 110.6 | +173° | 3.25 | 2.93 m, 4.53 | 2.75 m, 4.39 |
| 5 omega | 111.1 to 116.1 | -87° | 3.25 | 3.52 m, 4.96 | 3.85 m, 5.19 |
| 6 kitchen out | 118.8 to 124.6 | +90° | 3.50 | 4.26 m, 5.46 | 4.38 m, 5.53 |

The plans' own laps at their caps: centre line 19.48 s, bots 17.73, ace 17.57. Each bot and script alone
over three laps: no spin, wall contacts within its `mistake` budget (BT).

**The track (`chair_race.json`).** The tour of 13.2 A4 (137.8 m, the omega of three 3.25 m arcs,
half-width 1.7 there); the line moved to the glass row at (34, 32) (item 6), so lap 1 opens with the two
10 m bends and the window straight; the decent script's lap-1 kitchen is +0.10 s over its lap 2 in the
median ETAT race (KQ). The pads at bend exits on the outside, where a racing line runs: s 66 (lat -1.25,
1.0 wide) and s 130 (lat -0.9, 0.8 wide), +2.5 m/s fading over 1.2 s.

**The bots (ETAT rows; corner, line, rhythm, react, lag, mistake, gear).** Olek 1.00, 0.50, 0.50, 0.12,
0.06, 0.25 (and `early` 0.25) · Bożena 0.85, 0.10, -, 0.45, 0.16, 0, hold · Brajan 0.90, 0.20, 0.57,
0.30, 0.10, 0.05 · Aga 0.95, 0.20, 0.45, 0.25, 0.06, 0.08 · Marek 0.95, 0.35, 0.50, 0.35, 0.10, 0.10.
**Leagues** (skill only): gentle +0.00 corner, -0.05 rhythm, +0.30 react, +0.05 lag, mistakes x1.3,
Brajan on hold, Bożena -0.09, Brajan -0.13 and Marek -0.10 corner, Marek -0.15 rhythm · STAŻ -0.06
corner, +0.20 react, +0.03 lag, Brajan on hold, Olek -0.04, Aga and Marek +0.03 corner · ETAT the rows ·
ZARZĄD +0.36 corner, +0.45 rhythm, -0.02 lag, Brajan -0.36 corner and -0.45 rhythm, Marek -0.12 and
Bożena -0.06 corner. Bożena holds in every league; Brajan in gentle and STAŻ. The scripts: the ace
`use` 0.75, `corner` 1.3 (it lifts late and brakes by the slide), kick-turning on.

**Laps alone (B1, median of 5, s a lap):** hold 22.56 · clumsy 21.74 · decent 20.61 · ace 18.47 (2.14
under decent). The roll feel (frozen, printed): ace 16.64, decent 17.60, hold 19.33.
**The ace's skill budget (B2):** rhythm at 60 % +1.16 s a lap · the centre line +1.51 · both pads missed
+0.83 · a late start +0.33 s a race · kick-turning off +1.02 s a lap. **The rhythm (RH):** taps alone on
a straight hold 7.87 m/s on the stride, 7.25 at 0.09 s early, 6.73 at 0.11 s late.
**Lifting (B3):** the naive never-lift (nose at the aim, no hold on the slip) laps 19.71 s with 1.3
contacts a lap; the slide-braker (never lifts, holds its slip) 19.37, 1.24 s under decent: the slide is
the brake the critique asked for (item 5), so never lifting costs the walls, not the time, for a hand
that slides. The wall-rider is sixth in 100 of 100.

**The table (B4, 100 seeds a cell; win %, podium %, fifth or sixth %, median race s):**

| League | hold | clumsy | decent | ace |
| --- | --- | --- | --- | --- |
| gentle | 2, 29, 38, 71.2 | 23, 90, 0, 67.6 | 82, 100, 0, 64.2 | 100, 100, 0, 57.8 |
| STAŻ | 0, 14, 56, 71.4 | 7, 61, 4, 67.7 | 52, 99, 0, 65.0 | 100, 100, 0, 58.4 |
| ETAT | 0, 1, 90, 69.9 | 0, 28, 38, 67.2 | 30, 87, 1, 64.6 | 99, 100, 0, 58.4 |
| ZARZĄD | 0, 0, 99, 69.1 | 0, 0, 82, 66.6 | 0, 29, 25, 63.2 | 47, 95, 0, 58.0 |

**The bots alone (B5, median s; wins %):** gentle Olek 67.2 (48), Aga 67.5 (45), Marek 69.9 (7),
Brajan 74.2, Bożena 74.2, spread 7.0 s · STAŻ Aga 66.6 (37), Marek 66.6 (37), Olek 67.0 (26), Brajan
71.8, Bożena 73.6, spread 7.0 · ETAT Marek 65.4 (30), Olek 65.6 (26), Aga 65.7 (25), Brajan 65.9 (19),
Bożena 71.4, spread 5.9 · ZARZĄD Aga 58.7 (34), Olek 58.9 (32), Marek 59.0 (34), Brajan 65.5, Bożena
67.3, spread 8.6. Bożena never spun. **B6:** the decent script from behind Brajan passes him within a
lap in 89 of 100. **B7:** decent's winning margin in gentle 2.68 s (median); its ETAT races under 1.0 s
from the next place pass the 40 %. **B10:** decent's median ETAT race 64.6 s; AGAIN to GO 2.1 s.
**RB** (the player parked against the ace racing, no slipstream, 100 seeds): every bot within 2 %
(Marek 65.7 / 66.0 the widest). Place changes in decent's median race: 6 to 8.

**Bands moved, and why** (each a constant in `check_chair_race.gd` with its reason):

| Band | 13.2 | 2a | Why |
| --- | --- | --- | --- |
| B1 laps | hold 23 to 25.5, clumsy 21 to 23, decent 19 to 21, ace 17 to 19 | hold 21.5 to 23.5, clumsy 20.5 to 22.5, decent 19.5 to 21.5, ace 18 to 20 | hold set from its 6.4 m/s cruise (critique-2 item 4 (d)); the rest 0.5 s later (item 3's note: the bands leaned a second fast of the model) |
| B3 never-lift | 2 contacts a lap, 0.6 s behind decent | 1.0 contacts a lap, 0.3 s behind the ace; the slide-braker within 0.5 s of decent | a contact is an episode now; the slide is the brake (item 5): a hand that never lifts but slides is not slower than one that lifts |
| B4 gentle decent | wins 60 to 80 | 60 to 85 | decent and clumsy are 3.4 s apart in a gentle race; clumsy's 20 % floor and decent's 80 % ceiling leave a window of about five points, inside the noise of 100 seeds |
| B4 ETAT decent | podium 55 to 75 | 55 to 90 | four bots on decent's pace and decent from the back of the grid: the hand that wins 20 to 40 % gets through in most races; its only variance is the start and 3 % mistakes |
| B4 ETAT ace | wins 65 to 85 | 85 to 100 | the ace laps 2.1 s under decent and ETAT is decent's league; the ace's own test is ZARZĄD (35 to 55, met) |
| B5 Bożena | podium 20 %+ | never spun | her podium comes from the others' crashes, and the crashes come with 2b's items and hazards |
| B5 three bots at 10 % | every league | gentle two | B4's hold podium in gentle needs three bots at the held gear's pace (Bożena and Brajan hold, Marek is the slow tapper) |
| B5 best bot 1.5 s behind the ace | every league | not ZARZĄD | ZARZĄD is where the best bot meets the ace (B4 wants the ace to win 35 to 55 % there) |
| B7 gentle margin | 0.5 to 2.5 s | 0.5 to 3.5 | the gentle field is at the clumsy hand's pace (B4), 3.4 s behind decent |
| B6 | within a lap 80 % | (unchanged, met at 89) | |

Not built in 2a (critique-2's 2a row): the card's measured gap and the cost line (item 14) and the
AGAIN guard (item 13) wait for the card's PR; the label-swap test and a replay of F's own inputs (items
10 and 22) are not written. The oval and the roll feel run C1 to C8 and are printed, not tuned.

### 13.7 What 2b built (2026-12-03, "items and hazards"; PHONE-CHECK 15zzchairs2b)

PR 2b of critique-2's split: the items, the hazards and the bots' rules for them, drawn as plain markers
in the grey look (the dress is 2c); no words in `dialogue.json` yet (2c), the labels in `chair_race.json`
`ui`. Both run in the kick feel on the tour only (the roll feel is frozen, the oval stays grey). Every
number below is `check_chair_race.gd -- --full` (100 seeds a cell); the quick run in `verify.sh` is 40
seeds, about 115 s.

**The streams.** Items draw on `rng_items`, the lift lobby's timetable on `rng_hazards`, each brain on its
own: items off runs the same brains' rolls, so B8 is a paired difference. With items and hazards off a
race is 2a's to the bit (DG holds 2a's ETAT digest); three digests with them on are held for 2c, which must
not move them (critique-2 item 11).

**Items** (`chair_race.json` `items`, the tour's `trays`; critique-2 item 8 (a) over 13.2 C). Three
in-trays across the glass row at s 127 (just after the kitchen, before the pad at s 130: lap 3's fog is at
s 0 to 8, so it never lies over them), each catching 0.8 m either side; a chair with an empty slot takes
one a lap from second 12; a tray is back 1.5 s after it is taken (critique-2 said 3 s: at 3 s the pack's
back half found three empty trays, 9 pickups a race; at 1.5 s, 14). The draw by place as 13.2 C; a row the
league has emptied (P1 in gentle and STAŻ, where only espresso is open) draws espresso, so the front draws
as everyone does and an empty row is no catch-up. Effects as 13.2 C: espresso +3.0 m/s fading over 1.6 s;
sticky notes a 0.6 m-radius patch 1.2 m behind, `top` and kicks x0.5 for 1.0 s on the first other chair
over it (not the owner for 2 s), 20 s, six at most; Out of Office 4 s (Reply All, notes, paper, the
cake's cream and a shove's cost do nothing; walls, soft props and the person still do); Reply All a 0.7 s
tell (an envelope over each target), then the two nearest chairs ahead within 20 m, none in Out of
Office, `top` and kicks x0.6 for 1.2 s, twice a race a chair at most. Any item hit: 3 s with no other.
**Bots** (`items` in a bot's row): Olek `now`; Aga `last_lap` (her Reply All and notes wait for the last
lap, her espresso does not: holding it cost her two pickups a race); Marek `window` (s 56 to 84); Bożena
`ping` (keeps Out of Office for a Reply All); Brajan `no_reply` (draws notes for it). The rest, and the
scripts, `smart`: espresso off a braking zone, Reply All with a chair in reach, notes with a chair 1.5 to
8 m behind, Out of Office on a hazard ahead; any held item goes after 10 s. Every brain answers a ping
with Out of Office once its `react` has passed.

**Hazards** (the tour's `hazards`; critique-2 item 7 over 13.2 D). The phase is the leader's lap (the
first chair's, whoever it is). Soft props, knocked once each leader's lap and standing again at the next:
the wet-floor sign (s 85, lat -1.2, the kitchen's entry line), two ficuses (s 12 and s 130, lat +1.3,
opposite the pad): speed x0.8 (13.2 said 0.7; at 0.7 the bots with a wide `line` lost the most and
ETAT decent's podium rose to 95). The cake: a hit over `hit_v` on the hairpin's (bend 4) inner wall within
2 m of its apex; three tiers, one a chair; cream `top` x0.6 for 1.5 s. From the leader's lap 2, the lift
lobby (s 33.5 to 40) gets one paper drop and one person out of the lift a lap, in a seeded order, each 1
to 5 s after the last ends (2 to 5 between the two), never two at once: the paper (tell 1.5 s, the
sheets flying in from the printer on the inner side; on the outer half 3 s; grip and lateral grip x0.5
for 0.8 s) and the person (tell 1.5 s, the ding and a gold arrow at the view's edge; stands at lat 0.2 to
1.2 for 2 s; a chair that meets them keeps 0.3 of its speed, kicks locked 0.5 s, and they hop back).
Lap 3: the fog over the glass row, u 26 to 34, alpha 0.3, drawn under everything. A brain dodges a prop,
a patch, the person and the paper as it passes a chair, 8 m plus 0.3 s of its speed ahead, 0.15 m clear,
plus its own wander, so a wide `line` still clips one (the ace never does).

**The view.** The item box (`zones()` "item", 56 pt) is carved out of KICK, its centre 87 pt from the
KICK thumb's rest (the right thumb shadow's centre), above the shadow (critique-2 item 9): a press there
with an item held uses it, without one it kicks; key E. The item's name sits over the box. At most 46
rects a frame on the tour (C11, budget 300). Sounds from existing shots only (`pong_cup`, `nitro_whoosh`,
`scribble`, `watch_beep`, `stamp`, `pong_bounce`, `thump_hard`, `lift_ding`, `door_swish`; the `ping`
cue); 2c may replace them. The log's `chairs: race` line gains `items=used/hit hazards=`.

**The league rows moved** (the bands are the contract; with items on, the espresso is a passing aid for
the faster hand stuck behind: gentle decent rose 77 to 92 and STAŻ 54 to 85 before these): gentle rhythm
-0.05 to -0.03 and Olek +0.025 corner; STAŻ corner -0.06 to -0.035 and Olek -0.04 to -0.02; ZARZĄD corner
+0.36 to +0.34. ETAT is untouched.

**The table (B4; win %, podium %, fifth or sixth %, median race s; then win % and podium % with the
items off, the same seeds):**

| League | hold | clumsy | decent | ace |
| --- | --- | --- | --- | --- |
| gentle | 0, 28, 46, 71.5 (0, 23) | 23, 81, 1, 66.8 (22, 86) | 85, 99, 0, 62.8 (70, 99) | 100, 100, 0, 57.2 (100, 100) |
| STAŻ | 1, 12, 55, 70.2 (1, 11) | 5, 63, 3, 66.5 (3, 63) | 62, 98, 0, 63.2 (60, 99) | 100, 100, 0, 57.4 (100, 100) |
| ETAT | 0, 1, 90, 69.8 (0, 0) | 2, 22, 48, 67.5 (0, 21) | 32, 89, 3, 64.6 (28, 90) | 100, 100, 0, 58.3 (100, 100) |
| ZARZĄD | 0, 0, 99, 68.9 (0, 0) | 0, 1, 82, 67.1 (0, 1) | 0, 21, 19, 63.8 (0, 20) | 44, 97, 0, 58.4 (43, 98) |

**B8:** decent's ETAT win share with items on minus off +4 points (10 at most); the leader at the end of
lap 2 wins 92 % of the bots' ETAT races (55+); three item hits a chair a race at most in 100.0 % of 2,400
chair-races (one had four); 14 pickups in the median ETAT race (10 to 16); a Reply All costs 0.12 s on the
mean of ten moments of lap 2 (0.8 at most; under 0.6 x `top` it costs nothing, in the kitchen it can even
save a wall). Item / hazard hits a bots' ETAT race: Olek 0.49 / 1.38, Bożena 0.25 / 0.14, Brajan 0.53 /
0.40, Aga 0.59 / 0.40, Marek 0.74 / 0.87 (they follow the `line`, not the chair index). **B9:** both tells
1.5 s (1.2+), and no chair met the paper or the person under 1.50 s after its tell; the hazards cost the
ace -0.10 s a race (0.5 at most; 0.06 hits) and clumsy +0.20 s (2.5 at most; 0.91 hits), paired, items
off. **Every 2a band again with both on:** B1 hold 22.52, clumsy 21.58, decent 20.56, ace 18.70; B2
rhythm +0.97, centre +1.44, pads +0.69 s a lap, start +0.45 s a race, kick-turning +0.45 s a lap; B3 the
naive never-lift 1.0 contacts a lap, 1.21 s behind the ace; the wall-rider sixth in 100 of 100; B5 spreads
7.3, 6.7, 5.3, 8.2 s, nobody over 47 %, Bożena never spun (podium 0 to 5 %: items and hazards did not
carry her, 13.2's 20 % stays moved); B6 87 of 100; B7 gentle margin 3.03 s; B10 64.6 s; KQ +0.12 s; RB
(tow and items off, hazards on) every bot within 0.3 %.

**Not built in 2b:** Brajan's cover and Marek's phone call (13.2 D, the bots' own rules: they change
the race's balance and wait for F's session on items); the label-swap test and F's replayed inputs
(critique-2 items 10 and 22); words in `dialogue.json` and the dressed markers (2c).

### 13.8 What 2c built (2026-12-03, "the look and the words"; PHONE-CHECK 15zzchairs2c)

PR 2c of critique-2's split: floor 45's look, the riders, the crowd, the words, the sounds and the card's
final layout. **Not one line of `chair_sim.gd` changed** (critique-2 item 11): DG holds 2a's ETAT digest
with items and hazards off and 2b's three digests with them on (`7|etat`, `21|gentle`, `404|zarzad`), all
unchanged; the data the sim reads is untouched (Olek's chair colour, the `dress` list, `card` and the new
`ui` labels are read by the view only).

**The static layer (`chair_art.gd`, new).** Drawn once a race into the view's bake texture with
pixel_kit.gd's pen and tokens (six new tokens, as 13.2 B allowed: CARPET, CARPET_L, BOTTLE, SKY_DAY,
SKY_DUSK, SKY_NIGHT; no new shader). The bake covers the plate plus 8 m east and west and 3 m north (the
camera now runs 3 m past the north edge, critique-2 item 12) and 2 m south: 1216 x 784 px of floor at zoom 16
plus the atlas under it (1216 x 1034 in all, about 5 MB); 26 ms on the cloud box under xvfb (printed by
`--chairs-log` as `chairs: bake`). Outside the glass: Wola from 180 m up, small flat roofs, courtyards, a
street now and then, the haze by `ctx.hour` (day, dusk, night with lit windows). The window wall round the
plate with mullions every 1.5 m. Navy carpet tiles (APRON and JEANS seams); the track CARPET_L (about 60 %
lighter, critique-2 item 12 (a)) between 4 px grey partitions with a 1 px light edge on the track side;
the chequered line; the pads on a dark plate. Then the track's `dress` list (critique-2 item 11: [kind, u,
v, ...] in `chair_race.json`, drawn top to bottom): 12 trading desks in two rows between the window
straight and the core (the front row faces us over monitor backs, the back row shows its screens), the
lift core (roof panels, vents, the machine room with **45**; its south face, the one the camera sees, has
the bank's mark between the two posters: a gold crisps bag with a bottle-green pretzel on BOTTLE with
GOLDMEN SNACKS from `bank`, no blue, no serif box, the name nowhere else), the lift bank with two chrome
doors and green 45s, two printers, a water cooler, ficuses and plants, the kitchen bay on pale tiles
(counter, espresso machine, cups, fruit, fridge, the KAWA sign, five stools and a high table), the round
cake table in the hairpin, three glass rooms (SALA PRAGA, SALA WOLA, SALA MOKOTÓW / PRAGA ROOM ... in
English) with whiteboards, a sofa. The posters are the spec's: PRACUJ MĄDRZE / JEDŹ BOKIEM (WORK SMART /
DRIVE SIDEWAYS) and BEZ KAWY / NIE MA KWARTAŁU (NO COFFEE, / NO QUARTER). The oval has no `dress`: the
same carpet, track and city, no props.

**The movers.** The atlas: six riders x 8 headings x 2 frames (legs tucked, legs out on the kick) of 20 x
24 px (13.2 B said 16 x 20; 20 x 24 keeps the rider's head and the chair back apart), the player with a
1 px white outline, the chevron over it; each rival's chair back in its colour with its tag (Olek's colour
is now COBALT_L, not the pads' gold, critique-2 item 12 (b)); riders in white shirts with one mark each
(Olek a red lanyard, Bożena a purple cardigan and a bun, Brajan a folder, Aga a headset, Marek a gold tie;
yours an orange tie). The spin cycles the headings; castor spray over 20° of slip; a gold streak on a
boost. The rhythm ring is drawn round your chair (critique-2 item 12 (d)) while you tap (1.5 s after the
last tap): eight dots closing as the leg comes back, gold in the window. Items and hazards are sprites:
in-trays (full, empty), the sticky-note patch, the wet-floor sign and the ficus (standing, down), the
cake's three tiers, sheets of paper (flying in during the tell), the person with papers out of the lift,
the envelope over a Reply All target, the item icons in the disc, the gold arrow. The empty item disc is a
faint outline (a press there kicks). **The crowd:** the 21 seated coworkers of the dress (desks 12,
kitchen 5, rooms 4) jump up for 1.2 s as the leader or the player passes within 8 m (again after 2.5 s,
12 at once at most); the kitchen hangs its heads after the cake; every 6 s a bubble from `chair_crowd`
over a coworker in view. A rival's `chair_pass` word over it when it passes you or you pass it (one every
3 s at most); YOU LEAD! and a cheer when you take P1. **The first countdown** of a session opens on the
whole floor for 0.8 s and closes in over 0.8 s (critique-2 item 12's picture); a rematch does not.
**The HUD:** place and lap top left on a dark plate, the clock top centre, the evacuation-plan minimap
(46 x 34 px, six dots) left of the ✕, the item disc, the big call under the clock on a dark band, the
callout strip bottom centre (two rows of 26 at most, the line's colour on the first row).

**Budget (C11, the dry pen, every stamp and sprite counted as one):** at most 57 a frame on the tour (the
race at 22.4 s) and 46 on the oval, against 300; the card about 1,440 rects drawn once (twice: once more when
AGAIN arms). Per frame the view draws the floor texture once and the movers; nothing allocated but the
words' stamp textures (cached by the pen).

**The words (dialogue.json, 33 lines).** `chair_grid` (one rival's line under the first countdown, the
false start), `chair_race` (13.2 E's eleven with critique-2 item 21's two fixes, "16:55. IT DEPT DEPLOYS."
and "SHE'S STILL FORTY.", plus `wet_floor`), `chair_crowd` (13.2 E's five plus one for the cake),
`chair_pass` (13.2 E's five), `chair_result` (section 9's four, wrapped on the card). Brajan's lap-2 line
shows only with Brajan just ahead of you (his blocking is not built). C9 checks both languages, the rows
(two of 26 for the strip, one of 20 for the crowd and the passes), a glyph for every character, no
unfilled token, the denylist and every tag the view asks for. `chair_guard` and `chair_invite` wait for
PR 3 (the lift and the invite).

**Sounds and haptics (13.2 F).** Existing shots and cues only: the kick `thump_soft` (1.15 in time), the
wall `pong_rim`, the spin `scooter_clatter`, the pad `nitro_whoosh`, the espresso `nitro_whoosh` at 1.3,
the tray `pong_cup`, Reply All the `ping` cue then `stamp`, notes `scribble` and their hit `pong_bounce` at
0.7, Out of Office `watch_beep`, the lift `lift_ding` and `door_swish`, the paper `scribble` at 0.8, the
cake `thump_hard` and `crowd_eee`, the lead and a win `crowd_cheer`, the last lap `cafe_bell`, the card
`stamp`; cues `count`, `go`, `checkpoint` (a lap), `tick` (in time), `win`, `fail`. `Access.buzz` 12/0.3 in
time and on a pickup, 25/0.6 a wall and an item hit, 40/1.0 a spin and the cake, 20/0.5 twice at the
finish. A new `Sfx.DUCKS` row `chairs` (the pub's: radio -18 dB) while the race view is open.

**The card (13.2 G; critique-2 items 13 and 14).** Your place large; the gap to the next chair, now
measured: after your finish the race runs on undrawn (`run_on`, at most `card.run_on` 3 s) until the chair
behind you is in, so `card_gap` reads real finish times; a winner whose runner-up is not in after 3 s
gets the run-on plus its distance over its speed, shown with a "+". **GP** (new): within 0.2 s of the same
race run to its end in 100 % of 40 ETAT races (largest miss 0.07 s; 2 winners' runners-up not in after
3 s); the quick run in `verify.sh` takes 20 races (about 12 s on four threads), `-- --full` all the seeds. WHAT COST MOST, in seconds: a wall, an item hit or a hazard is measured from the speed lost until it
is back (the missing share of the speed before it, summed, at most 1.5 s an episode), the rhythm and the
start from B2's seconds kept in `card` (0.97 s a lap for 40 % of kicks out of time; the start 0, 0.2,
0.45, 0.75 by grade); the largest shows (WALLS ×3: 1.9 S, KICKS OUT OF TIME 36%: 2.6 S, START: +0.5 S,
INBOX ×1: 0.6 S) or A CLEAN RUN under 0.15 s. The three laps, the best gold; the `chair_result` line;
BACK and AGAIN. AGAIN arms once every finger has lifted and 0.8 s have passed since the card drew,
filling gold on the native layer while it arms (C11 checks a still-held KICK thumb neither starts nor
arms it, and that it arms once they lift); BACK waits for the same. B10's AGAIN to GO is now 2.9 s
(0.6 + 0.8 + 1.5). The `chairs: race` log line gains `gap=` and `cost=kind:seconds`.

**Not built in 2c:** the record headline (`REKORD −%s S` needs saved records, PR 3, critique-2 item 17);
the hazards' measured loss shows nowhere on the card (it is counted, the four lines of 13.2 G are shown);
the soft tick when the leg is back (critique-2 item 12 (d): the ring shows it, a sound every stride while
holding was noise); Brajan's cover and Marek's call (2b's list). Beehave and Dialogue Manager not used:
no agent chooses between behaviours (the crowd is a timer), no conversation has replies (single lines from
the JSON bags).

### 13.9 What 3a built (2026-12-03, "the staff door"; PHONE-CHECK 15zzchairs3a)

PR 3 split as critique-2 item 20 asks: **3a** the door, the lobby, the pay, the leagues and the records;
**3b** after hours (the ghost, the medal laps), the skins, the QUESTS row and icon and the invite after
pong. Critique-2 items 16 to 18 win over 13.3 where they differ.

**The probe** (`--chairs=door`, the `chairs: probe` line, both city paths, the same numbers): the ring
`RING` (-2712.5, 237.6) passes `graph.in_play`; the nearest lane **of any kind** is Łucka's, 17.0 m away
(edge 2771), and the nearest connected node 30.5 m, so the 4.5 m service drive is **not in the lane
graph**: the autopilot and Łuber cannot drive to the ring, the player can. Rays at 0.5 m along the drive
in from Łucka (the spur at (-2685.4, 247.8), three lines 1.2 m apart) and from the ring to the door find
**no solid** (the car itself left out). The car placed on the ring stays there at 0 km/h. The ring
stayed on the service drive (13.3's ring, not the Łucka fallback): the way in is open to a driver, the
drive is quiet (no traffic in the graph uses it) and the dressing stands behind it. `DOOR` is the
tower's south face behind the ring, (-2719.6, 230.4), read from the Spire's outline (the face from
(-2720.2, 229.1) to (-2724.3, 230.8)), about 10 m from the ring.

**The door** (`spire_staff_door.gd`, a `Places.TABLE` row, 1,498 triangles poured, budget 1,700, own 0,
nothing solid; critique-2 item 16): a steel surround and door in the glass under a small canopy with a
lamp, a bottle-green plate „WEJŚCIE SŁUŻBOWE” lit at night, a lit gold sign on two posts by the drive
(„KRZESŁA” in 0.35 m letters over „WEJŚCIE SŁUŻBOWE”; the first shots showed a 2 m plate with 13 cm
letters as a dark bar), two parked office chairs, a ficus and
two bollards. No bank name outside (critique-2 item 21). The map mark `chairs:door` (SERVICE layer,
group `chairs`, the new `MapIcons.POI_CHAIR`, a swivel chair on a gold disc, drawn by hud.gd `poi_mark`
on both maps) is always there (the invite that would reveal it is 3b). The ring glows within 120 m;
the pill WEJDŹ / GO IN within 11 m under 6 km/h (THE TAPCZAN's values and gate, `free_now`).

**The visit** (`chair_lobby.gd`, still screens on a 216-row canvas of their own): the lobby (the bank's
mark over the desk, Pan Zenek, the lifts, the hour's sky; the chips STAŻ / ETAT / ZARZĄD with the locked
ones grey; PREMIE DZIŚ n/3 as what is left; RACE · 20 ZŁ, RACE · ON THE FIRM or RACE, and LEAVE), the
lift (1.2 s, 0 to 45), the race, the card with the payslip on paper beside it, REMATCH (free) and LIFT
DOWN, Zenek's goodbye (TO THE CAR, any tap after 0.5 s, or 6 s), the car. ✕ mid-race goes to the
goodbye too. Zenek's tag: `door` on the save's first visit, `broke` when the fund cannot be paid,
`spent` when the day's slots are used, `first` when none is, else `hello`; the goodbye `league` after a
promotion this visit, else `bye_won` / `bye_lost`. Ten `chair_guard` lines (13.3's set, `friday`
retagged `first` without the Friday). The DEV page's CHAIRS and `--chairs=gp` stay a test race (no
fund, no pay, no records, the session's ladder).

**The pay** (`ChairRace.pay_of`, pure, C12; chair_race.json `pay`):

| | zł | respect |
| --- | --- | --- |
| Coffee fund, once a visit, at the first RACE | -20 (0 under 20 zł: on the firm) | |
| A paid slot (the day's first three races): 1st / 2nd / 3rd / 4th-6th | 60 / 30 / 10 / 0 | 10 / 5 / 0 / 0 |
| The day's first slot | its złoty twice (DISCRETIONARY BONUS), whatever the place | unchanged |
| A league's first win, once a save (STAŻ's gentle races count as STAŻ) | +150 | +40 |
| A race after the third, a ✕, no finish | 0 | 0 |

**A paid race** is one that took a slot: a slot is taken **at GO** (`chair_match.gd` `started`, the
rematch too) and saved at once, so a ✕ mid-race, an app killed mid-race or a DNF uses it and pays 0; the
double belongs to slot 1, so quit-and-retry cannot keep it for a better race. "A day" is the device's
date (`keep.chair_day`). `wallet.pay(zl, respect, "chair_gp")` only when money or respect moves (a spent
day's races call nothing). `chair_gp` is in `NOT_JOBS` (not a finished job) and the new `NOT_DISTRICT`
(not in Wola's count, critique-2 item 18). A perfect day: 120 + 60 + 60 - 20 = **220 zł** (C12); a decent
hand's ETAT day about 60 to 90 zł; pong pays 80 to 150 zł a win with no cap.

**The leagues** (saved): `keep.chair_league` is the highest open (STAŻ at first); STAŻ runs the gentle
profile until `keep.chair_wins` is 1; ETAT opens on a podium in STAŻ proper, ZARZĄD on a win in ETAT
(`next_league`, critique-2 item 18). The lobby picks the highest open; a chip picks a lower one.

**Kept** (wallet.gd, no new section, no `VERSION` bump; `check_save` `_chairs`): `[keep]` `chair_league`,
`chair_wins`, `chair_races`, `chair_first_<league>` (the day of its first win), `chair_day`, `chair_paid`,
`chair_rev`; `[best]` `chair_gp_lap_<track>_r<rev>` and `chair_gp_<track>_r<rev>` at 0.01 s.
`chair_race.json` has `"rev": 1`, raised by hand when a track or a feel number moves: a record of
another rev is never read (critique-2 item 17). `wallet.record(key, s, step := 0.1)` now snaps first and
then compares (17.836 against a kept 17.84 is no record); `fakes.gd`'s wallet the same.

**The record headline** on the card's band, gold: `REKORD -0,12 S` / `RECORD -0.12 S` (the race), else
`REKORD OKR. -0,08 S` (the lap), `PIERWSZY REKORD` / `FIRST RECORD` the first time. The 5x7 font has no
U+2212, so the minus is a hyphen.

**Checks:** C12 (the pay table, a perfect day, the save's ladder, the keys' rev); K's visit (the pill and
the mark, GO IN, the chips, the fund once, the lift, four races with three paid and the fourth at 0, the
records, a new day's ✕ on a slot, the goodbye and everything back, broke, LEAVE); `check_save` `_chairs`;
C9 reads `chair_guard`; verify step `chairs-door` (the visit on the prebuilt city, `--chairs=door:bot`).
Beehave and Dialogue Manager not used: Zenek says one line from the JSON bags, the lobby's buttons are a
menu, no reply changes an outcome.

**Cost:** idle, one distance test four times a second, the ring within 120 m, one map mark; the door's
1,498 triangles poured: no other place pours in the Spire's sector, so the places' sector meshes go
from 89 to 90 (`check_place_scripts`): **one draw call more, and its shadow pass, in that sector only**.
No bench was run for 3a (the build container has no GPU; the Linux software renderer's frame times are
not the phone's): the phone's BENCH card at the Spire is owed (PHONE-CHECK 15zzchairs3a). In the lobby the city's 3D is off (as in the race)
and the canvas is drawn once per change.

**Not in 3a:** the QUESTS row and icon, the invite after pong, a bubble at the canopy's front door
(critique-2 item 16's second half), after hours, the ghost, the medal laps, the skins, the eased losses
(`chair_lost_<league>`).

### 13.10 The look upgrade (2026-12-03, "upscale"; PHONE-CHECK 15zzchairsup)

F found the race too blocky and sent a target picture (a 3/4 top-down office floor: big riders on
swivel chairs with drift spray, a lift core with a WORK HARD DRIFT HARDER plate, cubicles with cheering
workers, a glass meeting room, a coffee bar, tall windows on a skyline, a gold sign, chevrons, a coffee
spill, a minimap and an item card). Astra's critique of the 2c frames measured why: a 467 x 216 canvas
at 16 px a metre (5.4 screen px a canvas px), 20 x 24 riders, posters that out-detailed the riders and a
roof grid for a skyline. The upgrade is **a view change only**: chair_sim.gd is untouched, so the
balance tables and the DG digests are the same to the bit (check_chair_race.gd quick and `--full`).

**Two canvases.** The world is drawn on its own canvas of **WH = 390 rows**, as wide as the screen's
aspect (`world_w`: **844 x 390** on a 2532 x 1170 phone, exactly 3 screen px a canvas px; 520 x 390 on
a 4:3 iPad); the HUD, the card, the words over the chairs and the touch zones keep the **216-row** HUD
canvas (`canvas_w`, 467 x 216), transparent, over it. Text stays the size it was; the riders get 3.3x
the pixels.

**The projection** (`chair_art.gd` DEPTH, HEIGHT, `hz`; `chair_match.gd` `_px`; the sheets' ray caster):
**20 px a metre across, 15 into the room** (depth 0.75, north up), heights rise up the screen at
**16.5 px a metre** (true 3/4 at sin a = 0.75, drawn 1.25x taller). The race view sees about
**42 x 35 m** of floor (was 29 x 13.5). `--chairs=gp:zoom:N` is 14 to 28 (default 20). The camera
(`cam`, pure) is unchanged in metres; `view_m` and `shadows_m` give it the projected view, and SKY_M
grew to 7.5 m so the north glass fits over the window straight. C13 still holds (look-ahead 1.3 s+ on
100 % of the tour's ticks, no tick under a thumb).

**The assets: scripted, not generated.** `tools/chair_art_sheets.py` (standard library only) draws every
sprite with a heading, a pose, a pivot or a footprint with a tiny ray caster: models of ellipsoids,
capsules and boxes, rendered in the race's own projection, each material in four tones of
pixel_kit.gd's tokens (cooled shadows), one light from the upper left, inner lines where a nearer part
crosses a farther one and a dark outline. 8 headings and 4 poses of one model stay the same person, and
a token change is one re-run (about 8 s). The 2D pieces (the skyline, the city tile, the floors, the
icons, the spill) are drawn in the same script. OpenAI Codex image generation was allowed but **not
used**: a generated master cannot keep eight headings, four poses and six identities on one pivot, nor
the room's light and palette with the scripted parts; the panorama is the one piece a model could have
painted better, and a scripted Warsaw with the Palace framed once reads well enough at 1x (redo it from
a generated master later if F wants more). The sheets (game/art/chair_race/, rects and pivots in
data/chair_art.json):

| Sheet | Size | What |
| --- | --- | --- |
| riders.png | 1792 x 408 | six riders x 8 headings x 4 poses (rest, reach, pull, tuck), **56 x 68** cells, pivot the wheel hub (28, 52): a big head with a face, shoulders outside the backrest, two shoes, the seat, the gas post, five castors; Bożena's bun and glasses, Aga's headset and long hair, Olek's spikes, Marek's suit and gold tie, Brajan's green hoodie collar |
| fans.png | 320 x 144 | four coworkers x 2 facings x 5 poses (idle, cheer, clap, point, slump), 32 x 36, waist-up |
| props.png | 512 x 176 | cubicle desks (2 facings x 4 variants: partition with cap, monitors, mug, pinned papers), meeting chairs (4 headings x 2), ficus, plant, cooler, printer, stool, sofa, round, bar and oval tables, espresso machine, fridge, cake 1-3, tipped mug, trays, wet sign, the person out of the lift, the coffee spill (wet and dull), the fallen ficus, notes, envelope, sheet, arrow, the four item icons at 32 x 32, chevrons |
| fx.png | 128 x 24 | the chair's soft shadow (24 x 9), caster dust (4 puffs), boost streaks |
| sky_day / dusk / night.png | 1600 x 160 | the horizon from floor 45: dithered sky, three skyline layers, the Palace of Culture once, framed in the north glass |
| below_day / night.png | 256 x 256 | the city 180 m below in 3/4, tiled outside the glass |
| carpet, lane, tiles, room.png | 64 or 32 | the navy weave, the track's lighter carpet, the bar's tiles, the rooms' oak |

**The room** (`chair_art.gd`, the bake): the city below and the horizon; the plate's weave carpet; the
track's lighter carpet with **two-tone tape on the wall line** (the drawn edge is the wall); the
chequered line; the chevrons sitting in the carpet (amber fringe, gold body, cream tip), their tips
pulsing at 2 Hz live; **tall glass** on the north faces (mullions every 1.5 m, a header, a sill, a sheen a
bay in three), posts on the east and west faces, a low parapet on the near ones; **the gold GOLDMEN
SNACKS sign** on its own wood panel in the north wall, the snack-bag mark, two warm spots (the name from
chair_race.json `bank`, nothing of the real firm's); **the lift core** with an open machine room on its
roof and, on its front, a recessed lift with brushed doors, the green **45**, the steel plate **PRACUJ
CIĘŻKO / DRIFTUJ CIĘŻEJ** (WORK HARD / DRIFT HARDER, ui `plate_1`, `plate_2`), the two posters, a cooler
and two ficuses; the lift bank; **the coffee bar** (dark tiled wall, a shelf of bright cups, KAWA 24/7,
the silver machine on the counter, the fridge); **the glass meeting rooms** (oak floor, a whiteboard, the
oval table and chairs seen through the front pane, a door with its handle, one diagonal sheen, the
sign); cool window light along the north side, a night wash after 20:30. The tour's `dress` gains nine
cubicles and two props (under the windows, in the infield, in the south corners) and loses the six
desks the core now hides; 24 coworkers.

**The movers** (`chair_match.gd`): every rider stamped from riders.png at its wheel hub, **drawn by its
feet** (the one nearer the camera on top; the player was always drawn last); the pose from the stride
(just kicked: pull; the leg back: tuck; seated; reaching for the next plant); a soft shadow 2 px right and
down; **caster dust** from 14° of slip at 2.5 m/s, thickest at 30°, along the travel, on the outside;
long gold **boost streaks** from both sides of the base. Shadows and effects for every chair go first,
then the riders, so each sheet is one run of draws. The coworkers are stamped live at their seats
(idle; cheer, clap or point with a hop as a chair passes; the kitchen's heads down after the cake), so
nothing baked hides under them. The wet-floor hazard is drawn as **a coffee spill** (the puddle on its
trigger, a tipped mug; dull and smeared once down): the same hazard, the same numbers.

**The HUD** (216-row canvas): the place as a **big outlined numeral** with its suffix (`ord`: 1ST, 2ND
.. or 1., 2.), **LAP n/3** under it, a small fixed clock; the **minimap** 72 x 54 in plan view (a pale
ribbon, the core, the chequered line, five rival dots and your orange diamond); the **item card** (32 px
art in a 46 x 44 card, its name over it) centred on the unchanged 56 pt item zone; your orange **TY /
YOU** tab and short rival tags with their place (`3 OL`), the nearest rival's always (lifted over yours),
another only where it covers none.

**Critique fixes:** the result card's "what cost most" now weighs the office's hazards too
(`cost_office`, BIURO ×n / THE OFFICE ×n); the HUD's box no longer covers the core's sign (the sign moved
to the north wall, the badge has no box); the card sits below the ✕ (it covered the payslip's corner).

**Checks:** check_chair_race.gd quick and `--full` with the DG digests and every B table as before (C11
now checks both canvases, 467 and 844 wide; K the zoom flag's new top, 28; C13 the projected view);
verify `chairrace`, `chairs-door`, `hud`, `architecture`, `devflags`, `fakes`.

**Cost** (estimates; the phone bench is owed, PHONE-CHECK 15zzchairsup): pen operations a frame at most
**142** on the tour and 131 on the oval (C11; 57 and 46 before; the budget is 300, Astra's target 150 in a
crowded corner); the card 1,442 once. Draw calls: the world canvas about 10 to 15 (the floor, the props,
the fans, the effects and the riders each a run of one texture), the HUD's words about 20 to 30 stamps
(each its own small texture, as before). Textures: the bake **1520 x 861** (5.0 MiB), the sheets about
4.6 MiB (riders 2.8, the hour's sky 1.0), the world canvas 1.3 MiB and the HUD's 0.4 MiB: about **11 MiB**
in all (Astra's ceiling 24 MiB). The bake takes about 9 ms on the Linux software renderer (26 ms before).
Fill: the world canvas is 329,160 px (3.3x the old canvas), drawn by a tile GPU at 3x; that and the
p95 frame time are what only the phone can show.

**Left from the critique:** a reference corner tuned with F; the tow's two-stage cue; Reply All's
travelling envelope and sent / incoming / hit; the 44 vs 48 pt steering trial; the cake's pedestal;
faces turned to the apex; the coffee spill moved onto its own encounter (needs the sim); the lap-three
fog as a dithered mask (now three feathered rims); the meeting-room masters and the panorama from a
generated master; a light pass over the riders' faces at 1x on the phone.

**Pass 2 (2026-12-03, "upscale 2"; the side by side with F's target).** Pass 1 read better, but the
riders were still a third of the target's size, tags and bubbles sat on each other and on the sign, and the
room read thin. Again a view change only: chair_sim.gd untouched, every DG digest and B table the same.

- **The zoom.** The race view is **30 px a metre** across (`ZOOM_DEFAULT`, was 20; `:zoom:` 20 to 40), so
  it sees about **28 x 17 m** (C13: the tour's look-ahead 1.3 s+ on 97 % of ticks at both screens, the
  oval's 91 %, printed only). The sheets are drawn at that zoom (`BASE_Z` 30), so a sprite is 1:1 on the
  canvas, still 3 screen px a canvas px. The room's hand-placed px are pass 1's times `u()` (`OLD_Z` 20).
- **The riders** are drawn 1.25x life on top (riders.png **106 x 134** cells, pivot (53, 101); about
  1.9x pass 1 on screen, the target's size): a chibi head with brows, eyes with a catch-light, a nose and
  a grin, the hair set back so the face shows from above, ears, a white shirt with collar and tie on
  everyone (Bożena's cardigan and brooch, Marek's jacket and lapels, Brajan's hoodie over the shirt), the
  sleeves and hands on the armrests, a taller back in the chair's colour, a seat rim and a wider
  five-star base. Five headings are drawn (E, SE, S, N, NE) and W, SW, NW are those mirrored
  (`Art.rider_flip`; pixel_kit.gd's `sprite` now mirrors in place), which keeps the sheet at 6.5 MiB.
  **Your rider is never lost**: covered by a rival nearer the camera, it is drawn again over it at 45 %.
- **The spray**: the caster dust is now **a white spray** of crescents and specks (fx.png, 24 x 16 a
  puff), from 10° of slip at 2 m/s (was 14° and 2.5), thickest at 26°, flung out behind the base on the
  outside and, when hard, a smaller fan on the inside; shadows and streaks are twice pass 1's.
- **The clutter.** The HUD has a **top band** (34 of the 216 rows, dark at 55 %, a gold rule) holding the
  place (numeral and suffix), the lap, the clock, the grid's lights and league and the minimap (52 x 30);
  nothing of the HUD lies on the room any more. The sign moved low on the north wall (0.2 to 1.9 m, one
  row), so on the window straight it sits under the band, readable. The camera keeps the chair `TOP_M`
  10.2 m below the view's top (a rider stands 4.6 m of floor tall, the band takes 2.7 m; on a short
  view at most 1.2 x the half-height), which also keeps the sign under the band on the window straight. **The sign never sits under the band**:
  while it is in view across, `cam` aims at the nearer of "the panel just under the band" and "the panel
  over the view's top" that the chair's margins allow (`Art.sign_box`, the same numbers the bake draws
  it with); C13 prints the share of ticks with the panel under the band (the tour 19 % before, about 3 %
  now, the moments no margin allows; the oval about 47 %, its camera all but fixed, the panel behind the
  clock, never the numeral). Over the chairs: your small orange tab,
  **each rival's place as a small badge** (2ND, 3RD .. in its colour), a rival's word over its badge, then
  the crowd's one bubble; every box is placed against the ones already drawn (`_place`: as asked, one or
  two rows up, else left out, your tab and the nearest rival's always), the band and the item card.
- **The room.** The core's 20 x 16 m is no longer one slab: **an infield** ringed by a low partition, with
  two rows of cubicles back to back and one facing us (their coworkers drawn live and cheering like the
  rest, placed only where a head clears the core's roof), plants, a printer, and on its south side, flush
  with the track, **the lift core** (12 x 5.5 m): a roof with the machine room, vents, a duct, two
  condensers and a lit hatch; steel doors with a brushed finish in a steel frame; the **green 45** at
  double size with its arrows; the **WORK / HARD / DRIFT / HARDER** plate in four rows (PRACUJ CIĘŻKO /
  DRIFTUJ CIĘŻEJ); a poster each side, a cooler, two ficuses and two plants. **Cubicles** have side
  walls (an L with the back one), keyboards, files, a plant, monitors with blue and green screens.
  **Coworkers stand up to cheer**, arms over their heads, clear of the partitions (fans.png 64 x 100).
  The coffee bar has two shelves (cups and jars, a plant), two machines and the KAWA 24/7 board; the
  meeting rooms a whiteboard with a chart and notes, a plant, papers and a mug on the table; the lift bank
  plants either side. **The skyline** (2400 x 240) has a Palace of Culture after the photos (the wings,
  the main block's corner pinnacles, three stepped stages, the drum with the clock, the lantern and the
  long needle spire) between Warsaw's glass: Varso's spike, the Spire's steps, Złota 44's sail, Rondo 1,
  and more. The chevrons have a painted glow, the track's tape is wider, the ceiling's lamps throw light
  pools on a 7.5 m grid, and each north bay throws daylight on the carpet.
- **The coffee spill** is twice the size (72 x 40, a glossy puddle with splashes and a glint) with the
  tipped mug: the same wet-floor hazard, the same numbers.

**Cost of pass 2** (the phone bench is still owed, PHONE-CHECK 15zzchairsup): pen operations a frame at most
**141** on the tour and 140 on the oval (C11; pass 1 143 and 131; budget 300); the card 1,441 once. Textures:
the bake **2280 x 1238** (10.8 MiB, was 5.0), the sheets about **10.7 MiB** (riders 6.5, the hour's sky 2.2,
fans 1.0, props 0.8), the canvases 1.6 MiB: about **23 MiB** in all (pass 1 about 11; Astra's ceiling 24).
The bake takes about 14 ms on the Linux software renderer (9 before). If the phone wants memory back, the
first cut is the bake's run-off (16 of its 76 m are the city below, which could be drawn live as one tiled
rect).

**Left after pass 2:** on the oval the sign sits behind the band's clock about half the race (its camera
is all but fixed; a shorter panel west of the middle would clear it); the riders' legs are long for a chibi; the meeting
rooms' chairs are dark blobs; the lap-three fog, Reply All's envelope and the tow's cue as before.

### 13.11 Pass 3: desk chicane and corpo life (2026-12-04; PHONE-CHECK 15zzchairstrack)

F's verdict on pass 2: the riders were big but the first pass's pixel look read better, the lap was one
long loop with one kitchen hairpin, and the floor did not yet feel like a corporate office. Astra's track
critique (office-chair-race/races-astra/astra-track-critique.md) measured the tour and proposed **Layout
A, the desk chicane**. Pass 3 builds it, puts the office's life on the floor and goes back to pass 1's look.

**The track (rev 2).** The first 31.5 m straight became a short run-in, a left-right-left chicane of three
R6 arcs (+48°, -96°, +48°) between the cubicles and an 11.9 m run to the window straight; the kitchen's
entry and exit bends opened from R3.5 to R4.25 and their straights from 3 m to 2.25 m; the cake sits on
bend 7 (the +173° hairpin) as before. `rev` 2 starts the records again. Placements follow the critique:
the desk-exit pad at s 80.52, the wet floor at 86.52, the tray row at 129.38, the glass pad and the second
ficus at 132.38, Marek's window 128.38 to 138.38. The tour's `mistake_k` 0.7 keeps a brain's mistakes a
lap at rev 1's (10 bends where there were 7); Aga keeps the rhythm (+0.12) in STAŻ and ETAT.

| C2 / BT (check_chair_race `--full`) | rev 1 (pass 2) | rev 2 (pass 3) |
| --- | --- | --- |
| centre line | 137.8 m | 139.5 m |
| straights | 75.0 m (54.4 %) | 54.2 m (38.8 %) |
| bends (least radius, m) | 7: 10, 10, 3.5, 3.25 x3, 3.5 | 10: 10, 10, 6 x3, 4.25, 3.25 x3, 4.25 |
| longest stretch with no bend | 32 m | 31 m |
| the plans' own laps (bots, decent, ace caps) | 19.48, 17.73, 17.57 s | 20.13, 17.76, 17.38 s |
| B1 alone: hold, clumsy, decent, ace | 22.52, 21.58, 20.56, 18.70 | 23.12, 22.21, 20.88, 18.73 |
| B2 the ace without rhythm, centre, pads, start, kick-turn | +0.97, 1.44, 0.69, 0.45, 0.45 | +1.23, 1.92, 0.72, 0.60, 0.64 |
| B6 decent passes Brajan within a lap | 87 of 100 | 88 of 100 |
| B10 decent's median ETAT race | 64.6 s | 65.9 s (58 to 66) |
| KQ lap 1 over lap 2: kitchen / desk chicane | +0.12 s / - | +0.10 s / +0.13 s |

New checks: C2's **wall envelope** (both walls inside the plate by 0.3 m, out of the core and 0.1 m clear
of all 65 dressed things' footprints: 0 samples out, the nearest 0.30 m) and the straight share; C10 the
cake's hairpin (its apex's inner wall 0.75 m from the table); KQ the desk chicane on its own (lap 1 at
most 1.0 s over lap 2 in 80 %; alone hold 3.27 s, clumsy 3.38 s with 3 walls, decent 2.82, ace 2.60).
The DG digests are re-recorded on purpose for rev 2 (check_chair_race.gd lists rev 1's). The quick run's B9 now fails the hazards' cost 0.25 s over its cap
(`B9_QUICK_SLACK`, as B4 and B8 have slack): the ace's paired cost is +0.08 s over the gate's 100 seeds
but +0.52 s over the quick run's first 40.

**The bands** (B4, 100 seeds a cell, items and hazards on; pass 2 in brackets):

| League | Script | Win % | Podium % | Band | Median s |
| --- | --- | --- | --- | --- | --- |
| gentle | decent | 80 (85) | 99 (99) | win 60 to 85 | 64.2 |
| gentle | clumsy | 29 (23) | 90 (81) | win 20 to 45, podium 55+ | 67.8 |
| gentle | hold | 1 (0) | 22 (28) | podium 20 to 50 | 73.3 |
| STAŻ | decent | 58 (62) | 97 (98) | win 45 to 65 | 64.5 |
| STAŻ | clumsy | 8 (5) | 56 (63) | podium 40 to 65 (rev 2 before Aga's rhythm: 67) | 67.6 |
| STAŻ | hold | 1 (1) | 7 (12) | podium 0 to 25 | 71.9 |
| ETAT | decent | 31 (32) | 85 (89) | win 20 to 40, podium 55 to 90 | 65.9 |
| ETAT | clumsy | 2 (2) | 25 (22) | podium 15 to 35 | 68.4 |
| ETAT | hold | 0 (0) | 0 (1) | 5th-6th 70+ (92) | 70.7 |
| ZARZĄD | decent | 1 (0) | 21 (21) | win 0 to 10, podium 20 to 40 | 64.7 |
| ZARZĄD | ace | 49 (44) | 98 (97) | win 35 to 55 | 58.8 |
| every league | ace | 96 to 100 | 100 | win 85+ (ZARZĄD above) | 57 to 59 |

B5 the bots' spread 7.0 / 6.5 / 5.9 / 7.9 s (gentle, STAŻ, ETAT, ZARZĄD); B8 the lap-2 leader wins 98 %,
pickups a race median 14, items on minus off +2 points, a Reply All costs 0.43 s; B9 the hazards cost
the ace +0.08 s and clumsy +0.31 s a race, the least tell 1.50 s; RB no rubber band. All pass.

**Corpo life** (the words in chair_race.json `ui` and dialogue.json, Polish with English; the props in the
tour's `dress`, drawn by chair_art.gd):

- **13 posters** (`poster_3` to `poster_15`: THIS MEETING COULD BE AN EMAIL, UNLIMITED LEAVE / LIMIT:
  NEVER, WORK-LIFE BALANCE / LIFE: COMING SOON, CAPACITY: 110 %, LET'S CIRCLE BACK NEXT QUARTER ..), **5
  stand signs** (Fruit Thursday, the yoghurt with footage, pizza instead of a raise, the cake collection
  20 zł, BUSY: A MEETING ABOUT MEETINGS), the **employee of the month** frame and the **Q4 TARGET**
  whiteboard (the zig-zag arrow, the last stroke red through the frame); on 8 roll-up stands, the board,
  the meeting rooms' back walls and the lift core.
- **Props**: 2 rugs, the pizza boxes, a stack of chairs, a row of plants, 3 yellow cable covers, a cart,
  3 bins, the fruit bowl with one apple, Kasia's yoghurt, a desk's monitor glow (cooler pool, brighter at
  night) and, by the desk's number, papers, a second mug or both. Six desks moved out of the chicane's
  lane (the envelope check).
- **The floor talks**: 6 corner names on lap 1 (STANDUP CORNER, HR CHICANE, QUARTER STRAIGHT, YOGHURT
  PASS, ONBOARDING HAIRPIN, PRESENTATION GLASS; 1.4 s on the callout strip) and **9 PA lines**
  (`chair_pa`, from 14 s, every 21 s when the strip is free). New lines: 19 cubicle shouts, 5 rival
  taunts, 10 pass lines (two a rival), 9 result-card lines. C9 checks every word's width in the 5x7 font.
- **The pack**: each chair's colour ring under its base, and riders whose cells overlap by more than half
  are eased apart on screen (at most 16 % of a cell, the nearer one moving least; view only). The empty
  item card stays drawn (INBOX: 0) as in F's target; a press there still kicks.

**The look: back to pass 1.** 20 px a metre (`ZOOM_DEFAULT` 20, `:zoom:` 14 to 28), riders 56 x 68 cells
on one sheet (1120 x 408, five headings drawn and three mirrored), fans 440 x 264, props 768 x 152; pass
2's room (the lift core, the infield, the coffee bar, the skyline with the Palace, the cheering coworkers
standing up) kept at the smaller scale; the grid a metre closer (`behind` 2 m). C13: look-ahead 1.3 s+
on 100 % of ticks on both screens; the bank sign sits under the HUD band on 10.4 % of the tour's ticks on
a phone and 14.0 % on an iPad (pass 2: 3.3 and 1.1; open question below).

**Recorded races** (bot on chair 0, 2532 x 1170 at 30 fps, then 1266 wide; office-chair-race/pass3/):
gentle seed 5 P1 62.38 s (best 20.05, 0 walls, 3 hazards); ETAT seed 12 P4 66.63 s, 0.25 s behind
Brajan after a close lap 3 (2 items used, 2 hits taken); ZARZĄD seed 9 P4 66.17 s (1 wall, 4.6 s behind
Marek). Nothing stuck; the pack threads the chicane three and four abreast with every badge readable.
One fix from the frames: the result card's line rolled again when AGAIN armed and changed under the
reader; it is now drawn once a result.

**Cost** (the phone bench is still owed, PHONE-CHECK 15zzchairstrack): pen operations a frame at most
**177** on the tour (pass 2 138; the posters, stands and rings) and 146 on the oval (budget 300); the card
1,318 once. Textures: the bake 1520 x 837 (**4.9 MiB**), the sheets with the hour's sky and the city
below about **3.9 MiB** (riders 1.7, sky 1.0), the canvases 1.6 MiB: about **10.4 MiB** in all (pass 2
about 23, pass 1 about 11). The bake takes about 14 to 33 ms on the Linux software renderer.

**Left after pass 3:** the sign under the band on 10 to 14 % of the tour's ticks (a lower panel or a
sign west of the window straight's middle would clear it); the big LAST LAP and fog callouts can sit
over a rival's bubble for a moment; the empty item card's dim box sits over the chicane's exit on the
window straight (lighter or smaller when empty?); the phone bench of passes 1 to 3; the lap-three fog,
Reply All's envelope and the tow's cue as before.

### 13.12 What 3b built (2026-12-04, "after hours"; PHONE-CHECK 15zzchairs3b)

The last piece of PR 3 (13.3, 13.9's 3b line; critique-2 items 17 and 19).

**The invite.** The door's map mark `chairs:door` now waits for the invite. The office crew is met
where they already are: tapczan.gd's pong against the `office` rival sets `[keep] tapczan_office_played`
(a save with one pong win also counts). From then on chair_race.gd's idle tick counts down a wait from
pacing.json (`chairs.invite_after`, 20 to 40 s) and, when `_hushed()` is false and the HUD's offer pacer
lets it, sends one COTAM note through `hud.show_note` (from „OPEN SPACE, 45. PIĘTRO”, a line of
dialogue.json's `chair_invite`, the Spire and the staff door off Łucka named), sets `[keep] chair_invited`
and the QUESTS NEW mark (`[intro] qnew_job_chairs`) and puts the mark up. A save that already raced
(`chair_races` > 0) keeps the mark with no note. Critique-2 item 19 asks for the note with the pacing wait
and the hush gate, not a card in a run, and that is what is built (docs/questions/2026-12-04-chair-invite.md).

**The QUESTS row.** quest_book.gd's jobs tab gets `job_chairs` with the new chair icon
(game/art/quest_icons/chair.png, drawn by tools/chair_art_sheets.py `icon`): the highest league opened,
races and wins, the best race and lap records, the after-hours medals by league and the chairs found.
`quest_entries()` puts the door on the quest map (`chairs_door`, the ring, gold).

**After hours** (`after_hours` in chair_race.json). From 21:00 to 6:00 the floor is empty: Zenek's
night lines, the lobby's RACE becomes AFTER HOURS (no fund, no slot, no bots, no items, no hazards, no
PA), five laps alone. chair_sim.gd records chair 0 at 10 Hz (`ghost` opt, after the end test, so the
race digests are unchanged to the bit); the best lap's samples are packed by chair_ghost.gd (format 1:
a byte, then five bytes a sample, u16 u, u16 v at 1/256 m, u8 nose; at most 450 samples or 45 s) and
kept as base64 in `[keep] chair_ghost_<track>_r<rev>` next to `[best] chair_ah_lap_<track>_r<rev>`. A
ghost of another rev is never read (its key is never asked); a retune starts a new ghost and the old one
stays in the save untouched. The tour's laps measure 916 to 1,121 bytes (1,224 to 1,496 characters),
the replay is within 0.05 m of the lap. chair_match.gd draws the ghost as a pale rider at `pose_at(t)`,
says the gap on each lap (DUCH +0,42 S) and shows the next medal's time. Medals per league
(`medals`, bronze, silver, gold in s: STAŻ 22.6 / 21.2 / 20.5, ETAT 21.0 / 20.3 / 19.6, ZARZĄD 20.0 / 19.2 /
18.5; the scripts alone: hold 22.4, clumsy 21.25, decent 20.2, ace 18.25) pay once a save per medal step
(`medal_pay`: 0 zł + 5, 15 zł + 5, 30 zł + 10 respect) through wallet.gd `pay` with kind `chair_gp`;
`[keep] chair_medal_<league>` 0 to 3. Medals are not keyed by rev (a medal won stays won).

**The chairs** (`skins`). Four chairs beside the office one, in game/art/chair_race/skins.png (a row
each, the riders' eight directions, drawn by tools/chair_art_sheets.py `skins`; riders.png unchanged to
the byte): the bar stool (any bronze), the mesh chair (first ETAT win), the gaming chair (any gold), the
executive leather (first ZARZĄD win). The lobby's CHAIR button opens the picker (locked chairs dark with
how to open them, WYBRANE on the chosen one), saved as `[keep] chair_skin`. A chair changes only the
player's sprite and the kick's pitch, never the sim. The lobby loads the sheets with `load()` itself.

**Checks.** check_chair_race.gd AH (ghost codec, cap, replay error, digests with and without the
recorder), SK (unlocks, rows, sheet), K's after-hours visit and the invite; check_save.gd's 3b case (the
new keys, an old save, another rev's ghost kept unread); check_quest_book.gd's chairs row; verify steps
`chairs-night` and `chairs-invite`.

**Left after 3b:** the phone bench of the after-hours view (one more rider drawn); whether after hours
should take RACE's place at night or sit beside it; medal times from players' laps, not the scripts'.

## 14. Open questions of the first spec (2026-11-30; the current list is 13.5)

1. **Where the car stops at the Spire** is not measured (section 2). Default: the ring 25 m north of
   the door on the paving, moved to the nearest lane if the probe says the car cannot reach it.
2. **The bank's name.** Answered (F, 2026-11-30): Goldmen Snacks, one constant.
3. **The pay** (section 7): 20 zł in; 80 / 40 / 20 zł; Friday doubles. And should a chair race count
   as a finished job?
4. **The lobby** is a still pixel screen (default, cheap) or a 3D cutaway room like the pub's (two
   more pull requests)?
5. **Hours.** Default: always open. Alternative: after 17:00 only, the guard turning you away by day.
6. **A cameo.** Mordor Mike (the ladder's rival from Wola, the one always on the phone) could be the
   boss of a later three-track cup. Default: not used; Dyrektor Marek is a new type.
7. **Steering.** Default: the car's sliding pad. Alternative after the grey box: two arrow pads.

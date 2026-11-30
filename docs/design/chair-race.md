# Open Space Grand Prix: the office-chair race at the Spire (concept A)

Written 2026-11-30 by the game-designer, from F's ask (a reel of an office-chair kart racer; "a game
like this, in the bank's office at Rondo Daszyńskiego"). The four concepts and why this one is first:
`office-chair-race/concepts.md` on the project mount. **Status (2026-11-30): PR 1, the grey box, is
built, as changed by the critique of 2026-11-30 (`office-chair-race/critique.md` on the mount);
section 12a says what was built where it differs from sections 3 to 6 and 11. PR 2 and 3 are still
spec.** Numbers marked *guess* are first values with the way to tune them. We take the genre idea only (chairs as karts in an office); no name, character,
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
| Words | spoken lines in `game/data/dialogue.json` groups `chair_*` (section 9); labels, tuning, track and bots in `game/data/chair_race.json` (as `tapczan.json`, `decks.json`) | none in code |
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
- **Touch** (zones in screen points of the safe area, measured by the check as `decks_match.gd`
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
| A set on the decks | 0 / 30 / 60 / 120 zł and 5 / 15 / 30 / 50 respect by tier, once a visit | `decks.json` `tips`, `respect` |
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
- **PR 2:** padel's, pong's and the decks' pixel look through `pixel_kit.gd`: carpet tiles, desks
  with screens, partitions, the glass rooms, the kitchen, colleagues at their desks who throw their
  arms up as the leader passes, the window band with Wola's skyline by the clock. No more than 1,500
  untextured rects (the decks' ceiling); `Kit.rects` read by the check.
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

## 13. Open questions (defaults are what this spec builds)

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

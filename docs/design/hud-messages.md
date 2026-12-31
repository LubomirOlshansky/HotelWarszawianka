# The message director: what the HUD says, when, and where

F (2026-11-11, with a screenshot of the night race): "the game starts to be overloaded and the user
does not see the game ... during missions limit the messages, do not show the radio messages, the
player is concentrated on the chase and can't read them; make the active quest view more organised
and compact; hide the ride app during quests; partners' messages should not make it hard to see
what is in front; racers like Pani Halina approach and the player does not see the start-race
button: make it a call to action, not text at the bottom." And: "also the incoming calls in this
queue, with logic too."

The screenshot (a race to the car park under the stadium, with the police after the car) had six
texts up at once over the road: the radio's news (KEBAB FM, a fender bender on Aleje), the
app-taxi's GPS joke (Łuber), the race card (two-line title, the metres, the hint and an empty
English line), the police pill, the partner's bubble (Darek „Bawarka") and the COTAM pin. None of
them knew about the others: each script decided on its own that its line mattered.

## 0. One place, one voice (F 2026-12-22; wins over the places named below)

F: messages "appear at random, now here, now there, wherever there is free room". The director chose
WHEN, but the layout tried up to five places for each box. Research and plan:
docs/research/2026-12-22-driving-screen-messages.md.

| Place | What lives there |
| --- | --- |
| Top left | the controls, the phone (its badge counts missed calls and missed messages) |
| Top right | the job row or the quiet NEXT line; every question (offer, call) right under it |
| Bottom centre, the message line (`hud.line_slot()`) | toast, find, radio, note, landmark card and the person speaking |
| Top centre | danger only: the police, a countdown, a warning when the message line is taken |
| Over the road | only the turn arrow and its street name |

- While moving or flying one message shows at a time (`messages.gd` `LINE`, `contends`); a waiting one
  never moves to another place. A standing instruction steps aside for a quest's line and comes back
  only if it had not been read yet.
- In Behind and Inside, one street line can speak at a time, even when parked. Passing lines
  over 15 km/h fit one row and at most 28 characters in the selected language. They can start up
  to 40 km/h when the speaker is visible and far enough ahead to read the whole line (60 m at most,
  4 to 18 m aside), 15 s apart. A driver bumped ahead answers from beside the road, only his tail crosses it.
  A line that has followed its speaker for 1.2 s is always read to the end: it stays put, without its tail.
- Classic and the overhead views use the crawl limit (`Chatter.STREET_KMH`) and the existing
  reaction rules. A driver's generic role is omitted in every view.
- A feedback line is two rows at most on a 667 pt phone, in both languages (`check_hud.gd`).
- The MISSED chip is gone: the list opens from the phone's row.

## 1. What talks today (the inventory)

About fifty scripts put text on screen through seven channels:

| Channel | Where (hud.gd or bubbles.gd) | Who uses it | Spot on screen |
| --- | --- | --- | --- |
| Speech bubbles | `bubbles.say`, `dialogue.say`, `say_reaction`, `say_ambient` | quests and partners, police and guards, rivals, crowds, buses, fans, packs, loud cars, crash scenes, GPS moments, eggs (≈30 scripts) | over the speaker, kept off the HUD |
| Radio ticker | `hud.track_caption` and `hud.announcement` from radio.gd | the host (dialogue.gd), crash scenes, crazy drivers, loud cars, EV tow, police radio, rave password, track and station captions | right column |
| Toasts | `hud.toast`, `hud.ambient_toast` | every quest's feedback (≈150 calls), flavour (packs, fans, wellness, city life) | bottom centre |
| Notes and info cards | `hud.show_note`, `hud.show_info` | easter eggs, notebook, districts, syrenki, cassettes, tape, storefronts, the COTAM pin; a tapped landmark | right column |
| Cards | `show_card`, `show_side_card` | offers, results, calls (ODBIERZ / ODRZUĆ), story answers | top centre or right column |
| Quest status | `show_status` | every running quest, race and ride | top right |
| Prompts and alerts | `show_challenge`, `show_banner`, `police_pill`, the context button (`show_pill`) | rivals and couriers, countdowns, the police, calls, Łuber, the tow | bottom centre, middle, top centre, top row |

The layout (hud.gd `_layout`) already keeps panels from covering each other, and the chatter budget
(chatter.gd, 2026-11-03) already caps the bubbles. What was missing is the game's state: a radio
joke is fine on a quiet drive and noise in a chase.

## 2. The director (game/scripts/messages.gd)

One small pure object, owned by the HUD (`hud.messages`), decides every line: **SHOW** now,
**DEFER** to a queue, or **DROP**. It takes the line's channel, its priority and the context.

**Contexts** (hud.gd `context_now`, worked out each frame from what the HUD shows and `quest_on`):

| Context | When |
| --- | --- |
| FREE | driving round the city |
| QUEST | a job, ride, rescue, tour or questline runs (the status card is up, or main.gd says so) |
| CHASE | the police after the car or searching, a race marked by its owner, a countdown banner |
| FOCUS | a scripted moment (the drag's rev counter: `hush`) |

**Priorities**, low to high: AMBIENT (flavour toasts), RADIO (the host, the news, a new track), INFO
(easter eggs, a district found), QUEST_LINE (a quest's own message: the COTAM pin), ALERT (a result,
a warning, the player's own action such as a station they picked).

**The rules** (the lowest priority each channel shows at once):

| Channel | FREE | QUEST | CHASE | FOCUS | Below it |
| --- | --- | --- | --- | --- | --- |
| Radio ticker | all | INFO+ (no host, no news) | ALERT only | ALERT only | dropped (a joke is stale a minute later) |
| Toast | all | RADIO+ (no flavour) | INFO+ | ALERT only | dropped |
| Note | all | QUEST_LINE+ | QUEST_LINE+ | ALERT only | **queued** |
| Find (a toast: the notebook's NEW ENTRY) | all | all | QUEST_LINE+ | ALERT only | **queued** (2026-11-29: it covered the race back's start) |

### Attention and reading time

After the context check, `messages.gd` chooses a reading allowance from `pacing.json` under
`reading`. A turn hold, chase or focused moment takes precedence over speed. Otherwise the
director distinguishes fast driving, a sustained stop, a quest drive and free driving. The
navigation system's existing cap releases the hold even at a stalled turn.

All optional channels share the words shown during the last minute. An admission reserves
words. The first placed, visible frame charges them once. A covered screen pauses the clock.
Removing an unseen caption returns the reservation. Switching driving state changes the
allowance against that same history. Quest lines, urgent warnings and navigation are exempt.

Moving captions show the whole line. `Messages.moving_time` includes text scaling, with
fades outside the reading interval. A gap separates unrelated captions. At a stop the HUD
can use its separate rectangles together. Chatter still checks speed, collisions, repeated
reactions and whether a card is up before speech requests a slot.

### Driving captions

In `dialogue.json`, a line can carry `"short": [pl, en]` in its third element. Both
languages keep the placeholders of their respective full lines. `Dialogue.caption`
fills both versions from the same selection, including a café street inside a city
announcement. Speech returns the original line to its caller for voice playback.

Ticker and speech requests keep `full_pl` and `full_en`. The director uses the short
pair outside STOPPED, falling back to the full words. It counts the selected language
before admission and checks again if a waiting line crosses a stop. Moving radio
announcements include the frequency and a separator. A moving track change shows the
title alone. A station choice keeps the full label and a skip keeps touch priority.

`pacing.json` holds the editorial budgets under `lengths`. `check_radio` measures
both languages of each driving group, including the radio head and real substitutions.
It checks two lines at the ticker's normal width on a 667 pt phone using the 18 pt
`T_HINT` size. Every overage prints. An enforced group needs a reason and per-language
ceilings in `known_over` for any existing exception. Keys use one-based positions
within the group. Remove exceptions as the copy comes within budget.

### Waiting and withdrawal

`hud.messages.request` admits a caption now, queues it or drops it. Both immediate and
released captions reach the renderer through `started`. The renderer acknowledges the
first visible frame with `displayed` and calls `complete` when reading time runs out.
`ended` removes the matching display, including when its owner calls `withdraw(id)`.

The director chooses the highest eligible priority first and preserves arrival order within
a priority. The channel defaults are in `pacing.json` under `expiry`. Discoveries can
share a `coalesce_key`. Notes and notebook finds keep their settle and spacing after a
chase. Track changes use the reserved key `track` and keep only the latest pending caption.
Retuning cancels pending commentary from the previous station. Only a tune or a skip can
claim the player's radio press. The launch greeting uses the same admission as scheduled
host lines. Passing reactions never queue.

Give an actionable quest instruction an `objective_id`. The next instruction for that
objective replaces it. Character lines can share the objective without replacing each
other. The director limits pending speech across bubbles and the portrait panel.
Withdrawing the objective retires the instruction and its speech together.

### Calls

Each activity still owns its call timer. When the timer comes due, `hud.call_ok()` checks
the normal offer spacing, calm period, post-run quiet, decline backoff and driving attention.
The rescue line can wait at zero. Tajny klient retains its opening and retry schedules and
asks the same attention gate. The ring starts only after clearance. An explicit player
request keeps its existing path.

## 3. Screen slots (where each thing lives)

| Slot | What | Rule |
| --- | --- | --- |
| Top row | gear, speed, context button, RADIO, HELI | fixed |
| Right column, top | the quest status | compact (below) |
| Right column, under it | notes, landmark cards, side cards and calls | beside the car, never over it |
| Top centre | call and offer cards, the police pill | one at a time |
| Middle | the countdown banner | only in a countdown |
| Bottom centre | **the call to action** (the race challenge), then toasts | the challenge first |
| Right column | radio ticker | the selected station has priority |
| World | bubbles | off the HUD; off **the road ahead** when there is room |

**The road ahead** (hud.gd `keep_clear_rects`): driving faster than 12 km/h, three boxes run from the
car's spot along its heading (the minimap's arrow, squashed as the isometric view is), further the
faster it goes (a quarter to almost half the screen's short side). A bubble tries every spot off
those boxes first and stands on the road only when the HUD leaves it nowhere else. A partner riding
along talks beside the car, not in front of it.

## 4. The compact quest card

- 240 pt wide (was 260); the title wraps to two lines at most.
- The clock and the metres on one line, no leading gap when there is no clock.
- The English line under the hint is gone (one language at a time left it empty, a blank line).
- The hint shows for its reading time plus HINT_HOLD (3 s) when it changes, then folds away; a hint
  that only counts (metres, seconds: "Seba: 40 m za tobą" to "35 m") is the same hint and stays
  folded. Measured: 94 pt tall with the hint, 74 pt folded (the screenshot's card was about 130 pt).

## 5. The race challenge as a call to action

The old prompt was a chip at the bottom ("MRUGNIJ ŚWIATŁAMI · PANI HALINA", in the chip's normal
body size): easy to miss while a racer rolled up. Now it is a button 58 pt tall in the racer's colour
(a dark fill, a 3 pt border), a chequered flag on its left, the challenge in the title size over what
to do ("WYŚCIG · PANI HALINA" over "Mruga do ciebie! Dotknij albo L"; in English "RACE · PANI
HALINA" over "Flashing you! Tap or L to race"). It pops in (18 % larger, settling in 0.35 s) and
breathes while it is up. The same for the couriers ("WYŚCIG · PĘDZIK") and a locked racer
("ZAMKNIĘTE", with what is missing under it).

## 6. The ride app during quests

PR #646 (open when this was written) keeps ŁUBER off the context button while any mission, race,
job, questline or tour runs (rides.gd `mission_on`). The director adds the other half: with a quest
on, Łuber's GPS jokes (ambient now) keep quiet too.

## 7. How to add a new message

- Use `bubbles.say` for dialogue, `say_reaction` for reactions and `say_ambient` for city chatter.
- Send paired words to `hud.toast` or a discovery to `hud.show_note`. Pass `Messages.QUEST_LINE`
  for necessary instructions and `Messages.ALERT` for immediate warnings.
- Pass the same objective id to the instruction and its speech. Call `hud.withdraw(id)` on
  success, cancellation or a stage change.
- Send a catalogue line through `dialogue.broadcast(radio, line, fields)`. Each field maps
  a placeholder to a PL/EN pair. Use `radio.announce` directly for plain text.
- Check `hud.call_ok()` before an automatic call rings.
- Tune reading and expiry in `game/data/pacing.json`, scheduling in `messages.gd` and
  reaction eligibility in `chatter.gd`. Extend `game/tools/check_messages.gd` for new rules.

## Open questions (parked in docs/QUESTIONS.md)

- Rides (Łuber) count as a quest, so the radio host keeps quiet during a ride. If F wants the
  radio on a ride, rides move to their own context (radio on, flavour off).
- The hint folds after a few seconds in every quest. If a quest's hint is a standing instruction F
  wants kept, that quest can pin it.

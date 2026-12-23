# The driving screen: one place for every message (research and plan, 22 Dec 2026)

## 1. Question

- **Player problem** (F, 22 Dec): messages appear "at random, here and there, wherever there is free room". One tester said too much happens on the screen; one voice is not a conclusion, so section 6 measures it.
- **Today:** `messages.gd` already decides *when* a line may show (priority, queue, reading budget). *Where* is decided by `hud.gd` `_spots` and `_place`: each box has a list of up to five spots and takes the first free one.
- **Limits:** a phone in landscape (667x375 to 844x390 pt), two thumbs, a car in the middle, a camera that follows it, 60 fps.
- **A good answer decides:** where each kind of message lives, how many show at once, and what goes to the phone instead.

**Measured** (the real HUD, 11 things that can be up, standing and at 45 km/h, two phone sizes). Different areas each box landed in on an 844 pt phone:

| Box | Areas today | What moved it |
| --- | --- | --- |
| Radio | top right, under the job, under an offer, under a call, bottom left | the job, an offer, a call |
| Find ("new entry" note) | top right, under the job, under an offer, under a call, left under the map | the same |
| Landmark text | top right, under the job, under an offer, left under the map | the same |
| Feedback line (toast) | bottom centre, higher up, top centre | a rival's button, a person talking, a low card |
| Card with buttons | top right, under the job, top centre, bottom centre | who sent it |

Street speech bubbles stand anywhere, over whoever talks.

## 2. What others do

- **Split/Second** put its race data behind the car. Black Rock's Nick Baynes: "We had the idea of putting it behind the car to free the screen up for the player" ([Diehard GameFan, 2010](https://diehardgamefan.com/2010/05/10/preview-nick-baynes-of-black-rock-studios-on-splitsecond/)). It is an interview with the maker, so strong evidence of intent.
- **GTA VI** has a separate on/off row for each kind of notice: feed, help text, objective, phone, area discovery ([guide](https://allthings.how/gta-6-hud-settings-minimap-street-names/)). Rockstar's stated rule is that the HUD "should be there when you need it, but at the same time is not distracting" ([TechRadar](https://www.techradar.com/gaming/gta-6-dev-says-rockstar-evolved-the-hud-by-pushing-the-design-language-forward-keeping-the-player-immersed-while-keeping-the-heritage-of-gta-the-game-is-what-matters-most-and-the-ui-is-there-to-serve-that-experience)).
- **Real cars, Android Automotive:** only actionable, time-sensitive notices pop up, for 8 s by default. The rest waits in one list, and text may be cut or hidden while the car moves ([Google](https://docs.partner.android.com/drivingux/automotive-os/notifications/car-vs-phone)).
- **US road safety guidance:** a glance away from the road should last at most 2 s ([US DOT](https://www.transportation.gov/briefing-room/us-dot-releases-guidelines-minimize-vehicle-distractions)). It is written for real cars; we borrow the order of size, not the rule.

## 3. What worked and what failed

- **Text cannot be read from the corner of the eye.** Outside about 2 degrees of where you look, "text is almost impossible to read", while movement still pulls attention ([Tilford, Player Research, 2016](https://gamedeveloper.com/design/perceiving-without-looking-designing-huds-for-peripheral-vision)). A box that appears somewhere new costs a search as well as the reading. That last step is our inference, not the article's.
- **Forza Horizon 5:** Kotaku's first advice was to switch off the skill pop-ups in the middle of the screen ([Kotaku](https://kotaku.com/before-you-start-five-settings-to-change-in-forza-hori-1848004522)). One writer's view.
- **Cyberpunk 2077:** PC Gamer complained of relentless calls and texts that cannot be declined ([PC Gamer, 2020](https://pcgamer.com/seriously-cyberpunk-2077-stop-it-with-all-the-phone-calls-and-texts)). Our calls can be declined and are spaced already.
- **Not found:** a study of message places in phone driving games. The choice below rests on the sources above and our own measurement.

## 4. Options

| | A. Fixed places, one line | B. Only cut the number of messages | C. No text while moving |
| --- | --- | --- | --- |
| Player feels | always knows where to look | fewer jumps, still jumps | calm, but jokes and job hints are lost |
| Cost | about 4 agent days | about 1.5 | about 2 |
| Risk | long lines need trimming | does not fix the complaint | loses the game's voice |

## 5. Recommendation: A, with the cheap half of B

**Five places, and nothing ever moves to another.**

| Place | What lives there | Rule |
| --- | --- | --- |
| Top left | pause, phone, speed, map | no text |
| Top right | the job you are on, or the NEXT line. A question with buttons (call, ride offer) always stands right under it | the job's clock and ✕ never hide |
| Bottom centre, behind the car | **the message line**: radio, finds, landmarks, job feedback, a person with a face | one at a time, same width, a mark on the left says who talks |
| Top centre | danger only: police (the order to pull over too, before any chase), a countdown | empty otherwise |
| Over the road | the turn arrow and name; no box of text | street bubbles only below 15 km/h |

- **One voice while moving.** The line, a bubble and a person share one slot. The rest waits or is dropped by today's priorities. A person's line pauses a standing instruction, which comes back after it if it still holds. Warnings still go first, and the first ten minutes keep their own order.
- **Flying counts as moving,** also when the speed reads 0 km/h (a slow descent on a rescue).
- **What was missed goes to the phone.** The floating MISSED chip becomes the phone button's badge.
- **Standing still** there is time to read: order and receipt cards stay centred, at the bottom.
- **A rival's challenge** stays a big button in the line's place, because F asked for that on 11 Nov. Optional lines wait while it is up; "tap ✕ again to quit" moves beside the ✕, so the button cannot hide it.

**Owners:** `messages.gd` (the shared slot), `hud.gd` (`line_slot`, `_spots`), `bubbles.gd` (the person panel uses the same slot; the speed limit is `chatter.gd`'s), `phone_hub.gd` (the missed list), `data/dialogue.json` and the scripts for the words.

**Steps** (stacked on PR 1864; merge after the build 22 cut, PR 1862 and PR 1864)

1. *Baseline, 0.5 day.* Log each text with its place and time in a played 10-minute first drive, before any change.
2. *Fixed places, 1.5 days.* One slot for all lines; the top right rule; long lines fit two rows; left-handed, arrows, flight and large text.
3. *One voice, 1 day.* The shared slot in `messages.gd`; bubbles by speed; MISSED into the phone.
4. *Fewer words, 0.5 day.* Read the 180 or so feedback lines. Drop those that repeat what the screen shows, shorten the rest to two rows on a 667 pt phone.
5. *Checks and play, 0.5 day.* `check_hud`: a box of each kind has one place in every state, size and hand. `check_messages`: never two texts while moving. Then the play-tester.

**Second review** (Codex Sol, 22 Dec): go with changes. Its seven findings are in the rules above: the job's clock stays visible, a person's line pauses an instruction instead of losing it, the ✕ confirmation, the stop order, flight, large text and the first delivery.

**Must stay working** (from the steering thread): the STEER cue has room 40 to 70 m before the first turn; lesson tickets are not covered; the vendor's turn line stays quiet under that cue. `check_first10` runs after every change of rectangles.

## 6. How we will know

- Places per kind of message: from 3 to 5 today to 1.
- Moving time with two or more texts up: baseline in step 1, target 0. Moving is above 3 km/h or in the air; every drawn frame counts, fades too. The job plate, NEXT, questions, police, countdowns and turn cues are not counted.
- Texts per minute of driving: baseline in step 1 on the same route, target a third fewer. Needed instructions are counted apart, and none may go missing.
- Players: PostHog has no signal for "too much on screen". Show both builds to five testers with one neutral question. Pass: at most one of five says it is too busy.

## 7. Risks

- The bottom centre is where thumbs come closest; on a 667 pt phone with arrow buttons the slot is about 260 pt wide.
- Large text on that phone may need three rows. A needed instruction may grow upwards; an optional line waits for a stop.
- With the fixed camera, driving down the screen puts the line ahead of the car. The default camera follows the car.

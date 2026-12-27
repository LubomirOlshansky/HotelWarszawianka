# The borrowed first flight: build plan

24 December 2026. F chose "Ideas 1 to 4, helicopter early" and then "Build in two steps". This is idea 2 and the two small parts of
step 1. Research: [a guided first flight on loan](../research/2026-12-24-first-flight.md). Route design: the Doc "Around Warsaw: the first ten minutes, designed".

**Goal:** more new players reach the Palm with Kemal's kebab. On build 21, five of 28 stopped on the way to Kemal's.
**Measure:** of all players whose first call rang, the share that ordered at Kemal's (`tk_order`) and then reached the Palm (`tk_palm`), against
build 21. Reaching the counter alone proves nothing, because the flight lands there by itself. About 150 new players per build prove a rise; fewer show a direction.

**The rule:** the helicopter still opens when chapter 1 is cleared. One flight, to Kemal's in the first run of chapter 1, is a loan.

Reviewed by a second Opus 5.6 (high) against the code the same day. Its findings are worked in; the last section lists what changed.

## What the player meets

1. **First delivery.** After the turn onto Świętokrzyska a helicopter comes down ahead of the car and lands by the Pawilon. No words.
2. **Call.** Kebabulo rings as today (LATER / ANSWER).
3. **Offer card.** "Take my helicopter there. It's yours when the job's done." Buttons **FLY** (gold) and **DRIVE**. Both take the job.
4. **FLY.** It lifts off and heads for Kemal by itself at about half speed, 45 to 50 s. The thumb turns it as in normal flight. One line: "Steer with your finger".
5. **On the way** two short lines from Kebabulo, at the Palace and at Złota 44.
6. **Landing** by itself at Kemal's kerb. On the way down he says: "I'm taking it back. Finish the job and it's yours." Then the counter opens.
7. **DRIVE.** The drive ends on whichever side of Aleje the player arrives: about 1.3 km, not 1.9.

## Facts the plan stands on (checked in the code and by playing, 24 December)

- The line from (-1202, -94) to Kemal's ring (-1647, 753) is 957 m. Flown at full speed today: 20 to 25 s, 45 to 84 m up.
- **Złota 44 and Varso stand just right of that line.** Tallest roof: 58 m up to 40 m left, 105 m at 60 m left, but 192 m at 20 m right and 310 m at 60 m right. The helicopter's roof lift would climb over them: a player who steers right would be carried to 291 m.
- Landing over Kemal's ring works: the car came back 4.6 m from its middle. It can also come back up to 24 m away.
- In the air the chapter has **no arrow**: `activities.targeted(true)` asks `flies_to_target()`, false for this chapter.
- The kit can take off without the HELI chip (`GameCtx.take_off`, as the TESŁO tow does), so **the unlock rule and `main.gd` need no edit**. `main.gd` is 2 lines under its limit.
- Road from the Pawilon to Kemal's: 1,944 m to his kerb, 1,325 m to the nearer carriageway. From Kemal's to the Palm: 1,582 m from his kerb, 2,200 m from the far side.

## Part 1. Kemal's stop from both sides (0.5 day, own PR)

- `_to_shop` compares the road distance to the two carriageways once and sets the target on the nearer one, so distance, arrow and route all end there. (`TargetRoute` follows one point, so one point is what it gets.) Arrival: within 16 m, the race finish's circle, which reaches both carriageways.
- **After the counter** the car stands at Kemal's own kerb facing the Palm, moved while the counter still covers the screen (`CarSpot.find`). Without this the 600 m saved would come back on the way to the Palm, with the kebab cooling. If no spot is free it stays where it is.
- Guard, `check_tajny`: every lane of both carriageways level with the shop counts, 40 m before does not; the route from the Pawilon is under 1.45 km; the way to the Palm starts from the kerb.

## Part 2. The loan and the guided flight (2.25 days, own PR)

**The card** (`tajny_klient.gd`). The kit starts a run only for button 0 and refuses for any other, so the chapter overrides `card_pressed`: 0 = FLY, 1 = DRIVE, both start the run and count as accepted.
A card nobody touches runs out as a no, as today. Who gets it: chapter 1 never cleared, not a replay, kebab not bought yet. Everybody else sees today's card.
A run closed before the counter comes back with the same two buttons instead of starting to drive in silence.

**The guide** (new `first_flight.gd`, owned by the chapter; `heli.gd` gets one hook, `guide`, asked at the top of `_step`):

- It flies toward a point 120 m ahead on its course at 22 m/s (0.44 of full), 75 m up. ▲ ▼ are hidden. It never stops, so a player who does nothing still gets there.
- Thumb left and right turns it at the normal rate, easing out toward 35° off the course. Thumb up 28 m/s, thumb down 15 m/s.
- **The corridor comes from the roofs.** At take-off it reads, every 25 m of the way, how far each side stays under 60 m, up to 70 m out, and centres the course in that room. Toward the edge the allowed angle shrinks to nothing. So Złota 44 and Varso stand beside the player and are never climbed. It works from any starting point.
- At 65 m from Kemal's ring the game takes over, sinking on the approach. Touch does nothing for about 6 s.
- It lands on Kemal's own kerb, not on part 1's target. If the touchdown is refused (`_on_heli_landed` lifts off again), it tries 12 m and 24 m along the kerb, then the nearest free road within 60 m.
- After touchdown it opens the counter itself; it does not ask the car to be inside the ring.
- In the air HELI answers "Landing at Kemal's in a moment" (`load_words`, as with the cow on the rope) and ✕ is away (`_can_abort`). After the landing the chip is locked again by itself, because nothing was unlocked.
- `flies_to_target()` is true during the flight: arrow, ring and distance work in the air.
- Closed app: the flight is not saved. The player comes back on the ground with FLY and DRIVE.

**Made quiet on this flight:** the two drive lines (`_shop_lines`), the chapter's banner, the 50 zł toast (the money still counts up), the "fly", "climb" and "land" hints, the radio toast. The Old Town card and "▲ ▼ for height" belong to the HELI button and never fire here. The First step "Fly" waits for the landing.

**Words** (`dialogue.json`, skill warsaw-tone): offer, two buttons, two lines in flight, landing line. Kebabulo sends an undercover customer by helicopter, and that is the joke.

**Play stats:** `tk_offer` fly / drive / later / ran out; `tk_fly` first touch (s), end (s, share of time with a thumb on, landing tries).

**Guards.** New `check_first_flight.gd` on the real roofs (nothing covers "a guided flight that ends somewhere else or climbs a tower"): no touch, full left, full right, up, down, swaying and random thumbs all land at Kemal's within 100 s, stay between 55 and 95 m until the approach, are never blocked, and move at least 15 m sideways when steered. Kerb taken: lands and opens the counter.
`check_tajny`: presses the real buttons, FLY and DRIVE both run, the card's timeout is a no, who sees which card, chip locked before and after, rescue, TESŁO and cow stay closed.

## Part 3. The helicopter that comes to the car (0.5 day, own PR, after part 2 has been played)

- One extra helicopter node, made as `promo_mode.gd` makes its own, with the high-quality body forced (4 pieces; the simple one is dozens) and its own lights. Only for a save that cannot fly, on the guided first order. Freed when not needed.
- When the car has turned onto Świętokrzyska it comes down ahead, in view, on a fixed pad by the Pawilon off the lanes, clear of roofs, trees and wires, chosen from shots. No overtaking: it cannot follow the corner, and a fast car would outrun it.
- FLY within 40 m of it takes off from there. Farther away it takes off at the car, so the view never jumps.
- After DRIVE or LATER it stays while in view and goes once 150 m away.

## Checks for the whole

Full definition of done: verify steps touched, phone-size shots by day and night, bench standing, in the flight and with the visitor in view, `--prebuilt`. Then the `play-tester` agent from the title with the break-it list: FLY without a touch, FLY fighting the corridor, DRIVE, LATER then FLY, pause in the air, HELI in the air, resume, Polish and English.
Only the phone can show: frame rate at 75 m on the A56 and the Nothing, and whether the thumb feels like steering. If the Nothing is too slow, DRIVE becomes the gold button there.

## Order and cost

| | Agent-days |
| --- | ---: |
| Part 1, both sides | 0.5 |
| Part 2, loan and flight | 2.25 |
| Part 3, the helicopter comes to the car | 0.5 |
| Play-test, bench, fixes | 0.75 |
| **Total** | **4** |

Not here: LATER's new words and nearby things to do (idea 3), the first delivery (idea 4), and step 2 (FLY TO BARTEK, easier hook, placed street event, minute-ten card).

## What the critique changed

- The corridor was the same width on both sides and ran over Złota 44 and Varso. Now the roofs shape it, and height is guarded.
- Cut: flying after choosing DRIVE, landing early, quitting in the air. Each needed its own rescue code for a flight of under a minute.
- The two-button card, the resume, the landing line (it came after the counter had covered the screen), the takeover distance and the measure of success were wrong or missing.
- Part 3 overtook the car before a corner it could not take. It now lands ahead of the car.

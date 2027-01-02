# Free driving: what makes the minutes between missions fun

F, 2027-01-01: "keep players from the start, and make it interesting to drive". This page says what is in the game and
what waits until after 7 January 2027.

## In the game

1. **Nothing stays empty for a minute.** `roof_cargo.gd` sends a car with something absurd on its roof after
   `roof_quiet` seconds without any other moment. See [eventful-drives.md](eventful-drives.md), "The filler".
2. **Nerve pays a little.** `daring.gd`: close passes, slides and broken fences in one go count up. Sound first (a note
   higher each time), one small pill from the second on, no button and no card. Calm driving for `calm` seconds (7) banks
   the streak, a crash loses it. All numbers and words are in `game/data/daring.json`.
   - The research of 31 December said "no combo score: the screen is busy, and the city is not a race". So it has no
     running points, no multiplier to read, and shows nothing until two things happen in a row.
   - A person is never part of it: a walker who has to jump aside ends the streak without pay.
   - It never pays best: at most 40 zł and 5 respect in three minutes, and nothing in a mission, a job or a chase.

## After 7 January, in this order

1. **The rival at the lights.** A car pulls up beside you at a red, revs, and green is the start; 200 to 400 m to the
   next lights, one line at the end, the next red is the rematch. No card, no menu. `race_cast.json` has eight drivers.
   Win 30 zł and 10 respect, a loss costs nothing, one paid win in three minutes, the same driver pays once a session.
2. **Speed you can hear:** a whoosh on the side where a pole, an arch or a wall goes past within a metre.
3. **The best streak is kept** (save data) and shown in QUESTS.
4. Green wave (every green in a row counts), a race with the tram on Marszałkowska, things to break after a bend.
5. Short dares from a friend ("to the Rotunda in 40 seconds"), one tap to try again.
6. The behind camera falls back a little while the nitro burns.

# Tory na Narodowym: three new drift tracks and the stars (2026-12-26)

F, 26 Dec 2026: "Ну, хай астерочка над народовим дрифта зробить цей критику і ще автопайлот потестить. І зробити на
народовим, тоді там хоч декілька, 3 таких траси різних. Типу вибудувати для дрифта, щоб було цікаво. І збудувати якусь
систему за цим." Read as: at least three different tracks inside the stadium, made for drifting, and what makes you come
back to them. Research: `docs/research/2026-12-26-drift-tracks.md`. The steered car stays as it is.

**The measure.** The test driver links swings in one slide on every track that is about swings (today 0), the four tracks
ask for different things, and a player who won the cup has something new to do each time.

## What the player meets

1. Darek's call, the warm-up, qualifying and the final as today, on a tighter Ósemka: the ways between its bends are 25 m,
   so the swing the game talks about can be done, also behind Hrabia.
2. After the win, and from the card of a failed qualifying or a lost final (to practise, and back): **TORY**, four cards
   with the track's shape seen from above, its three stars and the best run. Under them what it asks for, its goals, START.

| Track | What it asks | Length, a good run | The picture | Its three stars |
|---|---|---|---|---|
| **Patelnia** / The Frying Pan | hold ONE slide for a lap and a half that tightens | 295 m, 19 s | a black pan with a handle, a fried egg, somebody waiting under the clock with flowers (Metro Centrum's Patelnia) | beat Kaśka 4 800, 4 of 5 zones, one slide of 210 m |
| **Ósemka** / Figure Eight | two swings through the crossing | 278 m, 18 s | the two stages | beat Hrabia 5 000, 5 of 6 zones, 2 swings |
| **Agrafka** / The Safety Pin | five hairpins, the handbrake | 320 m, 27 s | a steel wire, red and white barrels, a giant safety pin | beat Lena's gran 5 500, all 5 zones, 5 hairpins on the handbrake |
| **Wisła** / The Vistula | swing after swing down a river | 314 m, 21 s | blue water, a sandbank with a party barge, the bridges' names said on the way | beat Bjørn 3 500, 4 of 6 zones, 4 swings |

3. The track's own trick counts live under the time. A run ends with its card: the points and the three goals, a new star
   said out loud. PONÓW, TORY, WYJDŹ.
4. Stars are earned in any runs that reach the finish, not all in one. Each pays 50 zł once; all 12 pay 600 zł and 100
   respect. **Every track is open from the start** (the critique: a lock hides the new thing from the player who came for it).

## Parts (one pull request; about 1.5 agent-days)

- **Line and place.** `drift_tracks.json`: the four tracks, their goals, road colour, things. `drift_venue.gd wall_path`:
  the convex hull of the line, 8 m off (it needed exactly two loops). New `drift_dress.gd`: the road, the arrows before each
  bend, the egg, the barge, the pin, the barrels, into the floor's one mesh, and what of them is solid for `drift_yard.gd`.
- **Change of track** (`drift_stadium.gd lay`): floor, bowl prints, flames, ground, boards swapped together; no new draw call.
- **System.** New `drift_stars.gd` (pure: goals, stars, pay; keys `bokiem_run_<track>`, `bokiem_stars_<track>`,
  `bokiem_all`), `drift_picker.gd` (the cards), in `drift_event.gd`'s practice.
- **From the critique** (Astra, ten findings, all read in the code): a best run, a star and the cut need the finish; the
  longest slide and the swings count new metres only; a gas thumb slides onto RĘCZNY and keeps the gas; the dial is green
  where it pays in full (42°); a strip shows how long a slide can still be linked; Hrabia's BLISKO needs the same stretch
  of the road, not the other road at the crossing.
- **Hrabia** records three new laps on the new Ósemka; the cut and the board follow.
- **Guards.** `check_drift.gd` L and V, `check_drift_free.gd` P over every track; new: two swings in one slide by the test driver,
  the handbrake needed on Agrafka, every star reachable and none by a blind thumb, pay once, old saves.

## Not now

Tuning, parts, other cars, boards online, daily tracks, ghosts. Lena's lessons split over two tracks (Astra's 3): after
F and a few players drove it.

## The critique, and what it changed

By a fresh critic (Opus), verdict "fix first". Taken: no locks; TORY also from a failed qualifying; proof that Agrafka needs
the handbrake (without it 4 of 6 test runs never finish); every layout driven again with its islands, barge and barrels
solid (Wisła's big bend threw the car off the road and is wider now); Hrabia's share goes by the best qualifying alone, so
practising never makes him harder; REWANŻ in the chooser; one goal shown live; the yellow second lap in the pan. Not
taken: the warm-up on Patelnia (it would teach on a track the quest doesn't use).

## The critique of the finished tracks (Astra and Opus, 26 Dec), and what it changed

Both: keep the four tracks and the car, Ósemka is the best, fix the stars, the judging and what follows a crash. The three
stars in the table above are the first version's; now each track goes from an easy one (points) over its trick (one slide of
170 m; both swings; 4 hairpins; 3 swings in one go) to its rival's points (`drift_tracks.json` `goals`). Agrafka's hairpins
tighten from 14 to 10 m. Not taken: every zone banks what waits (Opus; Astra found the 1.3 s right, and it would take the
risk out of a long chain); a post-win rematch from the chooser and a painted strip under each zone (later, if players ask).

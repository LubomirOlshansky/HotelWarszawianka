# "Zajęte!": portable toilets to the concert: build plan

26 December 2026. F's words, translated: "A mission with portable toilets where you have to collect them, or drive them on a truck so that they don't scatter before the concert.
Think which mechanic will be better. Toilets are funny." Research: `docs/research/2026-12-26-toilet-truck.md`.

**Reading taken:** F wants one mechanic picked and shown before the mission is built. **Goal:** the first bend makes the player hold their breath, the first fall makes them laugh.
**Measure:** the share of first runs followed by AGAIN, and of runs left with the X. No number exists yet.

## In short

**Carry them. All of them are occupied.** The crew loaded six toilets without knocking. In bends they lean; too fast, and one goes over the side, lands, grows two legs and runs after the truck. Wait for it and it leaps
back on. At the concert the doors open, and out of the gold one steps tonight's star. About 3.5 agent-days, the first of them a test for F.

Why not collecting: the boars already do it, and here it comes back by itself, as the price of a fast bend.

## What the player meets

1. **Start.** Top of Karowa. The boss of TUP TUP (parody; "tup tup" is also the patter of feet): "Sześć sztuk na koncert. Puste, sprawdzałem." / "Six units for the concert. Empty, I checked." From inside: "ZAJĘTE!" / "OCCUPIED!"
2. **The first bend, slow.** They lean, the doors flap, everyone sees the rule. It can't be lost here.
3. **Karowa's loop.** The skill: brake before the bend, not in it. The lean is the warning: a door swings open well before that one goes.
4. **One falls.** One somersault, it lands on its feet, slides, a pause. Two legs in red trainers. It runs at 34 km/h, so the player has to slow down: that is the price, and nothing else is. No turning back in traffic.
   Drive off and it stops, tired, with a mark on the map; coming near wakes it again.
5. **The gold one, VIP,** stands at the back and is the loosest. Somebody inside practises a chorus, and it wobbles with the lean.
6. **The clock** is the queue at the concert, not a number: it grows on the status line ("KOLEJKA: 38 OSÓB" / "QUEUE: 38 PEOPLE"). At the end of the time the concert starts anyway, with whoever has arrived.
7. **The end, on the Vistula boulevard.** Stop at the ring: they hop off into a row, all doors open. Five people walk out as if nothing had happened. A beat later the gold door: "GWIAZDA WIECZORU" / "TONIGHT'S STAR", straight on stage.
   The queue rushes in. No gold one: the band plays without a singer and the crowd sings.
8. **Result.** Six out of six, how many fell, the time: three stars (all six; nobody fell; before the queue passes 60). AGAIN.

## Facts it stands on

- Lent truck: `car.gd` `BORROWED` "boar_truck" (18 m/s at most), its body by `Models.lent_bodies`, the seats and the leap back as in `boar_herd.gd`. Read.
- Karowa from the top, over the viaduct, round the loop and under it, is driven in both directions by the rally stage (`data/rally_stages.json`), so the way is known. The last stretch, from (-177, -1128) to the boulevard near (18, -1154), about 250 m, is **assumed** and has to be driven first.
- **Measured** with a throwaway prototype on the real truck and the real Karowa, driven by a script, not by a thumb (`/mnt/project-files/toilet-truck/prototype/`, it takes the place of `boar_rush.gd` in a copy of the game;
  clip `/mnt/project-files/toilet-truck/toilet-truck-test.mp4`). The whole way without waiting for anyone: at 30 km/h two fall, both in the loop; at 42 km/h all six, over three bends; at 54 km/h all six in the first bend.
  So speed decides, and a careful driver has something to do. An early version with the full forward pull threw five off just by starting: pulling away counts a quarter, braking 0.4, sideways all of it.
  A toilet that has just leapt back can't fall for 2 s, or the landing starts the next fall. Values: goes over at a lean of 0.42 rad, reached at 11 m/s2 times its looseness (0.86 to 1.12), spring 38, damping 6.5.
- In the close view a tree by the loop hides the fallen ones for about a second: the view or the fade has to be looked at in part 1.
- The road works have a "TOJ TOJ" (`edge_roadworks.gd`). It sounds like the real company, so the mission uses TUP TUP; the old one can follow.

## Rules for all parts

- The lean is a sum of the truck's push, one number of looseness for each toilet, no chance. Same bend, same speed, same result.
- Owners: the Activity kit, `car.gd`, `sfx.gd`, `map_markers.gd`, `quest_book.gd`. One MultiMesh for bodies, one for doors, one for legs: at most +4 draw calls. Script under 0.2 ms on the A56, to be measured.
- Nobody is hurt, nothing spills, no jokes about dirt: the joke is the good manners of people in an absurd place. No real performer's looks or songs. A toilet on the road is no obstacle for traffic, and cars wait for one that runs.
- Never saved: the truck. Always back: the own car. Ends with X, a closed app or a tow as the boars' run does.

## Parts

1. **Is it fun? (1 day)** A DEV start at the top of Karowa: truck, six toilets, lean, fall, legs, leap back, a ring at the bottom, AGAIN. `toilet_load.gd` (pure numbers: lean, over, run), `toilet_run.gd` (the activity), `check_toilet_load.gd`:
   a slow driver loses none, a fast one some, the same drive twice gives the same result, one that fell always comes back or gets a mark, nobody counts twice. **A DEV build for F, then stop.**
2. **The whole mission (2.5 days).** Start, words in both languages, the queue, the concert with the star, stars and record, map mark, QUESTS row, picture, sounds (door, "zajęte", feet, the chorus), both city paths, play test with the break-it pass, bench.

## Not here

The rope version. Collecting as a mission of its own. A second route (cobbles in the Old Town would shake them nicely): only if the first is played again.

## Questions for F, with the default

Shown on the card in the thread: carry (default), collect, or both one after the other.

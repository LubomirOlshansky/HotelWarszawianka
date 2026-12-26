# Boars by helicopter to Ogród Saski: short plan

26 December 2026. F, translated: "OK, and once you have collected the boars, maybe take them on the helicopter and carry them off to a park or something; the zoo is a bit far, probably." A maybe, so
a rough version and its clip came first; F then picked "Yes, build it" (27 December). It ends the round-up of `2026-12-26-boar-roundup.md`.

**Goal:** the tower of boars gets its big moment and its journey an end. Nothing is asked of the player twice: no landing, no hooking on, no search.

## What the player meets

1. The gong. The zoo's helicopter sinks over the trailer, the rope comes down and hooks on by itself (about 3 s). All boars start to run in the air. "JEDNAK LATAJĄ!" / "BOARS CAN FLY!"
2. The player flies: about 900 m from the Palace to a lawn in Ogród Saski, about 40 seconds. Arrow and ring as in every flight. No clock: the minute just ended had one.
3. Swinging wild, a boar at a time gets off: it opens an umbrella and sails down, on its feet. At most five. Nobody is hurt, and they still count for the round-up; for the flight they are worth half.
4. Hovering over the ring lets the rope out by itself. They jump out, the people on the lawn run, and the boars run after them (F, 27 December, translated: "when the boars land, the people there scatter, and they start to chase them"), one human and a line of boars each, round and round. After six seconds all are out of breath: the boars do yoga and dance, the people get their phones out. "OGRÓD DZIKI", which is both "wild garden" and "boar garden".
5. The result card, there. OK puts the player back in the car by the Palace.

## Decisions, with the default

| Question | Default |
| --- | --- |
| Does AGAIN mean flying each time? | No. The first full run flies by itself. From then on the card comes at the gong, with AGAIN and FLY THEM, so beating the record stays one tap away |
| What is a flight worth? | A bonus for everybody brought, half with umbrellas. The round-up's pay and record are saved at the gong, before the flight, so a closed app loses nothing |
| The helicopter is locked that early | Lent, as for the first flight (`ctx.take_off` unlocks nothing); it goes home with the card |
| Fewer than 3 boars, or none | No flight, the card at once |
| Which way in | The player's own flying, not `first_flight.gd`'s guided one, so that file is not touched. If new players get lost, the guided corridor is the fallback |

## Parts

1. **Rough version (done, DEV only).** `boar_lift.gd` (the rope, chains, umbrellas' moment, the lawn), `boar_herd.gd` (`scare`, `bail`, `settle`), `boar_rush.gd` stages FLY and LAWN, `--boar-rush=lift`.
2. **The whole (done).** Pay and record at the gong, the bonus (2 zł a boar, 1 with an umbrella), the third button, the chase on the lawn, the camera and the plumb line for the landing, the kick drum there,
   checks (`check_boar_rush` R12), winter, night and Polish looked at in the real game.

Merges after the trailer (PR #2200), which waits for the cut of 27 December, 10:00 Warsaw. Stays DEV only until the A56 reading, as the round-up.

---
name: play-test
description: Tests finished work by playing the real Around Warsaw game one move at a time with touches (tools/playtest.py), as a new player from the title, in the cloud or on the Mac - turns a change's claim into plain player steps, tries it at the wrong moments, and gives PASS, FAIL or COULD NOT TEST from what is on the screen. Use when a change a player can meet is built and green, when asked "does it really work?" or "play it", and to repeat a player's bug report. For long free-play hunts on the Mac use autopilot-playtest; for the check scripts use verify-game.
argument-hint: "[PR number or the claim to test]"
---

# Play-test a finished change

The checks prove the code; this proves the game. `tools/playtest.py` starts the real game with the
real HUD and gives you eyes (every word and button on the screen, screenshots) and thumbs (tap,
hold, drive, fly). The game stands still between your moves, so think as long as you like.

Who runs it: agent `play-tester` (the main session starts it), or a thread itself.

## 1. Set up

- Play **the change's own code**: the branch or worktree under test, not main. Say its sha.
- The prebuilt city must be there. `tools/setup_map.sh` makes it: under a minute on the Mac, about
  15 to 20 minutes once in a fresh cloud container. A second worktree needs no new bake when the
  map and the builders are the same: copy `game/map/` (`cp -an`) and `game/.godot/` into it.
- Cloud: Godot 4.7.2 as `godot`, `xvfb`, `mesa-vulkan-drivers`, `zsh`.
- On the Mac a window opens. If a bench, shoot or export runs there, don't start.
- 60 s of play takes about 30 s. Runs with different `--run=NAME`
  play side by side; each takes about 4 GB of memory, so at most three in a 16 GB container. Quit each when done.

## 2. Turn the claim into a plan (before you start the game)

1. Write the claim as one sentence a player would say: "After my first delivery Kebabulo calls me,
   even if I already took another order." Take it from the change note, the PR and F's own words.
   A claim with no player in it (a refactor, a tool) is not for this skill.
2. Write the plain path: what a player taps and drives to get there from the title.
3. Add **two or three wrong moments**, because that is where finished work breaks: do it with an
   order or a quest already taken; with the phone or map open; while driving, not standing; decline
   first, then change your mind; twice in a row; leave half-way and come back.
4. Write what you must **see** for a pass and by when ("ANSWER on the screen within 30 s"), before
   you play. Don't move the line afterwards.

## 3. Play

```zsh
python3 -I tools/playtest.py start                 # a new player at the title
python3 -I tools/playtest.py tap 633 531           # TAP TO DRIVE
python3 -I tools/playtest.py wait 20               # a wait or drive ends early when a card comes up
python3 -I tools/playtest.py tap "LET'S GO"
python3 -I tools/playtest.py drive 90 --shot       # by road to the arrow, stops in the ring
python3 -I tools/playtest.py tap "Nice!"
python3 -I tools/playtest.py wait 60 --until=ANSWER --shot
python3 -I tools/playtest.py report                # moves, stops and engine errors of the run
python3 -I tools/playtest.py quit
```

- Each answer lists what came (`+`), what went (`-`) and what was said (`"`) with the second it
  happened, then the whole screen. `game:` is diagnosis (why something may not happen), **never
  the proof**: the proof is the screen.
- Take a `--shot` at each moment the verdict rests on, and **open it** with Read. The list can't
  tell you that a card is covered, cut off or ugly, and it leaves out what is drawn in the world and
  on the minimap (the arrow with "KEBAB 38 m", rings, marks): look at a shot before you say
  "nothing is offered".
- Kemal's counter, the tasting at the Palm and other full-screen scenes are **drawn**: the list is
  empty there and `drive` ends with "the pedals are gone". Take a shot, tap the button's middle by its
  x,y (`tap 425 531`), hold with `hold 640 300 1.2`.
- Places for `--to=X,Z` and `--at=`: +x is east, +z is south. `game:` gives where the car and the goal
  are; the start's log line `jobs: ... kebab stands` and `game/data/` give the rest.
- `drive` with no `--to` goes into the ring and takes what is there. To pass a place by, drive to a
  point beyond it on another street. The ✕ on an order asks twice: tap it twice within a second or two.
- Start from the title. A start flag (`-- --ride=2`, `-- --at=X,Z --heading=H`) is allowed only to
  reach something more than about 5 minutes in, and only if it doesn't do the thing under test.
  Name it in the report. `-- --heli` starts in the air with the lesson card still up, which holds the
  helicopter: tap "SKIP LESSON" first (a player never meets that pair, so it is not a finding).
- `STUCK` lines give the place and the `--at=` to return there. A bump from a traffic car is not a
  bug: play it again before you report it.
- Something failed: play it **once more from the start**. Then play the same steps on main (or on
  the version before the change), to tell "the change is broken" from "it was always so".

What it can't test, so say so: saving and coming back after a restart (every run is `--nosave`),
frame rate and heat, how touch feels, sound, purchases and store builds.

## 4. Report

```
PASS | FAIL | COULD NOT TEST: <the claim>, sha <...>
Played: <plain path>, then <each wrong moment>: what I saw, at which second, screenshot path
Not played: <parts skipped, start flags used>
Also seen (not this change): <place, --at=, what happens, screenshot>
```

FAIL when one planned path, plain or wrong-moment, doesn't show what the claim promises.

## 5. What happens with it

- **A FAIL on the claim means the change is not finished**: the same thread fixes the root cause,
  turns the failed steps into a check on the real scene (not a stand-in), and plays it again.
- **Everything else never holds the merge.** The main session passes it to the thread that owns the
  area, as a place and a screenshot, or notes it as `found:` in the change note.
- The PR says one line: what was played, the sha and the verdict.

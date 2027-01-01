# Quality gates: what a change passes before it goes in, and before it goes wide

F, 31 December 2026: every visible change gets a reviewer who looks whether anything is crooked, and rules and gates come before a
wide roll-out. Why: sunk shop fronts and a tree in a wall on Hoża stood in our own before and after picture, and nobody said so;
weak cut scenes reached F although their skill had been read. A rule without somebody to say no didn't stop either.
The green `gate` and the audit stay as they are; this page comes on top.

## Three rules for everything a player sees or hears

1. **A reviewer who didn't make it says PASS.** Agent `crooked-check` (about a minute, Sonnet), on the final pictures or clip.
   - Give it only the pictures: from Behind, by day **and** by night, whole screen, without "before", "after" or any other label, and a clip where something
     moves. Never say what changed. Both sides of the street, and the weakest place, not the best angle.
   - Its table and the pictures go on the pull request under `## Crooked check`, with the sha they show. **No PASS, no merge** (what counts as one: below).
   - The pictures come from the real game, not from a test rig: a rig's own faults cost a round.
   - FIX: the reviewer doesn't know what is yours, so sort its rows marked 1 yourself, each with its proof:
     **yours** (fix it) · **wrong** (a closer picture shows it) · **already on main** (a picture of main from the same spot and hour shows it too).
     One that is already on main doesn't hold your pull request. It gets a file in `/mnt/project-files/work-review/crooked-on-main/` (its README has
     the form: place, picture, owner, worst first), and its row on the pull request names that file.
   - After a fix of yours a **new** reviewer looks. When no row 1 of yours is left, that counts as the PASS: merge on your own. Ask the
     coordinator only when one of **yours** is still there after two rounds.
   - A big or doubtful one (a place, a film, a new look): Astra too, on our own pictures only.
2. **It stands beside the best of its kind.** Lay it next to the example F accepted (table below) and let the reviewer of your kind of
   work (skill `critique`, section 1) answer: level or better, or weaker, and at which second or in which corner? Weaker is not shown to F and not merged.
3. **Sample first, then wide.** Work that a rule repeats (shops, windows, fences, signs, trees, a batch of scenes) starts with 12 to 16 different
   places or the 2 hardest items, and a **second, different** sample passes before the rest is done. The steps and the score: `docs/design/street-rounds.md`
   section 4. Then count the whole: how many of all have the fault. The count becomes a check whose number may only go down.

## By kind of work

| Kind | Measured (red stops it) | Looked at, beside |
| --- | --- | --- |
| **Streets, houses, shops, signs, trees, fences** | `floorlevel` (drawn ground floors against the pavement), `entrances` (doors under the pavement), `pois` (cars, benches, bollards in the way), `fronts`, `ground`, `colliders`, `drive`, `stuckspots`; draw calls and phone time where they grow | the real street from the same spot; `docs/design/street-level-checklist.md`; city-wide rounds: `docs/design/street-rounds.md`; typical houses are also laid beside Plac Zbawiciela from above in the evening, which F praised on 31 Dec; accepted: the rebuilt reel places (Karowa, Plac Trzech Krzyży) |
| **Cut scenes, drawn or 3D** | `pixelscenes`; the share of repeated pictures and the longest still (`review_tiles.py CLIP`) are **a hint, not a verdict** | the film at full speed, with sound, beside `cow_roof` and `cow_clip` (drawn, F's pick of 31 Dec) and `oskar_goal` (movement); then the weakest second by name |
| **Gameplay, missions, driving** | its own check, `opening-play` for the first minutes (a new player, from the title), no camera jump (`camera`) | `play-tester` on the branch from the title, in the default view; what the player waits, drives and repeats, in seconds and metres |
| **Story, jokes, lines** | `language`, `stories`, `callcards`; fits its card on the smallest phone | read aloud beside Kebabulo's first call; skill `warsaw-tone`; somebody who doesn't know the story says what is going on, who is speaking, and whether everybody has one face and one name in all pictures |
| **HUD, menus, cards** | `hud`, `settings` | the smallest and the largest phone, Polish and English, over a bright and a dark street |
| **Cars, people, animals** | draw calls, `cabin`, `trafficbodies` | near, 10 m and 40 m from Behind, moving, day and night; feet and wheels on the ground |

## When something slips through anyway

Find the gate that should have caught it and change **that** one: a question in `crooked-check`, a row here, or a check with a number. Prove it on the case that
slipped through: the changed gate must find it by itself. `crooked-check` was made that way: its first brief called Hoża's sunk doors only
a "maybe", fourth and sixth in the table. With the second, two fresh reviewers out of two put the sunk fronts and the tree against the wall on the left
in their top three. Neither named a crown in the wall on the right, so a picture along the facade is still needed for crowns.

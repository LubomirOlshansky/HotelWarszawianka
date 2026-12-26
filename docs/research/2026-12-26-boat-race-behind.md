# A boat race from behind the boat: research brief

F's ask, 2026-12-26 (translated): "Let's try to make it in third person, and if needed work through all the boulevards alongside … I think
it will be more fun." "Model everything anew. Do some research, how such games are made." "With a view from low down, so that it is fun and
you can see … But the question is, we need to somehow limit the course, where it can go, and add something on it. Leave the old one. I'll
make a completely new version, using some ideas of the old one."

Read by Astra (gpt-6.3-astra, web) and Opus. YouTube, Instagram and TikTok pages did not open here, so the video side rests on written devlogs, reviews and
player comments; nobody watched those clips.

## What others do

| Question | What works | What failed for them |
| --- | --- | --- |
| Where may the boat go? | *Wave Race 64*: one kind of buoy marks the area, another rewards skill. *Hydro Thunder Hurricane*, *Riptide GP*: real walls close by, wide water that narrows and opens again. | Open water with rings: no feeling of speed. Being lost for 5 s ends a *Wave Race* run. |
| What makes speed? | Things rushing past close to the camera and narrow passages (GamesRadar on *Hurricane*), spray, a wider lens on boost. | A wide empty river; *Riptide Renegade*'s plain racing "rather tame" between its set pieces. |
| What is there to decide? | Shortcut or safe way; ride a rival's white water; save or spend one boost button. | Stunt gestures nobody remembers, a boost button out of reach (*Riptide GP2* on a phone). |
| Waves | Nintendo had to whiten the crests in *Mario Kart World* again and again until people knew when to jump. | Random wakes that throw the boat off its line feel unfair (*Hydro Thunder*, *Renegade*). |
| Rivals | A pack that stays near; whitewater to draft in. | Phone racers of 2024-26: "the opponents can't keep up", so players race alone. |

## What today's race teaches (critique of November, `docs/design/critique-boat-race.md`, and the code)

- Full gas through the middle of every ring never misses: one decision, thirty times. The boat never has to slow down.
- The river is 240 m wide and seen from above; the banks are far, so 145 km/h looks slow.
- About ten bonuses work at once (rhythm, gold rings, crates, hugging, drafting, inside lines…) and nobody can tell which one just helped.
- Worth keeping: the real bridges, Szymek, Pan Zdzisiek's tub and Kamil on the jet ski, two earned boosts, drafting, the choice of a bridge span.

## What fits us

1. **A closed loop on one bank instead of 3 km down the river.** Two laps of 1.8 km use the same 700 m of boulevard four times, so all the
   work goes into one place that can look good, the player learns the course, and both ends are hairpins: the boat must brake.
2. **The course is limited by things that are there**: the quay and moored boats on one side, a floating boom of race buoys on the other,
   bridge piers in between. They push back softly. No invisible wall, no resets for missing a ring.
3. **Three verbs**: steer (and lift for a hairpin), ride (a rival's white water, a tight gap, a white crest), boost (one button).
4. **Big waves only where a white crest shows them**; small chop is for the eye.
5. **A warm local reason**: Warsaw held motorboat races on the Vistula Day in 1924 (sports yearbook of 1934, p. 102) and in 1953 (newsreel, Filmoteka Narodowa).

Sources: Wave Race 64 manual (Nintendo) · GamesRadar, *Hydro Thunder Hurricane* review · Vector Unit, "Making Tracks" (2016) and "Hydro heritage"
(2017) · Nintendo, "Ask the Developer 18: Mario Kart World", part 3 · gsmarena, *Riptide GP2* · Android Central, *Renegade* guide · Google Play and App Store
pages of *Water Jet Ski Boat Racing 3D*, *Wake*, *Wake Wars* (2026) · yearbook: jbc.bj.uj.edu.pl/Content/367926 · newsreel: repozytorium.fn.org.pl node 7602.

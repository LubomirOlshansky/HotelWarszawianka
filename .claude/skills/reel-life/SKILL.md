---
name: reel-life
description: Brings a still-shot reel of Around Warsaw to life in rounds - writes the life plan, records a rough first video, finds what is boring, repeated or hidden in it with tools/reel_motion.py and a watch list, adds variety (other cars, a big slow thing, life in the dead corners), records again. Use when a reel place gets its moving cast, when a rough video exists, and when F says a video is boring or empty.
---

# Reel life: plan, record, find what is boring, record again

A plan on paper always looks lively. Karowa's had 20 small scenes; the first video showed a red van stealing the show from the
red car, four vans in a row, and 7 of 15 parts of the frame standing still. So the first video is a tool, not a result.

## 1. The plan (before any posing)

One table in the ledger folder, `life.md`. Every cell of the frame (A1 to C5) gets a row, also the quiet ones: "nothing, on purpose" is an answer.

| Cell | Second | What happens | How big (px) | Colour against its ground | Hidden by |
| --- | --- | --- | --- | --- | --- |

- **One hero**, with a colour that nothing else in the frame has, on screen at 0 s and in sight at least two thirds of the loop.
- **The hero is something that really happens at this place, stretched a little** (F, 2026-12-24): `../still-reel/ideas.md` has the test, the used ones and real events by place.
- **One big slow thing** (bus, tram, barge, crane, flock): people are 6 to 21 px, they are texture.
- **Small finds in different corners** (F, 2026-12-23: fun to look around in, so that the eye stops). About one per two cells.
- Cars: no two alike in a row; at least five colours and four shapes. Parked cars count.
- **Every vehicle may really be here, on its side, going the right way** (F, 2026-12-24: buses climbed Karowa, where no line runs). Step 1b, before posing.
- What locals really do here at this hour. Tone: skill `warsaw-tone`; nothing funny at a memorial or about a church.
- A model that is missing gets built (F, 2026-12-23: no need to ask). It goes into the game as a normal model, never film-only.

## 1b. The street card (before the first vehicle)

```zsh
python3 -I tools/reel_traffic.py --streets=X,Z,R    # the streets round the frame: one-way, width, for walking only
python3 -I tools/reel_traffic.py NAME               # the cast against the card; CI runs it for every reel (verify step reeltraffic)
```

Write `tools/reel_streets/NAME.json`, one line per street, and look each up, never guess (OpenStreetMap route relations and tags, the city's timetables, a street photo of the signs):

- **Buses and trams**: only a line that really runs there, with its number on the card. A turning loop or a stop nearby is not a line.
- **Bans**: weight limits (no lorries, coaches), streets closed to cars (then only what is let in: buses, taxis, deliveries in the morning), pedestrian streets.
- **One-ways**: also in car parks, ring lanes under a bridge and on the way into a bay. Bikes against a one-way only where the sign lets them.
- **Its own side**: right-hand traffic on every two-way street, also in the bend and behind the trees.
- **An event** that closes the street (a rally, a run, a procession): `closed` on the card lists the only vehicles that may drive; no normal traffic, no parked cars on the route.
- **Season**: no mopeds, road-bike clubs or open cars in snow.
- **On foot**: runners, walkers and skiers keep to the pavement and cross a road only at a pedestrian crossing (F, 2026-12-24: a running club ran over the road). The tool checks it; `on_foot` on the card names one that may stay, with the reason.

Fire engines, ambulances and police may go anywhere, the right way round. Parked cars point the way their lane runs. The tool can't see a map error, so
look at the finished video once for this alone: follow each vehicle from where it comes in to where it leaves.

## 2. Record the first version

The posed rig: one file `game/data/still_reels/NAME.json`, format in the header of `game/scripts/still_reel.gd`, Karowa is the example.
Rough means rough: low quality, 540x960, 6 pictures a second (`--fixed-fps 6`) in the cloud. The log must say `layout OK`: nothing
overlaps, jumps or pops up in sight, and nobody crosses a fence, wall or house (`view` is F's frame; `behind` names what hides an entrance).
Cars park only in real bays: `clear` takes the map's parked car out, and the log says the bay is free. `--fixed-fps 1 --shots=10,12,..` gives a still a second in a minute.
Don't wait for the last house to merge; use the joined local build.
F never gets a rough cloud video as the reel: what he is sent is filmed on the Mac at Max (skill `shoot-video`).

## 3. Find what is boring

```zsh
python3 -I tools/reel_motion.py VIDEO.mp4 --out=DIR      # motion.md, heat.png, look_1.jpg ..
```

Read the table, then **look at every sheet**, then watch it once at phone size (about 7 cm wide). Answer each line in writing, with the second and the cell:

1. First 2 seconds: what moves, and is it the hero?
2. Where is my eye at 5, 10, 15, 20 s? If not on the hero, what took it (bigger, brighter, same colour)?
3. How long is the hero out of sight at a stretch? Over 4 s: move the tree, the way or the timing.
4. Which cells stand still for half the loop? Swaying trees don't count as life.
5. The calmest moment: is it a rest on purpose or a hole?
6. What is there twice: same car, same colour, same walker, same speed, everybody in step?
7. Which joke can't be read? Cut out the spot at full size. Dark on dark, too small, half behind a crown, over in a second.
8. Does anything react to anything (heads turn, a car waits, birds fly up)?
9. What would I show a friend? If nothing, the main event is wrong, not the details.

The first answer to a boring video is not more people. In this order: make the hero win, fix what is hidden, swap repeats, add one big thing, then
fill dead corners. Take out what does not read.

## 4. Record again

Change, record, run the same tool: the two tables side by side show whether it helped. **Two rounds**, then it goes to F with a list of what to look for.
Someone who didn't pose the cast looks in round 2: that is the cold viewer of skill `reel-check`, which every version passes before F sees it.
Good enough: hero in sight two thirds of the loop and never away over 4 s, no more than 4 of 15 cells still for half the loop (unless the plan says so),
no two equal vehicles in a row, every joke readable at full size.
F's own words about a video win over every line here.

## 5. Length, sound and the place's name (F on Karowa, 24 December 2026)

- **About 8 seconds.** Put the best things into the first 8 s of the cast's loop. Cut hard at the end: never melt moving people or cars into the
  start, they look as if they vanish (F saw it at once). A melt is only for trees and flags in a cast that really loops.
- **Sound**: quiet city noise (birds, tyres), the small sounds (horn, bell, dog, camera) just audible, **no engines**: F heard them as a mess. Something to
  hear in the first second.
- **Music** on top, from ElevenLabs (`eleven_music_v2_5`, instrumental, 32 s, "exactly 120 BPM", no intro, no ending). At 120 BPM four bars are 8 s, so a cut from a bar line
  goes on in rhythm when the reel repeats. Offer two styles; F picked nu-disco for Karowa. City about 7 LU under the music, all at -14 LUFS.
  A shout or a joke that must be heard is louder than the music.
- **Name**: two lines, "Warsaw" and the place, Pixelify Sans 66 px, white with a dark edge, 82 px apart, inside x 60-960 and y 250-1500, over a quiet
  spot that hides no scene. Nothing else on the picture.
- One encode, from the lossless master.
- Film with `--life=0 --place-scenes=0`: the city's own dogs and scenes don't follow the loop.

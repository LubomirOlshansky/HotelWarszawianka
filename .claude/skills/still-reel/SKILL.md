---
name: still-reel
description: Turns a Promo Mode screenshot into a "still-shot" reel of Around Warsaw (one fixed camera, the city lives inside it) - lists every house and yard in the frame, writes the one-page script with life, loop, season and winter version, splits the modelling into jobs, and hands over to shoot-video. Use when F sends screenshots for city reels, asks to analyse a frame, or asks for "one more reel like that".
---

# Still-shot reel, from a screenshot to a finished video

The frame is F's and never changes: same camera, same height, same tilt, to the pixel. We change
what is in it. One place per thread. Filming itself is skill `shoot-video`; models are skills
`model-from-photos` and `street-fronts`; the order "place first, then shoot" is docs/WORKFLOW.md.

## 1. Read the frame (cloud, minutes)

```zsh
python3 -I tools/reel_frame.py SHOT.png --sites=build/models/sites.json --zones=build/models/zones.json --out=DIR
```

It reads the code strip in the shot and writes `frame.md` (houses by share with READY / CHECK /
MODEL, open ground A, B, C.., streets and tracks in sight, stops, doors) and `labels.png`. Known gaps: Old Town houses
show as MODEL (they have their own painter), new blocks inside one site (Towarowa 22) are not
listed, trees and river bridges are not in the depth picture. So **look at the picture**: name what
is behind every number and letter, and list what looks wrong (cut signs, black windows, blank
walls and roofs, fences that enclose nothing, crowns that hide the hero).
Check the reel map and earlier reels: has this place been shown, and what happened there?

## 1b. The pack, before any idea (Karowa pilot, 2026-12-22)

For every house and yard in the frame, in `refs/<slug>/`: 3D Tiles from four sides and the top
(`tools/tiles3d/render.mjs`), street photos (`tools/street_photos.py`), and what the place really is.
Then one table: place, in reality, in the game, job. It finds what the ledger cannot:

- **READY or a photo-built site is not proof.** The Karowa viaduct had its own model, yet its road was
  half the real width and the side facing the camera was wrong. Compare the 3D Tiles view that
  looks the same way as F's camera with F's shot, and look up measured widths.
- **Know a yard's real use before inventing its life.** The "private garden with laundry" was a convent's.
- **Note each photo's camera point and heading** before saying which side it shows.
- **A detail F asks for "as in reality" (tyre marks) is searched for first.** Not in the photos:
  say so, and call it a design choice.
- **Look for an open pull request on the frame's houses** before writing a job.
- Google pictures stay in `refs/`; Mapillary photos go to `/mnt/project-files/refs/` with their SOURCES.md.
- F's season comes from the shot's date; green trees need `--season=summer`.

## 2. One page and one cheap picture (stop here for F's yes, before any modelling)

The picture: a low-quality scout still of the event's key moment in the base season and in winter,
side by side, with the Instagram buttons drawn over it. F says keep, change or drop.


- **Hero**: one thing, readable at phone size in one second. What hides it?
- **Houses**: first the hero, its outline and the action's ground, then what looks wrong; the rest by
  size: 2 % of the frame or next to the action = full model from the 3D Tiles with a night
  check; 0.5 to 2 % = real shape and photo fronts; less = right height, roof, colour, no black windows.
- **Yards**: every patch gets an answer to "what is this, who uses it, what stands here".
  Every wall and fence starts and ends at something.
- **Life**: trams, buses, cyclists on the bike path, walkers not on it, dogs, groups who sit.
  Something is already moving inside the frame at 0.0.
- **One main event, and it is a big shape**: a vehicle, a group moving together, a light, something
  large. Pixels per metre = 1920 / frame height; people are 6 to 21 px, so a gesture or a dropped
  thing is invisible. A small joke is a bonus, never the story. Can the camera see it (roofs, trees)?
- **Loop**: spacing = speed x loop length (50 km/h, 7 s = 97 m), so the last frame flows
  into the first; the followers look identical, a unique thing leaves or returns. Sample time from the
  frame number and compare frame N with frame 0 (not exported twice). Test it before modelling.
- **Season and time**: the shot's time; summer or autumn as F chose; a winter version of the same
  script (bare trees, snow on roofs, coats, no parasols, what the place really does in winter).
- **Sound**: one track per source, no fades.
- Tone: affectionate, original brands, nothing funny at a memorial or about a church.

## 3. Split the work

One job = one owner thread = one PR into the game, never a film-only model. Hero and hard shapes: Opus.
Ordinary houses, yards, dressing: Sonnet from a written task with coordinates and a photo per side.
A job names the site ids it may touch. Road widths go first; trees and parked cars follow, because kerbs move.
Ledger: `/mnt/project-files/<reel>/shots.md` (place, x, z, status, owner, sha, F's words the same hour).

## 4. Still, rough, final

1. One still on merged code, compared with the approved picture: F's exact flags, clock frozen, weather clear. Compare with the list.
2. Rough video at low quality. Check every frame for overlaps, for sun, for things that vanish.
3. F says yes, then Max on the Mac (skill `shoot-video`). Only the takes F named.
4. The winter version: still first, then video.

## What went wrong before

| Problem | Guard |
| --- | --- |
| Missing models found by filming | step 1 before any render |
| Film-only models | step 3, merged first |
| Shadows creeping, clouds | frozen clock, locked weather, sun checked on the still |
| Cars through each other, buses and trams too | set paths; also buses, trams, couriers |
| Tables and parasols in snow | the winter script lists what leaves the frame |
| Unasked clips | only F's frame |

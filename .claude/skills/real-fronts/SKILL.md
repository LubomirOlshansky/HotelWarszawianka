---
name: real-fronts
description: Rebuilds the fronts and ground floors of a driven street of Around Warsaw from photos of the real ones, a few houses at a time - straightened photo strips (tools/front_strips.py), the wall written down as measured text, a Codex build, day and night pictures from behind the car, a critic beside the photo. The standard way since F, 2027-01-02, for a street that looks dull or generic. Use for real fronts, "as in life", "like the reels", new streets after Aleje Jerozolimskie, and when drawn or kit fronts read as every other street. Not for a landmark (model-from-photos), a closed race course (race-street) or a city-wide rule (street-fronts).
---

# Real fronts from photos

F, 2027-01-02: houses and ground floors as in real life, seen from behind the car, the way the reel places were built; low poly stays. A Varsovian driving past
knows each house. The first streets: Sawa on Marszałkowska, Krucza, Aleje Jerozolimskie. `docs/design/street-rounds.md` says what the camera sees.

## A piece

A piece is 4 to 5 neighbouring houses on one side of a street, their street face up to about 10.5 m. Masses, roofs, yards, side streets and everything higher stay
as they are. One thread and one PR a piece or a few pieces of one street. A batch is 6 to 10 houses and gets one bake.

1. **Photos.** `python3 -I tools/front_strips.py NAME X,Z X,Z` (the street's centre line in game metres) writes `refs/fronts/NAME/`: which building stands on which
   metre, and straightened 24 m strips from open Mapillary photos with dates. Open every strip, and a few uncut photos where depth matters. Newest daylight wins;
   look for a night photo too.
2. **Write the wall down**, house by house, left to right in metres: the order of openings and shops, their real widths, the depth of overhangs and passages, colours
   by day and by night, the **one thing** a local would name the house by, and what is wrong in our game today (a before picture, day and night, same spots).
   A cheaper model or Codex may write it. Before the build a **second reader** checks it against the best original photo, not only the strip: the rhythm of the bays,
   which windows the entrance is under, the wall colour, the head heights. What the photo hides is written as unknown.
3. **One Codex build** (skill `codex`) on a brief that holds all of it, because the builder has no memory of the street:
   - the facts of step 2, the pictures' paths, and "photos win over the text";
   - what must be there per house, and what to remove (invented shops, awnings, balconies);
   - the limits: at most about 2,000 more triangles a house, no new material, texture, node, light, draw call or per-frame code, nothing changed in
     `building.gdshader`, new kit functions only added, no map or chain data, no git, no bake; every removal listed with its reason;
   - its own look without a renderer (a small software render of the triangles beside the photo, two corrections), and the checks at the end.
4. **Correct on the preview, without a bake.** `game/tools/front_stage.gd` (its header has the command) draws only the named houses from behind the car, day and
   night: 8 houses and 16 pictures took 94 s. It does not show chain signs, ground height or anything in the street, so tell a critic that, or it asks for things
   that already exist. A fault that repeats is fixed in the shared part, not in each house.
5. **Bake once, look and judge.** Bake the batch, then about 11 spots along each piece from behind the car, both directions, by day and with
   `--time=night --clock=20:00` (`--time=night` alone leaves the city clock at midday, and nobody stands at the shops). Count draws and triangles before and after.
   Agent `street-critic` beside the photos, then agent `crooked-check`, which is not told what changed. Bar: **4 of 5 for known and for ground floor on each 20 m**.
   The rounds: one fix on the preview, one look in the city, one last fix if needed and a fresh look after it; then stop. Later rounds cost as much and move one
   piece each. Critics differ by a point on near-equal pictures, so work from the list of fixes, not the number. Still under the bar: it goes in only on F's yes,
   with the picture.
6. **PR** as any map change (change note, crooked check, audit GO). One sheet for F: the real street, ours before, ours now, day and night.

## What the shops need

- Real shop glass is dark by day but never a black hole: pale sky high up, a lit ceiling strip, goods and people at 0 to 2 m, white lettering. Make it with an
  **opaque** back wall 0.5 to 1.2 m behind the frame (transparent glass and posters are painted over by the full-screen pass), pale reveals and sills, and things near
  the glass in `M_STONE`, `M_STONE_LIT` or `M_LAMP` vertex colours, which `shop_glass` doesn't darken. Close the room's side cheeks: it is seen at 25 degrees.
- At night: warm rooms of different brightness, the café warmest, signs readable, a lamp inside a passage. A `"dark": true` unit is a black window at night.
- A real shop front is one dark band with small signs more often than a row of coloured boards. Colour belongs to goods, signs and portals.
- Signs are modelled strokes, capitals 0.3 m or more, with our own names (skill `warsaw-tone`, `game/data/brand_denylist.json`). Never a real brand.
- The kit's measured row (`kit_ground_row` with `at`, `docs/design/shopfronts.md`) where it gives the real thing; a local helper in the site's file where it doesn't.
- People at the shops belong to `busy_bands`, never to a walker with code of its own.

## Traps

- Every opening stands on the pavement height under it (`map.terrain_height`). A car must not drive into a recess deeper than 0.5 m.
- A house's bay or turret can be its own part in the map, and then the city draws its old box through the new house.
- A new anchor point in a site's list needs a box in `SITE_AREAS` (`tools/bake_sectors.py`) and a fresh `bake_sectors.py` run, or the bake stops.
- A failed bake leaves `--prebuilt` pictures of the old city without a word; equal draw and triangle counts before and after give it away.
- The wall shader lights only faces that carry a height over the street (UV). facade_kit pieces made without it are black beside a lit wall at night.
- Each site's triangle number in `check_mesh_quality.gd` is set to what is measured, inside the brief's limit.
- Google's pictures (3D Tiles, Street View) are for Claude's eyes only, never to Codex (street-rounds.md section 5).

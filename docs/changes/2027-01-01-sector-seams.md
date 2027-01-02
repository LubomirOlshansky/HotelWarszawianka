- Nowogrodzka by the Rotunda is a street again: the square's paving lay across it. Tram poles, railway portals and wires that were missing here and there are back, and so is the basin of the fountain by Warsaw Spire.

## Backlog
- fixed: a thing on the border of two sectors lost the part that hangs over it: the sector with its middle cut that part off and the neighbour never built the thing (45 places in map_builder.gd and city_barriers.gd ask `_draws` now)
- fixed: landmarks that read roads, carriageways, mapped surfaces or paths from their own `data` got an empty list in the streamed city (the square by the Rotunda, the metro lifts at Rondo Dmowskiego, the Spire's fountain, Palomka's deckchairs); they ask `_mapped` now
- found: the whole-city build (`MapBuilder.build`, diagnostics only) is not the truth at the Brühl palace dig: it draws a stone rim and leaves the ground uncut, because it freezes the heights before the landmarks cut them; `check_streaming.gd`'s identity part counts that as about half of its collider differences
- found: `check_streaming.gd`'s identity part files the chain shop fronts under the wrong tile
- found: Nowogrodzka by Marszałkowska, visible again: the kerb at the corner lies in loose pieces (about -812, 577 to -835, 590)
- found: the street plates MARSZAŁKOWSKA and NOWOGRODZKA at the same corner overlap, seen from -812, 577 towards the Rotunda
- found: `check_streaming.gd`'s `look` pass fails in the cloud on main too (stand-ins over the whole view for some frames): the look waits 1.5 s of wall-clock time for its sectors, which is about 90 frames on a phone and 6 in the cloud. It never plays in the views from the car (`_new_target` stops at `eyes.on`); from above it is measured on no phone since 1 November. Counting the wait in frames fits both
- found: at the sector corner (2048, -2048) a wide railway portal still comes out a little different in each of the sectors it crosses
- found: pocket walls (the invisible ones that close slits between houses) are worked out from the houses within 16 m of the sector, so a few differ from the whole-city build within 30 m of a border

## Evidence

Every sector (120) built alone against the same sector cut out of the whole-city build, triangles that only one of the two has, corners to 1 cm: see the pull request.
Repeat: `godot --headless --path game --script res://tools/check_sector_seams.gd`.

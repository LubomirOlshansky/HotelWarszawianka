# ADR-0025: The see-through gate opens for every occluder the ghost cuts (roofs and decks) and reaches ahead of the car

- Status: proposed (lands with #1431)
- Date: 2026-12-07
- PRs: #1431 (show the car behind buildings, F 2026-12-07)
- Area: graphics
- Owner: game/scripts/follow_camera.gd (`ghost_gate`, `covered`, `peek_point`), game/shaders/ghost.gdshaderinc (the window's shape), main.gd `_update_ghost` (the wiring)
- Guards: game/tools/check_ghost_gate.gd (verify step `ghostgate`: a deck the roof grid doesn't hold opens the window; a block hiding the street ahead opens it; main.gd's wiring; the shader's sweep)

## Context
Since 3 Dec (#1313) the occlusion ghost and the see-through hole open only while the gate's walk
of the roof grid finds a roof between the camera and the car, so a car in plain sight no longer
drives in a dithered circle. But the ghost cuts more than buildings: since 7 Nov (#513) it also
cuts bridge and viaduct decks (ground.gdshader's deck ghost). The roof grid holds no decks, so the
gate stayed shut under Trasa Łazienkowska and the Poniatowski viaduct and the car vanished there,
which the deck ghost had fixed a month before. And the window only ever showed the car: at 30
degrees a 20 m front hides about 35 m of street behind it (the camera critique of 5 Dec, Astra S1),
so the player saw the car and not the corner it had to take.

## Decision
- The gate opens on every occluder the ghost cuts: the roof grid walk, and map_builder.gd
  `deck_hides` (main.gd `_deck_hid`, already computed for the tunnel silhouette). A new kind of
  geometry the ghost cuts must give the gate its own test in the same call, never a second gate.
- The forward peek: the gate walks a fourth point PEEK_TIME s ahead on the car's travel
  (PEEK_MIN..PEEK_MAX m; none when crawling or flying), and the window is the ellipse swept from
  the car to that point (a capsule on screen). The near-side test sweeps with it, so only what
  stands between the camera and that part of the street is ghosted.
- The walk stays at one point per walk, four points per GATE_EVERY: a frame pays for one walk at most.

## Consequences
- The car shows under decks again; the street ahead shows through the block in front of it.
- The window is a little longer when the car moves fast (up to 12 m more along the travel).
- A few shader instructions more where the ghost runs (building, ground, post, neon, wall marks);
  none where the window is shut (the radius is 0 and the functions return first).
- Since 19 Dec trees feed the same walk (map_builder.gd `_mark_crowns`/`crown_covers`, follow_camera.gd
  `crowned`): a crown between the camera and the car opens the leaves' own hole (`crown_shown`) and
  never the buildings' ghost, so a park's trees don't half-draw the roofs round a car seen past them.

Chosen against: opening the window whenever a deck is anywhere near (the gate's point is to stay
shut over a seen car), and a bigger window instead of the peek (a wider circle ghosts more roofs
round a seen car, F's complaint of 3 Dec, and can't open a gate that is shut).

## Revisit when
The ghost starts cutting something else (trees, a new kind of structure), the default camera's
pitch changes (the hidden stretch behind a front is height / tan(pitch)), or phone checks say the
longer window flickers or ghosts too much in narrow streets.

## History
- 2026-12-07: written with #1431 (F's "the windows when the car is behind a building").
- 2026-12-19: tree crowns join the same walk (a build 20 tester's "big crowns in the Powiśle park hide
  the car"): a crown grid beside the roof grid, saved in the prebuilt index; crowns open only the
  leaves' hole. Guarded in check_ghost_gate.

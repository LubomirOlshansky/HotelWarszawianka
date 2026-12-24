# Do świtu (Till Dawn): the game inside Smoła

F, 2026-12-24: the DJ mixing game Za deckami was boring. Make a new one from nothing: pixel art, a sun
with the sky behind it and a crowd below, the vampire club scene of an old film as the mood, real techno
dancing, fast hard techno, an active tapping game, fun and not hard. It starts by itself right after
the scene at the door, and the player can leave it. Research: docs/research/2026-12-24-smola-club-game.md.

## In one line

Half the floor are vampires. Hold them off with a kebab knife until the kick drops out, crank the sun
open, and let the daylight clear the room. Three times; the last one is dawn.

## Rules (`dawn_sim.gd`, numbers in `game/data/dawn.json`)

- **Two halves of the screen, one tap each.** A tap strikes the nearest vampire on that side. Nobody in
  reach: a short stumble and the combo loses five.
- **The track is the clock.** 155 BPM. Every vampire is sent so that he comes into reach on a half beat;
  tapping what comes is tapping in time, and nothing is judged for being off it.
- **Four cloves of garlic** are the lives. A bite takes one; a sun opened at least half way gives one back.
- **Who comes:** a walker; one that leaps over to your other side; a bat, fast; the big one, four blows.
- **The breakdown:** the kick stops, the room fills up, and every tap anywhere turns the crank. On the
  drop the light burns everyone who waited, for points by how far the sun is open.
- **Combo** ×2 at ten in a row up to ×8. Four ranks by score. Tip 0 / 30 / 60 / 120 zł and respect
  5 / 15 / 30 / 50, once a visit.
- One night is 1 min 45 s. The ✕ leaves at any moment and pays nothing.

The bots (`check_dawn.gd`): a steady hand reaches the top rank, a middling one sees the dawn in about
nine nights of ten, a poor one falls in the first or second round.

## In the club

`club.gd` starts a night from black at the end of `enter()`, so it follows straight on from the door
scene. After it the player is on the floor of the old room (TAŃCZ, PATIO, WYJDŹ) with a DO ŚWITU button.

## Look

- 216 rows, one pixel size, the project's pixel style v1. People, DJ, bat and hall are drawn by Codex
  image generation (F's look A) and forced onto the grid by `tools/dawn_art_sheets.py`: one palette a
  character, the commonest colour of each cell. The source pictures and prompts are in the project's
  files, `smola-dawn/source`. The sun's shutter, the skies, the arc of the blade and the ashes are code.
- **The hall is the real club's**, from photos: the grid of black panels under cyan-lit concrete, square
  columns, the truss towers, red tubes, mirror balls, the jungle by the stage, old television sets.
- **The dancers** have one real move each, eight steps over two beats: the stomp, the two-step with
  elbows, the running man, the arm waves, hakken, the fist pump. At the drop everybody jumps.
- Words stand on a dark plate in the ceiling, so the sun, the DJ and the fight stay clear.

## Budget

At most 1,500 draws a frame (a perfect night: 218), two sheets of about 0.75 M pixels, loaded only while
a night is on; the city's 3D is off.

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
  reach: a whiff, the combo loses five; three in a row are a stumble, 0.4 s without a hand. Gold at his
  feet marks whom a tap would strike now.
- **The track is the clock.** 155 BPM. Every vampire is sent so that he comes into reach on a half beat;
  tapping what comes is tapping in time, and nothing is judged for being off it.
- **Four cloves of garlic** are the lives. A bite takes one; a sun opened at least half way gives one back.
- **Who comes:** a walker; one that leaps over to your other side; a bat, fast; the big one, four blows.
- **The last moment:** a red bar over whoever is about to bite drains; a blow then is worth 20 more.
- **The breakdown:** the kick stops, the room fills up, and every tap anywhere pulls the chain. On the
  drop the light burns everyone who waited, for points by how far the sun is open; past a full one four
  lamps give 25 each.
- **Combo** ×2 at ten in a row up to ×8. Four ranks by score. Tip 0 / 30 / 60 / 120 zł and respect
  5 / 15 / 30 / 50, once a visit.
- One night is 1 min 45 s. The ✕ leaves at any moment and pays nothing.
- **What to tap** (F, 24 Dec): the save's first night waits behind a card of three moving pictures (tap his
  side, crank like mad, a bite takes a garlic) and starts on a tap; then arrows mark the two halves until
  each was used well three times. In that first round the last clove cannot be lost.
- A call or another app holds the night until a tap.

The bots (`check_dawn.gd`): a steady hand always reaches the top rank, a middling one sees the dawn nearly
every night and the top rank in about half of them, a poor one falls in the first or second round, and
drumming with one or both thumbs without looking earns less than a third of a middling night.

## In the club

`club.gd` starts a night from black at the end of `enter()`, so it follows straight on from the door
scene. After it the player is on the floor of the old room (TAŃCZ, PATIO, WYJDŹ) with a DO ŚWITU button.

## Look

- 216 rows, one pixel size, the project's pixel style v1. People, DJ, bat and hall are drawn by Codex
  image generation (F's look A) and forced onto the grid by `tools/dawn_art_sheets.py`: one palette a
  character, the commonest colour of each cell. The source pictures and prompts are in the project's
  files, `smola-dawn/source`. The sun's shutter, the skies, the arc of the blade and the ashes are code.
- **Three places, the real club's** (F's own photos of the hall and the patio, reference only): round 1 the
  hall in cyan light under its black panels, round 2 the patio with its trusses, lit trees, deckchairs,
  mirror ball and bar hut, round 3 the hall in red with the foil ducts and hot tubes. They change behind
  a wipe while the sun is still in. The iron sun is ours.
- **The dancers** have one real move each, eight steps over two beats: the stomp, the two-step with
  elbows, the running man, the arm waves, hakken, the fist pump. At the drop everybody jumps. They wear
  plain black, like the people at the door (F, 24 Dec: classic hard techno, no punks); only the vampires
  are dressed up.
- Words stand on a dark plate in the ceiling, so the sun, the DJ and the fight stay clear.

## Budget

At most 1,500 draws a frame (a whole night: 439 at most), two sheets of about 1 M pixels, loaded only while
a night is on; the city's 3D is off.

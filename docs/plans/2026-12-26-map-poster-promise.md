# The map's posters say what START does: build plan

26 December 2026. Second of the five steps F approved ("okay implement with codex/claude"); the first is `2026-12-26-kebabulo-on-the-receipt.md`.
Reading taken: words on the three posters that exist and what START does; the layout F picked (one big poster, two small ones, faces on the map), the choice of
missions and their order stay.

**Goal:** the poster promises what comes, and START gives exactly that.
**Measure:** `activity_start` within 120 s of `play_now` `shown`; before the posters 12 of 24 players who opened the map (build 23). The posters
themselves first go out with build 24, so that build is the "before" for this step. Small numbers: a hint.

## What the player meets

1. Kebabulo's big poster, while his helicopter can be lent: **"Borrow a helicopter or drive · 5 min"** / "Pożycz śmigłowiec albo jedź · 5 min", not "Kebabulo · car · 5 min".
   His face is on it, so his name gives way. When it can't be lent: as before. Small, it says "Heli · 5 min".
2. The small posters: how it is played, in one short word, and how long: **"Race · 1 min"**, "Game · 3 min". The metres stay on the big one: START puts the car there, and the face on the map shows the place.
3. START on Kebabulo's poster: the map closes and the **FLY / DRIVE card is up at once**, no ringing phone. The same for every friend who is asked by phone
   (Bartek, Pyza, Halina): their offer card. Left unanswered, a story friend still calls back after 90 s.
4. His job left in the middle (QUIT, or the app closed): the button says **CONTINUE** / "KONTYNUUJ" and the line who waits ("Kemal's is waiting for your order", then
   "Kebabulo is waiting for you"), for 5 min is the whole job's length. It goes on from its saved stage, or asks FLY / DRIVE again while the way to Kemal's is ahead. The advance is never paid twice.
5. QUESTS' "CALL KEBABULO" still rings: that button says call.

## How

- `main.gd` `_fill_map_list` gives the fact `opening` (`tajny_klient.gd` `poster_facts`: the loan by `lends_heli()`, the saved stage); `quest_book.gd` puts it on chapter 1's row.
- `play_now.gd` `parts` (big), `brief` (small) and `start_word` are the only places that make the words; `play_now_panel.gd` draws them.
- `play_start.gd` → `story_quests.gd` `play_now(id, resume)`: the offer without a ring (source `play_now`), `tajny_klient.gd` `go_on` for CONTINUE, a chosen replay as before.
- `activity.gd` `offer_step`: an offer opened by START counts as the ring it replaced, so the call back is armed.
- Stats: no new event. The measure is `play_now` how=start, then `activity_start`; `offer_decision` with source `play_now` tells START from a call.

## Checks

`check_quest_book` (his four states, every kind's words), `check_hud` (every line and CONTINUE fit, PL and EN, all sizes), `check_tajny` (START, unanswered, quit and CONTINUE at both stages, a chase),
`check_offer_pairs` (every START on the real map). Then the game from the title with touches and the break-it list.

## What the critique changed (an Opus critic, same day)

- CONTINUE is for chapter 1 only: the later chapters start from their first stage again and resume by themselves two seconds after a launch, so the word would have been a new false promise.
- The first draft lost Kebabulo's call back when the FLY / DRIVE card went unanswered.
- "Mini-game · 3 min" did not fit a small poster; short words, and the minutes are never dropped.
- His poster, when small, would have said "Car · 5 min" again.
- Not so for a street rival: START makes Janusz wait in a ring 120 to 280 m away, and the race starts there.

## Not here

New pictures, new pop-ups, the order of missions, side jobs (none of them can be taken up again).

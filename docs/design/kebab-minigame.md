# Kebabulo's MLASK at the counter: the 2D kebab stand in his review (built 2026-12-04)

F's TODO (memory: "kebab minigame"; BACKLOG "kebab mini-game", readings 1 and 2): Kebabulo's
**MLASK** review gets the kebab mini-game, so his grade follows how well the player did. The game
exists: `kebab_stand.gd` (rules) and `kebab_stand_ui.gd` (view), built for Tajny klient's opening
at KEBAB U KEMALA, "the one owner of the kebab mini-game". This wires MLASK to it; no second game.
(Opus planned, Fable critiqued, Opus built; this page is the cut after the critique.)

## 1. Before

`trend_job.gd` MLASK: Kebabulo's van → stop 1.5 s at a new place's queue → drive back warm (5 min)
→ review card with a **random** grade 7.5-9.5 (cold: 3) → the sticker leg. Pay `ml_pay` (by road,
PT-77): base, a 15 zł tip and 15 respect when warm and on time. That MLASK is unchanged.

## 2. The kebab MLASK

The new places are not kebab shops, so the kebab one is at **KEBAB U KEMALA** (Kemal's own stand,
the `kemal` row of data/kebab_stand.json; no new row). It comes once Tajny klient is done (the
save's `keep` `kemal_mlask`): every 2nd request (`ML_KEBAB_EVERY`). MLASK repeats every ~5 min, so
the counter stays short (about 15 s, every pick one tap).

1. **The wish.** At the offer Kebabulo names a dish (W BUŁCE, TORTILLA, BOX, XXL) and a sauce
   (CZOSNKOWY, MIESZANY, OSTRY), rolled per order from the stand's menu: "Weź mi kebaba: BOX ·
   CZOSNKOWY. I ma być ciepłe!". The pickup status line repeats it while the car is far off.
2. **The counter.** The 1.5 s stop at Kemal's queue opens the 2D stand straight away (no WEJDŹ
   card). The world is held by `KebabStandUi.hold_world` (one copy, Tajny's run uses it too): the
   city's 3D off, the car still, the HUD away. No "Dla kogo?". His wish is a paper ticket top left
   (`KEBABULO CHCE:`), under the chips, clear of the board (check: `TICKET_MAX`).
3. **His tab.** BLIP says KEBABULO PŁACI and charges nothing; Kemal's lines `hello_back`,
   `pay_tab`, `paid_tab`. The tip jar works as in Tajny.
4. **Back to the van**, the clock from WYJDŹ.
5. **The review** (`trend_job.gd ml_grade`, pure, checked):
   - 7.0, + 1.0 his dish, + 0.5 his sauce,
   - + up to 1.0 heat: full up to the par time (`ml_par`: 20 s + the road at 9 m/s, at most 240 s),
     none at 300 s, linear between,
   - pour: good 0, dry − 0.6, jacket − 0.3,
   - rounded to 0.1, clamped 6.0-9.5; **10** for his dish and sauce, a good pour, in par time;
     over 300 s cold, 3.
   - The roast line (`ml_roast`, dialogue.json `mrozulo_review` tags `wrong_dish`, `wrong_sauce`,
     `cooling`, `dry`, `jacket`, `perfect`, `kebab_good`, `cold`) is about what cost most; the card
     says what he wanted and what he got.
6. **Pay:** `ml_pay` with the grade: the 15 zł tip only from 8.5 up. No sticker leg (Kemal has his
   since Tajny). Respect as before.

Every end of the run (done, ✕, a timeout, a drop) goes through `_ended`, which takes the stand down
and lets the world go (`_close_counter`).

## 3. Skip, accessibility, tests

- DOSTĘP auto-pour already pours to the middle of the green (`Access.auto_pour`).
- The autopilot plays the stand and picks the wish (`kebab_stand.gd auto_play`).
- `--mlask-kebab` makes every request the kebab one; `--trend-job=6 --mlask-kebab --autopilot`
  plays it.
- Checks: `check_trend_job` part H (grades, roasts, the tip rule, a full run to the review with and
  without the wish, a drop at the counter, which request is the kebab one); `check_kebab_stand`
  (Kebabulo's order, the new words, the ticket and BLIP widths); `check_tajny` unchanged.
- The stand is landscape only (the game is sensor-landscape), so no portrait layout.

## 4. Owners (docs/architecture/extending.md)

- The game: `kebab_stand.gd` / `kebab_stand_ui.gd` (`for_kebabulo`, `ticket`, the `wish` on
  `open`, the shared `hold_world`). The run: `trend_job.gd` (MLASK's activity). Words:
  dialogue.json. Flag: dev_flags.gd. No new script, no saved value.
- Beehave / Dialogue Manager: not used (no NPC behaviour; line bags).
- The Tapczan crawl's kebab leg (reading 1) is a later PR on the same stand.

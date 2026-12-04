# The Craft Route's last stop: a kebab "na ostro" at Kemal's (built 2026-12-04)

F's TODO "kebab minigame", reading 1 (BACKLOG "extend the Tapczan quest ... drive to a kebab place
and there a 2D kebab, 'na ostro'"). Reading 2 (Kebabulo's MLASK) is done in
docs/design/kebab-minigame.md on the same stand. This plan puts that one stand at the end of the bar
crawl's Craft Route (`bar_crawl.gd` "kraftowa": THE TAPCZAN → KRAFTOWNIA → MACKI I KUFLE). No second
game: `kebab_stand.gd` / `kebab_stand_ui.gd` stay the one owner. (Opus plans, Fable critiques, Opus
builds.)

## 1. Today

The crawl: pick the group up, three bars, a stay at the first two, the night ends at the third. Pay
`pay_for`: 35 zł a bar, a tip by mood (up to 60), 40 on time; respect per bar and +20 when the mood
is 70+. The mood drops with knocks, hard stops and leaving the kerb.

## 2. The kebab leg (Craft Route only; built after Fable's critique)

1. **The ask.** At the third bar the bars are made (and in time, locked there): the group does not
   stay, it comes straight out shouting for a kebab (a new `kebab` line per group in
   data/bar_crawl.json). The route's `kebab` stop is KEBAB U KEMALA (`Storefronts.HYPE`
   "kemal_kebab", by Plac Zawiszy), about 0.9 km on. The offer card says "Potem kebab u Kemala!".
2. **Its own clock.** The offer's clock is the bars' as before; the kebab leg gets `leg_time` of its
   own distance when they come out, so the kebab cannot lend time to the bars or take bars away.
3. **The order**, rolled per night (`kebab_order`): a dish of the menu and OSTRY ("na ostro") 70% of
   nights, else another sauce. Shouted in the car, pinned as the ticket ("EKIPA CHCE:").
4. **The counter.** The stop at Kemal's kerb opens the 2D stand, the world held (the stand's own
   `hold` / `release`), the bubbles cleared. No "Dla kogo?". BLIP says "EKIPA PŁACI" and charges the
   player nothing. The crawl's clock and tick stop while it is up (Stage.COUNTER).
5. **The pay** at WYJDŹ (`kebab_pay`, pure, checked), on top of the bars' pay and outside the capped
   mood: 15 zł their dish, 10 zł their sauce, pour good + 5 / dry − 5 / jacket − 10, never under 0;
   + 10 respect for the exact one well poured. The result card's quote is the group's `kebab_good`
   (exact and well poured) or `kebab_bad` line, and the pay line names the kebab's złoty.
6. **Late.** Out of its clock on the kebab leg: the night ends made (bars, tip, on-time bonus) with
   "Kemal już zamknął. Kebab jutro." and no kebab pay.
7. Any end with the stand up (✕ by key or pad, the director) goes through `_ended`, which takes the
   stand down and lets the world go.

## 3. The stand's side

- `for_kebabulo(dish, sauce)` is now `for_order(dish, sauce, who)`: `who` "crew" picks the ticket
  head, the BLIP words and Kemal's lines (`*_crew` tags in dialogue.json `kebab_stand`).
- `open(id, who, wish, payer)` passes it on.
- One copy of the owner's wiring on the view (`wire`: autopilot, auto-pour, log, the wallet's tip
  jar, the HUD's cues; `hold` / `release`: the world held once, let go once). Tajny's run, the MLASK
  and the crawl all call it (the critique found three hand-made copies).

## 4. Skip, accessibility, tests

- DOSTĘP auto-pour works as everywhere; the autopilot picks the order.
- `--crawl-route=kraftowa --crawl-call --autopilot` plays the whole night with the kebab.
- Checks: `check_bar_crawl` (the kebab stop on the map, every group's kebab lines, `kebab_pay` and
  `kebab_order`, a full night with the real stand twice (exact, wrong dish), late on the kebab
  leg, ✕ at the counter); `check_kebab_stand` (the crew's order, words and widths). `check_tajny`,
  `check_trend_job` pass unchanged.

## 5. Owners

- The game: kebab_stand.gd / kebab_stand_ui.gd. The run: bar_crawl.gd (the crawl's activity). Words:
  data/bar_crawl.json (the group's lines) and dialogue.json `kebab_stand` (Kemal's). No new script,
  no saved value, main.gd untouched.
- Beehave / Dialogue Manager: not used (no NPC behaviour; line tables).

## 6. Parked (defaults built)

- Which kebab place: Kemal's (the game's kebab stand; BACKLOG named Kebab Zagłębie as a candidate).
- The tipsy drive (`tipsy.gd`) is the player's own pint at THE TAPCZAN's door, not the crawl's: the
  crawl does not change it.

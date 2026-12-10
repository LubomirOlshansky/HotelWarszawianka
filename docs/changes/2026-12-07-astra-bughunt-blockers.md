- A chapter's reward can no longer be paid twice when the game closes on its result card, and a won boat race or drag stays gold.
- Android's Back button no longer freezes the game at Kemal's counter or during padel.
- The full map no longer freezes the game when you open it again after switching between Polish and English.
- Kebabulo's first mission can be started from STORY on older saves where it never rang.

## Backlog
- fixed: Astra bug hunt 2026-12-07 (doc https://claude.ai/artifact/QcKusLUJAERAmGJnajCikX, raw in project files astra-bughunt-2026-12-07/) S1-1: padel, TESŁO and Smoła paid and saved before their result card but marked the chapter done and dropped the run mark only when it closed; closing the app on the card resumed the chapter and paid it again. Activity `bank_result` writes the result and drops the mark right after the payout (check_activity)
- fixed: S2-1: a won boat race or drag closed on its card reloaded as silver (`settle_old` writes only done); both now bank gold at the payout
- fixed: S1-2: Android Back (and Esc) opened the settings card on a hidden HUD (Kemal's counter, padel, chair race, drift stadium, Fotka) and paused the game behind it; `_open_settings` refuses while the HUD is hidden (check_pause A2, B8)
- fixed: S1-3: after a language switch the full map kept its freed clock buttons; the next opening stopped on one with the game already paused (check_game_time)
- fixed: S1-4: Tajny's "fresh save" rule needed 0 zł and no rival while STORY counted chapter 1 open on any save without a job, so a pre-#1335 save with First Steps or mermaid money never got Kebabulo and its STORY button did nothing; Tajny now uses STORY's rule (check_tajny)
- fixed: S2-6: STORY's chapter 1 button started Kebabulo over a running mission; it now waits behind the same gate as the other chapters
- found: S2-2 boat REMATCH quit with ✕ loses the first result's gold until relaunch (boat_race.gd:657-661)
- found: S2-3 kebab night bonus and the Leżak round-up never fire: `tod.mode == 2` is never true under the game clock (jobs.gd:1756, roundup_job.gd:208; use `is_night()`)
- found: S2-4 a drag false start or off-strip run then KONIEC pays the full pot and finishes chapter 4 silver (street_meet.gd:2753, 2879-2888)
- found: S2-5 arriving late to Kuba's DESKA call finishes padel silver with no match (trend_job.gd:1718-1744)
- found: S2-7 Szymek's boat chapter started while flying: no way to land (boat_race.gd:531-533; add flying to the start gate)
- found: S2-8 Classic arrows steer the boat at ~36 %: `controls.release()` every boat frame (main.gd:6393-6403)
- found: S2-9 a fresh install shows CONTINUE on its first title (`tajny_owed` counts as progress; wallet.gd:562)
- found: S2-10 Zając egg E29 can't be earned: Kolka moves by game hours at 30x (city_life.gd:865)
- found: S3-1..S3-38 and the S4 group in the doc above (Continue under a flyover lands on the deck, ✕ right after a pong or DJ win, no controller path in the phone, counter and padel, Auto quality judges once per process, streamer timing arrays grow forever, and the rest)

## Decisions
- none: bug fixes inside existing owners (Activity's result, main's settings card, the map's rebuild, Tajny's due rule now reads story_arc's); no new owner, pattern or default

- The kebab night bonus now pays at night, and the Leżak scooter round-up opens after dark.
- Kuba's padel chapter and Darek's night meet stay open when you didn't really play them (a late arrival, a false start).
- Boat steering with the arrow keys reaches full lock, and Szymek's boat chapter can be started from the helicopter.
- A fresh install opens on TAP TO DRIVE, not CONTINUE.
- The Wednesday running club runs at a running pace again, so the Zając egg can be earned.

## Backlog
- fixed: Astra bug hunt 2026-12-07 (https://claude.ai/artifact/QcKusLUJAERAmGJnajCikX) S2-3: `tod.mode == 2` is never true under the game clock; jobs and the round-up use `is_night()` (check_job_play, check_side_jobs, check_night_sync)
- fixed: S2-4: a false start or off-strip run then KONIEC paid the full pot and finished chapter 4 silver; a void run now leaves the chapter's last real result and pays only a real loss's halved pot (check_street_meet)
- fixed: S2-5: a late arrival to Kuba's DESKA call finished padel silver with no match; now no result, Kuba calls again (check_trend_job)
- fixed: S2-7: Szymek's boat chapter taken in the helicopter could not land; the race lets the helicopter land on the way to the pontoon (check_boat_race)
- fixed: S2-8: `controls.release()` ran every boat frame and held Classic arrows at ~36 % lock; it runs on boarding and leaving only (check_boat_race)
- fixed: S2-9: the owed-Tajny and opening marks counted as progress, so a fresh install showed CONTINUE (check_tajny)
- fixed: S2-10: Kolka moved by game hours at 30x (90 m per real second) so E29 could not be earned; the game clock schedules the start, the club runs in real seconds (check_city_life)
- fixed: S2-2: REWANŻ then ✕ no longer loses the boat gold (fixed by #1428's bank; regression fact added in check_boat_race)

## Decisions
- none: bug fixes inside existing owners (jobs, roundup_job, street_meet, trend_job, boat_race, main's boat input, wallet's progress rule, city_life's Kolka); no new owner or pattern

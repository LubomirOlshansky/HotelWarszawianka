# Seasons: switching winter and summer (plan, waits on F)

F, 2026-12-14: "we should also think through how we switch winter and summer, and seasonal things
like whether the summer café gardens are there or not". Plan only; nothing is built until F says go.
Research: docs/research/2026-12-14-seasons.md. Builds on docs/design/trees-and-seasons.md (Fable,
15 Nov: trees, ground, winter looks) and docs/design/seasons-promo.md (S0). Shared doc for F:
https://claude.ai/artifact/81GHdYYj3c1Vw6fWK6GJhL

## Decisions (defaults)

1. The real date in Warsaw picks the season (Auto); a setting "Pora roku / Season" pins Lato or Zima
   (Jesień, Wiosna later).
2. Snow is its own switch: about half the winter days start white by the date; "Śnieg / Snow" Auto,
   Zawsze, Nigdy. Roads stay clear with slush at the kerbs; pavements, roofs, parks and parked cars go
   white. Driving on snow (`weather.snow`, #1524) only on snow days; races stay dry.
3. Christmas is a dated window on winter: 1 December to end of February (F's Old Town rule).
4. Switches are live (shader values, shown or hidden sets), with a short fade.
5. Shots, reels and the bench pin a date by flag.

## Owners

- `season.gd` (new, pure static): `Season.at(date, setting)`; replaces the inside of
  `main.gd _crowd_calendar`, so every reader takes one calendar. `check_season`.
- Settings in `settings.gd` + `settings_panel.gd` (saved value: audit).
- Shader values `tree_season`, `snow_cover`, `ground_season` written by `time_of_day.gd`.
- Seasonal sets: pieces tagged `summer`, `winter`, `xmas` pour into their own mesh per sector per tag
  (both city paths; prebuilt sectors save them). `season_sets.gd` shows or hides them and switches
  their colliders and crowd seats. Hidden costs no draw call. `check_season_sets` builds four dates
  on the runtime path and the phone map.
- Plac Zamkowy's café gardens come back as a summer set; #1537's Christmas sites, the Jarmark,
  Wiecha and the Zamkowy tree become the `xmas` set (answers `docs/questions/2026-12-05-choinka-season.md`).

## Phone cost

Calendar, values, trees, ground: +0 draws. Snow cover: +0 draws, a few math ops; `building.gdshader`
must stay under the Adreno 6xx limit (505), else Adreno 6xx gets no roof snow. Snowfall costs what
rain costs, never both. Summer and winter sets: +1 draw per sector that has one, only in season.
Targets against build 21 (14 Dec, avg / 1 % low): iPhone 11 60 / 41.8, A56 57.3 / 31.2, Nothing
26.6 / 8.2; a snowy day within 2 fps of a dry one.

## Phases (agent-days)

| # | Phase | Days | Model |
| --- | --- | --- | --- |
| 1 | Season core: `season.gd`, one calendar, settings, flags | 1.5 | Opus |
| 2 | Seasonal sets on both paths, Zamkowy gardens + Christmas as pilot | 2 | Opus |
| 3 | Snow look on main from the reel branches, phone bench | 2.5 | Opus |
| 4 | Summer life: tag every café garden, leżak, cart, beach bar; river and fountain by season | 2.5 | Sonnet + Opus |
| 5 | Trees and ground by season (Fable's T4, S2) | 1 | Opus |
| 6 | Festive December tram, coat and summer palettes | 1 | Sonnet |
| 7 | Radio and dialogue lines by season | 0.5 | Sonnet |

Core (1-3) about 6 days; all about 11. A Codex Sol critique comes before phase 1.

## Questions for F (defaults above)

Q1 date + setting; Q2 summer and winter first; Q3 snow on about half the winter days; Q4 Christmas
Dec-Feb; Q5 mild snow driving; Q6 store shots summer; Q7 live switch.

Film rig of the boar reel series "Warsaw locals" (F, 2026-12-26), outside the game's code. `run.sh OUT W H QUALITY SHOTS.json LOOK...` films a shot list with
`fly.gd`; `cut.py` joins the pictures on the beat. Old Town: `old.json` with `--game-clock --clock=11:00 --date=20261229 --season=winter --winter-cover=0.6`;
other places: `winter.json` (11:40), `summer.json` (`--clock=16:30 --date=20260620 --season=summer`). Apply `film-lens-bias.patch` for the run only.
Krakowskie by day: `day_a.json` and `day_b.json` (12:20, the bus stop at ultra), `day_c.json` (the rink, 11:00), cut with `krakDay`; the evening version is
`krak2.json` and `rink.json`. Old Town by day, no bus: `old_day.json` (12:20) and `day_c.json`'s rink. All with `--traffic=none --sectors=all`. The bus is `city_bus.gd`
(an ordinary 12 m city bus, line 180; `AW_BUS=ogorek` for the old one); `"skates": 1` puts ice skates on the family. Sounds and drafts are in the project files, `boar-series/`. From Ultra up the people are the detailed ones; below that they are boxes.

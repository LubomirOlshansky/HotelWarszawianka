# The modelling queue: one file a row

Each row of the modelling queue (rows 1-102, towers T, paused rebuilds A, named landmarks B, main
streets C) and of the ranked next-100 list (3 Dec 2026) is one file here, so two lanes that mark
their own rows never touch the same file (audit, 2026-12-03). `tools/model_tracker.py` reads them all.

- `queue-001.md` ... `queue-102.md`, `queue-T001.md`, `queue-A001.md`, `queue-B001.md`, `queue-C001.md`, `queue-N001.md` (the north-east area, 4 Dec)
- `next-001.md` ... `next-100.md`

The format: a `# Name` line, then `key: value` lines. Queue rows: `source`, `section`, `lane` (C Codex,
G Gemini), `district`, `now` (the state: `generic`, `built, #1261 merged`, `parked ...`, `SKIPPED ...`),
`claim` (who is building it), `notes`, and optionally `priority` (P1-P4) and `x`, `z` (game metres, for a place the map does not name yet). Next-100 rows: `source`, `why`, `where`, `also`, `x`, `z`.
A lane that starts a row writes `claim:`; when its PR merges, the row's `now:` says `built, #N`.
To tie a row to a site whose name the tracker can't match, write the key in backticks in `notes:`.
A new row is a new file with the next free number.

What follows is the queue's background as it stood on 2026-12-03 (moved from the project files).

F, 27 Nov 11:18: start with the buildings that have no model at all, don't re-do the ones that
already have their own. Each row below was checked in the code (game/scripts) and on the map
(centrum.json). **generic** = only the city's LoD2/OSM box, at most a colour skin. **missing** = not
in the game at all. Inside that, the order still weighs importance to players against the least alive
districts (Praga 1%, South Centre 8%, Ujazdów/Łazienki 8%, Wola 12% of building area modelled).
**C** is Codex (this thread), **G** is Gemini (Kino Muranów thread, after #1142).

> **Old Town lane (28 Nov 16:30 UTC, thread "Fix Old Town roofs and facades from 3D tiles")**: the walled Old Town (Rynek, Piwna, Świętojańska, Kanonia, Jezuicka, Krzywe Koło, Nowomiejska, Podwale houses) and the New Town (Freta, Rynek Nowego Miasta) roofs and fronts belong to that thread. C and G: skip rows 33, 89 and B15 and any other house inside the walls or on Freta/Nowe Miasto. Plac Zamkowy, the castle, St Anne's stay with their own thread.

> **Intraco tower (Stawki 2) is G, priority (F, 28 Nov 16:26 UTC)**: the 1975 office tower "Intraco" with its podium, built in the Gemini lane thread. Row 51 (Vizja Park + Intraco Prime, the low new building beside it) stays C.

> **Stadiums lane (28 Nov 18:15 UTC, thread "Rebuild Legia stadium from 3D tiles")**: Stadion Leguminy (Legia, site `legia`, Łazienkowska) is rebuilt from 3D Tiles in that thread, then Stadion Narodowy (F asked, keep the drift bowl scene working). DONE: Legia #1181 and Narodowy #1191 merged (28-29 Nov). Both free for other lanes; phone bench at both owed before a store build.

> **MDM / Plac Konstytucji (3 Dec 12:55 UTC, thread "Rebuild MDM from the lost spec")**: site `mdm`, the whole ring round Plac Konstytucji (blocks, arcades, candelabras) is rebuilt in that thread from the 26 Nov spec. C and G: skip every MDM block on Plac Konstytucji and Marszałkowska between Waryńskiego and Piękna.

## Part 1: the 100 with no model of their own (build these first)

Rows 37-100 group neighbours into one build where they share a block. Each was checked by name and by position against game/scripts.

## Part 2: already has a model of its own (re-do only with F's ok)

Tower styled models (TOWERS in landmarks.gd): Mennica Legacy, Q22, Rondo 1, Cosmopolitan, WFC,
Skyliner, InterContinental, WTT, Warsaw Unit, Oxford Tower (Chałubińskiego 8), Ilmet, Widok +
Spektrum, Platinum A/B + Babka, Westin + Hilton, PZU, Generation Park Y. Built models: Tower 75
(_build_tower75), Sheraton, Muzeum Chopina in Zamek Ostrogskich (powisle.gd), Stacja Filtrów's
water tower, Sąd Najwyższy's colonnade (on its LoD2 mass), the NBP branch, and the churches Katedra
Polowa, św. Jacka, św. Antoniego, św. Augustyna, Piotra i Pawła, MB Zwycięskiej (Kamionek), MB
Częstochowskiej (Skaryszewska). Warsaw Spire stays as a shape fix only (F).

Left out, F says they already look good: Hala Mirowska, Teatr Wielki, Teatr Narodowy, Most
Świętokrzyski, the Presidential Palace, Pałac Błękitny.

## The sparse districts: what has nothing

- **Ujazdów / Łazienki (the embassy district)**: about 66 named buildings with no model, almost all
  small 19th-century villas and town houses on al. Ujazdowskie, Matejki, Wiejska and Piękna (rows 10,
  18, 30, 36), plus Dom Poselski, Polskie Radio, and three monuments that are not in the game at all
  (Witos, Sikorski, Państwa Podziemnego). The embassies themselves sit in those villas.
- **Praga**: about 61, the big ones Teatr Powszechny, Targowa 33A, Centrum Praha, Manufaktura Praska,
  DOSIR, the Okrzei towers.
- **South Centre**: about 68, mostly the Politechnika campus (Chemia, ITC, Elektronika, Fizyka,
  Architektura) and the medical buildings on Chałubińskiego, plus NIK.
- **Wola**: about 71, the office towers round Rondo Daszyńskiego (Oxygen, City Gate, Meridian,
  Crown, Wola Center, V Tower, Generation Park X/Z, Unique), Sąd Okręgowy, Sienna/Prosta offices.

After these: the rest of OTHER-BUILDINGS-TO-REBUILD (Part 2 by size, then Part 1 street by street),
Sejm + Senat, Plac Zbawiciela church, Elektrownia Powiśle, Norblin, the embassy district, and the
smaller ones dropped from the first draft (Muzeum Karykatury, Pałac Blanka, Dom Pod Królami, Pałac
Teppera, św. Ducha, św. Marcina, Pomnik Sapera).

## Taken by the facade-recipe thread (F, 28 Nov 15:34): not for lanes C or G

"Make building facades recognisable within budget" thread models these four itself, with the new
lean kit parts: **Babka Tower** (site `babka`, with its podium blocks), **Słomińskiego 5/7** (the
residential towers and blocks north of Gdański Business Center, game x -2200..-2030, z -2580..-2480),
**Gdański Business Center** (site `gbc`), **Apartamenty Murano / Pokorna 2** (site `pokorna2` and
its neighbours, x -2250..-2110, z -2270..-2180). Files: `landmarks/skyline.gd` (babka, gbc) and
`landmarks/muranow.gd` (pokorna2): tell that thread before editing those functions.

New rule for every build from 28 Nov (lands with that thread's kit PR): docs/design/facade-kit.md
section 9 (the recognisable-facade recipe), the lean parts `kit_casement(s)`, `kit_rhythm`, `kit_flat`,
`kit_shade`, `kit_balcony_run`, `kit_loggia`, and the facade sheet `tools/closeups.sh KEY` in every PR.

---

# Background: how the lanes work

F, 27 Nov 2026: the Mac is unavailable all weekend. Modelling goes on in the cloud, within the limits of
two tools in parallel:

## Rules for every item (same as All Saints / Krakowskie)

1. The owner thread (or the lane host, if none) renders 3D Tiles refs and writes a **whole-model v2 spec**:
   "v2 changes", a parts table, colours, `kit_window` styles, budget. `check_spec` OK.
2. The lane host writes the brief from the template: facade-kit parts only (`check_facade_kit`),
   walls `M_STONE`/`M_MONUMENT`, existing materials only, no git, the per-site mesh check, `check_sites`,
   turntable, `refs_compare`.
3. Claude reviews the turntable against the refs; at most one fix round on the tool.
4. PR with the change note; **audit GO + green `gate`**, then merge.
5. One build per tool at a time. Two lanes never edit the same `.gd` file at once (e.g. two churches
   in `churches.gd`): such items alternate.
6. **Mac-only, parked until F is back:** video renders and reels, phone benches (iPhone, A56, Nothing),
   Autopilot runs. The re-bake chain and the `--prebuilt` look run in the cloud.
7. Google 3D Tiles and Street View images stay in each working copy's `refs/`, never in project files.
8. **NIGHT AND HOURS (29 Nov, night build plan Part A)**: every new or touched spec has a "Night and
   hours" section (`check_spec.py` S6: night photo or "no night photo (why)", family, profile, light
   elements table, "By day and in rain"). Every brief carries the NIGHT paragraph of the
   model-from-photos skill, section 6a, beside SHAPE FIRST. The PR shows the closeups' dusk and night rows.

## T. Towers first (F, 27 Nov 11:04)

F: the towers come first, starting with Unique Tower and then the other high-rises, weakest first.
"Now" is the current triangle budget on main. A key of "—" means there is no model yet: the tower
is still a LoD2 or OSM mass.

Varso, Złote Tarasy and LIM/Marriott already have photo rebuilds of 4-9k triangles. They're left out
unless F asks.

## A. The other paused rebuilds (after the towers)

## B. Named landmarks from OTHER-BUILDINGS-TO-REBUILD Part 2, by importance

Importance = seen on the first-hour route or from the main avenues, then size.

## C. Main streets from Part 1, one street block a build

Each build is one block of the street (4-8 buildings), the same way the Krakowskie thread did the
tenements. In the file's order: the main streets first.

## Done, re-do only with F's ok

## Pace

About 30 builds a week across both lanes (C ~10, G ~20). That covers the towers (T) this weekend and early next week, then A, then B1-B20, and then C street by street. When the Codex weekly cap runs out before
Dec 1 23:20 Warsaw, the lane host asks F before using the Dec 1 reset.

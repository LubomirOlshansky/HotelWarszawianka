# Modelling queue (F, 27 Nov, v2: buildings with no model of their own first)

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

| # | Building | Lane | District | Now | Claim |
| --- | --- | --- | --- | --- | --- |
| 1 | Unique Tower (Grzybowska, Browary) | C | Wola | generic, unnamed box; Codex build starting |  |
| 2 | Generation Park X + Z (Y already has its own) | G | Wola | generic |  |
| 3 | Teatr Powszechny | C | Praga | generic |  |
| 4 | Centrum Praha + Pasaż Targowa 33A | G | Praga | generic |  |
| 5 | Pałac Mostowskich | C | Muranów | generic |  |
| 6 | Polskie Radio (Myśliwiecka) | G | Ujazdów | generic |  |
| 7 | Sąd Okręgowy (al. Solidarności) | C | Wola | generic |  |
| 8 | Dom Poselski + Stary Dom Poselski | G | Ujazdów | generic |  |
| 9 | Oxygen + City Gate + Meridian (Rondo Daszyńskiego) | C | Wola | generic |  |
| 10 | Embassy row 1, al. Ujazdowskie: Pałacyk Rembielińskiego, Willa Raua, Pałacyk Dziewulskich, Pałac pod Karczochem | G | Ujazdów | generic |  |
| 11 | Hotel Saski (Plac Bankowy) | C | Muranów | generic |  |
| 12 | Pałac Prymasowski | G | Old Town | generic |  |
| 13 | Najwyższa Izba Kontroli | C | South Centre | generic |  |
| 14 | Pałac Jabłonowskich | G | Old Town | generic |  |
| 15 | Crown Tower + Crown Square + Crown Point | C | Wola | generic |  |
| 16 | Politechnika: Gmach Chemii + Instytut Techniki Cieplnej | G | South Centre | generic |  |
| 17 | Muzeum Niepodległości | C | Muranów | generic |  |
| 18 | Embassy row 2: Pałacyk Wielopolskich, Pałacyk Leszczyńskich + Ambasada Węgier, Kamienica Szelechowa, Ministerstwo Sprawiedliwości | G | Ujazdów | generic |  |
| 19 | Wola Center + V Tower | C | Wola | generic |  |
| 20 | Pałac Biskupów Krakowskich | G | Old Town | generic |  |
| 21 | Pomnik Państwa Podziemnego i AK | C | Ujazdów | missing |  |
| 22 | Archiwum Główne Akt Dawnych (Pałac Raczyńskich) | G | Old Town | generic |  |
| 23 | Muzeum Etnograficzne (Kredytowa) | C | City Centre | generic, unnamed box |  |
| 24 | Pomnik Witosa | G | Ujazdów | missing |  |
| 25 | Pomnik Sikorskiego (al. Ujazdowskie) | C | Ujazdów | SKIPPED 2026-11-29: the Warsaw Sikorski bust is at Belwederska/Turecka 3, 1.7 km south of the map edge; the al. Ujazdowskie/Chopina monument is Rowecki „Grot” (generic statue at -18, 1243), a candidate for a later row |  |
| 26 | Muzeum Wodociągów + stacja ozonowania „Sokrates” (Filtry grounds; the water tower already has its own) | G | South Centre | generic |  |
| 27 | NBP headquarters, Świętokrzyska (the Plac Powstańców branch already has its own) | C | City Centre | generic |  |
| 28 | Praga, Okrzei and Targowa: Manufaktura Praska, Kamienica pod Sowami, Na Okrzei, Rainbow Center | G | Praga | generic |  |
| 29 | Auditorium Maximum UW | C | Royal Route | colour skin only |  |
| 30 | Wiejska row: Kancelaria Senatu, Wolf Nullo, Kamienica Karskich, Kamienica Lindelfelda | G | Ujazdów | generic |  |
| 31 | Sienna Center + Prosta Office Center + Feniks | C | Wola | generic |  |
| 32 | Politechnika campus: Gmach Architektury + Inżynierii Środowiska | G | South Centre | built, #1261 merged | A (Codex), 1 Dec |
| 33 | Muzeum Warszawy + Muzeum Literatury (Rynek north and east sides) | OT lane (skip) | Old Town | Old Town kit fronts, no model of its own |  |
| 34 | Collegium Anatomicum + Medycyna Sądowa (Oczki, Chałubińskiego) | G | South Centre | generic | B: parked 1 Dec, Cesium/Google 3D Tiles 404 in this area (blurry views) |
| 35 | DOSIR „Prawy Brzeg” + Szpital Praski front | C | Praga | generic |  |
| 36 | Embassy row 3, Matejki and Piękna: Kamienica „Krakowiacy i Górale”, Dom Oficerski, Kamienica Breslauera | G | Ujazdów | built, #1261 merged | A (Codex), 1 Dec |
| 37 | Atrium 2 + Mennica Legacy Tower West + Apartamenty Pereca | C | Wola | generic |  |
| 38 | Ministerstwo Funduszy (Wspólna 2/4) | G | Royal Route | generic | B (Codex), DONE #1263 merged 1 Dec |
| 39 | Klif shopping centre (Okopowa) | C | Muranów | generic |  |
| 40 | Narodowe Centrum Sportu + Warszawa Wschodnia station building | G | Praga | built, #1261 merged | A (Codex), 1 Dec |
| 41 | Ministerstwo Aktywów Państwowych (Krucza) | C | City Centre | generic |  |
| 42 | Torwar II | G | Ujazdów | generic | B (Codex), DONE #1263 merged 1 Dec |
| 43 | Atelier Residence + Radisson Collection Hotel (Grzybowska) | C | City Centre | generic |  |
| 44 | Rezydencja Symfonia + Symfonia + Stacja Dializ (Okrzei) | G | Praga | generic |  |
| 45 | Ministerstwo Cyfryzacji (Królewska) | C | City Centre | generic |  |
| 46 | Pałacyk Sikorskiego | G | Wola | generic | B: parked 1 Dec, same 3D Tiles 404 area |
| 47 | Ethos + Nautilus (Plac Trzech Krzyży side) | C | Royal Route | generic |  |
| 48 | Pracownia Sztuk Plastycznych + USC Praga-Północ | G | Praga | generic |  |
| 49 | Kamienica pod Zegarem + Stacja Sanepid + Katolicka Agencja Informacyjna | C | Wola | generic |  |
| 50 | Desa Unicum (Ujazdowskie) | G | Ujazdów | generic | B: phase 1 started 1 Dec, stopped (Codex run cut), free |
| 51 | Vizja Park + Intraco Prime | C | Muranów | generic |  |
| 52 | Mokotowska Square + Stratos + Norway House | G | South Centre | generic |  |
| 53 | Rezydencja Foksal + Restaura Górskiego | C | Royal Route | generic |  |
| 54 | Ibis Styles + Ibis Budget (Wybrzeże Kościuszkowskie) | G | Ujazdów | generic |  |
| 55 | Biuro Rzecznika Praw Obywatelskich (Długa) | C | Muranów | generic |  |
| 56 | Nobu Hotel + Służba Wywiadu Wojskowego (Wilcza, Oczki) | G | South Centre | generic |  |
| 57 | Pałac Teppera-Dückerta + Villa Bogoria (Miodowa, Długa) | C | Muranów | generic |  |
| 58 | Kamienica Bagieńskiego (Sienna) | G | Wola | generic |  |
| 59 | Dom Pod Królami + Pałac Blanka | C | City Centre | generic |  |
| 60 | Kamienica pod Strzelcem + Instytut Pileckiego (Sienna) | G | Wola | generic |  |
| 61 | Kamienica Petyskusa + Reduta Bank Polski + PURO (Plac Teatralny) | C | City Centre | generic |  |
| 62 | Gmach Urzędu Telekomunikacyjnego + Centrum Systemów Telekomunikacyjnych (Nowogrodzka) | G | City Centre | generic |  |
| 63 | Pasaż Saski + Saski Park + Grzybowska Park | C | City Centre | generic |  |
| 64 | Ministerstwo Nauki + Kamienica Zofii Kiersnowskiej (Hoża) | G | City Centre | generic |  |
| 65 | Moxy + Ibis Styles Warszawa City (Rondo Daszyńskiego) | C | Wola | generic |  |
| 66 | Pałac Tyszkiewiczów-Potockich + Kamienica Grodzickiego (Krakowskie) | G | Royal Route | generic |  |
| 67 | Dom Księdza Boduena + Kamienica Rostkowskiego + Kamienica Krongolda | C | Wola | generic |  |
| 68 | Ambasada Włoch + Brain Embassy + Dom Technika (Plac Dąbrowskiego) | G | City Centre | generic |  |
| 69 | Nowa Dziekanka + Dziekanka + Departament Mecenatu | C | Royal Route | generic |  |
| 70 | Biały Pałacyk + Rezydencja Orłowicza | G | Powiśle | generic |  |
| 71 | Telewizja Polska + Naczelny Sąd Administracyjny (Plac Powstańców) | C | City Centre | generic |  |
| 72 | Wydział Elektroniki + Instytut Techniki Budowlanej + Stołówka (Nowowiejska) | G | South Centre | generic |  |
| 73 | Pałac Przezdzieckich + Gmach Biblioteki Ordynacji Krasińskich | C | Powiśle | generic |  |
| 74 | Biuro Bezpieczeństwa Narodowego + Polskie Towarzystwo Higieniczne | G | Royal Route | generic |  |
| 75 | Solec Residence + GfK Polonia | C | Powiśle | generic |  |
| 76 | Kamienica pod Gryfami + Indigo + Pałac Brzozowskich | G | Royal Route | generic |  |
| 77 | Pałac Marii Radziwiłłowej + Sąd Rejonowy (Ogrodowa) | C | Muranów | generic |  |
| 78 | Wojewódzki Sąd Administracyjny + Kamienica Hoserów + Warsaw Corporate Centre | G | City Centre | generic |  |
| 79 | Gmach Elektrotechniki + Gmach Fizyki + Nowa Kreślarnia | C | South Centre | generic |  |
| 80 | Metropoint Office + Pauza Ochota + Polityka (Wola edge) | G | Wola | generic |  |
| 81 | Kamienica Lilpopów + Rezydencja Warecka | C | City Centre | generic |  |
| 82 | Związek Nauczycielstwa Polskiego + Carpathia Office House | G | Powiśle | generic |  |
| 83 | Bankowy Fundusz Gwarancyjny + Dom Spółdzielczości Pracy | C | South Centre | generic |  |
| 84 | Kamienica Muranów + Pasaż Muranów + Pływalnia Foka | G | Muranów | generic |  |
| 85 | Instytut Matematyczny PAN + Wydział Pedagogiczny UW + Biblioteka Publiczna | C | South Centre | generic |  |
| 86 | Wydział Neofilologii + Socjologii + dawne Centrum Informatyczne UW | G | Royal Route | generic |  |
| 87 | Bazar Polna + Polna Corner | C | South Centre | generic |  |
| 88 | Prima Court + Kamienica Mikołaja Szelechowa + Dom Katolicki Roma | G | South Centre | generic |  |
| 89 | Teatr WARSawy + Mazowieckie Centrum Doskonalenia Nauczycieli | OT lane (skip) | Old Town | generic |  |
| 90 | Prokuratura Praga-Północ + Kamienica Różyckiego (Targowa) | G | Praga | generic |  |
| 91 | Gmach Szkoły Biznesu + Kancelaria WUM + Klinika Dermatologiczna | C | South Centre | generic |  |
| 92 | Wydział Dziennikarstwa + Artes Liberales UW | G | Powiśle | generic |  |
| 93 | Miejskie Przedsiębiorstwo Wodociągów (Filtry offices) | C | Wola | generic |  |
| 94 | Gmach Mechaniki + Lotniczy + Nowy Lotniczy + Aerodynamiki | G | South Centre | generic |  |
| 95 | Komuna Warszawa + Muzeum Zoologii PAN | C | South Centre | generic |  |
| 96 | Mazowiecki Instytut Kultury + Kamienica Osnosa | G | City Centre | generic |  |
| 97 | Strzelnica Legia + Wisełka (Łazienkowska) | C | Ujazdów | generic |  |
| 98 | Bursa Salezjańska | G | Powiśle | generic |  |
| 99 | Osiedle Graniczna block | C | City Centre | generic |  |
| 100 | Dom studencki nr 4 + Bursa nr 6 + SP 210 (Muranów) | G | Muranów | generic |  |
| 102 | White office block with the glass barrel vault, Senatorska west of Pałac Jabłonowskich's tower (OSM part at -1041, -1160, LoD2 23-28 m; found 29 Nov) | G | Old Town | generic |  |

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

| Lane | Tool | Model | Host thread | Rough capacity |
| --- | --- | --- | --- | --- |
| **C** | Codex CLI (ChatGPT Plus) | gpt-6.2-sol, effort high | Codex pilot thread (All Saints) | 3-4 builds a 5 h window; weekly cap ~10 builds; Dec 1 reset available (F decides) |
| **G** | Antigravity `agy` (Google AI Pro) | gemini-4-neon-high | Gemini setup thread (Kino Muranów #1142) | ~20 builds a week |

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

| # | Tower | Key now | Now (tris) | Lane | Notes |
| --- | --- | --- | --- | --- | --- |
| T1 | Unique Tower (Grzybowska / Jana Pawła II) | — | — | C | not named on the map: find its outline by the pin first |
| T2 | Generation Park X, Y, Z | — | — | G | X is the 140 m tower; Y and Z are the lower wings, all one build |
| T3 | Mennica Legacy Tower + west building | mennica | 650 | C | |
| T4 | Q22 | q22 | 720 | G | |
| T5 | Rondo 1 | rondo1 | 900 | C | |
| T6 | Cosmopolitan (Twarda) | cosmopolitan | 420 | G | the twisted façade bands |
| T7 | Skyliner | skyliner | 440 | C | keep the KANTOR / SUSHI boards |
| T8 | InterContinental | — | — | G | the open "gate" at the base |
| T9 | Warsaw Unit | unit | 1450 | C | keep the green wall (MODERATO) |
| T10 | Ilmet | ilmet | 400 | G | |
| T11 | Warsaw Trade Tower | wtt | 1900 | C | |
| T12 | Oxford Tower (Chałubińskiego) | — | — | G | not named on the map |
| T13 | Warsaw Financial Center (Emilii Plater) | — | — | C | not named on the map |
| T14 | Tower 75 / PZU | tower75, pzu | 220 / 900 | G | two weak masses, one build |
| T15 | Widok Towers + Spektrum Tower | — | — | C | |
| T16 | Platinum Towers A + B, Crown Tower | — | — | G | Wola and Grzybowska group. **Babka Tower is taken** by the facade-recipe thread (F, 28 Nov), not this row |
| T17 | Hotel towers: Westin, Hilton Warsaw City, Sheraton Grand | sheraton | — | C | Westin's glass lift tube |
| T18 | Warsaw Spire: **shape fix only** (F: "mostly fine, fix its shape") | spire | 6600 | G | a fix round on the current model, not a rebuild |
| T19 | Złota 44 | zlota44 | 2160 | C | only if the sheet still looks weak; it had a pass on 26 Nov |

Varso, Złote Tarasy and LIM/Marriott already have photo rebuilds of 4-9k triangles. They're left out
unless F asks.

## A. The other paused rebuilds (after the towers)

| # | Building | Lane | Owner thread (holds refs) | Notes |
| --- | --- | --- | --- | --- |
| A1 | Sejm + Senat | G | Rebuild Sejm and Senat | sejm.md v1 → v2; no real crests |
| A3 | Plac Zbawiciela church (Najświętszego Zbawiciela) | G | Rebuild Plac Zbawiciela church | zbawiciela.md → v2 |
| A4 | Elektrownia Powiśle | C | Rebuild Elektrownia Powiśle | elektrownia.md → v2 |
| A5 | Norblin | G | Rebuild Warsaw Spire, towers and Norblin | norblin.md → v2 |
| A6 | Embassy district: survey, then embassies | C | (new, lane host) | survey which embassies are on the map and rank them; neutral or parody signs only, no real flags or crests |

## B. Named landmarks from OTHER-BUILDINGS-TO-REBUILD Part 2, by importance

Importance = seen on the first-hour route or from the main avenues, then size.

| # | Row | Building | Lane |
| --- | --- | --- | --- |
| B1 | M001 | Hotel Saski, Plac Bankowy 1 | C |
| B2 | M552 | Sąd Najwyższy (Supreme Court, Plac Krasińskich) | G |
| B3 | M568 | Auditorium Maximum UW (Krakowskie) | C |
| B4 | M690 | Narodowy Bank Polski, Jasna/Świętokrzyska | G |
| B5 | M563 | Klasztor Sióstr Wizytek (convent next to the church) | C |
| B6 | M567 | Radisson Collection, Grzybowska 24 | G |
| B7 | M553 + M561 | Ethos + Centrum Giełdowe (Plac Trzech Krzyży) | C |
| B8 | M551 | Senator, Bielańska 12 | G |
| B9 | M571 + M002 | Saski Crescent + Saski Park (Królewska) | C |
| B10 | M590 | Dom Pod Królami | G |
| B11 | M730 + M727 | Polska Agencja Prasowa (Bracka) + Mała PAST-a | C |
| B12 | M558 | Teatr Powszechny | G |
| B13 | M573 + M564 + M555 | Politechnika: Architektura, Elektrotechnika, Elektronika | C |
| B14 | M673 | Naczelny Sąd Administracyjny, Jasna 6 | G |
| B15 | M795 + M778 | Old Town Market tenements (Baryczkowska, Busserowska) | OT lane (skip) |
| B16 | M570 | Dom Poselski, Senacka 1 | G |
| B17 | M602 | Barceló, Wybrzeże Kościuszkowskie | C |
| B18 | M599 + M601 | Nowa Dziekanka + BBN (Krakowskie) | G |
| B19 | M550 | Klif (Okopowa) | C |
| B20 | M597 | Ambasada Włoch, Plac Dąbrowskiego | G (with A6) |
| … | Part 2 rest | the other ~230 named buildings, in Part 2's order (size) | alternate C / G |

## C. Main streets from Part 1, one street block a build

Each build is one block of the street (4-8 buildings), the same way the Krakowskie thread did the
tenements. In the file's order: the main streets first.

| # | Street | Rows | Builds (est.) | Lanes |
| --- | --- | --- | --- | --- |
| C1 | Marszałkowska | M003-M035 | 5 | alternate C / G |
| C2 | Aleje Jerozolimskie | M036-M076 | 6 | alternate |
| C3 | Świętokrzyska | M077-M092 | 3 | alternate |
| C4 | Krakowskie Przedmieście (the rest) | M093-M123 | 4 | alternate |
| C5 | Chmielna | 26 rows | 4 | alternate |
| C6 | Nowy Świat | 12 rows | 2 | alternate |
| C7 | Aleje Ujazdowskie | 8 rows | 2 | alternate |
| C8 | Senatorska | 22 rows | 3 | alternate |
| C9 | Miodowa | 17 rows | 3 | alternate |
| C10 | Długa | 33 rows | 5 | alternate |
| C11 | Aleja Jana Pawła II | 34 rows | 5 | alternate |
| C12 | Mokotowska, Krucza, Hoża, Wilcza, Piękna | 228 rows | ~30 | alternate |
| C13 | Targowa (Praga) | 46 rows | 6 | alternate |

## Done, re-do only with F's ok

| Building | State on main | Note |
| --- | --- | --- |
| Hala Mirowska | own model (not a skin), budget 2050 | F, 27 Nov: already looks good. Re-do only if F says so |
| Teatr Wielki | photo pass, budget 820 | F, 27 Nov: already looks good |
| Teatr Narodowy | its model on main | F, 27 Nov: already looks good |
| Most Świętokrzyski | its model on main | F, 27 Nov: fine for now |
| Presidential Palace | v2 merged (Krakowskie) | done |

## Pace

About 30 builds a week across both lanes (C ~10, G ~20). That covers the towers (T) this weekend and early next week, then A, then B1-B20, and then C street by street. When the Codex weekly cap runs out before
Dec 1 23:20 Warsaw, the lane host asks F before using the Dec 1 reset.

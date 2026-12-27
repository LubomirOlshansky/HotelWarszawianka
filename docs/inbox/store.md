# Inbox: TestFlight and the stores

Lines the change notes found and did not fix, folded on 2026-11-30 from `docs/changes/` (one line each: the
note's date, its pull request, the line). Sorted into lanes by keyword, so a line can sit in the wrong
lane: move it. A lane's thread takes from here: fix it (its change note says `fixed:`), move it to
`docs/BACKLOG.md` as an item, or strike it as stale (`~~line~~ stale, date`). Rules: `docs/inbox/README.md`.

## Open (57)

- 2026-11-12 (#679): the boot scene's first launch froze on the title for 219 s once (2026-11-12, iPhone 16 Pro Max, the first install of the app on that phone, a debug export of main with #673 in it: `boot: the title up 4013 ms after the engine started, the game's scene loaded in 219284 ms on a thread (2 frames drawn meanwhile)`). Not reproduced in 11 launches after it, 4 of them fresh installs after deleting the app (3 the new way, 1 the old way, title up 3.8 s and the game's scene 2.2 to 2.4 s later); the cause is unknown, and the old way was never tried on a very first install. A first launch after an install costs about 3.6 s before any game code runs, the old way and the new way alike. The audit lifted the build hold on #673 for closed-beta builds on three conditions: this line, the next beta's release notes ask testers to report a first launch that hangs on the title, and any such report brings the hold back with the boot scene the first suspect. Evidence: `/mnt/project-files/architecture/boot-device-run-2026-11-12.md`
- 2026-11-12 (#670): architecture TD-21, a release build does not report a script's mistakes (three kinds end the app, the rest carry on with a wrong value and no line); F decided on 2026-11-12 that testers' builds stay on the release engine, unchanged, and script mistakes are found in debug runs
- 2026-11-14 (#777): the technical plans' review (docs/design/tech-plans-review.md): the collision preset is a command-line flag only, so it cannot be tried on a TestFlight build (a settings row would unblock the default's change)
- 2026-11-15 (#790): TD-4 (a2) as planned loads the test harness whenever any game flag is passed, and `--nosave` is one, so only a release build would ever run without it; three conditions in `tech-debt.md`'s order
- 2026-11-15 (#867): PostHog's Godot SDK is marked experimental and unverified on real iOS/Android devices: check the first TestFlight build's events arrive (docs/PHONE-CHECK.md)
- 2026-11-15 (#867): Play's Data safety form and App Store Connect's App Privacy answers must be changed by hand before the next build is submitted (docs/store/*)
- 2026-11-16 (#907): the version under the pause card's title (`config/version`) and the TestFlight marketing version (`application/short_version`) are two settings that nothing syncs; WORKFLOW's build train now says to move them together (audit ask on #875).
- 2026-11-19 (#936): Experimental drops to Ultra on the governor's first GPU drop (main.gd `_experimental_drop`), and single 0.5-1.0 s stalls (flying, night rain, the opening flight's CPU dips; TestFlight 11 and 12 alike on the Mac) are enough. Step back only on a sustained struggle, never in the opening, a load or a wide view; and make full resolution its own switch (x2 with MSAA 4x and the 8K soft shadows held 60 on 2026-11-11)
- 2026-11-19 (#936): the iPhone 16 Pro Max on TestFlight 12's source: Ultra 60.0 fps (1% low 48), Experimental 37.1 cool and 30.1 warm on the bench route, the same as 2026-11-11 (Ultra 60, Experimental 29-37): no regression there; Experimental at full resolution never held 60 on the bench route
- 2026-11-19 (#936): the Mac picture below Experimental is 480 lines with no MSAA, scaled up with nearest filtering: x4 (756x491) on the MacBook's 3024x1964 screen, x2 on the iPhone. On a Mac draw x2 (screen height / 2, inside Ultra's 1.6 MP) and add MSAA at High and Ultra, or export a macOS build; F decides the look. The Mac plays TestFlight build 11 as an iPhone app; check what `OS.get_model_name()` returns there before keying a rule on it
- 2026-11-20 (#979): Mac step 2 (F 2026-11-20, not started): a native macOS build, gamepad-first and a desktop HUD (mouse hover, window menus), and the Mac App Store listing
- 2026-11-20 (#979): the Mac detection (`mac:` log line) needs one run of the App Store / TestFlight build on a Mac to confirm what the model id and GPU read there
- 2026-11-20 (#969): when the open beta opens, put the store buttons back (strings.json android_live, TestFlight and Play links in wrangler.jsonc are kept)
- 2026-11-21 (#1001): Play Data safety and App Privacy answers must be updated for email, message, device and place sent by the player, before the next store build
- 2026-11-22 (#1006): the Jarmark site mesh is 190,815 triangles (2.75x before); no TestFlight or Play build from main until the iPhone bench near the Palace is done (F's yes for the device run)
- 2026-11-23 (#1040): the beta guide still shows drawn phone screens; real TestFlight / Play screenshots go to site/public/img/beta/<ios|android>-<n>.webp and replace them by themselves
- 2026-11-26 (#1106): owed before any store or beta build, from the audits of house types 2a and PR 3 (#1092, #1098): - a phone bench before and after on the iPhone and a weaker Android: the const facade rows are read per pixel, and the ~39k roof-furniture triangles also go into the shadow pass - the runtime-path city build time before and after on the Mac (roof furniture placement loops over the baked box tops) - the re-bake chain on main plus a `--prebuilt` look
- 2026-11-26 (#1100): phone look and a device bench at the Palace (26.9k triangles, one mesh) are owed; the prebuilt sectors must be re-baked before a store build
- 2026-11-27 (#1156): phone bench near the Palace (Plac Defilad) owed before the next store build
- 2026-11-27 (#1151): owed before any store build: re-bake with --prebuilt looks and a phone bench at Nowolipki
- 2026-11-27 (#1159): owed before any store build: re-bake with --prebuilt looks and a phone bench at Rondo Daszyńskiego
- 2026-11-27 (#1154): owed before any store build: re-bake with --prebuilt looks and a phone bench on Solidarności by the court
- 2026-11-28 (#1173): owed before any store build: re-bake with --prebuilt looks and a phone bench on Prosta
- 2026-11-28 (#1164): owed before any store build: re-bake with --prebuilt looks and a phone bench at Plac Bankowy
- 2026-11-28 (#1177): owed before any store build: re-bake with --prebuilt looks, a phone bench on Solidarności, and a check that the 2.5 cm window layers do not shimmer on the iPhone
- 2026-11-28 (#1167): owed before any store build: re-bake with --prebuilt looks and a phone bench on Filtrowa
- 2026-11-28 (#1196): owed before any store build: re-bake with --prebuilt looks, and a phone bench by Rondo Daszyńskiego
- 2026-11-28 (#1187): owed before a store build: re-bake sectors, `--prebuilt` look at Złota 44, Varso and Tarasy, phone bench at night from the Palace
- 2026-11-29 (#1213): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzaumax
- 2026-11-29 (#1209): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzbuw over the roof
- 2026-11-29 (#1220): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzpraga35
- 2026-11-29 (#1199): --prebuilt looks and phone benches are owed at AGAD and Jabłonowskich before a store build
- 2026-11-29 (#1206): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzkop over the roof
- 2026-11-29 (#1204): carved ornament and roof hardware are simplified; owed before a store build: re-bake with --prebuilt looks, phone check 15zzetno
- 2026-11-29 (#1211): owed before a store build: re-bake with --prebuilt looks and the phone check 15zznbp
- 2026-11-29 (#1202): owed before any store build: re-bake with --prebuilt looks, and a phone check on Wiejska (15zzpak)
- 2026-11-29 (#1218): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzprosta
- 2026-11-29 (#1217): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzsienna
- 2026-11-30 (#1232): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzrow41
- 2026-11-30 (#1234): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzgrzyb43
- 2026-11-30 (#1228): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzonz37
- 2026-11-30 (#1236): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzcyfr
- 2026-11-30 (#1230): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzklif
- 2026-12-03 (#1276 and the Centralna canopies/taxis PR): owed before a store build: re-bake chain (bake_sectors, bake_city with a renderer, check_map_data) for the retyped centrum.json (object_types v5), --prebuilt looks round Centralna, and the phone check 15zzcentralna1
- 2026-11-30 (#1240): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzethnau
- 2026-11-30 (#1249): owed before a store build: re-bake with --prebuilt looks and the phone check 15zzwola49
- 2026-12-01: owed before a store build: re-bake with --prebuilt looks and a phone check of the seven sites
- 2026-12-04 (#1319): FALL at Zygmunta Słomińskiego (-1658, -2733), a 1.5 m drop at the new north-west edge (check_walk); fix or fence it before any store build
- 2026-12-04 (#1319): phone bench (iPhone, A56, Nothing) owed for the new area before a store build
- 2026-12-06 (#1404): Mac release gate on 247e1e6 (2026-12-06): `kebab` and `ride` exit with "4 / 10 ObjectDB instances were leaked at exit" warnings, counted red by tools/release.sh
- 2026-12-06 (#1415): `tools/release.sh` bakes the prebuilt city once with the default walls look (panels) and then runs `export_android.sh --skip-city`, so a release from it ships Android with panels instead of the typed look ADR-0017 calls for (Codex Astra review); needs a typed bake or a stamp check before packaging Android
- 2026-12-12 (#1554): store privacy answers do not change: these are still anonymous app-activity analytics with the same random install ID, no personal data and no tracking. The privacy page (EN+PL) names the new measures and goes live with this merge (site.yml deploys on push to main when docs/privacy.md changes), before any store build sends them.
- 2026-12-16 (#1644): the footer's build number (v0.1 (1)) needs checking against the signed store build
- 2026-12-20 (#1735): `streaming` runs only with release.sh --thorough (the nightly skips it): no build gate has run it since the fast gate was added
- 2026-12-23 (#1962): tools/release.sh --keep --skip-bake after an Android build would export the iPhone app with Android's typed fences
- 2026-12-25 (#2094): `release.sh --github` is opt-in until a `--no-upload` run on the Mac has signed both apps; then make it the default
- 2026-12-26 (#2119): Godot 4.8 has an open crash report on Adreno 660 phones (godotengine/godot#126533); one start on the Nothing Phone and the A56 is owed before a store build

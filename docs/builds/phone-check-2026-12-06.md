# Phone checks, 2026-12-06: iPhone 11 probes, Android launch crash

Run from the Mac on main `bd236443` (rows 236/237 merged), Debug build through `tools/device_run.sh`,
`--nosave` on every run. Phones on the cable: iPhone 11 (iPhone12,1, iOS 26.5), Samsung Galaxy A56
(Xclipse 540, Android 16), Nothing Phone (1) (Adreno 642L). The iPhone 16 Pro Max was only on Wi-Fi
and was not used.

## 1. Android: every build since PR #1348 crashes at launch

An APK of `bd236443` dies about 10 s after launch on the A56 **and** the Nothing Phone, before any
game script prints: a loader thread allocates ~4 GB (lmkd kills every cached app), then
`ERROR: Parameter "mem" is null` at `alloc_static (core/os/memory.cpp:104)` and SIGABRT. The
backtrace is ~160 frames of a 4-frame loop, about the depth of the `extends` chain in
`game/scripts/landmarks/` (~40 files, ~170k lines in one inheritance chain).

| Test | Result |
| --- | --- |
| Debug APK and release-template APK of `bd236443` | crash, both |
| Script export mode 2 (compressed tokens), 1 (tokens), 0 (text) | crash, all three |
| `main.tscn` loaded synchronously on the main thread instead of `load_threaded_request` | crash (main thread) |
| F's sideloaded build of 2026-12-02 on the same A56 | runs |
| Bisect, first-parent merges since 2026-12-02 (release APKs, debug key, test package `...perfgfx`) | `ef20cd36` runs, `5bc66cc3` (#1348, rows 84-86, +1,345 lines in the landmark chain) crashes; every later commit tried crashes |
| The same commit on the iPhone 11 | runs |

The fix has its own thread ("Fix Android crash at launch"). Until it lands, no Android build of
main should go to Play, and the Android rows below stay open.

## 2. iPhone 11 probes (Auto → High ×1 sharp, 1792×828, traffic Low)

`--probe --at=X,Z --time=T --bench-seconds=15`, 240 frames settle then 15 s standing, in this
order, back to back (the phone warmed up over the hour; per-10 s fps stayed flat inside each run).

| Spot (row) | fps | 1 % low | worst ms | draw calls | triangles | static MB | video MB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Rondo Dmowskiego, day (15zzrondo1) | 36.9 | 15.7 | 88.2 | 162 | 1.85 M | 458 | 587 |
| Rondo Dmowskiego, night (15zzrondo1) | 35.2 | 23.6 | 53.2 | 134 | 1.18 M | 459 | 578 |
| Varso car park -1700,735, day (15zzwkdslot2) | 39.2 | 17.3 | 112.1 | 196 | 1.05 M | **494** | 582 |
| WKD slot near Plac Starynkiewicza (15zzwkdslot2) | 42.5 | 28.1 | 35.9 | 154 | 1.00 M | 457 | 570 |
| Marszałkowska, day (15zzwallson1) | 42.1 | 25.3 | 47.6 | 155 | 1.28 M | 456 | 570 |
| Marszałkowska, night (15zzwallson1) | 38.2 | 23.2 | 51.2 | 130 | 0.84 M | 456 | 561 |
| Plac Grzybowski, night (15zzwallson1) | 29.9 | 22.0 | 45.8 | 145 | 1.04 M | 447 | 497 |
| Stadium, day (15zzwallson1) | 48.6 | 30.8 | 41.0 | 139 | 0.96 M | 454 | 416 |
| Plac Zamkowy tree, night (15zzchoinka1-4) | 35.1 | 22.1 | 51.2 | 128 | 1.02 M | 463 | 493 |
| MDM, night (15zzmdm1) | 38.4 | 24.5 | 51.1 | 122 | 0.60 M | 454 | 448 |
| LIM footbridge, night (15zzlimbridge1) | 33.2 | 23.7 | 42.3 | 139 | 0.92 M | 450 | 510 |
| Rondo Daszyńskiego, night (20zztowernight1) | 35.6 | 22.8 | 57.6 | 126 | 0.74 M | 455 | 521 |
| Rondo ONZ, night (20zztowernight1) | **25.2** | **12.5** | 79.9 | 133 | 0.93 M | 464 | **646** |
| Kijowska, night (15zzrow234) | 35.4 | 24.9 | 45.4 | 116 | 0.66 M | 451 | 402 |
| Krucza 6/14, night (15zzrow235) | 31.8 | 21.1 | 55.0 | 114 | 0.66 M | 455 | 525 |
| Grzybowska 81, night (15zzrow236) | 31.7 | 21.1 | 51.5 | 125 | 0.63 M | 446 | 434 |
| Wał Miedzeszyński, night (15zzm3640) | 34.0 | 24.2 | 48.1 | 111 | 0.71 M | 455 | 425 |

Then the standard `--bench` route: **34.7 fps**, 1 % low 20.0, worst 60.8 ms, frame 28.85 ms
(draw 17.15), 149 draw calls, 1.61 M triangles, static 469 MB, video 651 MB.

**What the numbers say.**

- **The iPhone 11 lost about 40 % of its frame rate.** Loop G1b (archive, "Performance budgets")
  recorded the same phone at the same level (Auto → High ×1 sharp, 1792×828) at 60 fps with 0 missed
  refreshes on the bench, and 30 s standing probes at 60.0. Today no spot reaches 50 and the bench
  is 34.7. Video memory went from ~336 MB then to 400-650 MB now. Draw calls are inside the old
  range (111-196), so the frame is not draw-call bound alone: main thread draw 17-18 ms, process
  6-11 ms. When this came in is not known from this run; it needs a bisect over iPhone builds.
- **Varso / s_-4_1 (15zzwkdslot2):** the frame is in line with the street (39-42 fps against
  36-42 around it), but static memory is ~40 MB above every other spot (494 MB against 446-464)
  and the worst frame is the longest of the run (112 ms). Draw calls 196, the highest of the run.
- **Night towers (20zztowernight1):** Rondo ONZ at night is the worst spot of the run (25 fps,
  1 % low 12.5, video 646 MB). Rondo Daszyńskiego is in line with the rest (35.6).
- **Zamkowy tree with the crowd (15zzchoinka1-4):** 35.1 fps with the full crowd and the lit tree
  in view: no worse than the city around it.
- **Rows 234-237:** 31.7-35.4 fps at night, in line with the streets around them.

Device screenshots (onz, daszynskiego, zamkowy, mdm, lim and rondo at night, rondo and varso by
day) were sent to F in the thread; they are not committed. The `--spots=NAME:X,Z,H;...` form of a
shots run did not move the car on the phone (every spot printed `spot: 0.0, 330.0`), so each look
was one `--at=` run.

## 3. Rows not done in this sitting

- Every Android row (19zzlowauto, 19zzautoresume, 20zzshowers1 on the A56, 15zzwkdslot2 and the
  choinka rows on the A56 and the Nothing): blocked by section 1.
- Touch and feel rows that need F's hands: 20zzslider1, 20zzsteer2, 20zzrising1 (the feel part),
  15zzvipkac1 (the questline), 20zzshowers1 (a 15-20 min drive).
- 20zzbeach1 belongs to PR #1376, not merged.
- The looks (windows by the hour, cards, roofs from the helicopter) stay F's to judge; the
  screenshots are a first look only.

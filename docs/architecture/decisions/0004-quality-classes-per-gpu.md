# ADR-0004: The starting quality comes from a GPU class table; weak GPUs start Low, unknown Android Medium

- Status: accepted
- Date: 2026-12-04
- PRs: #1354, #1359, #1361
- Area: performance
- Owner: game/scripts/tiers.gd (`android_auto`, `android_gpu_level`; `android_level` is the non-Android fallback), game/scripts/gpu_quirks.gd, game/scripts/play_stats.gd (quality analytics)
- Guards: check_tiers.gd; verify step `qualitykeep` (check_quality_keep.gd); check_stats (undocumented event properties fail)

## Context
Auto mapped every Mali GPU to Medium and any unknown Android GPU to High. Budget phones (Mali-G52,
G57; Redmi 13C, realme C55, Galaxy A16) played at 7-16 fps, and the step-down waited for a cold
launch after 180 s, which a resumed app never made. Players reached Low only by hand.

## Decision
- On Android a classifier reads the GPU name whole (`Tiers.android_gpu_level`): Low for Adreno
  3xx-6xx, Mali-G31/G51/G52/G57, Mali-T, a small G68 and PowerVR GE8xxx; Medium for Adreno 7xx under
  740 and 8xx under 825, the other Malis and PowerVR, Maleoon, Xclipse under 540 and 900 and up (920 S22, 930, 940, 960); High for Adreno 740
  and up, 825 and up, Xclipse 540-899, Immortalis. A GPU it does not know starts Medium, never High, and Low
  on a phone with 4 GiB or less; the beta's weak phones that report no GPU name are Low by model id
  (`WEAK_MODELS`). Name matching is case-insensitive.
- A step down is taken on resume as well as on a cold launch.
- Each launch sends the settings in use and the GPU name and RAM, so the table is tuned from data.

## Consequences
- A strong but unknown Android GPU starts lower than it could; the player can raise it.
- The table is data to keep current as new phones show up in PostHog.

## Revisit when
Live in-session rescue (quality plan rows 4-8, F's device test) replaces most of the start guess.

## History
- 2026-12-04: rows 1-3 of the quality plan merged.
- 2026-12-06: written (backfilled); see also ADR-0003.
- 2026-12-10: Xclipse 9xx (920 S22 family and later) starts Medium: an S22 Ultra ran 32 fps at High (build 20 analytics). A manual Low keeps the governor's traffic and people cuts and never shows the "heavy" toast (`QualityKeep.holds_governor`). Build 20 feedback step 0.

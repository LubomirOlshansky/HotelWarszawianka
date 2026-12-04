- The beta's anonymous stats now say which settings people actually play with (camera angle, quality, controls), so the next test shows what to make the default.

## Backlog
- fixed: stats counted only setting changes, so the 46 of 55 phones that never opened Settings were invisible (30 days to 4 Dec)
- fixed: fps was sampled only at 2 and 10 minutes, without the GPU or whether Auto or the player chose the level
- added: `settings_now` (one snapshot per launch), `quality_change` (from, to, Auto or player), fps at 0.5/2/5/10/20 min with `choice`, `gpu` and `ram_gb` on every event
- added: check_stats fails when an event property or super property is not named in docs/STATS.md, or a device fact (gpu, ram_gb, model, system version) not in docs/privacy.md
- owed (before the next store build): publish the site by hand so /privacy/ names the graphics chip and memory size no later than the build that sends `gpu` and `ram_gb` (the site deploy is manual: Cloudflare secrets missing)
- owed (after that build has ~7 days of play): PostHog check that Auto's new Low phones run faster. Cohort: `platform = android`, `test_device = false`, `gpu` in the weak list of tiers.gd `android_gpu_level` (mali_g31/g51/g52/g57, small g68, adreno below 700, powervr ge8xxx). Compare `fps_sample.avg_fps` and `low_fps` by `gpu` and `quality`: builds before #1354 (`$app_build` older, no `gpu`: match on `device_name` from the same phones) vs builds with #1354; expect the median at Low above 25 fps where Medium sat at 7-16

## Roadmap
- ticks part of: "Per-phone quality: classes, frame target, live Auto rescue, new OBRAZ tab (plan of 2026-12-04)"

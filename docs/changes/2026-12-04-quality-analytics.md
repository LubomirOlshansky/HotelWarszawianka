- The beta's anonymous stats now say which settings people actually play with (camera angle, quality, controls), so the next test shows what to make the default.

## Backlog
- fixed: stats counted only setting changes, so the 46 of 55 phones that never opened Settings were invisible (30 days to 4 Dec)
- fixed: fps was sampled only at 2 and 10 minutes, without the GPU or whether Auto or the player chose the level
- added: `settings_now` (one snapshot per launch), `quality_change` (from, to, Auto or player), fps at 0.5/2/5/10/20 min with `choice`, `gpu` and `ram_gb` on every event
- found: once a build with this is out, check in PostHog that phones Auto now puts on Low run faster than before (fps_sample by gpu and quality)

## Roadmap
- ticks part of: "Per-phone quality: classes, frame target, live Auto rescue, new OBRAZ tab (plan of 2026-12-04)"

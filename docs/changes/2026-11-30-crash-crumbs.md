## Backlog
- fixed: architecture audit C1 (part): a release crash had no context in PostHog; a lost session's `session_end` now carries the crash crumbs (activity, district, vehicle, sector, worker sector, venue) and `hang`
- fixed: architecture audit C2 (part): `_join_worker` waited without bound or report; after 30 s (prebuilt, 120 s runtime) it now says `push_error`, writes `hang` into the stats checkpoint at once, and a wait that ends sends `stall` (the thread is never abandoned)
- found: a hang during the quit join after the session ended in order is only in the log (the checkpoint is gone by then); a `stall` still goes out if the wait ends

## Roadmap
- added: "Release crashes and hangs say where (crash crumbs, PHONE-CHECK 15zzcrumb)"

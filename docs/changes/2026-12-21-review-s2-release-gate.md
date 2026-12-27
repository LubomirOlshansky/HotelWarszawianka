- No player-visible change: the release gate no longer accepts a partial, failed or half-finished nightly as evidence, and dialogue-only PRs now run the first-minute drive.

## Backlog

- fixed: daily review 21 Dec S2 DR21-P1..P4 (one-step nightly qualifying a release, failed setup or interrupted shard passing, WARN rows ignored, content tier skipping opening-drive)

## Evidence

`release_evidence.py --selftest` gained fixtures (partial green after full red, failed map setup, interrupted shard, complete table with a WARN); each fails on the old judge (Sol build, re-run here). `ci_tier.py --selftest` asserts an `opening-drive` shard for a dialogue-only change. No workflow YAML change. Live Actions run of the new shard is the first-PR proof.

`tools/release_known_red.txt` is untouched.

Proof on the real build 21 nightly (run 50699342983, sha 52e6d19f, new judge over that commit's own tools, since the expected shard plan comes from the checkout): with `first10-run` known, `known  run: first10-run: ...` and `release_evidence: OK on 52e6d19fc401`; with an empty known list, `RED    run: first10-run: exit 1 ... garage never triggered` and `REFUSED`. Run from today's main instead, it refuses with "expected steps ... logged ..." on all four shards because the plan changed since: the judge must run from the commit being cut (release.sh does).

CI cost for a content-only PR: `quick` plus one `opening-drive` shard (ci_tier's own estimate 60 s for the step, plus map setup, which is cached). Estimated from the ci_tier table, not yet measured on a live content-only run; link to be added when one exists.

After the workflow PR (#1905) the content tier also covers helper tools (QUICK_TOOLS). A change that touches only those skips the `opening-drive` shard and the map setup (`drives_opening()` in ci_tier.py, asserted in the selftest); game data and dialogue still run it.

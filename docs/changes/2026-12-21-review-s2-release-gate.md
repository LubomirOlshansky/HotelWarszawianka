- No player-visible change: the release gate no longer accepts a partial, failed or half-finished nightly as evidence, and dialogue-only PRs now run the first-minute drive.

## Backlog

- fixed: daily review 21 Dec S2 DR21-P1..P4 (one-step nightly qualifying a release, failed setup or interrupted shard passing, WARN rows ignored, content tier skipping opening-drive)

## Evidence

`release_evidence.py --selftest` gained fixtures (partial green after full red, failed map setup, interrupted shard, complete table with a WARN); each fails on the old judge (Sol build, re-run here). `ci_tier.py --selftest` asserts an `opening-drive` shard for a dialogue-only change. No workflow YAML change. Live Actions run of the new shard is the first-PR proof.

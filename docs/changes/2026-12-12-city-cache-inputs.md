## Backlog
- fixed: street-block data (game/data/street_blocks) was not in the prebuilt city's stamp or the three CI cache keys, so editing one pane left CI and release smoke on an old city; a deleted street-front set no longer passes the freshness check; a cache key written over several lines or in a form the guard cannot read now fails the guard instead of passing; the nightly Bitok replay fails when it never reaches the payout (Codex review 12 Dec, platform #3 #4 #5, tools #10)
- found: the Bitok replay still starts with --shisha-call instead of at the Browary stop (platform #5, second half)

## Roadmap
- none

## Decisions
- none: bake input list and cache keys only

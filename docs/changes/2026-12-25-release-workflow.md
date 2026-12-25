## Backlog
- fixed: the store apps could only be built on F's Mac; the `release` workflow builds both on GitHub by hand, without a store key
- found: the windows of The Tides sit slightly elsewhere in a city baked on macOS than on Linux: `_td_hash` in `landmarks/fronts.gd` feeds its own result back through `sin() * 43758`, which magnifies the platforms' last-bit rounding

## Decisions
- none: a trial that ships nothing; F decides about the signing keys next, and that choice gets the record

## Evidence
- `release` workflow runs 51702263686 and 51705346740 on this branch (started by a temporary push trigger, removed before the merge): all four build jobs green twice; times and peaks in docs/build-train.md section 4

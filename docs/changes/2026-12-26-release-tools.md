## Backlog
- fixed: H24-F1, `tools/release.sh` lost its Python helpers after the gate when it was started with a relative path (they are found from `self` now, never from `$0`)
- fixed: H24-F4, `--promote --ios` (or `--android`) of a candidate without that build said "promoted" and sent nothing
- fixed: H24-F6, an Android build made on the Mac carried no commit in its feedback and statistics

## Evidence
- `--promote --ios` with an Android-only candidate in a scratch HOME: "the candidate abc has no iOS build", exit 1; with `--android` it goes on to the key check.

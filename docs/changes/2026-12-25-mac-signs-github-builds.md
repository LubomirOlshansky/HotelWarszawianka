## Backlog
- fixed: the Mac gate in tools/release.sh repeats the local steps that the nightly already proved on the same commit
- fixed: tools/release.sh --keep --skip-bake after an Android build would export the iPhone app with Android's typed fences
- found: `release.sh --github` is opt-in until a `--no-upload` run on the Mac has signed both apps; then make it the default

## Decisions
- none yet: F's card of 2026-12-25 (the Mac signs and uploads) gets its record when GitHub's builds become the default

## Evidence
- `release_github.py --selftest` (encrypt and open, another commit, another key, a changed file, re-signing an AAB) and `store_presets.py --selftest` pass
- Not tried: anything on the Mac, the workflow with a build number, signing GitHub's unsigned iPhone archive

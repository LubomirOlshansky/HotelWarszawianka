## Backlog
- found: the Mac gate in tools/release.sh repeats the local steps that the nightly already proved on the same commit (docs/build-train.md section 4)
- found: a `release` workflow could bake and build both apps on GitHub's free runners without store keys, as a trial (docs/build-train.md section 4)
- found: tools/release_evidence.py does not read the `release smoke` run that a release now dispatches
- found: tools/release.sh --keep --skip-bake after an Android build would export the iPhone app with Android's typed fences

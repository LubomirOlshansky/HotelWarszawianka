## Backlog
- fixed: build 21's cut kept moving (about 14 "final" commits from 13 to 20 Dec); docs/build-train.md is now a release train with fixed cut times, scope frozen at the cut and S1-only cherry-picks
- fixed: release.sh refused the 19 Dec cut because main's next merge cancelled the cut's push run, and it could package a different commit from the one it checked; the gate now takes CI evidence on the exact commit (tools/release_evidence.py: newest verify plus a nightly on that commit) and archives the resolved sha
- found: `streaming` runs only with release.sh --thorough (the nightly skips it): no build gate has run it since the fast gate was added
- fixed: the first-delivery drive to Kebabulo's call (`opening-drive`, ~30-45 s on the prebuilt city) ran only at night and at the Mac gate; it now runs in every pull request's smoke shard

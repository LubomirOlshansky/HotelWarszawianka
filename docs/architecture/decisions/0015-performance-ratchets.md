# ADR-0015: Performance and size are held by ratchets that fail CI, not by review

- Status: accepted
- Date: 2026-11-30
- PRs: #816 (main.gd ratchets), #1247 (sector weight); #1413 (phone bench floors) open
- Area: performance
- Owner: tools/check_architecture.py (code bands), tools/check_sector_weight.py + tools/sector_weight.json, tools/check_phone_bench.py + tools/phone_bench.json (with #1413)
- Guards: verify steps `architecture`, `sectorweight` (smoke); `phonebench` proposed with #1413

## Context
The phone's frame grows with draw calls, not triangles, and with what each sector carries. Reviews
did not catch slow growth: `main.gd` reached 9,581 lines, a prebuilt sector could double without a
red step, and the iPhone 11 fell from 60 to 35 fps at Auto with nothing failing (ADR-0003).

## Decision
- `main.gd` and the big files have measured bands (lines, functions, `_build_*`, flags); a band
  only tightens.
- Each prebuilt sector's nodes, own pieces and bytes are recorded; a number above
  max(recorded × 1.10, recorded + slack) fails (slack 2 nodes, 2 pieces, 64 KiB, for near-empty sectors).
  A PR that adds weight on purpose re-records with `--record` and shows its bench before and after.
- Proposed with #1413: device benches have floors per phone and level; the newest bench log below its floor fails.

## Consequences
- The 10 % is per PR and the PR re-records, so growth over many PRs is not bounded; an absolute
  per-sector budget is a candidate (inputs to the phone-performance plan, 2026-12-06).
- Re-recording is part of any PR that adds geometry; the numbers in the record files are the
  budget history.
- Bench floors need device runs, which only F allows; the cloud cannot refresh them.

## Revisit when
A per-frame draw-call budget can be measured headless (then it joins as a ratchet).

## History
- 2026-11-15: code ratchets. 2026-11-30: sector weight. 2026-12-06: phone floors (#1413); written.

# Release pages: one per store build

One file per build, `docs/releases/bNN.md`, written by that train's release thread
(docs/build-train.md). It is the single status page for the build: other threads read it and
do not ask. Keep it short. It records facts and leaves out the discussion.

```markdown
# Build NN

| | |
| --- | --- |
| Cut | Tue 2026-12-22 16:00 Warsaw, main `abcdef123456` (reviewed: checkpoint-accepted `abcdef123456`) |
| Release branch | `claude/release-bNN-...` (cherry-picks: none) |
| CI evidence | `release_evidence.py`: verify run …, nightly run … (known red: none) |
| Mac gate | release.sh log `~/.config/aroundwarsaw/gate/<sha>/`; bench table … |
| Phones | 16 Pro Max (F), A56: installed `<sha>`, first-10 hand check OK |
| Upload | iOS N / Android N, internal tracks, F's word at … |
| External | not yet (F's word) |

## In this build
- one line per player-visible change (from docs/changes/)

## Phone rows owed
- `<row id>`: what to look at
```

A train that misses its cut gets no page. Write one line in the next page's header instead
(for example: "Fri 18 Dec skipped: S1 X open").

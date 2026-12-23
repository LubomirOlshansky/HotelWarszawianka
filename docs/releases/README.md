# Release pages: one per store build

One file per build, `docs/releases/bNN.md`, written by that build's release thread
(skill `release`, docs/build-train.md). It is the single status page for the build: other threads read it and
do not ask. Keep it short. It records facts and leaves out the discussion.

```markdown
# Build NN

| | |
| --- | --- |
| Cut | 2026-12-23 18:00 Warsaw, main `abcdef123456` (reviewed: checkpoint-accepted `abcdef123456`) |
| Release branch | `claude/release-bNN-...` (cherry-picks: none) |
| CI evidence | `release_evidence.py`: verify run …, nightly run … (known red: none) |
| Mac gate | release.sh log `~/.config/aroundwarsaw/gate/<sha>/`; minutes for the bake, the local steps and each app; disk used |
| Phones | A56 against the last build: table …; iPhone look; F played 10 minutes |
| Upload | iOS N / Android N, internal tracks, F's word at … |
| External | not yet (F's word) |

## In this build
- one line per player-visible change (from docs/changes/)

## Phone rows owed
- `<row id>`: what to look at
```

A build that was cut but not uploaded still gets its page, with one line on why.

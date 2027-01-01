# Instructions for Codex

Read `CLAUDE.md` first: its rules apply to every agent (content, hard rules, performance, git,
change notes). This file only says what differs without Claude. Answer the owner in the language
they write in.

## What Claude did that you now do by hand

- **Hooks do not guard you** (`.claude/settings.json`). Keep "Runs" and "Deletes" in `CLAUDE.md`
  yourself, and run `git config core.hooksPath tools/githooks` once per clone.
- **Skills are runbooks:** open `.claude/skills/<name>/SKILL.md` when a task matches it
  (`release`, `verify-game`, `play-test`, `bake-map`, `codex`).
- **Cloud threads and `/mnt/project-files/` do not exist** on the Mac.
- **Merging:** branch, `tools/verify.sh --quick`, PR, merge once `gate` is green on the PR's head.

## Ordinary work

One task per session. `git fetch origin`, branch from `origin/main`, change, check, PR.
A fresh clone runs `tools/setup_map.sh` once.

## Cutting and sending a build

Follow `.claude/skills/release/SKILL.md` and `docs/build-train.md`; where this differs, they win.
**Never upload or send to outside testers without the owner's words for that step.**
Store keys stay on the Mac (`tools/release.sh --check-keys` says what is there); never print or
commit them. `NN` = the last build number in the `claude/release-bNN-*` branches plus one, unless
that build was never sent. `NOTES` = an absolute folder with `en-GB.txt` and `pl-PL.txt`
(500 characters each at most).

```zsh
tools/release.sh --check-keys
tools/phones_status.sh --need=ios,android
git fetch origin main
SHA=$(git rev-parse origin/main); BRANCH="claude/release-b${NN}-$(date +%s)"
git push origin "$SHA:refs/heads/$BRANCH"
for w in verify nightly release-smoke; do gh workflow run "$w.yml" --ref "$BRANCH"; done
python3 -I tools/release_evidence.py --sha="$SHA" --branch="$BRANCH"   # repeat until it passes
gh run list --workflow release-smoke.yml --commit "$SHA"               # must be green too
# Review what is new since the last build's branch; no open S1 before the upload (skill codex).
python3 -I tools/codex_review.py --range="<last release sha>..$SHA"
# Owner's word for the upload: builds both, sends to TestFlight internal and Play internal.
tools/release.sh --ref="origin/$BRANCH" --notes="$NOTES"
# Phone checks, then the owner's word for outside testers.
tools/release.sh --promote --phone-ok="who, which phones"
```

Record the result in `docs/releases/bNN.md`. Emails to testers are not part of these scripts.

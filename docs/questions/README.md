# Parked questions and lanes: one small file per pull request

A pull request does **not** edit `docs/QUESTIONS.md` to park a question or claim a lane. It adds one
file here, so two pull requests never touch the same lines (before 2026-12-03 every PR added to the
same list and conflicted when main moved).

## The file

Name: `YYYY-MM-DD-short-name.md` (today's date, lower case, hyphens). Two forms:

```markdown
section: Waiting
- **2026-12-03 · gameplay · The short title (default built, PR #1)** — What was decided meanwhile, the default that was built, and the alternative. As long as it needs.
```

```markdown
section: In progress
| gameplay | The item | the cloud thread's name | 2026-12-03 |
```

A Waiting entry joins the top of that list (newest first); an In progress row joins the end of the lane
table. `python3 -I tools/pr_lists.py --check` checks the format (CI, every pull request; verify step
`prlists`); the bookkeeping fold after a store build (`python3 -I tools/changelog.py --fold`) moves them into
`docs/QUESTIONS.md` and deletes the files.

Answering a question and freeing a lane (removing the lane's row once its item lands) still edit
`docs/QUESTIONS.md` directly: they are rare and the line only moves or goes.

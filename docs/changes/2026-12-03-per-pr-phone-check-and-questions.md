## Backlog
- fixed: PHONE-CHECK.md and QUESTIONS.md were appended to by nearly every pull request, so PRs conflicted whenever main moved, each conflict meant a merge of main and a fresh multi-hour CI run, and approved PRs never landed; a PR now adds one file (`docs/phone-check/<id>.md`, `docs/questions/<date>-<name>.md`) and the weekly `changelog.py --fold` moves them in (new verify step `prlists`, 5 s)
- found: the open PRs that still add rows to PHONE-CHECK.md or QUESTIONS.md must move them to the new folders (the coordinator hands that out); the PHONE-CHECK "Mac gate" header and F's answers still edit the big files by hand

## Roadmap
- added: "Bookkeeping: per-PR phone-check and question files" (done 2026-12-03)

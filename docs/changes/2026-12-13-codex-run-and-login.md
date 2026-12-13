## Backlog
- fixed: Codex sign-in broke for every cloud thread when one thread refreshed the stored login (tools/codex_auth.py keeps one live copy on the project mount, newest wins, refreshes written back)
- fixed: every thread wrote its own Codex setup; runs hung on stdin, died on "File name too long" or at turn end, ran at low default effort (tools/codex_run.py, skill codex)
- fixed: the daily review's checkpoint moved before Claude verified anything (collected vs accepted: `codex_review.py --accept`)

## Roadmap
- added: "One Codex launcher and sign-in for all threads (tools/codex_run.py, tools/codex_auth.py, skill codex)"

## Decisions
- none: tools and process only; the plan is F's 13 Dec approval in the project thread, not a global architecture record

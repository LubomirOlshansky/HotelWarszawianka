- Nothing visible in play; the store release gate can read CI job logs again, so a known red step can be let through on F's yes.

## Backlog

- fixed: tools/release_evidence.py fetched nightly job logs with plain `gh api`; newer gh (Mac) refuses a body with terminal escape sequences, so the build 21 release stopped with "GitHub did not answer" before judging the known-red first10-run. Logs now go through gh_log(): `--allow-escape-sequences` with a fallback for older gh (cloud 2.89 has no such flag) and ANSI codes stripped before the rows are judged. Checked against the real build 21 nightly 50699342983: known line -> OK, empty known -> REFUSED on run: first10-run
- found: the release gate's first real red nightly was the first time the log path ran outside the selftest

## Decisions

- none: a fix inside the existing evidence tool

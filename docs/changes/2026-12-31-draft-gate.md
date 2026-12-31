## Backlog

- fixed: the `gate` check was skipped on a draft pull request, GitHub counted that as passed, and #2290 merged without its checks. The gate now runs on a draft and fails there, so a draft shows a red `gate` until it is marked ready.

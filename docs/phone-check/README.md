# Phone checks: one small file per pull request

A pull request does **not** edit `docs/PHONE-CHECK.md`. When its change note says "only the phone can
show", it adds one file here instead, so two pull requests never touch the same lines and never
conflict when main moves (before 2026-12-03 every PR appended to the same table).

## The file

Name: `<id>.md`. The id is the row's id: lower case letters and digits, at least one letter, unique in
this folder **and** among the ids already in `docs/PHONE-CHECK.md` (for example `15zzmdm1`; take the
build's number, then a short word). Content:

```markdown
part: 4
| 15zzmdm1 | Drive past the new MDM candelabras by day and at night | the three stone candelabras stand, the court's lights read, the frame holds | #1307 |
```

- `part: N` is the section of `docs/PHONE-CHECK.md` the row joins (1 launch, 2 driving feel, 3 races and
  police, 4 places, 5 the frame). The row goes to the end of that section's table.
- The row has four cells: id, **Do**, **Look for**, **From** (the PR or plan).
- A question with a default still goes to `docs/questions/`; a look goes here.

`python3 -I tools/pr_lists.py --check` checks the format and the unique ids (CI runs it on every pull
request; verify step `prlists`). The bookkeeping pull request after a store build runs `python3 -I tools/changelog.py
--fold`, which also runs `python3 -I tools/pr_lists.py --fold`: the rows move into the table, the files go.
F's answers ("fine", "wrong: ...", "skip") still edit `docs/PHONE-CHECK.md` itself, in the bookkeeping
pull request.

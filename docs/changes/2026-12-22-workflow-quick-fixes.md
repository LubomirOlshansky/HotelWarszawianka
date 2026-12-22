## Backlog
- fixed: every change under `tools/` and any new `game/data` file ran the full CI suite (~300 runner minutes); helper tools and data no bake or map step reads now run the quick or the code set, and `ci_tier.py --selftest` fails when a listed file does reach the map
- fixed: pull requests that broke only a text rule or had a script that did not compile cost a full CI round (73 of 179 failed runs in the week to 21 December); `tools/prepush.py` now stops them before `git push`
- fixed: CLAUDE.md and docs/build-train.md still described releases at fixed times and Codex as the default builder
- fixed: the bookkeeping fold had no owner and needed hours of filing by hand, so 600 notes piled up since 30 November; `changelog.py --fold` now files the found, ticked and added lines itself, and the release thread runs it after each store build

## Evidence
Of the last 215 commits on main, 98 had a path outside the registry files that asked for `full`; with the new lists 58 do.
`tools/prepush.py` takes about 4 s for a small change, plus about 20 s once per clone for Godot's import. Both guards were broken on purpose: a bake input put in the content list, a map tool put in the quick list, a note with a bad name and a script with a type error each failed.

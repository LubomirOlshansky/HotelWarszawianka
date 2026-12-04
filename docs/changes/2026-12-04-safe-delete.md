## Backlog
- fixed: a scratch script's unchecked `shutil.rmtree` got `../` from a worktree (zsh's `set -- $pair` does not split) and deleted the Mac's whole Developer folder; folder clears now go through tools/safe_rm.py, which refuses $HOME, home folders, top-level folders, Developer folders, the repo, its parents, the working folder and any path ending in `..`
- fixed: every folder clear in tools/ (wiki_build, fetch_demo, check_architecture and pr_lists temp dirs, shots, turntable, closeups, clip, release, release_smoke, device_run, bake_all) switched to safe_rm with an allowed root
- fixed: PreToolUse hook tools/hooks/guard_delete.py blocks `rm -r`, `find -delete` and rmtree that reach $HOME, a Developer folder, the project or its parents, or `..`, and scratch scripts that delete without safe_rm; warns on `set -- $var`
- fixed: verify step `safedelete` (tools/check_safe_delete.py): no bare rmtree or `rm -r` in tools/, the hook wired, and the refusals tested on a throwaway tree

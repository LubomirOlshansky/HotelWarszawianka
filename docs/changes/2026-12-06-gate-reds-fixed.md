## Backlog
- fixed: build 19's three known-red gate steps. `police-runs` P4 ("stopped at frame -1"): PT-75
  renamed the log line "stopped by unit" to "stopping by unit" and verify.sh still grepped the old
  words; the pull-over itself worked. Guard: check_police's "P4 lines" case reads P4's patterns
  from verify.sh and holds them against the lines a real chaser stop logs.
- fixed: `kebab` and `ride` "N ObjectDB instances were leaked at exit" (Mac): sounds still playing
  at the quit. Godot's audio server never frees a playback left on its list at exit, and how many
  were left depended on timing (4 or 6, 10 or 0; none in the cloud). New quiet_quit.gd (installed
  by sfx.gd) runs last at the exit, stops every player and gives the mix thread 250 ms. It covers
  every quit, so dev_harness's sweep-2 quiet quit is now a plain quit. Guard: verify step
  `quietquit` (check_quiet_quit.gd: 9 looping sounds up to the quit, fails on any leak line; the
  old game leaked 9 runs of 10).
- removed the three lines from tools/release_known_red.txt.

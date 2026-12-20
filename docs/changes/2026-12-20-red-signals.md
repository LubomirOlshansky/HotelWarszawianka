## Backlog
- fixed: the models viewer deploy was red from 16 Dec (its WebGL2 port of building.gdshader did not know `world_n` inside palace_night); the quick tier now compiles the port on every pull request (`tracker` step, `model_tracker.py --shader`)
- fixed: the nightly's known-red list named an old first10-run failure and a closed thread for weeks; each line now has an end date (KNOWN_RED_UNTIL) and tools/ci_health.py treats a passed date as unowned
- found: first10-run red since 18 Dec, "garage never triggered" (fix thread cmsg_01Wpeh8EWgTuMb2pLZqwgbx29WAPKT7oDfgX693cgefbwR)

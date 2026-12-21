- No player-visible change: main stays inside its architecture band again.

## Backlog

- fixed: main red on `check_architecture` (main.gd `flags.` reads 471 over 470) after #1742 and #1745 merged side by side; the two `place_pass` tests in main.gd moved into dev_harness `_place_start` and `_place_environment`, which test the flag themselves (listed in check_dev_flags TESTS_ITSELF).

## Evidence

`check_architecture` fails on main 28568283 and passes here (469/470); `check_dev_flags`, `check_places`, `check_boot` pass. Every open PR's `tier` job was failing on this.

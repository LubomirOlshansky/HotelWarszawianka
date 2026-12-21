- No player-visible change: main stays inside its architecture band again.

## Backlog

- fixed: main red on `check_architecture` (main.gd `flags.` reads 471 over 470) after #1742 and #1745 merged side by side; the two `place_pass` guards in main.gd were redundant, dev_harness `_place_start` and `_place_environment` already return outside a place pass.

## Evidence

`check_architecture` fails on main 28568283 and passes here (469/470); `check_places`, `check_boot` run. Every open PR's `tier` job was failing on this.

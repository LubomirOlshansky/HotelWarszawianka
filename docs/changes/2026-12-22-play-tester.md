## Backlog
- fixed: finished changes were proved only by checks, so #1838 was green while Kebabulo never rang in the game; agent `play-tester` now plays the finished branch

## Evidence

Tooling only, nothing a player can see. `tools/playtest.py` played Kebabulo's first call from the
title, as a new player, with a GŁODNO order taken right after the first delivery (the case that
passed its check in #1838 but did not work in the game):

| Code | No order taken | Order taken |
| --- | --- | --- |
| main c212824 | rings 10 s after the receipt closes | no ring in 120 s |
| #1846 f81a31c | rings 10 s after the receipt closes | rings 9 s after the order is taken |

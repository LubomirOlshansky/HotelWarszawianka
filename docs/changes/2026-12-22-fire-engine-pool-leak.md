- A long drive no longer thins the traffic a little after each fire engine.

## Backlog

- fixed: ARCH-1 (architecture audit 2026-12-22), a fire engine that finished out of view never gave its driver back to the traffic pool (road_life.gd `_end`; `remove()` keeps a persistent driver out), and the same for a wedding convoy that could not fill its column. check_road_life now counts the pool's drivers after every scene.

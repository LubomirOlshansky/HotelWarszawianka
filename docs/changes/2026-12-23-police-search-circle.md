- When the police lose you, both maps show a blue circle where they are looking for you.
- Stand still beside a police car in a chase and a red bar shows how close you are to being caught. Drive off and it empties.

## Backlog
- fixed: the police box jumped sideways for one frame when its words changed
- found: the full map shows no police cars during a chase, only the search circle

## Evidence
The circle is `police.gd search_circle()` drawn inside each map's own batch, so it adds no draw call. The bar is a third
mode of the police pill and shows the real stop timer (`_still / PULL_HOLD`), so it never fills while the car gets away.

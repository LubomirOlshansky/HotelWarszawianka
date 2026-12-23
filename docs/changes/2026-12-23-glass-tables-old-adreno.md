- Glass towers look plainer for now: they keep their colours and models, but lose the sky reflections, the per-tower window grid and the night lights by building use. The new glass cost too much speed on phones.

## Backlog
- found: the tower glass (#1804) costs up to 0.88 ms of GPU on the Galaxy A56; bring it back on Ultra and Max only, after its own phone test (remove NO_GLASS_TABLES there)

## Decisions
- ADR-0051

## Evidence
Galaxy A56, High, the same build with and without the glass (GPU ms, repeats within 0.05):

| View | With | Without | Difference |
| --- | --- | --- | --- |
| Rondo Daszyńskiego, day | 14.92 | 14.04 | +0.88 |
| Rondo Daszyńskiego, night | 14.08 | 13.93 | +0.15 |
| al. Jana Pawła II, day | 10.96 | 10.70 | +0.26 |
| al. Jana Pawła II, night | | | +0.05 |

With `--gfx=glass_mode=0` the first view reads 14.83, so most of the cost was compiled in, not run.
`check_shader_budget` fails if the `NO_GLASS_TABLES` define is removed, and on any const table over 16 rows in either copy.

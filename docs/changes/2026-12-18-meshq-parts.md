## Backlog
- fixed: the landmark mesh check (`meshq`, 788 sites in one CI step) reached 890 s of its 900 s step limit and timed out PR #1681, whose code never touched it. It now runs as three parts (`meshq1`..`meshq3`, every third site each, jarmark pinned to part 2): about 6, 7 and 5 minutes each on a loaded 4-core box
- found: the whole run grew from 471 s (Nov) to about 11 min as sites were added (jamnik 60 s alone, jarmark 140 s, dtc, arkadia, rondo about 20 s each); jarmark's 192k triangles and the pairwise z-fight probe are the next thing to speed up
- found: a time budget now guards it: `ci_tier.py --check` fails when a quick step is listed at 600 s or more (two thirds of the 900 s limit), and `verify.sh` marks a step that takes that long WARN

## Roadmap
- ticked: "CI: keep every step well under its limit"

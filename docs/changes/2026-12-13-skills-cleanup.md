## Backlog
- fixed: PixelLab is retired for images, but a skill, two agents and CLAUDE.md still sent 2D art to it (the skill is retired, and its art rules moved to the art bible)
- fixed: rules that disagreed:
  - "re-run a tier up" in street-pass and gameplay-dev;
  - Astra used for per-area critiques in area-pass;
  - dead links in area-pass and road-design;
  - a stale city.scn and stale counts in bake-map;
  - ask-before-download in map-engineer;
  - leftover backlog mode.
- fixed: 4 skill and agent descriptions broke strict YAML. They are now quoted, and check_architecture guards the front matter.
- fixed: guard_godot missed game runs started without --path. It now has a --selftest.
- fixed: refs_store could copy *_sides.png sheets, which hold Google imagery, to the shared store.
- fixed: the agents `scout` and `Explore` duplicated each other. `scout` is folded into `Explore`, and `street-scout` is retired.
- fixed: model-from-photos, autopilot-playtest, street-pass and object-modeler were trimmed from 9-20 KB to 6-9 KB. The detail moved to reference.md files, and the Gates are unchanged.

## Decisions
- none: skills, agents and small tool guards only

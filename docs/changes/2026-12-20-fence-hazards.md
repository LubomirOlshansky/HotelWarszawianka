## Backlog

- fixed: a change to a crossing path or service drive could leave a stale generated fence gate
- fixed: a fence's hazard evidence (water, drop, deck, railway) was lost when its class was softened or gated first (F01)
- found: 47 smashable lines (2,799 m) stand by a hazard and should be hard; 23 guard rails and parapets are drawn taller than real (F08); both wait for the opt-in tier rules (--fence-v2)

## Decisions

- none: bake-side candidates only; the tier rule itself is recorded with the opt-in switch (PR4)

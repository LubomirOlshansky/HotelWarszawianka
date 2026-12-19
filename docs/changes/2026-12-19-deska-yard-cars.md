- The cars in the DESKA padel club's car park stand straight in their row instead of poking into each other.

## Backlog
- fixed: DESKA yard cars had a mirrored yaw (atan2(-ax, az)) and five pairs overlapped; daily review 2026-12-19 R19-M1 (S2). Guard: `deska_ground.check` now tests every yard car's built footprint against the cars near it (separating-axis test).
- fixed: one DESKA thuja stood 10.4 m from the court's middle, inside ujazdow.gd's 11 m tree-free circle, so the city dropped it after the bake counted it (R19-S3). Guard: the check asserts every thuja is outside that circle.

## Decisions
- The car yaw follows bake_lots.py's rule (atan2(-ax, -az), PARKED_FOOT's length on local z). The thuja moved to u 34 between the poplars rather than narrowing the court's tree-free circle, which also keeps the lamps clear.
- `ao.bin` is a full fresh bake (map pack 3); against main it differs by 521 px inside the DESKA box x 1560-1745, z 1140-1365 and by 0 px outside. `lots.json` is unchanged.

## Roadmap
- none

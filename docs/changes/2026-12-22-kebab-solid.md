- The kebab shops are solid: the car no longer drives into the one you start at, or into two others in Śródmieście.

## Backlog
- fixed: three kebab fronts of #1882 (the start stand on Marszałkowska, `k-698_931`, `k-1480_367`) were drawn but not solid where the host's own collider stands further in; main's `colliders` step was red. Every kebab shop now files a body of its own (`map_builder.gd` `_kebab_solid`, `front_kit.gd` `kebab_body`), and a pair of stand-up tables stands 2.9 m apart. Guard: `check_colliders.gd` kind T

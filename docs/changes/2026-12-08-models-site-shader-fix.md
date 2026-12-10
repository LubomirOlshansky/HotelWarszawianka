- The model site at models.aroundwarsaw.app draws every building again, and a model no longer fails to load after the site is updated.

## Backlog
- fixed: after a game shader change (a new argument to facade() and house_facade()) the model site drew no building at all; the site's shader port now carries the game's whole fragment() and is compiled as WebGL2 at every build, which fails before a broken site can ship
- fixed: "Could not load the model file" after an update: the phone kept last build's model packs (cached an hour) under the same names; packs are now named by their content and the list is checked on every visit
- found: skins and photo fronts show only their added details on the model site, without the city's LoD2 building they stand on

## Decisions
- none: a viewer-only change to the model site's build and caching

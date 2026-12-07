- The model site at models.aroundwarsaw.app now shows the buildings with their windows, shop fronts, glass and lit night windows, the way the game draws them.

## Backlog
- fixed: the model site drew only each model's shape and base colours (the game paints windows, shop fronts, panes and glass in its building shader from wall UVs the export dropped); the site now runs a port of the game's shader generated from it at every build
- found: the model site's GLB packs grow from about 71 MB to about 123 MB (float UVs, less welding); one model loads about 1.7 times the bytes
- found: fine window patterns shimmer on the model site on a low-DPI screen

## Decisions
- none: the workflow only gains a trigger path for the export script it already runs

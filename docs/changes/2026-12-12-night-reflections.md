- Wet streets keep their lamp reflections in low camera shots. Moonlight stays on the flowing river and fades out in heavy rain at every graphics quality.

## Backlog
- fixed: wet lamp selection now accounts for camera tilt, street elevation and the distance from each lamp to its reflection
- fixed: Moon + river keeps glints off boats and still water, preserves the bridge deck exclusion and uses the actual rain amount
- fixed: changing Colours clears the DEV night selection so the same look works again on the next tap
- fixed: Medium skips the three extra reflection samples reserved for High and above

## Decisions
- none: shader tier gate only. Reflection refinement now runs only on High and above, so Medium gets the saw-toothed bridge edge back (the graphics doc's rule; it ran on Medium by mistake). Shader budgets: ground 244, post 119 (limits unchanged), draw calls 120 to 120. Moon glints moved from the post pass to the ground shader's flowing-water branch.
- owed on the phone: A56 look (Medium bridge reflection edge, clear-night river moon glint, rain), A56 rain bench, wet_streaks rebuilds per second and ms per rebuild (they now also fire on pitch and viewport changes); a clear-night --prebuilt water look was not shot here (no renderer in this container)

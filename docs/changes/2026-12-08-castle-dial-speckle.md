- The Clock Tower's dials and the gold Bazyliszek on Plac Zamkowy no longer speckle when the camera comes close.

## Backlog
- fixed: dark speckle on the castle clock dials and the Bazyliszek's gold under a perspective camera (material id rounded by interpolation)

- found: residual risk of #1446: `flat` takes the provoking vertex, so an emitter that writes different UV2.x at one triangle's corners would now show one corner's value (all current emitters write one value a triangle; check_shader_ids does not catch this)

## Decisions
- ADR-0032

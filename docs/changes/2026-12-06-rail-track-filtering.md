- The railway tracks no longer shimmer into stripes and dots from the driving camera: sleepers and ballast blend smoothly with distance.

## Backlog
- fixed: railway: ground.gdshader drew the sleepers (layer 9, every 0.65 m) as a hard step and the ballast grains as unfiltered 7-a-metre noise, so at the game's zoom they aliased into moire and sparkle; both are filtered by the pixel's footprint now (box-filtered sleeper share, grains fade to their mean), derivatives in uniform control flow
- found: railway: the rails themselves are 0.2 m strips (0.07 m heads), under a pixel at the game's zoom, so they read as dashed lines; widening them with the view or a shader line is the next part of step 3

## Roadmap
- added: "Railway step 3: track look filtered at every zoom (docs/design/rail-network.md)"

## Decisions
- ADR-0020

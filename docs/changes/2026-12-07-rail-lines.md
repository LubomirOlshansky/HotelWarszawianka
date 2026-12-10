- From the driving camera the railway's rails now read as two unbroken lines instead of dashes.

## Backlog
- fixed: railway: the rails are 0.2 m strips (0.07 m heads), under a pixel at the game's zoom, so they broke into dashes; the ballast layer's street.y is now the offset from the track's centre line (map_builder `_across0`), and ground.gdshader draws the two rails 0.72 m either side never thinner than a pixel (their ink kept), under the rail strips that stay for close-ups

## Roadmap
- added: "Railway step 3: track look filtered at every zoom (docs/design/rail-network.md)"

## Decisions
- ADR-0020

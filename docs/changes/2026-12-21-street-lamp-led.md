- Ordinary street lamps now have slim galvanised steel poles, curved arms and flat LED heads.

## Backlog
- found: until street furniture PR 3, the light pool under an ordinary lamp sits 0.4 m behind its halo along the arm (bake keeps the 1.2 m arm, the head is at 1.6 m)
- found: a store re-bake of the prebuilt city is owed for the new lamp

## Roadmap
- added: "Street furniture: Warsaw's real lamps, signs and stop equipment by street (first street pilot, then the city)"

## Decisions
- ADR-0049

## Evidence

- The single LED uses an 80-triangle mesh at every tier. The 110-triangle double LED is available in the specimen tools.
- The ordinary lamp's head, halo and wet streak use the socket at `(1.6, 9.64, 0)` along +X. The legacy model's head centre, `(1.2, 6.85, 0)`, is recorded in the catalogue. The light bake still uses a 1.2 m arm offset.
- Legacy lamp meshes are identical to main 4d464cf (hash of vertex, normal, colour and UV arrays, FurnitureModels factories vs main's MapBuilder `_shared`): lamp 465967153, lantern 1362151162, candelabra 3498704902, kp_lamp 1248127538, bent_arm 4239711599, single_pendant 222668038, double_pendant 1999195124, on both sides.
- Pool vs halo: until PR 3 the light bake's pool stays at the 1.2 m arm and the halo and wet streak sit at the 1.6 m LED head, 0.4 m apart along the arm.

- The ground, roads and buildings are drawn again on older phones such as the Nothing Phone (1).

## Backlog
- fixed: main after #1904 and #1966 drew no ground, roads or buildings on the Nothing Phone 1 (Adreno 642L, "Failed to link shaders", VkResult -13)
- found: check_shader_budget's estimate can fall while the compiled shader grows (#1966's lite building: 386 to 379 by the estimate, 395 to 396 branches in the SPIR-V)

## Evidence
Selections in the largest fragment variant, SPIR-V after inlining (`spirv-opt --inline-entry-points-exhaustive -O`):

| Shader | 7c27f613 (phone drew it) | 99de000a (holes) | here |
| --- | --- | --- | --- |
| ground | 389 | 391 | 387 |
| building, lite | 395 | 396 | 391 |

Karowa's setts at 60,000 random points against #1904: same mask, positions within 8 mm.

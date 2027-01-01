- Night drives run smoother on weaker phones at the Low graphics level.

## Backlog
- fixed: at Low, a night drive in rain was slower than by day on the Nothing Phone because of the lights, not the rain

## Evidence
- Nothing Phone, Low, night rain, the fixed bench on main 9970c35cd, p50 / p95: 20.2 / 34.7 ms; without the car's real light 2.2 / 4.3 ms less, without the lamps' pools 2.0 / 4.8 ms less, all night lights off 17.3 / 23.4 ms.
- `car_lamp` (Tiers, false at Low) leaves the car's SpotLight3D off; the light fan and the glowing lenses stay. `--gfx=car_lamp=true` brings it back.
- The old Adreno's ground and building shaders take the pools from `pool_smooth`, the same light as `pool_bands` at `soft` 1 without the bands that value throws away.

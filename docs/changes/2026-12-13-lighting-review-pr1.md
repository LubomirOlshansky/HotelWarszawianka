- Rainy nights are easier to read: the lamps light more of the wet road between them, while the reflections stay the same.
- Other drivers' cars at races and meets now throw the same soft headlight beams as the traffic, and your own headlights fade in at dusk instead of switching on all at once.
- Glass roofs fade into their night look, cloud shadows leave every surface when it rains, and the daytime rain haze looks the same at every graphics quality.

## Backlog
- fixed: wet lamp pools kept ~8% of their dry strength between lamps (pool edge curve + wet asphalt lit as near-black); grass and under-viaduct roads got the wet dimming with no streak to replace it (lighting review 2026-12-13, rows 1 and S2)
- fixed: the daylight rain veil scaled with the tier's streak density (Low 0.07, Medium 0.13, High 0.18); post now takes `rain` and `rain_density` apart (check_grades)
- fixed: rivals, street meet and loud cars used the old headlight_pools path (red disc, banded beams); check_tail_streaks now fails on any old caller
- fixed: the player's headlight emission and SpotLight switched on at lights_on 0.001 (start of golden hour); they now scale with the clock (check_tail_streaks at lights 0.3)
- fixed: glass_roof albedo jumped at sunset/sunrise (check_night_sync)
- fixed: moving cloud shade stayed on buildings, people and trees in rain (common.gdshaderinc cloud_shade; noise skipped when its weight is 0)
- fixed: helicopter searchlight geometry and surface queries ran with the searchlight off
- fixed: wet lamp streaks ignored the tunnel cutaway (floating reflections over an opened tunnel; check_wet_streaks)
- fixed: screen-space reflections cut off with a hard line at the screen edge; they now fade there
- found: typed and Old Town facade glass still switch albedo at the dusk threshold (building.gdshader ~246, ~297)
- found: fixture poles and halos can disagree at a tunnel cut edge (pole foot vs lamp head)
- found: SSR side colour taps are still not depth-checked (needs 2 extra depth reads per hit; bench first)
- found: tools/night_readability.py (N3) compares night shots before/after; the next night-look PR (N1 revised, grass at night, N2 roofs) must pass it

## Decisions
- none: fixes and tuning inside existing owners (night.gdshaderinc pools, weather.gd post rain, Models.headlight_pools); visible default change: Low and Medium's daylight rain veil rises to High's 0.18 (it had scaled with streak density 0.4/0.7), so daytime rain looks greyer on those tiers (phone row 22zzrainveil1)

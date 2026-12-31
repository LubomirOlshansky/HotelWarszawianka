- Northern Nowy Świat has real shops now: the 18 houses from number 47 to 68 get their own doors, windows with goods, awnings and signs you can read from the car, by day and at night. Kamienica Mikulskiego gets its columns.

## Backlog
- fixed: every shop on northern Nowy Świat was the same blue glass with an empty sign and no door
- found: the KEBAB board on Nowy Świat 54/56 crosses the first-floor windows (kebab_stands.json)
- fixed: three old neon signs (BUTIK ZOFIA, GALERIA NIEPOJĘTA, FOKSAL PRZY WINYLU) hung over the new shop fronts at night as unreadable glow
- fixed: shop posters in the ground-floor kit flickered against their window frames
- found: Nowy Świat 58's empty awning frames should run the whole width of the house, the balcony part only takes one width for both

## Evidence
Spec measured from panoramas; `check_fronts.gd` (nswiat_north 17 houses, centrum_blocks 31), `check_site_ground.gd`, `check_sites.gd` and `check_colliders.gd --through --sectors=-1,-1` are green. Budgets are the finished build + 20 %, set once:

| House | Budget before | Budget now | Triangles |
|---|---|---|---|
| nswiat_north_235 | 3250 | 4450 | 3730 |
| nswiat_north_234 | 4350 | 6300 | 5294 |
| nswiat_north_233 | 2450 | 3250 | 2683 |
| nswiat_north_227 | 3600 | 4000 | 3233 |
| nswiat_north_6634 | 3150 | 3750 | 3116 |
| nswiat_north_226 | 3550 | 4400 | 3669 |
| nswiat_north_225 | 3100 | 4350 | 3599 |
| nswiat_north_222 | 5000 | 7000 | 5771 |
| nswiat_north_7024 | 2250 | 3100 | 2556 |
| nswiat_north_221 | 2200 | 1800 | 1474 |
| nswiat_north_6859 | 3350 | 5250 | 4377 |
| nswiat_north_201 | 2600 | 2950 | 2782 |
| nswiat_north_220 | 1850 | 2400 | 2000 |
| nswiat_north_217 | 5000 | 6700 | 5491 |
| nswiat_north_216 | 2400 | 3100 | 2542 |
| nswiat_north_223 | - | 7600 | 6217 |
| nswiat_north_224 | - | 1800 | 1490 |
| centrum_blocks_389 | 3300 | 4450 | 3680 |

One view behind the car at (-389, -203): 157 draw calls against 154, with one more sector in full detail in the new run; the sector file holds 96 resources before and after. Not measured on a phone.

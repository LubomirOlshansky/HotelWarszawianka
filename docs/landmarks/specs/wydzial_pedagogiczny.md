# Wydział Pedagogiczny UW

## 1. Identity

The former school at Mokotowska 16/20 has an I-shaped plan, square projecting ends, a long run of pale window piers and a flat slate-grey roof. Five levels read from the street, including a low base. The University confirms the address, entry ramp and all-night porter. [Faculty accessibility statement](https://www.pedagog.uw.edu.pl/deklaracja-dostepnosci/)

## 2. Massing

3D check: refs/wydzial_pedagogiczny/3dtiles/wydzial_pedagogiczny_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -383,1370,-295,1515 --heights`. The capture's source log is dated 2026-12-04. From (−328.3, 1406.7) run 68.5 m south-southwest along (−0.389, 0.921), with positive depth toward the garden.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Teaching range at −336, 1443 | Named 924 m² outline, 37 corners, 18 × 68 m, h 17.5 m, LoD2 roof band 23 m | Five levels at about 3.7 m each plus the plinth and roof edge. Long straight middle with shallow steps near its ends | fixed: one continuous roof at 21.4 m and a simplified body retaining the shallow steps |
| North end block | First 11 m of the same outline, 17.5 m wide | Full-width head on both sides, roof level with teaching core. Four pale long skylights on top | match: keep the full width, with 3–4 m projection on each side of the waist |
| South end block | Last 11 m of the same outline, 17.5 m wide | Matching square head at the same height. Five pale long skylights on top | match: keep the full width and separate the two skylight groups |
| Roof ridges and plant | Minor variations within the 23 m band | Two low transverse breaks over the middle and service clusters beside both end skylight rows | fixed: use a flat roof, two upstands and grouped low housings |
| Tall building at −355, 1501 | 531 m², tag 27.4 m, LoD2 around 34 m | High pale party wall at the south end, behind a clear gap | not ours: separate building toward Plac Zbawiciela |
| North return at −312, 1390 | 226 m², tag 24.1 m, separate LoD2 run | Pale housing edge past the north end of the garden | not ours: north court range |
| North housing at −299, 1376 | 1193 m², tag 20.8 m, LoD2 26–28 m | Wide light residential block with grey roof | not ours: beyond the north garden |
| South court range at −329, 1501 | 666 m², tag 20.8 m, LoD2 23–24 m | Grey-roofed residential wing beyond the south party wall | not ours: separate south range |
| Across Mokotowska at −357, 1389 | 299 m², tag 17.5 m, separate LoD2 run | Long street wall opposite the northern end, light roof | not ours: opposite frontage |
| Across Mokotowska at −368, 1410 | 280 m², tag 17.5 m, LoD2 14–19 m | Lower frontage opposite the middle | not ours: opposite frontage |
| Part at −358, 1515 | 52 m², tag 7.6 m, LoD2 about 7 m | Low piece at the end of the southern block | not ours: beyond the south end |
| Part at −370, 1424 | 62 m², tag 7.6 m, very low LoD2 | Small element within the opposite frontage | not ours: across Mokotowska |
| Part at −375, 1377 | 117 m², tag 7.6 m, LoD2 around 10 m | Small roof tucked behind the northern street row | not ours: beyond Mokotowska |
| Part at −378, 1440 | 64 m², tag 7.6 m, LoD2 mostly 0–1 m | Low piece beside the small pitched building opposite | not ours: across Mokotowska |

## 3. Facade

The west front along Mokotowska has a three-axis end at each side, a two-axis recessed joint at the north, one blind or narrow stair position at the south, and 14 closely spaced central axes. Read as `[1,1,1, -0.55, 0.8,0.8, 1,1,1,1,1,1,1,1,1,1,1,1,1,1, -0.7, 0.8, 1,1,1]`. Use `kit_lesenes` and `kit_casements` with Bars.TEE and a shade under the roof lip. Four upper rows share the piers, with a shorter fifth row in the dark plinth. On the short end returns use four dressed bays per end and a darker seam at ground. The east garden front has smaller panes in the same structural division and a blind margin at each joint. Place the ramp and glazed door below the main steps near the middle of the street front.

## 4. Roof

The slate-grey roof in `refs/wydzial_pedagogiczny/3dtiles/wydzial_pedagogiczny_top.png` has a thin pale rim and two modest upstands across the waist. The rim rises 0.35 m and has a 0.32 m coping readable from above. Use four north and five south shallow pale rooflights, with small service caps clustered on their inboard ends. Leave the centre mostly clear.

## 5. Colour and material

Warm buff plaster `#aa9986`, pale stone piers `#d2c6b0` and ivory window frames `#eee9df`. The roof is slate grey `#656974` and lower walls carry dark stone `#77756e`. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Run collision along the stepped body. Keep the east lawn free of new structures. On Mokotowska, allow for the steps and accessible ramp at the recessed entrance. The sign can read “Wydział Nauczania” in small plain letters without a university logo.

## 7. Night and hours

Night check: no night photo (faculty and address searches found daylight views), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Mokotowska door and porter station | warm neutral | all night | kit_lobby |

By day and in rain: The west wall takes the afternoon sun and the garden panes mirror the morning sky. The narrow entry reflection stays close to the steps on wet pavement.

## 8. Detail level and budget

L2 triangle budget 2100. Phase 2 plan 1902 triangles, including 360 for the stepped mass, rooflights and entry light. Shots: top and full turntable, then street and garden at day, dusk, night and dead of night after massing approval.

```sh
python3 -I tools/facade_budget.py casement_dressed:88 casement:24 panes:112 lesenes:2:23 canopy:1 shade:6 --base=360 --budget=2100
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | I-shaped prism | 68.5 × 17.5 m including ends, 21.4 m to rim | Mokotowska outline | M_STONE buff plaster | Square end blocks and long narrow middle |
| roof | flat cap, upstands and rim | 0.35 m coping with two low roof breaks | full range | M_STONE slate grey and stone | Continuous roof line |
| rooflights | shallow rectangular caps | four north and five south, about 1.5 × 3.0 m | outer ends of roof | M_STONE pale grey | Two groups on the end blocks |
| street | grouped casements, piers and shaded head | central 14 axes and two projecting ends across five rows | Mokotowska | M_PANE and M_STONE | Vertical pale stone panels |
| garden | simple panes | up to 112 panes including the lowest row | east side | M_PANE | Repeated school windows |
| entry | glazed recess, steps and ramp | one entrance bay | middle of Mokotowska side | M_STONE and M_PAVILION | Warm porter station |

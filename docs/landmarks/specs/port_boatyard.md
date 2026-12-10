# Plac Szalup · port_boatyard

## 1. Identity

A squat two-storey harbour office, a longer pale-blue maintenance shed, and boats on stands or trailers either side of the yard lane.

## 2. Massing

3D check: refs/port_spit/3dtiles/port_spit_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Harbour office (1317,777) | no building in 1270,710,1352,905 | two floors, about 7.4 m, shallow dark flat lid, short transverse wing | fixed: add grey office on west bank |
| Workshop (1316,760) | no outline | one high bay, about 24 × 12 m, low pale-blue gable | fixed: add shed north of the office |
| Service lean-to | no outline | low light-roofed bay west of main shed | fixed: add narrow low volume |
| Storage rows | no building outlines | rows of dry hulls beside the lane and north of the shed | fixed: leave the service lane open |

The mapped quay walk and service road establish placement. Heights and shapes come from the orbits, GUGiK aerials and street images.

## 3. Facade

Use the blue-grey office and upper window strip from F's archive and Panoramax 77f5a989. Group the west-facing office windows [2,1,1,1,-1,2]. The end with mural colours gets abstract blue and sand areas. The shed opens onto the hardstand with wide doors [2,2,-1,1] and a short high window band behind.

## 4. Roof

The port_spit top view shows a charcoal flat lid over the office and a larger pale blue shed roof. Keep the lean-to below both.

## 5. Colour and material

Blue-grey #81909a office, sand #bd945c accent and dark metal #38454d frames. Silver-grey workshop with #9fb6c3 roof. Shared stone and pane materials.

## 6. Ground

Boats sit on trailers and cradles either side of the service lane, with tow bars and dark wheels. Keep the public walk clear.

## 7. Night and hours

Night check: refs/port_boatyard/night/port_boatyard_dusk.jpg 2025-12-17

Family: bridge and river

Profile: industrial

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | service entry beside the shed | warm white | dusk to dawn | kit_edge_line |

The blue-hour street image shows a dark office under warm street lamps. The service entry light is an approximation for the hidden yard face.

By day and in rain: The upper band reflects blue sky. The working light marks the wet shed threshold at dusk.

## 8. Detail level and budget

L2 triangle budget 1800, including up to 15 dry boats and supports.

    python3 -I tools/facade_budget.py gateway:7 ribbon:3:5 casement_dressed:10 shade:4 --base=1400 --budget=1800

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| office | two-storey flat prism | about 16 × 10 m | south of shed | M_STONE and M_PANE | dark lid and upper sashes |
| shed | low gable and lean-to | about 24 × 12 m | west of service lane | M_STONE | pale blue roof |
| hardstand | existing city yard | open service lane | west bank | city ground | access between storage rows |
| dry boats | tapered hull and cradles | 4–7 m | storage rows | M_STONE | mixed covers and stands |

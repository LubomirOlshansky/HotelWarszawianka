# Majami Wawa · port_majami

## 1. Identity

A dark timber deck under willows, low service cabins, stretched canvas, festoons and two small fires by a river landing.

## 2. Massing

3D check: refs/port_spit/3dtiles/port_spit_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Terrace and cabin (1404,687) | 383 m² irregular retail outline, 14 m tag | open deck to north, low dark service cabin toward street | fixed: split the outline into deck and one-storey cabin |
| Small kiosk | no separate outline | small timber unit by terrace | fixed: add subordinate volume |
| Canopy and garden | within mapped complex | shallow canvas and open timber rail among trees | fixed: use shallow stretched sails |
| Landing | absent, F's boarding photo | low floating deck with white sides | differs: retain existing safe landing placement relative to race fleet |

Scan 1350,630,1450,736. The race pontoon is a separate activity farther east.

## 3. Facade

Modest [2,-1,1] grouping of openings on the service cabin towards the deck. A broad hatch, dark jambs, open rails and slim poles. Parody name on terrace.

## 4. Roof

Low charcoal service roofs under the trees. Undulate the red and tan canvas using F's deck-side and evening images.

## 5. Colour and material

Dark stained timber #584335, honey hatch #b68b56 and dark frame #332d29. Red-orange #c64d37 and sandy #cbb99e canvas. Shared M_STONE, M_PAVILION and M_LAMP.

## 6. Ground

Retain rail, small fires, chairs and river landing. Leave some timber deck open between the sheltered areas.

## 7. Night and hours

Night check: refs/port_majami/night/02-miami-canopy-evening.jpg 2026-12-03 (review date, exposure date unavailable)

Family: neon and letters, bridge and river

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | under the sails and over the fire bowls | warm cream and ember orange | dusk through night | M_LAMP |
| lobby | timber bar hatch toward deck | warm amber | dusk through evening | kit_lobby |
| letters | parody name on terrace rail | coral | dusk to dawn | neon atlas |

By day and in rain: The canvases take the late light above dark timber. At night, the festoons and lettering give small warm highlights over the wet boards.

## 8. Detail level and budget

L3 triangle budget 4200, including terrace and floating landing.

    python3 -I tools/facade_budget.py shopfront:1 casement_dressed:2 gateway:2 --base=3700 --budget=4200

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| deck | low platform | about 17 × 10 m | north tip | M_STONE | timber rail |
| cabins | two low prisms | 2.6–3.1 m | towards street | M_STONE | bar and kiosk |
| sails | four flat panels each | two canvases | over deck | M_STONE | shallow canopy |
| lights | festoons, embers, letters | local | rail and fire bowls | M_LAMP and atlas | evening identity |

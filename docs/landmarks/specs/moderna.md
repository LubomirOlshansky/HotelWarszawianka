# Moderna Powiśle: spec

Site key `moderna` in `game/scripts/landmarks.gd` (`_find_moderna`, `_build_moderna`). Written
2026-11-02 in a cloud thread from the OpenStreetMap outline and height and the developer's
listing (rynekpierwotny.pl); no photo reachable and no LoD2 here. It replaces the plain block.
Rebuilt 2026-12-26 from Google's 3D view (eight sides and the top) and open street photos, all local refs only.

## 1. Identity

Moderna Powiśle, Zajęcza 1A, 51 flats: the developer joined a restored pre-war tenement ("fine
plaster") to a new wing with large glass surfaces, ground floor plus six, two-level penthouses.
The card uses a parody of the developer's name: "Modernka Powiśle", PL "Z jednej strony odnowiona
przedwojenna kamienica, z drugiej nowe szkło i penthouse'y. Wisła trzysta kroków stąd."

## 2. Massing

3D check: refs/pw_zajecza_n/3dtiles/pw_zajecza_n_top.png 2026-12-26 (and the eight side views)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| old house | one outline of 36 m, 14.2 m high | the north-east half of the front, cornice at 13.6 m, a glazed storey on top | fixed: it was a front strip along the whole outline |
| new house | the same outline | the south-west half, 17.8 m | fixed: grey frame with glass balconies |
| penthouse | not told apart | set back, to 21.2 m | fixed: 3.8 m higher than before |
| rear roof | flat | half built in the older aerial | differs: kept plain, no later view of it was found |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-west | Zajęcza | 225 | refs/moderna/street/map_1140006179883727.jpg, refs/moderna/street/map_365007712474288.jpg, refs/moderna/street/map_261122205794514.jpg | yes | the white old house beside a pale grey frame with glass and glass balconies, shops below |
| south-west | the neighbour's yard | 315 | none (a yard wall, 3D view only) | no | a plain pale party wall |
| south-east | the yard | 45 | none (closed yard, 3D view only) | no | single windows |

Both halves stand on one glazed shop floor of 3.8 m. The old half has five window columns and a cornice, the new
half four floors of glass behind glass balconies.

## 4. Roof

Flat and grey, a lighter band round the penthouse.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Old house | #dcd4c6 | M_STONE |
| New frame | #b6b5ae | M_STONE |
| Glass | #4c5966 | M_PANE, M_SKIN S_RIBBON |
| Roof | #686b6e | M_STONE |

## 6. Ground

Car collision follows the mapped outline; the pavement and the garden come from the map.

## 7. Night and hours

Night check: no night photo (the open photos of 2021 and 2022 are by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | lit windows and the ground floor's glass only | none | all night | none, the real house has no facade light |

By day and in rain: the glass half mirrors the street, the old half stays matt; the shop floor shows in the wet pavement.

## 8. Detail level and budget

L2, 192 triangles, budget 230. Shots: from Zajęcza (`--at=306,-593`, size 50), looking south.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shops | wall | 0 to 3.8 m | Zajęcza front | S_DARK | glazed shop floor |
| old house | wall, panes, ledge | 3.8 to 13.6 m | north-east half | M_STONE | cornice |
| new house | panes, balcony runs | 3.8 to 17.8 m | south-west half | M_PANE | glass balconies |
| penthouse | prism | 17.8 to 21.2 m | front 14 m | S_RIBBON | 4 roof |

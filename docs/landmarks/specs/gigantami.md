# Kamienica Pod Gigantami (site `gigantami`)

## Identity
Two stone giants flanking the gate and holding a small balcony; the long iron balcony; grey patterned stone; the deep cornice.

## Massing

3D check: refs/gigantami/3dtiles/gigantami_top.png 2026-12-19

LoD2's mass kept in its stone skin. Street front on Aleje Ujazdowskie from (-32.1, 763.1) to (-27.7, 793.6), 30.8 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street range (the front) | footprint x -32.1..7.9, z 757.7..793.6, LoD2 mass kept in the stone skin | A four-storey stone front with a deep cornice and a balustraded attic, the gate with two giants in the middle | match: the front keeps LoD2's mass; the builder dresses the west face |
| Rear and court | the rest of the footprint | Courtyard roofs behind the range | match: skin only, nothing added |
| Neighbour to the south | not in the outline | Ławrynowicza's red and yellow brick house (own site) | not ours: Ławrynowicza's own site dresses it |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west (the avenue) | west | 90 | refs/gigantami/streetview/gCdBXaHazgN3bCZRdxICRg_h151.jpg | yes | nine bays on a banded stone ground floor, the gate with two giants holding a small balustraded balcony, the long iron balcony on the second storey, the deep cornice |
| north | north | 180 | none (a party wall against the neighbour, hidden from every street) | no | blank party wall in LoD2's skin colour |
| south | south | 0 | none (a party wall against Ławrynowicza, hidden from every street) | no | blank party wall in LoD2's skin colour |
| east | east | 270 | none (the court, no street sees it) | no | the court wall, plain, in LoD2's skin colour |

Banded ground floor to 4.9 m, four upper storeys, nine bays of 3.42 m, pilasters round the middle bays, gate in the centre bay.

## Roof
LoD2's roof, behind a balustrade at 22.4 m.

## Colour and material
Stone #b5ae9f, base #a29b8c, pale #cfc8b8, iron #2b2d2e, glass #2e3840; M_STONE.

## Ground and night
Giants on piers at the gate. Night windows from the skin on the other faces.

## Night and hours

Night check: no night photo (searched; every public photo of the gate is daylight, the uplight under the giants is F's brief), family default

Family: floodlit stone

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the gate, the two giants and the small balcony, a small lamp at each plinth foot | warm cream | all night | `kit_flood(FLOOD_WARM)`, `_lbox` in M_LAMP |
| stairwells | the window columns on the nine bays | warm, a few lit | by the hour | `_lit` panes |

By day and in rain: grey patterned stone, the giants a step paler; the wet avenue mirrors the warm gate.

## Detail level and budget
L2 (no real night photo found, so not L3), triangle budget 4400 (exception: the two atlantes, about 260 triangles each, over the old 4000). Shots: the street front from Aleje Ujazdowskie.

## Parts table
| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | slab | 30.8 x 21 m | street face | M_STONE | stone |
| windows | boxes | 9 bays, 4 storeys | front | M_STONE | rhythm |
| balcony | slab, iron rail | 7 bays | y 9.2 | M_STONE | long balcony |
| giants | two marble atlantes, arms up under a stone block, uplit at night | 3.4 m | gate | M_STONE (floodlit) | giants |
| cornice | boxes | full front | y 20.6 | M_STONE | cornice |

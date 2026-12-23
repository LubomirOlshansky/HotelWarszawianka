# Kamienica Pod Gigantami (site `gigantami`)

## Identity
Two stone giants flanking the gate and holding a small balcony; the long iron balcony; grey-brown worm-patterned stone blocks on the two lower storeys; the deep bracketed cornice.

## Massing

3D check: refs/gigantami/3dtiles/gigantami_top.png 2026-12-23, with gigantami_h060.png for the front: one straight street front, a closed court behind it, flat dark roofs

LoD2's mass kept in its stone skin. Street front on Aleje Ujazdowskie from (-32.1, 763.1) to (-27.7, 793.6), 30.8 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street range (the front) | footprint x -32.1..7.9, z 757.7..793.6, LoD2 mass kept in the stone skin | A five-storey stone front about 29 m tall, one storey over No. 26, with a deep bracketed cornice, the long balcony over the second storey, the gate with two giants in the middle | match: the front keeps LoD2's mass; the builder dresses the west face |
| Rear and court | the rest of the footprint | Courtyard roofs behind the range | match: skin only, nothing added |
| Neighbour to the south | not in the outline | Ławrynowicza's red and yellow brick house (own site) | not ours: Ławrynowicza's own site dresses it |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west (the avenue) | west | 90 | refs/gigantami/streetview/YQ6Nc-94t3WZgA40CAidLg_h095.jpg | yes | nine bays: a smooth plinth with cellar lights, two tall storeys of vermiculated blocks, the gate with two different giants holding a small balustraded balcony, the long iron balcony, three smooth storeys with four fluted pilasters, the bracketed cornice |
| north | north | 180 | none (a party wall against the neighbour, hidden from every street) | no | blank party wall in LoD2's skin colour |
| south | south | 0 | none (a party wall against Ławrynowicza, hidden from every street) | no | blank party wall in LoD2's skin colour |
| east | east | 270 | none (the court, no street sees it) | no | the court wall, plain, in LoD2's skin colour |

Heights measured on the June 2026 panoramas (m over the pavement): plinth 1.85, ground windows 1.95 to 5.95, gate arch radius
1.23 springing at 4.3, giants 1.75 to 6.2 under blocks to 6.9, small balcony rail to 8.35, first-floor windows 8.2 to 11.15, the long
balcony 12.45, upper storeys at 13.0, 17.85 and 22.6, capitals 25.2 to 26.4, cornice top 28.35. Nine bays of 3.42 m. The front stands
0.44 m out of the mapped line: LoD2's own wall leans out to 0.39 m at the north end.

## Roof
LoD2's roof, behind a low attic at 29.0 m.

## Colour and material
Colours are the `GG_*` constants in fronts.gd: warm brown blocks with dark joints, a paler smooth stone above, white marble giants with a
side light baked into their faces, black iron; M_STONE.

## Ground and night
Giants on plinths at the gate, a planter before each. On the pavement: three bollards each side of the gate's drive, the low rail round
the grass strip and two timber planters (`_gg_pavement`); the setts, the grey cycle path and the dry grass are `tools/ujazdowskie_ground.py`. Night windows from the skin on the other faces.

## Night and hours

Night check: no night photo (searched; every public photo of the gate is daylight, the uplight under the giants is F's brief), family default

Family: floodlit stone

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the gate, the two giants and the small balcony, a small lamp at each plinth foot | warm cream | all night | `kit_flood(FLOOD_WARM)`, `_lbox` in M_LAMP |
| stairwells | the window columns on the nine bays | warm, a few lit | by the hour | `_lit` panes |
| windows beside the gate | the four next to the giants | never lit | always | a bright pane behind a giant swallows him |

By day and in rain: grey patterned stone, the giants a step paler; the wet avenue mirrors the warm gate.

## Detail level and budget
L2 (no real night photo found, so not L3), triangle budget 8200 (exception, 2026-12-23: 7,975 measured; two different atlantes, the vermiculated blocks with their worm marks, three iron balconies, the stone balusters and the pavement before the gate). Shots: the street front from Aleje Ujazdowskie.

## Parts table
| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | slab | 30.8 x 28.4 m | street face | M_STONE | stone |
| windows | boxes | 9 bays, 5 storeys | front | M_STONE | rhythm |
| balcony | slab, iron rail | 9 bays | y 12.45 | M_STONE | long balcony |
| giants | two marble atlantes, arms up under a stone block, uplit at night | 4.4 m | gate | M_STONE (floodlit) | giants |
| cornice | boxes | full front | y 27.7 | M_STONE | cornice |

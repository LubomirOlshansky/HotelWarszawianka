# Torwar II

## 1. Identity

The 1996 indoor rink at ul. Łazienkowska 6A, Ujazdów, sits west of
the Torwar arena. It reads from above as two broad terracotta roof
planes with a raised blue-grey ridge skylight. A pale two-storey rim
with a brick-coloured base and a transverse entrance stair faces
Łazienkowska. [ARCHIwum Warszawy lat 90.](https://archiwumlat90.pl/obiekty/obiekt/?id=329)
[Centralny Ośrodek Sportu accessibility statement](https://cos.pl/5156/deklaracja-dostepnosci)

## 2. Massing

Use the named 14-point `centrum.json` outline. Its northwest core
corner is (1103.2, 1265.5). Local east follows the first edge
(0.9977, 0.0685), with depth measured south. The rink is one tall
clear-span hall around the ice, with two usable levels in the lower
perimeter and no court. Heights below are above the lowest footprint
ground. The separate Torwar arena and its service buildings stay on
their existing city geometry.

3D check: refs/torwar2/3dtiles/torwar2_top.png 2026-12-01

Map measurements use `python3 -I tools/massing_parts.py 1089,1266,1177,1319 --heights`
and the surrounding box `1000,1220,1225,1380 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Rink shell and two roof slopes | One named 86 × 48 m outline, 3864 m², h 17 m. LoD2 has a 14 m band over 2440 m² and a 15 m band over 574 m² | Dark hall walls under two nearly level terracotta planes. The north wall spans the full height. The roof rises gently towards the south and meets at the north–south middle seam | fixed with a roughly 69 × 42 m hall and broad eaves at 13.3 m north and 15.4 m south, with a shallow 0.55 m rise towards the seam |
| Ridge skylight | No separate footprint. Narrow raised strip in LoD2 | One raised, pitched blue-grey strip, ending short of both gables. Red roof continues north and south of it | fixed with a roughly 31 × 4.5 m ridge monitor, about 1.9 m above the adjoining roof |
| West and south rim | West step begins about 13 m back from the north edge. Lower roof band about 9 m across the wings and entrance range, 777 m² in all | Two-storey pale service wing along the west, turning across the south as a continuous flat red deck. West return is about 11 m deep. The rim has a jog near the southwest corner | fixed with the mapped steps and a flat 9.1 m roof distinct from the upper hall |
| East return and low south ledge | East step begins about 13 m back from the north edge. LoD2 has a 5.2 m band at the southeast front edge | Narrow red lower rim on the east with a two-storey service wall. A low projecting red roof is visible on the eastern stretch of the street front | fixed with the mapped east return, an inset upper face at the southeast and a 5.2 m deck over the projection |
| South stair and canopy | Beyond the mapped wall, without a separate outline | West-to-east stair rises along the facade to a central landing under a small blue-grey canopy | fixed with an approximately 11 × 5 m stair, 4.3 m landing and 6 × 6 m canopy |
| Torwar arena and east service ranges | Arena named separately, street block `25844922`. Nearby parts at (1199, 1314) and (1201, 1262) have 14 m and 4.3 m tags, with roofs near 8 and 6 m in LoD2 | Large dark arena roof with its own flat annexes across the service lane. A narrow connector crosses the lane | not ours. The arena and its extant annex coverage stay with the existing arena site and neighbouring map geometry |
| West and south surroundings | Parts near (1010, 1317), (1006, 1300), (1015, 1351), (1036, 1349) and (1165, 1364) | Separate low roofs, small service structures and parking-area objects beyond the rink forecourt | not ours. Keep their existing map treatment |

## 3. Facade

Use the supplied south and side captures as the bay evidence. The
Commons, COS and parking image downloads were inaccessible, so the
window widths and the smallest dark openings are approximate.

- South upper rim, west to east, reads as a sign bay, then three
  windows, a gap, two smaller bays, four regular bays, one isolated
  opening, the stair/landing interruption, three narrow high panes,
  a pair of taller panes and a six-bay east run above the low ledge.
  Starting weights for `kit_rhythm` are
  `[-2, 1, 1, 1, -0.8, 0.8, 0.8, 1, 1, 1, 1, -0.8, 1, -4, 0.55, 0.55, 0.55, 1, 1, -0.8, 1, 1, 1, 1, 1, 1]`.
  Match the large dark shop/door openings at the west end of the base,
  smaller punched base windows through the middle, the entry mass at
  the stair and a second door group below the east ledge.
- West return, north to south, shows four windows, a group of three,
  a tall recessed door field, and three more windows. Use
  `[1, 1, 1, 1, -0.6, 1, 1, 1, -1.6, 1, 1, 1]`.
- East return, south to north, shows seven small upper windows with a
  taller recessed service-door field near the middle. Use
  `[1, 1, 1, -1.5, 1, 1, 1, 1]` with the base openings positioned under
  the photographed groups.
- North is the tall dark back of the hall. Keep it largely blind.
  Reproduce only any confirmed small openings with `kit_panes`.
  Above the low wings, keep the high walls dark and mostly blank.

Use lean `kit_casements` with `Bars.NONE` or a single mullion on the
larger bays. Use square `kit_gateway` recesses for the three dark
street-level openings at the west end, `kit_shopfront` for the glazed
door at the upper landing and `kit_shade` under the deck and east ledge.
The west sign bay is a blank interval in the rhythm.

## 4. Roof

The top capture shows two shallow red roof planes with a long
north–south seam. Keep the blue-grey pitched monitor continuous with
closed ends and mark its repeated panels with subtle colour changes.
Red flat decks wrap the west, south and east, leaving the north wall
exposed. The compact duct group sits on the east deck. Low vents
punctuate the south and west decks.

## 5. Colour and material

Use pale grey-beige cladding `#c4c2b9` for the rim wall, brick red
`#a06353` for the base accent up to 3.2 m and dark blue-grey `#41536b`
for frames and doors. The taller hall walls are charcoal grey `#565964`.
Use muted terracotta `#a35f62` on the high roof, `#99575a` on the
flat deck and `#4e5b69` on the monitor. Use existing M_STONE for the
masses and M_PANE for the casements and timed lobby glazing.

## 6. Ground

The Łazienkowska forecourt serves the ground-level doors and the
raised central landing. Keep the canopy open below its blue-grey slab,
with a brick-coloured stair flight and handrail rising from the west.
Keep the parking and the arena service lane outside the model.
[Centralny Ośrodek Sportu accessibility statement](https://cos.pl/5156/deklaracja-dostepnosci)

## 7. Night and hours

Night check: no night photo (night searches yielded the neighbouring arena or interior skating views), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | three glazed leaves at the street-level rink entrance under the east ledge | warm white | dusk through evening opening, dark by the dead-of-night phase | kit_lobby with closes enabled |

By day and in rain: Low sun warms the south and west rim and the skylight picks up the sky. Wet paving catches a small pool of light at the rink entrance during evening opening.

## 8. Detail level and budget

L2 triangle budget 1150, fixed before the build from a 1024-triangle
estimate. The base allowance covers the roof and skylight, shell,
decks, entry stair mass and simple roof plant.

```sh
python3 -I tools/facade_budget.py casement_dressed:51 panes:18 shopfront:6 canopy:2 shade:7 lesenes:1:12 --base=250 --budget=1150
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | tall hall and two shallow roof slopes | 69 × 42 m, 13.3–15.4 m eaves | inside named footprint | M_STONE charcoal and terracotta | broad hall silhouette |
| monitor | pitched ridge skylight | about 31 × 4.5 × 1.9 m | centred on north–south seam | M_STONE blue-grey mass | long raised roof light |
| rim | stepped flat-roof ranges | about 9.1 m high, plus 5.2 m ledge | west, south and east perimeter | M_STONE pale grey and brick red | low two-storey wings |
| access | stair wedge and flat canopy | 4.3 m landing, canopy to 7.0 m | south, near centre | M_STONE pale sides, brick red flight, blue-grey lid | projecting entry |
| openings | kit_casements, kit_shopfront and kit_shade | grouped two-level openings | low rim | M_PANE, M_STONE | street and service bay rhythm |
| lobby | kit_lobby with closes enabled | one door group | street level below east ledge | M_PANE warm white | evening entrance |

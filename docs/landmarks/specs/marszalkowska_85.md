# Marszałkowska 85

Marszałkowska 85 at (-744, 823) stands on the west side of the avenue just south of Wspólna and faces east. The broad open loggia stack identifies the building in `refs/a_m85/street/map_1469196250442556.jpg`. Frame e labels it as building 1567.

## Identity

- Three large columns of open loggias in the southern half of the street face, joined by a pale slab edge on every floor.
- Small double casements and isolated colored balconies across the rest of the face, with a bright shop base.
- A long grey deck with short transverse roof hatches. The north end has simple rows of small windows.

## Massing

3D check: refs/aleje_marsz/3dtiles/aleje_marsz_top.png 2026-12-26 for the north roof, with h000, h090, h270 and labelled frames e and f for the rest of the slab.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| slab | 1567, tagged 30.7 m, approximately 92 m along the avenue | one long level slab with shallow street and deeper courtyard steps; the LoD2 roof averages 32 m above its lowest sample | fixed, simplify the smallest jogs and keep the major facade steps and flat felt roof |
| street loggias | inside the outline of 1567 | three wide dark openings separated by white piers and repeated slabs | fixed, recess the back wall and carve floor-by-floor openings |
| yard wing | 1573, about 17.5 m | separate lower neighbor with a pitched roof | not ours, keep its outline and LoD2 run |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Marszałkowska | 90 | refs/a_m85/street/map_1469196250442556.jpg, refs/a_m85/street/map_1514286133300990.jpg | yes | open tower of three loggia bays near the south, regular casements and alternating single balconies to its north, glazed shops below |
| north | Wspólna | 180 | refs/a_m85/street/map_528916716288891.jpg | yes | light wall with simple columns of small rectangular windows |
| west | interior court | 270 | none (the rear is read from h045, h090 and frame f) | no | staggered flat risers, stacked balconies, a darker foot at the court entries |
| south | toward the next slab | 0 | none (the long street wall is visible in the street photos, with the south return read from frame e) | no | pale end with sparse windows and the wide plaza-side strip |

The `kit_rhythm` follows four separate avenue runs with 13, 3, 3 open loggias with flanking casements, and 3 end casements from north to south. The court uses simpler grouped panes with fixed balcony stacks.

## Roof

Mid-grey felt and zinc with a pale edging. Long low roof boxes turn across the narrow plan. The southern loggia stack meets the roof under a continuous pale band.

## Colour and material

| part | colour | material |
| --- | --- | --- |
| plaster | light beige-grey #dedcd4 | M_STONE |
| slabs and joinery | warm white #eceae2 | M_STONE |
| rails | subdued blue-grey and green with pale fascia | M_STONE |
| felt | slate grey #5f656d | M_STONE |
| home glass | slate glass | M_PANE |

## Ground

The footprint supplies the walls and collision in the whole city and in the streamed city. The Wspólna crossing and the separate numbered courtyard wing are clear of the model.

## Night and hours

Night check: refs/a_m87/street/map_1141683101915926.jpg 2026-11-28, looking toward the Wspólna crossing. The near shops establish the street light level. No. 85's upper floors are distant, so their pattern follows the residential profile.

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | court entries and the street shops | warm neutral shop glass | evening and select shops late | kit_lobby, kit_shop_band |
| stairwells | courtyard risers | soft white | evening and late | kit_stair_strip |

By day and in rain: sunlight catches the horizontal white loggia slabs. Shadow sits at the back of the loggias and the glazed shops reflect on wet pavement.

## Detail level and budget

L3, triangle budget 6000 in `check_mesh_quality.gd`. The slab, shop plinth, roof and kit pieces share one building surface.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | stepped plan with flat deck | 92 m along the avenue, about 31 m high | south of Wspólna | M_STONE, M_PANE | open south loggia tower and checkerboard balconies |
| shop base | glazed plinth | 4 m tall | under the avenue face | M_STONE, M_PANE | silver shop divisions above a grey foot |
| yard | stepped secondary faces | full length | behind the avenue | M_STONE, M_PANE | spaced balcony stacks and stair glazing |
| hatches | shallow roof housings | about 4–6 m long | scattered along the deck | M_STONE | grey felt silhouette |

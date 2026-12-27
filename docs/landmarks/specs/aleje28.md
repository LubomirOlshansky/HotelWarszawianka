# Al. Jerozolimskie 28

Site `aleje28` in `landmarks/srodmiescie.gd`, the eastern parcel of the unified Aleje frontage.
The [captioned photograph of no. 28](https://architektura.muratorplus.pl/krytyka/polska/w-centrum-warszawy-strasza-pustostany-porazka-miasta-to-nie-takie-proste-aa-XLeA-hN3z-yCJi.html)
shows its position immediately west of Nowy Świat 15/17. The present street order dates to the
1952–53 unification of nos. 28–34. [Realizm socjalistyczny w Warszawie](https://zabytki.online/ksiazki/realizm_socjalistyczny.pdf#page=327)

## 1. Identity

The long brown order above the pale coursed shop base. Strong vertical strips and framed
first-floor windows end at two simpler corner bays. A nine-axis return frames the alley.
A recessed attic with a silver street slope rises behind the low warm deck of the return.

## 2. Massing

3D check: refs/aleje_rondo/3dtiles/aleje_rondo_top.png 2026-12-13

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 28 plot | `blk_28126427`, centre (−309, 246) by vertex mean, 784 m², h 17.5 m, LoD2 bands about 21 m and 26–27 m | L-shaped parcel, open on the court side. One shop floor and four upper rows below the street cornice | fixed: retain the L and the rear jogs, separate the flat and pitched roof levels |
| Avenue range | Long 46 m leg of the same ring, 12–14 m deep | Brown range, 15 axes in four upper rows, roof joins no. 30 at the west wall | fixed: continuous street cornice at about 20 m, add the recessed attic |
| Recessed attic and pitched roof | LoD2's 26–27 m band above the long range | Thirteen short street openings in a brown attic wall. Short east hip meets a flat terrace, ridge runs west into no. 30 | fixed: set the attic back 1.45 m from Aleje, eave about 23.5 m and ridge about 26 m |
| East return and rear shoulder | Perpendicular leg of the same ring, about 27 m from pavement to back. LoD2's 21 m band | Four upper rows on the return under a full-height flat terrace. Shallow inside shoulder with dark deck and pale coping | fixed: warm flat strip and darker inner patch, keep the tall return above the low connector |
| No. 30 | Separate 580 m² ring, roughly 39 × 22 m, 26–27 m LoD2 band | Ranges share the avenue alignment, with a roof finish break above the party wall | not ours: west neighbour and continuation of the frontage |
| Nowy Świat 15/17 | Separate 601 m² retail parcel, model `nowy_swiat15` | Low mosaic connector across the passage toward the green hipped corner roofs | not ours: the connector and open gap belong to the existing model |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Al. Jerozolimskie | 0 | refs/aleje_nw/streetview/IQjFMZidtDF_qifG1Lc8Iw_h317.jpg, refs/sv_aleje_n/streetview/IQjFMZidtDF_qifG1Lc8Iw_h339.jpg, refs/sv_aleje_n/streetview/IQjFMZidtDF_qifG1Lc8Iw_h300.jpg | yes | Thirteen bays in one giant order plus two plain corner bays, four upper rows, bracketed lower hoods, cream bands, three dressed door portals and one double-width east shop |
| east | Passage toward Nowy Świat 15/17 | 90 | refs/aleje_nw/streetview/E1fPFTuF8jwf5Ua_tWVi2w_h280.jpg | yes | Nine bays total from the orbit, five clear of the connector in Street View, four upper rows. Two dark russet belt courses enclose the pale rusticated first upper floor. Dark storefronts on the foreground stretch |
| north | Court | 180 | none (enclosed court; the north face is visible in `aleje_rondo_h180.png` and `aleje_rondo_h135.png`) | no | Four simple axes across the end of the return and a plain punched grid on the inside range |
| west | Shared wall with no. 30 and inside of return | 270 | none (west party wall is concealed; the court-facing return is visible in `aleje_rondo_h045.png`) | no | Roof and street wall continue onto the adjacent parcel. Simple openings on the inside of the return |

South `kit_rhythm` from west to east `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`.
The last two axes lose the giant order and sit above one wide display. The first three taller
rows under the cornice sit between shallow strips with inset stone panels near their feet. The
lowest upper row has heavier bracketed hoods and contrasting jambs. East `kit_rhythm` from the
avenue to the back `[1, 1, 1, 1, 1, 1, 1, 1, 1]`. The east return has plain grey frames and
sills, lower rustication and a wooden portal below the first axes. No balconies or loggias.

## 4. Roof

`refs/aleje_rondo/3dtiles/aleje_rondo_top.png`, `aleje_rondo_h045.png` and `aleje_rondo_h090.png`
show the shallow asymmetric ridge, short east hip, light-grey street slope and colder grey
rear slope. Keep a low chimney group around the middle and the smaller stacks toward the ends.
The return has a flat warm grey-brown membrane, pale coping and a darker inner membrane panel.

## 5. Colour and material

Warm stone and brick brown `#a88b71`, pale coursed limestone `#ccbda2`, muted grey window
frames `#bcbdb3`. Bronze-brown lower surrounds, dark blue-grey glass and muted timber at the
portals. Cool metal and a weathered warm membrane on the roof. All use the shared building surface.

## 6. Ground

Blank shop glass, narrow wooden portals and a low plinth. The east wall reaches the pavement
and continues under the neighbouring connector. Keep the space beneath the connector clear.
The collider follows the occupied L and rear wall jogs.

## 7. Night and hours

Night check: no night photo (cloud proxy blocks Commons/Flickr), family default + curator night score docs/design/aleje-smolna-reel-plan.md

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Three framed portals on Aleje and one on the east return before the connector | warm amber, shared golden tone | dusk to dawn | `kit_lobby` M_PAVILION |

By day and in rain: low light warms the brown order and the pale stone courses. The shop
transoms pick up the sky, and in rain the portals break into short warm reflections at the foot.
The pitched roof, terrace and attic glass stay dark at night. The portals use all-night amber and
the ordinary office windows dim with the city clock. There is no dedicated flood or sign light.

## 8. Detail level and budget

L2, 3,000 triangles on one shared surface. The pre-build estimate was 2,849 triangles from
`facade_budget.py` including 1,035 for walls, roof, copings, deeper brackets and portal trim.
Take the lit top and east orbit first, both public faces at driving zoom by day, dusk, night and
late night, and the reel view at (−290, 265) by day and night.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| avenue | L perimeter walls and `kit_ledge_ring` | 46 × 12–14 m, 4 upper rows | long edge on Aleje | brown stone | long order and aligned cornice |
| return | L perimeter walls and flat deck | 27 m from front to back | east, at connector | brown stone, warm grey deck | full-height return and alley wall |
| attic | recessed cap, asymmetric double slope, `kit_chimney` | about 38.5 m, 26 m overall high | above avenue range | grey metal over brown masonry | short east hip and joined ridge |
| south order | `kit_pier_slots`, `kit_lesenes`, `kit_tenement_window` BRACKET_HOOD, `kit_casements` | 13 ordered axes and two plain | street frontage | brown stone and grey frames | lower bracket hoods and tall piers |
| east and court openings | `kit_casements`, `kit_panes`, `kit_joints` | nine east axes and four north return axes | passage and court | muted trim and blue-grey glazing | banded return and quiet court |
| shop base | `kit_display_window`, `kit_gateway`, `kit_ledge`, `kit_lobby` | one pavement level | both public fronts | limestone, bronze and warm glass | banded foot, dark bays and warm portals |

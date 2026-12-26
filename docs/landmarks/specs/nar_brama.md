# Wjazdy parkingowe Stadionu Narodowego

## 1. Identity

South and west concrete deck strips, (1443, −407) and (1288, −671). The south opening looks west into its approach and the west one south-west. Street View h092 shows the west podium's concrete edges. The garage openings are clearest from the orbit.

## 2. Massing

3D check: refs/narodowy/3dtiles/narodowy_top.png 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| south 4688 | curved 74 × 10 m, h 5 m | deck edge at open drive | match the footprint and nominal scale, follow the rising edge |
| west 4685 | curved 68 × 10 m, h 5 m | matching curved deck edge at west drive | match the footprint and nominal scale, follow the rising edge |
| end portals | outside each long footprint | square openings in short returns where the ramp closes | fixed with recessed open bays |
| stadium | independent landmark | mast ring and bowl | not ours, stadium site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West approach | river road and apron | 315 | refs/nar_sv/streetview/Ry8wTVK6tUbunvaBzMjT0g_h092.jpg | yes | Concrete podium walls and stairs in the street view. Orbit h045 and h090 resolve the lining and square portal. |
| South approach | south apron | 315 | none (tree cover and gates limit street visibility) | no | Orbit h000 and h315 show the curved wall and square end portal |
| Outer edges | grass and paths | 0 | none (partly hidden by the bank) | no | Plain low wall and coping along the deck |

## 4. Roof

Cool grey strip and narrow pale parapet rising toward the closed end. The short headers meet the deck at the returns.

## 5. Colour and material

Pale lined concrete, grey deck, pale parapet and shaded soffit in each opening.

## 6. Ground

Bed the walls into the bank. Project the south and west portal faces 5 m and 7 m over the existing lower lanes respectively, where the mapped ground has room below the soffits. Collide the walls and piers. No mapped lane goes in, so each opening ends in a dark door 2 m back, and a coping runs round every deck edge: `check_colliders.gd -- --through` found cars rolling from the bank through the decks. The terrain behind them remains the mapped bank.

## 7. Night and hours

Night check: no night photo (the reference set does not confirm garage luminaire positions), family default
Family: bridge and river
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| none | both approaches | unlit | all hours | shaded soffits and unlit voids |

By day and in rain: Pale parapets take the sun. Wet approach pavement may pick up stadium and road lighting.

## 8. Detail level and budget

L2 triangle budget 504 from 420 on the mesh check (the copings and doors that keep cars out, 26 December 2026). Review from inside both drives and from 45°.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| strip | curved sloping deck and wall | two strips near 70 × 10 m | 4688 and 4685 | concrete, grey wearing surface | follows the turning apron |
| parapet | narrow upstand | under 1 m | driveway edges | pale concrete | outlines the grey deck |
| portals | square open bays on piers | roughly 25 m each return | east and north ends | grey concrete and shaded soffit | visible open passage |

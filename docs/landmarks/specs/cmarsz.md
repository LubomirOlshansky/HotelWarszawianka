# Centrum Marszałkowska (Marszałkowska 126/134)

Site `cmarsz` in `game/scripts/landmarks/srodmiescie.gd`, centred near (-995, -87) on the east
side of Marszałkowska. Street-level refit dated 2026-12-31. The west front faces Marszałkowska and
the north front faces Świętokrzyska.

## 1. Identity

The glass office steps back above a dark shop line and a deep north arcade. Its tall pale double fins and short white LED strokes show the floors at night.

## 2. Massing

3D check: refs/first_route_a/3dtiles/first_route_a_top.png, recorded 2026-12-24. The earlier aerial
shows the building at completion, with west scaffolds and roof plant going in. The street refit uses
the mapped outlines for the soffit and shop line and the 2026-12-31 Mapillary references for the arcade.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Main shop line | 5494, h 8.9, 1,807 m² | Dark strip beneath the lower tier | fixed: dark shop front to 6.6 m on the west line and north return |
| Lower tier | 8141, h 17.8, mh 6.6, 2,133 m² | Stepped block over the west front | fixed: soffit at 6.6 m with about 7 m of west overhang and about 20 m at the north corner |
| Main tier | 6168, h 34, mh 17.8, 1,497 m² | The main roof with plant | match: 17.8–34 m |
| Top tier | 6167, h 40, mh 34, 1,257 m² | Raised block and roof at the north | match: 34–40 m |
| North shop box | 8262, h 4.4, 45 m² | Base partly hidden by the overhang | fixed: separate 4.4 m kiosk at the mapped corner |
| Arcade supports | 11610–11615, six footprints around 1 m² | Posts behind the edge of the slab | fixed: six black stone supports at the mapped positions |

The builder selects the parts by height and plan area. Part numbers identify the reference survey.
The shop line combines nearly straight edges within 9 cm so the glazing can span the mapped run.

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| west | Marszałkowska | 270 | refs/s1_cmm/street/map_1529560617658576.jpg, refs/s1_cmm/street/map_1340672596314656.jpg, refs/s1_tw/street/map_212949027044768.jpg, refs/s1_tw/street/map_3851807318229628.jpg | yes | Deep blue curved tier, white floor lines and staggered double fins, black gallery, west screen and bank windows |
| north | Świętokrzyska | 180 | refs/s1_tw/street/map_25425627060362278.jpg, refs/s1_cmm/street/map_155615376510140.jpg | yes | Deep open soffit, square stone supports, lobby on the shop return, silver SEZON above the corner box |
| south | the bank's lane | 0 | refs/s1_cms/street/map_391860370392781.jpg, refs/s1_cms/street/map_302081518065817.jpg | yes | POMARAŃCZ screen and side door, dark fins along the lane, staggered curtain-wall fins above |
| east | yard | 90 | none (no street evidence for the closed yard) | no | Dark service walls below the existing outline of the glass tiers |

The west gallery runs south to north from the phone shop to BANK ZŁOTY and BANK LISTEK. The latter
has a green square. The BIURA lobby sits on the north return, between the mapped support axes.
The shop panes reach 4.6 m with transoms at 3.0 m. Warm display backs alternate with teal
glazing along the shop line. The 1.4 m black fascias project 0.24 m and carry bold bank names.
The upper glass is #456c87. Three courses of double blades shift by a quarter bay each storey
from the soffit to 17.8 m. Upper tiers use full-height fins and thin pale floor lines.

## 4. Roof

Flat grey roofs on the mapped tiers. Glass and pale coping line the exposed edges of the 17.8 m
terrace. The top parapet, dark panels in white frames, fans, plant houses, ducts and roof names
follow the 2026-12-24 roof model.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Shop panels, frames, stone supports | #171b20, #292d32 | M_STONE |
| Shop glazing | Warm tan display backs and dark teal #526970 | M_PAVILION |
| Upper glass and exposed glass parapet | #456c87 | M_GLASS |
| Soffit, fins, roof | #babfc0, #c9d0d4, #6f7477 | M_STONE |
| Letters, downlights, LED strokes and screen | orange #ff963c, silver #c9d0d4, white #e6eef6, muted screen tones | M_LAMP |

## 6. Ground

Take the terrain 0.5 m in front of both ends of each opening. Set its sill to the high end and run the
plinth 0.3 m below the low end. Recessed doors have 0.9 m leaves, 2.4 m height, metal pulls and
projecting hoods. The street-level colliders follow the shop line, the separate kiosk and the
mapped black columns. The space between the shop line and the soffit's street edge is open.

## 7. Night and hours

Night check: refs/s1_cms/street/map_224037992454116.jpg and refs/s1_cms/street/map_4026837757391786.jpg, reviewed 2026-12-31.

Family: edge and crown

Profile: glass_lantern

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | Banks, shop rooms and lobby in alternate bays | Warm | Dusk through dawn | `kit_curtain_grid` |
| edges | West and north soffit, roughly one downlight per 6 m | Pale | Dusk to dawn | M_LAMP |
| edges | Every fourth fin, shifted from floor to floor | Cool white | Dusk to dawn | M_LAMP |
| letters | Phone shop, banks, lobby and corner shop | Orange, white and silver | Dusk to dawn | `kit_letters` |
| screen | Phone shop corner | Muted white, blue and violet | Dusk to dawn | M_LAMP |
| crown | HEJ! and SPACJE | Blue and white | Dusk to dawn | Existing roof signs |

By day and in rain: the pale fins take the low sun and the wet street reflects the staggered LEDs.

## 8. Detail level and budget

L2, triangle budget 5500, an exception for the open arcade and three modelled curtain-wall courses.
The refit measures 5,467 triangles; the budget is 5,500 since 2026-12-31 (2,500 before).

## 9. Parts table

| ID | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Shop glass | `kit_curtain_grid` | 4.6 m head, 3.0 m transom | Shop line | M_PAVILION | Slim black frames and warm alternate bays |
| Doors | `kit_door`, `kit_canopy` | 2.4 m high, 0.9 m leaves | 0.2 m behind glazing line | M_STONE | Recess, pulls and a hood |
| Panel band | `kit_ledge`, `kit_joints` | 1.4 m tall, 0.24 m proud | 4.6–6.0 m | M_STONE | Tenant signs and shop fascia |
| Phone portal | `kit_proud_block`, `kit_letters` | 6.5 m high | Southwest corner | M_STONE, M_LAMP | Black case, bright screen and orange word |
| Soffit and columns | slab and mapped square footprints | 0.23 m slab edge, roughly 1 m² columns | 6.6 m soffit over west and north arcade | M_STONE, M_LAMP | Open arcade |
| Corner shop | `kit_curtain_grid`, `kit_letters` | 4.4 m box, 1 m bold letters | North corner, letters starting at 4.75 m | M_STONE, M_PAVILION, M_LAMP | SEZON on a 1.4 m black fascia |
| Lower curtain wall | glass and canted double blades | 0.18 m blades, three floors | 6.6–17.8 m | M_GLASS, M_STONE, M_LAMP | Shifted seams and night strokes |
| Upper curtain wall | glass, full-height fins and bands | Nominal 1.35 m fin pitch | 17.8–40 m | M_GLASS, M_STONE, M_LAMP | Staggered night strokes |
| Terrace parapet | glass panels and metal cap | 0.6 m high | Exposed edges at 17.8 m | M_GLASS, M_STONE | Low glass upstand |

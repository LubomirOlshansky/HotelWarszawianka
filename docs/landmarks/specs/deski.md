# WTS DESKA

## Identity

South of Most Łazienkowski at Zaruskiego 8. The white winter tennis balloon sits beside a long silver hard-court hall. The squash clubhouse has rooftop ducts, a cyan DESKA sign and a white terrace canopy. A glass padel court stands outside.

## Massing

3D check: refs/deski_real/3dtiles/deski_real_top.png 2026-12-01

The source manifest dates the capture to 2026-12-03. Survey box (1585, 1150) to (1730, 1345). The clubhouse is two tall storeys beneath a deep roof edge and mechanical plant. The structural designer confirms the two storeys and 38 m clear span of the adjoining hall. Sports hall heights follow the roof proportions.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| hard-court hall (1649, 1232) | 7068, ~74 × 40 m along roof axes, 14 m tag | Shallow silver ridge and dark slots over pale metal walls, ~9 m at eaves | fixed: reduce height and keep the shallow ridge |
| squash, gym and bar (1610, 1242) | 5447, 26 × 22 m, 14 m tag and 8–11 m LoD2 roof | Two tall levels, deep roof edge and flat grey roof with grouped plant | fixed: ~9.6 m, keep footprint and model roof plant |
| south annexe (1621, 1287) | 1801, 21 × 14 m, 14 m tag and 4–7 m LoD2 | Low, dark red roof west of the canopy | fixed: one storey and shallow roof |
| parking shed (1681, 1294) | 7067, 15 × 6 m, 3–4 m LoD2 | Low grey roof and dark walls by the parking edge | fixed: low service shed |
| garden shed (1695, 1280) | 7066, 6 × 3 m, 3 m tag | Mostly hidden under trees beyond the lawn | not ours: leave mapped shed |
| garden building (1694, 1319) | 7074, 44 × 14 m, 4.3 m tag | Long grey wooded southeast roof | not ours: beyond the car park |
| garden part (1678, 1344) | 7075, 6 × 4 m, 4 m tag | Small roof in southeast trees | not ours: garden outbuilding |
| winter balloon | pitches 1784, 137, 1783 | White barrel with rounded ends, red-brown base, ~55 × 34 m, 11 m high | fixed: cover the three mapped clay courts |
| drive canopy | unmapped | Narrow white canopy along the annexe by the drive | fixed: open-sided terrace canopy |
| open padel | no verified outline | Owner confirms panoramic outdoor glass; the aerial date does not locate it | differs: place on the southeast lawn |
| fourth clay court | no verified outline | Owner reports a clay court under a lightweight structure | differs: infer a lightly sheltered court west of the balloon |
| parking | no identified parking outline | Grey parking court south of the lawn | fixed: parking apron with painted stalls |

## Facade

Clubhouse drive face [1, 2, 2, -1, 1] and west face [1, 1, -2, 2], with taller upper casements, vertical timber joints and shop glass below. Hall south face [-2, 1, -2, 1, -4, 1, -2] and west face [-1, 2, 2, -2], with narrow industrial glazing and dark doors. Trees screen parts of the fronts, so the rhythm is approximate. The dome is blank except for its skirt and access.

## Roof

The top view shows nine short dark strips along the shallow hall ridge. The dome rolls down at the ends. The clubhouse has a pale rim and grey rooftop ducts and plant. The south annexe is dark red, with its white terrace canopy following the drive.

## Colour and material

Cool pale grey wall and cladding, muted red-brown timber accent and charcoal window frames. Blue-grey glass, silver roof, off-white membrane, charcoal padel surface and russet clay.

## Ground

The clubhouse, terrace and parking face the south approach. The beacon is at (1628, 1328) with the existing 28 m helicopter arrival radius. The 20 × 10 m padel court stands on a striped lawn (~72 × 24 m) along the hall's south-east side, closed by a tall clipped hedge and a row of thujas; poplars line the hall side. The cage is black frame and mesh over glass, lit by four curved swan-neck poles. Cream deckchairs, a bench and a few visitors (place `deska_garden`) sit on the lawn; a paved walk runs along the hedge to the timber clubhouse, whose black outside stair climbs from a paved forecourt. The car park east of the hedge is irregular, with planted islands and lime trees (map pass `tools/deska_ground.py`).

## Night and hours

Night check: no night photo (available owner and street views do not show the complex at night), family default
Family: neon and letters, screens and shop glass
Profile: industrial

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | clubhouse approach | cyan | all night | DESKA neon |
| lobby | drive side below the sign | warm amber | all night | kit_lobby |
| flood | padel at four corners | warm white | all night | M_LAMP fixtures |

By day and in rain: Low west sun warms the clubhouse timber and silver hall. At night wet ground is darker than the lamps and glass.

## Detail level and budget

L2, 2900 triangles. Plan before build from facade_budget.py casement_dressed:25 ribbon:4:9 shade:9 --base=2220 (2626 triangles). Review top, eight orbit views and driving-zoom sheets.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hard_hall | prism and two shallow roof planes | 74 × 40 × 10 m | 7068 | silver and grey | hard-court hall |
| air_dome | segmented barrel and rolled ends | 55 × 34 × 11 m | three mapped courts | white membrane with red-brown skirt | winter tennis |
| clubhouse | prism, parapet, plant and kit_casements | 26 × 22 × 9.6 m | 5447 | brick, grey and glass | squash and gym |
| terrace | light canopy and deck | 22 × 4 m | south drive | white cloth and timber | terrace |
| annexe | prism with shallow roof | 21 × 14 m | 1801 | roof-red and brick | low west building |
| clay | four marked courts with roof covers | four surfaces | three below dome, one west | russet | winter tennis |
| padel | glazed enclosure with net and players | 20 × 10 m | southeast lawn | charcoal and blue-grey glass | padel call |
| parking | apron, stalls and service shed | ~30 × 34 m | south of lawn | grey asphalt | arrival |

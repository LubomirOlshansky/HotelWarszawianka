# Urząd m.st. Warszawy

## 1. Identity

The city offices at Kredytowa 3 occupy the former gasworks company's Art Nouveau
tenement. Its tall stone street elevation has a raised centre and a green roof.
The plain rear range turns across the courtyard, and rounded stair bays project from the
back of the street range. The historic four upper floors sit above a tall ground floor and
mezzanine. [Hereditas survey](https://lapidarium.fundacja-hereditas.pl/index.php/2022/10/28/kamienica-ul-kredytowa-3-warszawa/)

## 2. Massing

Use the 30-corner named outline. Start at (−858.7, −446.3), with the street axis pointing
west-southwest along (−0.942, 0.335). The 34 m street building is about 16 m deep.
The rear office wing follows the east drive, turns west across the yard and leaves a
narrow tail attached to the separate building beyond its south wall.
The LoD2 run centre (−869.9, −415.0) and the OSM vertex mean (−873.4, −419.5) fall
in the open court. Two 2 m replacement squares cover those centres while the named
outline defines the main replacement zone.

3D check: refs/urzad_miasta/3dtiles/urzad_miasta_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -922,-449,-845,-380 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kredytowa 3 named outline | h 17.5 m (LoD2), 30 corners, 55 x 36 m, 1172 m2. LoD2 bands 26 m, 28 m, 31 m | One green-roofed street range with a tall ground floor and four upper window rows, joined to a six-to-seven-level rear wing. | fixed: split the pitched street range and flat rear wing along the rear wall |
| Kredytowa 5 | h 17.5 m (LoD2), 11 corners, 27 x 17 m, 388 m2. LoD2 bands 20 m | Lower same-street neighbour with a grey-green roof and red stacks along the west party wall. | not ours: its own street building |
| Kredytowa 7 and rear range | h 14.2 m (LoD2), 42 corners, 56 x 26 m, 1035 m2. LoD2 bands 14 m, 17 m, 19 m, 21 m | Lower enclosing ranges west of the common yard. | not ours: the adjacent frontage and courtyard ranges |
| Street roof and side hips | Front of run 3052, with a 31 m ridge band. | Sea-green central hip above two lower darker-green sheet-metal hips. A stone curved gable breaks the street eave and the return shows a stone gable. | fixed: 23.3 m eaves and central crest to 29.5 m |
| Rounded courtyard stair turrets | Two lobes on the south wall of the street range. | Larger rounded stair turret under a dark grey shallow cap and smaller rounded turret to its east. | match: retain both lobes and cap them just above the rear eave at 23.85 m |
| Rear office wing | East leg and crosswing of run 3052, 26–28 m roof bands. | Flat grey L around the paved court, with a cooler west terrace and narrow tail behind the crosswing. | fixed: roof decks to 25.7 m and 27.2 m |
| Rear ridge vent and stair overrun | High points within the shared run. | One prominent rectangular overrun on the crosswing and a low vent bank on the long roof. | fixed: two plant volumes and smaller vents |
| Kredytowa 3A and museum | Separate outlines, rear run 3195 and museum run 3613. | The long building past the far south seam and the museum across the east drive have separate roofs and street fronts. | not ours: rear property and existing muzeum_etnograficzne model |
| Across Kredytowa | Separate map blocks and visible church beyond. | Grey-roofed street block occludes the foot of the office in north views. | not ours: opposite frontage, church and surrounding properties |

## 3. Facade

On Kredytowa read seven axes from east to west:
`[0.85, 1, 1.18, 1.25, 1.18, 1, 0.85]`.
Use the wide three-bay centre as one group above the tall base and mezzanine.
Give the four full rows a stone reveal and pale divided sash with `Bars.TEE`.
Use `kit_tenement_window` and reserve projecting bodies for the central bays that show real shadow.
The east street range has paired outer windows and a broad blind recess:
`[0.9, 1, -1.2, 1, 0.9]`. The rear east face along the drive is plainer,
`[1, 1, 1, 1, 1, -0.85, 1, 1, 1]`. Use compact rectangles for the rear rows
and a regular grid for the courtyard. The narrow west wall at the party line is largely blind.

## 4. Roof

In `refs/urzad_miasta/3dtiles/urzad_miasta_top.png` the centre roof is a broad
hip with a blue-green shaded slope. Two smaller green roofs flank it, and a low
dark grey stair cap projects into the court at the west end. The rear L
has flat grey roofing and a lighter grey crosswing, with a stair box at the elbow
and one narrow vent bank along the drive-facing wing.

## 5. Colour and material

Use buff-grey stone and plaster `#c4b9a9`, deep taupe ground stone `#77716b`,
and pale painted sash `#efede5`. The central hip is green `#6d8d78`, with
greyer flanks `#6b807a`. Use grey `#626970` on the rear roof. Glazing is muted
blue-grey. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

The street portal reads as a deep carved arch with a dark door at the inner line. Two arched windows flank it. Two shallow iron balconies pick out the wider axes above.
Keep the narrow side drive outside the walls and the inner court paved and clear.
A small civic plaque can sit beside the door.

## 7. Night and hours

Night check: no night photo (Kredytowa 3 address and historic building name searches yielded daylight views), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | stone around the central Kredytowa portal and middle axes | low warm cream | dusk to dawn | kit_flood(FLOOD_WARM) |
| lobby | glazed overlight inside the Kredytowa portal | warm neutral | dusk to dawn | kit_crown_band at the height of the overlight |

By day and in rain: Low light reaches the pale east return and the green roof slope. Wet paving catches a small warm pool at the portal and cooler reflections along the shaded drive.

## 8. Detail level and budget

L2 triangle budget 1900, from a 1563 triangle plan for the pitched roofs,
courtyard ranges, sash and street portal.

```sh
python3 -I tools/facade_budget.py tenement_window:28 casement_dressed:24 casement:20 panes:105 gateway:1 balcony_run:2 lesenes:1:4 shade:10 --base=305 --budget=1900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street | stone prism and green hips | 34 × 16 m, crest 29.5 m | Kredytowa | M_STONE buff wall and green roof | raised middle and paired lower hips |
| stairs | paired rounded projections | approx. 4 m wide each | south of street range | M_STONE grey | turret caps below the main ridge |
| rear | two-height flat L and plant | rear reach 55 m, roof to 27.2 m | east and back of court | M_STONE grey roof and pale wall | lower street-side leg and step around the elbow |
| sash | tenement windows and casements | seven axes, four full tiers | street face and returns | M_PANE and M_STONE | grouped centre and tall ground level |
| portal | arched gateway and lobby | central ground-floor bay | Kredytowa | M_STONE and M_PAVILION | lit recessed entrance |

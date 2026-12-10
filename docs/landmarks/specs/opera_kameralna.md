# Warszawska Opera Kameralna

## 1. Identity

The compact theatre at Solidarności 76B occupies the city's first Reformed
church building. The white gable and shallow entrance projection face the
garden, below a two-level green metal roof. A long red roof closes the north
side of the block and two plain residential slabs flank the theatre.
[Mazovia Warsaw Film Commission](https://mwfc.pl/en/location/warsaw-chamber-opera/)
[The main entrance in the Ombudsman's photograph](https://bip.brpo.gov.pl/pl/content/rpo-warszawska-opera-kameralna-mobbing-umwm-pip)

## 2. Massing

3D check: refs/opera_kameralna/3dtiles/opera_kameralna_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -1850,-1155,-1730,-1045 --heights`.
The theatre's long axis runs northwest into the block. Keep the paths and the
garden open between the four building footprints. The four owned outlines
cover their separate LoD2 runs. The east slab needs a small replacement area
at its run midpoint because the midpoint falls beyond the bend. The neighbouring church already has its own model.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Theatre shell at −1810, −1099 | Named 13-corner, 25 × 21 m shell, h 10.9 m, LoD2 10 m and 13 m | Two tall levels above the partly exposed base. Broad rectangular auditorium with a shallow central projection on the south gable | fixed: 8.2 m eaves and a 1.6 m entrance projection |
| Lower theatre roof | LoD2 10 m band over 290 m² | Blue-green metal skirt along both sides and across the north, rising toward the inner hall | fixed: surround the hall with slopes from 8.2 to 9.8 m |
| Upper hall roof | LoD2 13 m band over 182 m² | Set in from both long edges and the north end. Raised dark green gabled hall roof with a hipped north end and a triangular white south end | fixed: put the ridge at 13.1 m and the setback at 3–4 m |
| Pałac Działyńskich at −1794, −1138 | Separate named 50 × 9 m ring, h 10.9 m and LoD2 ridge near 13 m | Two tall storeys, shallow centre projection and a continuous red-orange hip | fixed: a separate cream range with a 9 m eave and 12.9 m ridge |
| Palace dormers | Small shapes on the main ridge band | Three roof projections punctuate the garden slope | fixed: add three shallow hip-capped projections |
| West slab at −1839, −1091 | 70 × 12 m ring, h 14.2 m, LoD2 15 m | Ground plus three upper rows. Long pale slab under flat muted green membranes | match: 14.5 m slab with a shallow roof parapet |
| East slab at −1769, −1078 | 63 × 25 m across the bend, h 17.5 m, LoD2 bands 17–18 m | Ground plus four upper rows. Pink-grey plaster, bent plan and dark grey flat roof | match: keep the bend and the flat 17.3 m slab |
| Reformed church at −1749, −1104 | Named 113-corner footprint, LoD2 7–22 m | Tall separate nave, slate roof and spire east of the theatre | not ours: existing `church_reformowany` model |
| Dom Dysydentów at −1788, −1050 | Named 24 × 14 m outline, h 7.6 m | Detached two-level street-edge house, beyond the theatre garden | not ours: separate street frontage |
| Service part at −1763, −1140 | 6 × 6 m OSM outline, h 4.3 m | Small low element near the church behind the palace end | not ours: church-side service yard |
| Shed at −1840, −1132 | 8 × 4 m OSM rectangle, h 2 m | Small low red roof beyond the west slab | not ours: separate yard shed off the gap |

## 3. Facade

Use `kit_rhythm` from the garden-facing left end of the theatre. The entrance
front is `[1, 1.8, 1]`, with a wide door below the arched centre opening,
two narrow outer windows and a plain triangular gable. The theatre's west
and east returns use `[1, 1, 1, 1, 1, -0.8]` and
`[-0.8, 1, 1, 1, 1, 1]`. The rear has five openings grouped
`[1, 1, 1.3, 1, 1]`. Use pale casements with crossbars on the theatre
and dressed windows around the main entrance.

The palace garden side reads `[1, 1, 1, 1, 1, 1, 1.6, 1, 1, 1, 1, 1, 1]`
with a shallow centre bay. Keep the two flanking slabs quiet. Read their long
faces by stair group, west `[2, 1, 1, -0.6, 1, 1, 2, 1, -0.6, 1, 1, 2]`,
east `[1, 1, -0.6, 1.7, 1, 1, -0.6, 1.7, 1, 1]`.
Use casual punched panes toward the back courts, and shade under eaves.

## 4. Roof

The top and opposing orbit views show an inner ridge running the length of
the hall. On the north the raised roof closes with a hip above a low skirt.
The white end wall closes the south gable. The palace has an orange hip
with three prominent projections along the south-facing slope. The west
slab's flat roof is grey-green. The east slab's flat roof is darker grey.

## 5. Colour and material

The theatre's wall is chalk cream `#dcd9cd`, the accent is deep muted green
`#566f67`, and frames are brown-charcoal `#493c33`. The lower roof is
`#778c79`, the upper roof `#63786d`. The palace has cream plaster and
burnt terracotta `#ac5a3f`. West and east slab plaster is `#c9c8bc` and
`#bab4b5`. Use M_STONE shells, M_PANE casements and M_PAVILION at the vestibule.

## 6. Ground

The garden face has short steps to a recessed central doorway, two planters
by the door and a clear path in front. Keep the west and north passages
open. Use fictional lettering if the entrance receives a sign.

## 7. Night and hours

Night check: no night photo (the exterior references are daytime and the light-show coverage shows a special event), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | garden gable and entrance wall | warm cream | dusk to dawn | kit_flood(CREAM) |
| lobby | recessed garden entrance | warm ivory | dusk to dawn | kit_lobby |

By day and in rain: Low sun warms the south gable and the terracotta on the palace. The wet garden path picks up only the warm doorway and a faint reflection at the foot of the wall.

## 8. Detail level and budget

L2 triangle budget 1360. The plan counts 1222 triangles, including the four
shells and the roof transitions. Review turns in Phase 1, then day, dusk,
evening and late-night driving closeups after the facade pass.

```sh
python3 -I tools/facade_budget.py casement_dressed:45 casement:34 panes:45 gateway:2 shade:12 --base=340 --budget=1360
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| theatre | stepped solid | 25 × 21 m, eaves 8.2 m | garden centre | M_STONE chalk plaster | Former church |
| hall_roof | stepped hip and front gable | 13.1 m crest | theatre centre | M_STONE painted metal | Green double roof |
| palace | shallow stepped prism and hip | 50 × 9 m, 12.9 m ridge | north edge | M_STONE plaster and terracotta | Red roof behind theatre |
| flanks | rectangular and bent flat-roof prisms | 14.5 and 17.3 m eaves | west and east edges | M_STONE muted plaster | Open paths beside the theatre |
| entrance | kit_gateway and kit_lobby | 3 m central bay | garden face | M_STONE and M_PAVILION | Recessed foyer |
| openings | kit_casements and kit_shade | two tall levels | theatre and palace | M_PANE and M_STONE | Tall regular sashes |

# Polska Grupa Energetyczna headquarters, Mysia 2

## 1. Identity

The former Ministry of Energy at Mysia 2 is the postwar extension to the
BGK block. It wraps three streets with pale stone, a long horizontal
Mysia frontage, a projecting entrance pavilion and dark flat roofs.
The narrower Bracka side returns to the bank on Aleje Jerozolimskie.
[Warsaw architectural guide](https://otwartawarszawa.pl/przewodnik/ulica-mysia-w-warszawie)
and [the owner's building record](https://www.gkpge.pl/content/download/bb347cf5b6878d7c62e235e31a0c174d/file/sprawozdanie-rady-nadzorczej-2024-pl.pdf?contentId=172879&inLanguage=pol-PL&version=2#page=17).

## 2. Massing

3D check: refs/pge_hq/3dtiles/pge_hq_top.png 2026-12-01

The survey uses `python3 -I tools/massing_parts.py -347,277,-193,426 --heights`.
The supplied reference manifest dates the actual captures 2026-12-04.
The named landmark is in the map's landmarks layer. The west corner is
(−343.7, 315.3). Measure along (0.9512, −0.3086) and into the block
(0.3086, 0.9512). The named outline is about 132 × 75 m at its widest,
including the kinked seam with BGK. The lower court is cut from the
middle of the west wing from above. Use one datum from the outline grade.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Mysia 2 perimeter, Bracka and Jerozolimskie returns | Named 29-vertex landmark, with the bank's south wing cut out and no complete equivalent in the buildings layer | Ground plus five full office rows and a compressed top row, about 7 × 3.7 m including the base. Long pale south and west ranges, with a flat, dark-grey roof | fixed: build the west and south ranges at 25.8 m with a 28.1 m stepped cap |
| Mysia entrance and east return | 4 m south projection at u 32–45, and short east hook at the Nowy Świat end | The entrance pavilion interrupts the south wall, and the end bends north to join the bank. Both have flat dark tops | match |
| West inner court and low cross-range | Big concave cut in the landmark boundary near u 27–48, v 17–42 | One deep west recess with pale inside walls and three blue-green lower roof lights. Its east side is shared with the BGK ranges | fixed: lower the west court deck to 15.8 m and keep the boundary recess |
| West cross-range roof part at −312, 364 | OSM tag h 27.4 m, mh 23.1 m, 103 m² | Square blue-grey hipped light above the south end of the west court | fixed: build a shallow roof monitor on the cross-range |
| West cross-range roof part at −289, 357 | OSM tag h 27.4 m, mh 23.1 m, 96 m² | Second square light, on the same west cross-range further east | fixed: build the second monitor on the same deck |
| Main roof plant | No separate mapped ground part | A few low flat plant clusters on the long deck, visually below the roof lights from the street | fixed: group them in three low grey volumes |
| BGK at −251, 333 and its roof bands | 21 corners, h 27.4 m, LoD2 bands around 13, 25, 29 and 37 m | Adjacent higher bank range, two deep glazed courts, and court-side wings between the bank and Mysia | not ours: the north bank and its court volumes are carried by the existing BGK model |
| Liberty Corner at −252, 416 | h 27.4 m, LoD2 27–33 m | Higher square pale office beside a lower wing across Mysia | not ours: the opposite office and its roof plant |
| Mysia 3 at −227, 389 | h 14.2 m, LoD2 about 17 m | Low grey-green street wing meeting Liberty Corner | not ours: separate building south of Mysia |
| Narrow part at −335, 400 | h 25.6 m, OSM strip 6 m² | Piece of the separate dark department store at its bend | not ours: Vitkac cladding |
| Narrow part at −342, 381 | h 20.4 m, OSM strip 4 m² | Thin strip along the department store side of Bracka | not ours: Vitkac cladding |
| Narrow part at −346, 367 | h 15.2 m, OSM strip 3 m² | Thin upper strip along the dark department store | not ours: Vitkac cladding |
| Low part at −207, 363 | h 3.0 m, OSM only, 31 m² | Street-level feature near the southern end of the east return | not ours: it stands across Mysia |
| Vitkac main volumes west of Bracka | Named 31-point store outline and LoD2 to about 33 m | Dark rounded building with a densely planted flat roof in the west-facing orbits | not ours: already modeled across Bracka |
| PAP and south-west housing | Separate LoD2 roofs south of Liberty Corner and Mysia | Flat stone office and red/pink residential block at the edges of the orbit | not ours: across Mysia and Bracka |
| Beyond the northern and eastern roads | Separate outlines across the avenue and near the roundabout | Long orange frontage to the north, Dom Partii and the palm island to the east | not ours: across the avenues |

## 3. Facade

The sunlit Mysia frontage is six main bands including the tall base, then
a narrower attic row. Group paired metal windows between pale stone
piers. On Mysia the principal upper rhythm is
`[1,1,1,1,1,1,1,1,2,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]`,
reading west to east. The three broad middle-left bays align with the
projecting portal. Use `kit_rhythm`, then grouped `kit_ribbon` with a
charcoal frame for the lower two levels. Four upper rows use lean
casements in the eight bays west of the portal and twenty bays east
of it. At Bracka, read the office groups as
`[1,1,1,1,1,1,-0.7,1,1,1,1,1,1,1]`, with the entrance-side stone break
as a blind gap. The short avenue frontage uses
`[1,1,1,1,1,1,1,1]` until the bank seam. The short eastern return uses
`[1,1,1,1,-0.6,1,1,1,1]`. Trees and the adjacent buildings obscure
some end bays. Court sides get the plain panes, keeping the warm inner
stone visible. Shade the bands at the base, at the top and below the
portal head. The street photo and the orbits show no balcony stacks.

## 4. Roof

Read `refs/pge_hq/3dtiles/pge_hq_top.png`. Most of the roof is level
charcoal membrane, with a narrow continuous lip. The west interior
has three shallow blue-grey roof lights across the light court and two square glazed
hips on the south cross-range. Place grouped dull-grey plant along the
south strip and at the eastern elbow. The taller north bank roofs and
its pair of longer glass courts belong to the neighbouring model.

## 5. Colour and material

Pale warm-grey wall stone `#c2bcb0`, ash-grey entrance and inner accent
`#8c8982`, and charcoal window frames `#393e40`. Use `M_STONE` on the
massing, `#555860` on the flat deck, and muted blue-grey `#465c66` on
the lower roof lights, with a lighter `#617884` on the square monitors.
`M_PANE` carries the recessed window glass in phase 2.

## 6. Ground

Set the perimeter into the local grade and put collision on the
ground-level wall edges. Leave the Mysia pavement and the approach to
the projecting portal free. The portal has three tall openings. The
south-facing roof sign uses the game's existing PEGE parody.

## 7. Night and hours

Night check: no night photo (the name and address search and blue-hour panoramas did not show the Mysia elevation clearly), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | three-bay portal on Mysia | warm cream | dusk to dawn | kit_lobby |
| letters | south-facing sign above the east return | warm white | dusk to dawn | kit_letters with M_LAMP |

By day and in rain: Low afternoon sun warms the Bracka and Mysia stone.
Wet paving catches the entrance glow, with the quieter office rows above it.

## 8. Detail level and budget

L2 triangle budget 1850. Pre-build estimate 1650 including 470 triangles
for the shell, roofs and plant. Compare top and orbits in phase 1. The
facade and its dusk and night close-ups are the phase 2 look gate.

```sh
python3 -I tools/facade_budget.py ribbon:6:31 ribbon:6:13 ribbon:12:8 panes:96 lesenes:1:24 shade:16 arcade:1:3 letters:1:35 --base=470 --budget=1850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| perimeter | stepped polygonal prism | about 132 × 75 m maximum, to 25.8 m | named Mysia 2 outline | M_STONE pale stone | Three connected street faces |
| cap | inset flat roof prisms | to 28.1 m | Mysia, Bracka and west avenue returns | M_STONE charcoal roof | Thin continuous top and setback |
| court | recessed deck and two hipped monitors | 15.8 m court deck, two approximately 8 m square monitors | western interior and south cross-range | M_STONE blue-grey | Light court and two roof lights |
| plant | three grouped low prisms | 1–2 m high | west cross-range, south deck and east corner | M_STONE weathered grey | Roof service masses |
| street | ribbons, piers and shade | six rows with a compressed top | three street ranges | M_PANE and M_STONE | Rhythms on Mysia and Bracka |
| portal | tall arcade, lobby and seal zone | three wide openings | Mysia projecting entrance | M_STONE and M_PAVILION | Strong street entrance |
| letters | lit parody letters | one sign | south-facing east return | M_LAMP warm white | PEGE sign |

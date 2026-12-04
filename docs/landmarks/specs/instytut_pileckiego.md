# Instytut Pileckiego

## 1. Identity

Sienna 82 has a pale six-storey street slab below the taller Pod
Strzelcem, an open west drive and a low workshop-and-garage range behind
it. The slab's flat red-grey roof carries a long light metal ventilation
spine. The 3D Tiles and street photographs capture the building before
the 2025 reopening. The massing and facade plan use that appearance.
[2019 site survey](https://instytutpileckiego.pl/public/upload/bip_files/ZA%C5%81%C4%84CZNIK%2013B%20-%20WST%C4%98PNA%20OCENA%20STANU%20TECHNICZNEGO%20%281%29.pdf?v=1584469615#page=4),
[2025 reopening](https://www.gov.pl/web/kultura/instytut-pileckiego-otworzyl-nowa-siedzibe)

## 2. Massing

Register the named `centrum.json` outline and the separate garage.
Build the street slab from the same Sienna origin and street axis as its
adjoining neighbour, running west for 28.5 m. The named outline includes
a dark open yard beyond the tall slab's 16–17 m depth. The annex branches
off the east end at the rear and extends towards the older housing.
The north-west yard and drive stay open.

3D check: refs/instytut_pileckiego/3dtiles/instytut_pileckiego_top.png 2026-12-01

The replacement top capture is dated 2026-12-03 in its source log. Survey
zone `python3 -I tools/massing_parts.py -2165,369,-2083,438 --heights`.
The 2019 survey identifies a six-level slab and a physically connected
two-storey workshop and garage behind it.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Sienna 82 street slab | Named 9-corner outline, 29 × 33 m, 889 m², h 20.8 m, OSM only | Six levels at about 3.7 m each. Roughly 28.5 × 16–17 m with a shallow street break, flat rusty red deck, dark membrane and short parapet | fixed: shrink the tall body to its street bar and raise the deck to 22.2 m |
| Rear workshop and garage | Unnamed garage at −2120, 391, 20 × 16 m envelope, 281 m², h 4.3 m. LoD2 roof around 7 m | Two-storey range with an articulated dark flat roof extending behind Pod Strzelcem. Open yard west of it | fixed: use a 6.5 m garage deck with low equipment above |
| East-end connection | No separate outline. The named outline and the garage meet at the party line | Short low shoulder at the east end of the yard under the main slab, mostly in shadow | fixed: close the 2.1 m join with a 5.3 m connecting volume |
| Roof spine and hoods | No separate mapped outlines | Pale longitudinal duct on the centre of the red deck, flanked by short transverse hoods and smaller boxes | fixed: 13 × 2.2 m raised spine to about 24.0 m and shorter equipment groups |
| Pod Strzelcem at −2105, 400 | Named 30.7 m tag, LoD2 bands at 23, 29 and 33 m | Much taller buff building east of the party line, two setbacks and pale grey roof | not ours: the corner block is its own site |
| Housing at −2131, 378 | Unnamed 14.2 m tag, 1385 m², LoD2 at 19–22 m | Separate grey-roofed tenements closing the north side of the court | not ours: older Żelazna housing beyond the rear line |
| Outbuilding at −2160, 388 | Unnamed 4.3 m tag, 42 m², no LoD2 cover | Small isolated dark roof on the far side of the open access strip | not ours: detached yard structure beyond the street slab and attached workshop |
| Rezydencja Sienna and the blocks across Sienna | Their centres lie outside the survey | Pale and glazed residences, with green terraces west of the drive and a white tower south | not ours: they frame the approach from both sides |

## 3. Facade

The Sienna elevation in the pre-reopening references has a repeated
pale punched grid, a slightly wider grouping near the centre and
quieter end strips. Plan the visible upper apertures from west to east
with `kit_rhythm` weights `[-0.65, 1, 1, 1, 1.15, 1.15, 1, 1, 1, 1, 1, -0.75]`.
Use tall `kit_casements` with a single mullion over the recessed ground
units. The uppermost row is shorter. On the west drive face, use four
narrow columns nearer Sienna and a blind strip toward the yard
`[1, 1, 1, 0.9, -2.9]`, with dressed casements on the first upper row and plain panes above it.
Use about ten simple narrow bays between the two glazed court stairs.
Keep the east party wall plain and the low garage doors dark. Use a
short `kit_canopy` to mark the recessed main entrance between the
tenant units.

## 4. Roof

The north-up `refs/instytut_pileckiego/3dtiles/instytut_pileckiego_top.png`
shows a rusty red rim around a charcoal membrane field. Set the long
pale metal spine parallel to Sienna, near the middle of the roof.
Group two transverse hoods on the street side, a larger supply elbow
near Pod Strzelcem and small paired boxes to the west. The workshop cap
is charcoal, with a small pale raised vent housing. The tall slab has
a low grey rim and a slight rise at the party ends.

## 5. Colour and material

Use light neutral plaster `#cecac0` for M_STONE and muted brown-grey
`#7f7569` for the low base and door surrounds. Use off-white aluminium
`#f2f0e9` frames around blue-grey M_PANE glass `#697780`. The main
roof combines muted russet `#885b57`, charcoal `#4c4b50` and pale
galvanised metal `#b9bec0`. Keep the garage roof dark.

## 6. Ground

Keep entries along Sienna and leave the west service drive, the open
part of the yard and the pavement clear. The recessed glazed entrance
uses a short canopy and a small institutional plaque. Use shallow solid
collision at the main wall feet and the closed garage walls.

## 7. Night and hours

Night check: no night photo (address, opening and illumination searches showed daylight exteriors or interior events), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed Sienna entrance | warm cream | all night | kit_lobby |
| flood | Sienna wall, strongest at the foot | soft warm cream | all night | kit_flood(FLOOD_CREAM) |
| stairwells | grade-level panes in the two rear court strips | pale warm | dusk and night | kit_stair_strip with public_dark |

Tenant windows on Sienna follow the sparser `industrial` profile.

By day and in rain: Low sun warms the Sienna plaster while the stair strips pick up the sky. Wet paving catches the lobby and a little warm light below the wall.

## 8. Detail level and budget

L2 triangle budget 1300. The estimate is 1176, including walls, both
decks, plant and the lobby. Review the top and orbits at the massing
gate and the Sienna, drive and court faces at driving zoom afterward.

```sh
python3 -I tools/facade_budget.py casement_dressed:54 panes:60 stair_strip:2:6 shopfront:5 shade:3 canopy:1 --base=310 --budget=1300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | shallow stepped prism | 28.5 × 16–17 m, 22.2 m deck | Sienna frontage | M_STONE pale plaster | Six-level street slab |
| garage | low bent prism and low connector | 6.5 m flat deck | east side of rear yard | M_STONE charcoal and light grey | Attached workshop around open access |
| plant | long spine and short transverse hoods | 13 × 2.2 m spine | centre of street roof | M_STONE galvanized metal | Pale raised roof line |
| upper | kit_casements, kit_panes and kit_stair_strip | five upper tiers | Sienna, drive and rear | M_PANE and M_STONE | Pale rhythm and rear stair strips |
| ground | kit_shopfront, kit_canopy and kit_lobby | one storey | main Sienna entrance | M_PAVILION and M_STONE | Warm entry under pale slab |

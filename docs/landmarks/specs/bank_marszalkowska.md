# Bank at Marszałkowska 115 / Przechodnia

## 1. Identity

Marszałkowska 115, game (−1432, −805), unnamed map outline 386. The bank stands west of Marszałkowska and east of Przechodnia, with its entrance facing west. The east street photo `refs/bk_m115/photos/386_dir093_1278105840265807.jpg` places the white bank between the mansard block and tall slab. The number is screened in the supplied street views.

1. A wide, stepped white upper block hangs above a continuous shadowed ground floor.
2. Deep white fins alternate with dark bronze glazing and brown spandrels on the street and courtyard walls.
3. The broad charcoal roof opens to a square light court and carries raised plant with muted red roof strips.
4. A red steel entry frame and short green canopy mark Przechodnia.

## 2. Massing

3D check: refs/bk_m115/3dtiles/bk_m115_top.png 2026-12-26

The eight orbit views and `bk_m115_map.png` separate the bank from the neighbours. The outline is about 54 × 73 m, with jogs at the south and west ends. Heights are relative to site grade. The upper box begins at 5.15 m and its roof edge reaches 19.0 m. The lower wall is recessed about 1.5 m from the stone front and about 2 m from the roof rim.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Four-wing bank at (−1432, −805) | Outline 386, 13 vertices, 3,244 m², mapped 14 m, survey main level 19 m | Ground storey in shadow under four upper glazed tiers, with white blind south-west and north wall sections and a flat dark roof | fixed: lower glazed volume under a 19 m court shell, with the roof and south plan steps |
| Light court at (−1427.5, −814.4) | 529 m² near (−1427, −815) in the 11 m survey band | Roughly 23 × 23 m open well with glazed inner walls and a gridded lower deck | fixed: roof opening with a closed deck at 11 m |
| North plant deck | Shares outline 386 | Raised dark rectangular deck and low curb across the north wing in h000, h180 and h225 | fixed: shallow 34 × 14 m housing at 19–20.5 m with red strips |
| South stair head and east hatch | Share outline 386 | Small raised grey block south of the court and a low rectangular hatch at the north-east end | fixed: compact boxes set back from the street rim |
| Grey-mansard block to the north | Hotel Saski at (−1425, −875) | Separate stone building with a higher mansard and its own court | not ours: separate mapped parcel and site |
| Tall slab to the south | Mapped heights 51–54 m near (−1427, −723) | Long 17-storey slab whose end partly screens the bank in h000 | not ours: across the access and outside the bank's replacement zone |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Access lane and tall slab | 0 | refs/bk_m115/photos/386_dir163_333651078177027.jpg, refs/bk_m115/photos/386_dir163_922537155211485.jpg | yes | Stepped blank white slab courses above dark glazing, with five fin bays on the east tip visible in h315 |
| East | Marszałkowska | 90 | refs/bk_m115/photos/386_dir093_1278105840265807.jpg, refs/bk_m115/photos/386_dir093_363229843393866.jpg | yes | Sixteen fin slots across the upper box above a setback glass base. Brown bands divide the upper glazing vertically |
| West | Przechodnia | 270 | refs/bk_m115/photos/386_dir273_215969916733046.jpg, refs/bk_m115/photos/386_dir273_393789541733330.jpg | yes | Fifteen fin slots north of the blank south-west return, dark recessed ground floor and a red entrance with green canopy |
| North | Lane behind the mansard block | 180 | none (the mansard screens the gap at street level) | no | h180 and h225 show six central slots between broad blind ends and a separate narrow north-east return |
| Courtyard | Inward on all four wings | 0 | none (private upper court, visible in the saved top and orbit views) | no | Seven-bay inner fins on each side above the gridded low deck |

The upper bays use `kit_rhythm`, read with the h090 and h270 views where perspective or trees hide the street-level slots. East is `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`. West has `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` plus a blank return. The south-east tip uses `[1, 1, 1, 1, 1]`. The north centre uses `[-2.1, 1, 1, 1, 1, 1, 1, -2.1]`. The court has four runs of seven. Deep white fins give about 55% stone to 45% slot. Full-height bronze frames behind the fins carry dark vision panels with horizontal transoms and warm spandrels. The blank ends have pale slab joints. Low dark glass, broad mullions and a shadowed soffit keep the foot distinct from the upper stone.

## 4. Roof

`refs/bk_m115/3dtiles/bk_m115_top.png` shows a charcoal flat deck with a broad edge, a pale court lip and a long low plant deck above the north wing. Raised trim and faded red strips sit over the north plant. The south stair head, north-east hatch and a few squat vents break up the roof. A dark six-by-six panel field on the 11 m concrete court deck gives the visible lightwell grid.

## 5. Colour and material

- Wall is pale limestone `PAL_WHITE_STONE` in `M_STONE`. Slightly darker courses and returns keep the south slabs and deep fins legible.
- Accent is warm brown infill `M115_SPANDREL` in `M_STONE`, lifted from the bronze bands in the east and west photos. Frames are near-black brown `M115_FRAME`, with dark tinted glass `M115_GLASS` in the kit's dark pane mode.
- Base is charcoal granite `PAL_DARK_GRANITE` and roof is charcoal bitumen `PAL_ROOF_DARK`. Entry steel is `PAL_SIGNAL_RED`, the canopy uses a deep green from the west photos and the faded roof strips use `PAL_ROOF_TILE`. All geometry uses existing materials.

## 6. Ground

The recessed glazed core and entry plinth sink below local grade. The upper white mass has a shaded soffit over the setback, well clear of traffic. A shallow west landing meets the door under the canopy. Car walls follow the recessed core and the two steel posts. The access lane, roadway and both adjacent lots stay open.

## 7. Night and hours

Night check: no night photo (the supplied night drive-by is obscured by traffic and lamp glare), family default
Family: screens and shop glass
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Przechodnia entrance, paired glazed doors under the green canopy | Soft amber | all night | `kit_shop_pane` with a warm room colour |

By day and in rain: Low afternoon sun catches the white west fins and warms the bronze infill. Dark panes pick up the sky. After dusk the wet paving by the west door picks up the small amber light.

## 8. Detail level and budget

L2. Triangle budget 3000, with 2900 measured headless. Review the south, east and west turntable and closeup tiles at driving zoom, the top tile for the court and plant, and the night closeup for the west entrance.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| core | Recessed ground prism and soffit with `kit_curtain_grid` | Ground to 5.15 m, roughly 1.5 m recess | Under upper footprint | `M_STONE` charcoal granite, dark pane modes | 1 |
| white_box | Stepped shell, `kit_slab_cladding` on blind ends | Up to 19 m across four wings | At mapped footprint edge | `M_STONE` `PAL_WHITE_STONE` | 1 |
| fins | `kit_pier_slots` closed by the shell and decks, recessed `kit_curtain_grid` with brown spandrels | 42 outer slots, 28 court slots | Long sides, east tip of south and north centre, interior faces | `M_STONE` limestone and dark bronze, dark pane modes | 2 |
| court | Lightwell with pale lip, charcoal glazed panel inlays | About 23 × 23 m, floor at 11 m | Inside the roof ring | `M_STONE` pale concrete and dark inlays | 3 |
| roof | Flat roof, north plant with `kit_roof_parapet`, stair head and vents | 19 m rim, plant top about 20.5 m | Four wings, principal plant to the north | `M_STONE` `PAL_ROOF_DARK`, `PAL_ROOF_TILE` | 3 |
| portal | Steel posts and header, shallow canopy, landing and `kit_shop_pane` doors | About 6 × 3 m in plan, under 4.2 m high | Along northern half of Przechodnia | `M_STONE` `PAL_SIGNAL_RED`, green paint and amber room mode | 4 |

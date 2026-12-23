# Centrum Praha (Kłopotowskiego / Jagiellońska, Praga Północ)

Site key `centrum_praha` in `game/scripts/landmarks/florianska.gd` (`_build_centrum_praha`). Rebuilt on
2026-12-23 for the cathedral's reel frame: the version of 2026-11-27 dressed all four sides in one
pattern of stone fins under a zinc mansard, and the 3D view shows two different fronts, a glass corner
and a white attic. Sources: Google 3D Tiles (`refs/florian_east/3dtiles/`), Mapillary
(`refs/ml_cpraha/street/`, `refs/ml_fl2a/street/`). All local reference, never shipped.

## 1. Identity

Praga's old department store after its rebuild. What makes it itself:
1. The **glass corner** to the crossing, grey-green, six storeys.
2. On the crossing's side a **pale stone grid** of paired windows over two glass storeys, with a loggia
   storey on top.
3. On ul. Kłopotowskiego the kept 1960s **relief frame**: tall stone fins in five bays, hung in dark glass.
4. A white attic block set back on the roof.

## 2. Massing

3D check: refs/florian_east/3dtiles/florian_east_top.png 2026-12-23, with `florian_east_h090.png` and `florian_east_h045.png`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| the block | 17.5 m, 1,770 m2 | flat roof at about 24.4 m | fixed: was 17.5 m with a mansard |
| the attic | not mapped | white box set back, to about 29.6 m | fixed: was missing |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-west | the Jagiellońska crossing | 225 | refs/ml_fl2a/street/map_2819772348288568.jpg, refs/ml_fl2a/street/map_167423628639573.jpg | yes | glass corner and foot, stone grid of paired windows, loggia storey |
| north-west | ul. Kłopotowskiego | 315 | refs/ml_cpraha/street/map_2063693971333271.jpg, refs/ml_cpraha/street/map_1355301113376242.jpg, refs/ml_park/street/map_939425125659064.jpg | yes | dark glass round a stone relief frame of tall fins |
| north-east and south-east | the yard and ul. Okrzei | 90 | none (party walls and a yard; plain) | no | plain grey walls |

Built with `kit_curtain`, `kit_shop_band` and boxes for the stone.

## 4. Roof

Flat pale roof with a parapet, the white attic with its own parapet and three plant boxes.

## 5. Colour and material

Glass `#80959a` over `#5d6d73`, stone `#cdc8bb` and `#d9cfb6`, attic `#d6d7d6`. City surface only.

## 6. Ground

The glass ground floor meets the pavement; collision follows the outline.

## 7. Night and hours

Night check: no night photo (none on Mapillary at this corner), family default
Family: screens and shop glass
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the ground floor on the crossing's side | warm | dusk to closing | kit_shop_band(...) |

By day and in rain: the glass corner mirrors the sky and the low sun draws the stone grid's shadows; the wet crossing reflects the shop glass.

## 8. Detail level and budget

L2, triangle budget 2300 (1,832 measured).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism of the outline | 24.4 m | outline | M_STONE | 1 |
| corner | curtain glass | full height | both street sides | M_GLASS | 1 |
| grid | stone piers, slabs and mullions | 6 bays, 4 storeys | crossing side | M_STONE | 2 |
| relief | stone frame with fins | 28 x 14 m | Kłopotowskiego | M_STONE | 3 |
| attic | set-back box | 5.2 m | roof | M_STONE | 4 |

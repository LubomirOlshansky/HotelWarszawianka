# The seminary, Res Sacra Miser and Bednarska 2

Sites `seminarium` (behind the Carmelite church and the Presidential Palace), `res_sacra_miser`
(Krakowskie Przedmieście 62) and `kp_bednarska_2` (the corner across from it) in
`game/scripts/krakowskie_rows.gd`, drawn by `rynek_houses.gd`; the gate house's front is
`_build_np_twin` in `churches.gd`. Written 2026-12-26 for the rebuilt Krakowskie Przedmieście.

## 1. Identity

1. The seminary: white ranges round a square garden court under pale green sheet with rows of dormers.
2. Res Sacra Miser: a gate house that repeats the church's front, stepped attic and cross included.
3. Between the two fronts a cream house with four lunettes and the inscription RES SACRA MISER.
4. Four red-tiled ranges round a yard that runs down to Bednarska, white dormers on both slopes.
5. Bednarska 2: a rose house under tile next to a cream one under pale sheet.

## 2. Massing

3D check: refs/kp_rsm/3dtiles/kp_rsm_top.png and refs/kp_ste/3dtiles/kp_ste_top.png 2026-12-26, their orbit views; heights from the laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| seminary: ranges round the court | one block, flat grid | closed square with hipped sheet roofs and dormers | fixed: thirteen volumes |
| seminary: east wings and pavilion | in the same block | separate lower roofs down to the slope | fixed |
| Res Sacra: street house | one block with the yard | eaves 16.4 m, sheet ridge 18.5 m, small attic | fixed |
| Res Sacra: gate house | in the same block | tiled gable across the street front, eaves 17.4 m, stepped attic in front | fixed |
| Res Sacra: long wing | in the same block | eaves 14.5 m, tiled ridge 19.2 m | fixed |
| Res Sacra: Bednarska halves | in the same block | ridges 18.5 m and 20.7 m, dormers both ways | fixed: two roofs |
| Res Sacra: back range | in the same block | ridge 19.5 m, nine white dormers, flat terrace pavilion at 9 m | fixed |
| Res Sacra: garden range and link | in the same block | ridges 18.4 m and 15.9 m | fixed |
| Bednarska 2 | one block | tile ridge 20.4 m, sheet ridge 18.3 m | fixed: two houses |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Res Sacra Miser | the street, west | 90 | refs/kp_ste_st/street/view_-640_-1238_2162374931322524.jpg; refs/kp_ste_st/street/view_-645_-1220_1618062620060310.jpg; refs/kp_ste_st/street/view_-638_-1200_4555302584704950.jpg (Mapillary, 2026-10) | yes | four bays with lunettes, frieze with the name, the twin gate house, cream wing with small windows |
| Bednarska | the lane, south | 180 | none (narrow lane; read from the 3D view) | no | two rows of windows, dormers |
| Seminary | garden court and slope | 45 | none (closed garden; read from the 3D view) | no | white plaster, even windows, sheet dormers |
| Yards | inner courts | 270 | none (closed yards; read from the 3D view) | no | plain plaster, two to three rows of small windows |

## 4. Roof

Each range has its own section from the laser model: pale green and grey sheet on the seminary, dark
brick-red tile on Res Sacra Miser, tile and pale sheet on Bednarska 2.

## 5. Colour and material

Apricot plaster of the church on the gate house and the street house, cream on the wings, off-white
in the yard and on the seminary. Trim a shade lighter.

## 6. Ground

Colliders follow each range, so both courts and the passages into them are open.

## 7. Night and hours

Night check: no night photo (the October 2026 photos are by day), family default
Family: residential grid, screens and shop glass
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | whole block | warm | evening | nothing beyond ordinary room lights in an institution |

By day and in rain: the low sun picks out the stepped attic; the wet sheet roofs turn dark green.

## 8. Detail level and budget

L2 each house, budget 11500 triangles for the largest site (res_sacra_miser 8000, kp_bednarska_2 1800;
`check_mesh_quality.gd`). Exception over L2: two sites are whole blocks, 13 and 9 volumes.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| court ranges | closed square of ranges | about 60 m a side | seminary, middle | white plaster, green sheet | dormers on every slope |
| gate house | gabled house | 9.7 by 12.9 m | south end of the street front | apricot plaster, tile | stepped attic, cross, two columns |
| street house | four-bay house | 16.6 m front | beside the church | apricot plaster, pale sheet | lunettes, inscription |
| back range | long tiled range | 45 by 12 m | over the garden | cream plaster, dark tile | nine dormers, flat terrace pavilion |
| bednarska pair | two party-wall houses | 14.4 and 10.9 m fronts | corner of Bednarska | rose and cream plaster | tile next to pale sheet |

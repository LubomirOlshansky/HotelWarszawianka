# Państwowe Muzeum Etnograficzne

## 1. Identity

Kredytowa 1, at the west side of Mazowiecka. Henryk Marconi designed the Renaissance
Revival building for the Towarzystwo Kredytowe Ziemskie. Its current three tall ranges
frame a rear courtyard with lower infill. The street elevations read as three tiers
of arches under a continuous cornice. Two columns and a shallow stone balcony mark the
Kredytowa entrance. [Museum history](https://ethnomuseum.pl/en/museum/about-us/our-history/)

## 2. Massing

The site is on the south side of Kredytowa, opposite Plac Małachowskiego and the
Holy Trinity church. Use the unnamed perimeter in `centrum.json` at `(-817.14, -430.74)`
and `(-769.19, -438.21)` (respectively building array entries 880 and 879), joined along
the map seam across the north range. The merged trapezoid has a straight 84 m Kredytowa
front and a sharp, slightly obtuse corner with the 58 m Mazowiecka wing. The west wing
runs about 54 m back. Keep the west court open and retain the two separate low roofs of
the central and eastern court ranges. The current plan comes from the postwar
reconstruction of the E plan and the later exhibition pavilion.
[Museum project documentation](https://bip.ethnomuseum.pl/wp-content/uploads/2018/10/pb-OPIS-07.06-PME-c-poz.pdf)
[OpenStreetMap way](https://www.openstreetmap.org/way/50228689)

Map readings from `python3 -I tools/massing_parts.py -849,-478,-756,-399 --heights`,
with the rejected candidate and church from a wider run. The mapped 10.9 m is a storey
tag. Use three tall storeys, eaves near 20 m, and a shallow roof shoulder around
21–22 m over Kredytowa pavement. LoD2 includes higher levels over roof equipment.

3D check: refs/muzeum_etnograficzne/3dtiles/muzeum_etnograficzne_top.png 2026-11-29

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kredytowa and west ranges | unnamed part at -817, -431, h 10.9 m, 20 corners, 67 × 54 m, 1,634 m² | three tall storeys, straight principal front, west wing returns into the yard | fixed: use measured storeys and merge with east range |
| Mazowiecka range | unnamed part at -769, -438, h 10.9 m, 15 corners, 58 × 17 m, 828 m² | three storeys and a shallow dark roof at the same height as the front | fixed: keep the sharp corner and continuous cornice |
| Centre court range | part at -798, -437, h 4.3 m, 5 corners, 23 × 15 m, 350 m², LoD2 roof band 11 m | low service block with its own roof and equipment | fixed: use low roof at about 11 m |
| East court pavilion | part at -782, -444, h 4.3 m, 11 corners, 22 × 21 m, 372 m², LoD2 roof band 7 m | lower, dark roof beside the tall east wing | fixed: roof at about 7 m |
| Open west court | gap between west range and centre roof, small part at -812, -431, h 4.3 m, 18 m² | large open yard | match: retain the open yard and existing small mapped object |
| Roof equipment and lights | LoD2 roof bands around 23 and 25 m, combined across historic ranges | runs of low housings and rooflights behind the parapet, concentrated near the yard-side edges | fixed: add grouped volumes over the shallow roof |
| Rejected candidate and its small parts | unnamed 20.8 m part at -751, -549, 86 corners, 52 × 63 m oriented, 3,012 m², with nearby parts at -714, -541, -763, -546 and -715, -539 | taller white office block north of Traugutta, in the original obliques | not ours: separate city geometry |
| Holy Trinity church and Kredytowa 3 | named church at -855, -511, h 10.9 m, 1,188 m²; west bank LoD2 run around -870, -415 | church dome across the square, tall bank block across the narrow west drive | not ours: separate properties |
| Mazowiecka and south neighbours | parts at -812, -400, h 20.8 m; -770, -410, h 17.5 m; -782, -406, h 7.6 m; -757, -411, h 7.6 m and five adjacent 4.3 m fragments | southern buildings and minor parts south or east of the historic ranges | not ours: outside the museum mass |
| Across Mazowiecka | part at -728, -502, h 14.2 m; parts at -726, -497 and -739/-742, -456, h 17.5 m | long office and stone ranges across the street | not ours: separate properties |

## 3. Facade, base to top

Kredytowa has an ashlar base above a grey plinth, tall glazed arches on the ground
and first floors, and shorter round-headed casements under flat caps on the upper
floor. Mazowiecka repeats the hierarchy, with stretches of blind ashlar arches
and an arched side door at the south end. Keep vertical pilasters between the first
floor arches, a sill band and a heavy cornice with shade. The central doorway on
Kredytowa has two columns, a stepped approach and a projecting balustraded balcony.
The first-floor sills elsewhere have shallow stone aprons. Use pale painted glazing
bars and blue-grey recesses.

| elevation | kit_rhythm widths in the kit's face order | change by tier |
| --- | --- | --- |
| Kredytowa, east to west | `[-0.36, 1.03, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.22, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.03, -0.36]` | 21 axes. The wider centre is the entrance on the ground tier and a glazed arch over the balcony on the first |
| Mazowiecka, south to north | `[-0.42, 1.14, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.02, -0.40]` | 15 axes, with the southernmost an arched door. Model seven blind ground arches in stone and shorten the third tier |
| West service drive and court | west drive repeats the three heights with smaller surrounds, courtyard bays follow each straight range | flat panes on the court walls, glass across the low east pavilion |

## 4. Roof

The north-up 3D reference and the obliques show a shallow grey roof around the U,
a pale edge parapet, and a mostly clear street-side roof strip. Use a shallow sloping
edge around a dark deck. Group the large rooflights and the mechanical housings
over the three historic ranges, following the inner roof edges. Keep the lower
court roofs distinct from the street eaves and leave the western yard exposed.

## 5. Colour and material

Use warm ivory ashlar `#eadac1`, deeper ochre stone at the base and surrounds
`#b99a74`, and pale painted sash `#eceee7`, read from the daylight street views.
Use 12 cm glazing bars on the street elevations to hold their shape at driving zoom.
The plinth is darker grey, and the roof is zinc grey `#888d90`.
Use warm cream and terracotta on the inner walls. Stone and roofs use `M_STONE`,
windows use `M_PANE`, and the front entry transom uses `M_PAVILION`.

## 6. Ground and night

Collide the historic perimeter and the court infill. Set floor heights from the
central pavement and sink the wall bases into the terrain. Keep the outside
steps within the entry bay. Light the entrance transom and group the gallery
windows by floor within each range. Keep the blind arches opaque at night.

## 7. Detail level and budget

L3, 4400 triangles. The pre-build estimate is 3992 triangles, rounded up by
about 10%. Spend the allowance on the two street elevations and the entrance.
The base allowance covers massing, major roof housings, solid bands, columns,
steps and parapets.

```sh
python3 -I tools/facade_budget.py tenement_window:105 casement_dressed:6 gateway:2 \
    arcade:1:3 lesenes:1:53 joints:1:29 shade:10 panes:90 chimney:10 --base=1290 --budget=4400
```

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic ranges | joined polygon shell | 84 m along Kredytowa, 58 m along Mazowiecka | OSM entries 880 and 879 | M_STONE, warm ivory | sharp street corner and open rear plan |
| court roofs | two low infill slabs | 23 × 15 m and 22 × 21 m | central and east courts | M_STONE, grey roof | stepped courtyard silhouette |
| ashlar and windows | kit_joints, kit_rhythm, kit_tenement_window ARCH | three different tiers of apertures | both street fronts | M_STONE, M_PANE | rusticated base and tall first-floor arches |
| upper order | kit_lesenes, kit_ledge, kit_cornice_ring, kit_shade | continuous bands and narrow piers | street elevations | M_STONE, ochre stone | shadow under cornice and first-floor order |
| entry | kit_gateway, kit_column, kit_balcony_run | two columns, shallow balcony and steps | centre of Kredytowa | M_STONE, M_PAVILION | lit entrance below stone balcony |
| roof | shallow sides and parapet, grouped rooflights and services | roughly 21–24 m over pavement | each tall roof range | M_STONE, grey zinc | shallow silhouette with pale edging |

## 9. Omitted details

Individual relief sculptures, metal window grilles, small roof ducts, temporary
scaffolding and interior spaces. The shared west drive stays open.

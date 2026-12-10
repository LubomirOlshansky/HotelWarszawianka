# Hotel Mazowiecki

## 1. Identity

The hotel at Mazowiecka 10 has a short rusticated street frontage with tall
ground arches, a quieter rendered upper wall and a grey attic roof. A projecting
stair bay and a low flat-roof range face the Dowcip parking court. It occupies the
rebuilt Mazowiecka 10 property. [Hotel exterior and entrance](https://mazowiecki-wowhomes.pl/) · [Warsaw atlas building history](https://www.iwaw.pl/obiekt.php?id=kamienica-stanislawa-zamoyskiego)

## 2. Massing

The named envelope is about 32 × 32 m. Use a local axis from (−739.3, −396.6)
south-southeast along (0.1506, 0.9886). Split the street range from the low
rear range at its irregular party seam inside the named outline. Retain the
north green-roofed neighbour, the long frontage to the south and the detached
hostel across the court.

3D check: refs/hotel_mazowiecki/3dtiles/hotel_mazowiecki_top.png 2026-12-01

The lane’s reference date is above. The local top and orbit captures were regenerated
on 2026-12-05. Survey `python3 -I tools/massing_parts.py -765,-410,-680,-343 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Housing at −763, −382 | h 20.8 m (LoD2), 27 corners, 39 x 18 m, 563 m² | Long mid-rise street row across Mazowiecka with shallow grey roofs | not ours: opposite street frontage |
| South Dowcip office bar | h 17.5 m (LoD2), 7 corners, 30 x 12 m, 358 m² | Flat grey office roof beside the open parking yard | not ours: separate building south of Dowcip |
| South court and adjoining offices | h 17.5 m (LoD2), 11 corners, 42 x 15 m, 543 m² | Lower yard elements below the longer office roofs | not ours: across the hotel yard and Dowcip |
| Upper OSM part at −726, −382 | h 17.5 m (LoD2), 10 corners, 32 x 14 m, 383 m² | Overlaps the taller street range. No freestanding second building at this address | fixed: absorb into the single street range and its raised attic |
| Hotel street range | h 17.5 m (OSM tag only), 12 corners, 32 x 15 m, 427 m² | Rusticated ground floor, four upper rows and a small attic band under a shallow grey ridge. Rear wall has a central projection | fixed: 17.3 m main cornice, 19.8 m attic eave and 22.1 m ridge |
| Opposite corner at −757, −350 | h 17.5 m (LoD2), 18 corners, 37 x 16 m, 523 m² | Articulated grey roof and light stone frontage south across the street | not ours: opposite street frontage |
| South wall-side part at −727, −352 | h 14.2 m (LoD2), 9 corners, 13 x 11 m, 146 m² | Mapped part under the adjoining frontage south of the hotel seam | not ours: leave the south neighbour intact |
| Street strip immediately south | h 14.2 m (OSM tag only), 5 corners, 13 x 7 m, 87 m² | Grey adjoining roof continues beyond a clear seam and rises at its own attic lip | not ours: belongs to the south neighbour |
| Kapsuła Hostel | h 10.9 m (LoD2), 12 corners, 31 x 15 m, 452 m² | Detached pale mid-rise rectangle with a flat roof and a row of roof plant | not ours: preserve the separate Dowcip 4 run and photo front |
| Hotel rear range | h 4.3 m (LoD2), 18 corners, 22 x 30 m, 527 m² | One to two lower levels behind the hotel, with a detached-looking dark flat roof at the east yard and a lower seam against the tall rear wall | fixed: cap the range at 6.7 m and step down the inner connector to 5.1 m |
| Opposite frontage part at -756, -403 | h 4.3 m (OSM tag only), 8 corners, 2 x 1 m, 2 m² | Small fixture below the roofline across Mazowiecka | not ours: belongs to the west frontage |
| Opposite frontage part at -756, -405 | h 4.3 m (OSM tag only), 9 corners, 2 x 1 m, 2 m² | Small fixture below the roofline across Mazowiecka | not ours: belongs to the west frontage |
| Opposite frontage part at -757, -410 | h 4.3 m (OSM tag only), 10 corners, 1 x 2 m, 2 m² | Small fixture below the roofline across Mazowiecka | not ours: belongs to the west frontage |
| Street attic and ridge | Sublevels ~21–22 m in the street-range footprint | Raised grey attic behind the street cornice, then a shallow dark gable with a few stacks and a rear cap | match: ~22 m total height with a separate upper tier |
| Rear stair projection | Offset in the twelve-corner street part | Small central court-facing projection across the upper wall, with a short pitched cap | fixed: keep the ~12 × 2 m projection on the street range |
| Green-roofed north frontage | Separate outlines north of the named hotel | Longer and taller adjoining building with a distinct green main roof, connected to a further low plant roof | not ours: retain both north runs |
| Brain Embassy | Separate named site outside the survey box | Terracotta and green tiered roof beyond the detached hostel | not ours: keep the existing Brain Embassy model |

## 3. Facade

Use a dark grey rusticated base with arcuate openings under the pale
brow of the hotel. At the entrance, the arch and light stone surround
carry a small generic hotel sign. Above, use four rows of warm-grey
wall, pale grey frames and darker sills, then narrower attic windows
under the shallow pitch. The street frontage reads in regular pairs
with a stronger arched base rhythm. The court side has simpler windows
and a vertical stair stack on the projecting bay.

| street face | kit_rhythm widths | treatment |
| --- | --- | --- |
| Mazowiecka upper wall, north to south | `[-0.4, 1, 1, 1.03, 1, 1.03, 1.03, 1, 1.03, 1, 1, -0.4]` | Ten axes in pairs, broad main openings below shorter attic panes |
| Mazowiecka ground | `[-0.4, 1, 1, 1.15, 1.15, 1, 1, 1, -0.4]` | Seven arched fields, with the hotel door at the sign and shop windows beside it |
| Dowcip court approach | `[-0.6, 1, 1, 1.2, 1.2, 1, 1, -0.7]` | Six bays across the rear projection and flanks. Treat the lower yard range as separate, plain street-height glazing |

Use `kit_casement` with cross bars on the first four street rows, bare
attic windows and `kit_gateway` or grouped arches at the base. Use a
simple pane rhythm on court faces and retain the blind party walls.
[Mapillary street front](https://www.mapillary.com/app/?pKey=319128106236237) · [Mapillary southward court approach](https://www.mapillary.com/app/?pKey=3871541366260107)

## 4. Roof

The north-up `hotel_mazowiecki_top.png` shows the long grey street roof
between green to the north and darker grey to the south. Its low ridge runs
parallel to Mazowiecka. Give the central rear projection its short roof
return and preserve the open strip above the low connecting deck. The
rear membrane roof is dark and flat, with a slightly higher rim and small
vents. Use a few grouped grey chimney volumes on the street roof.

## 5. Colour and material

Warm-grey M_STONE wall `#aaa397`, charcoal-grey stone accent `#66615c`
on the base, and cream-grey window frames `#ded8c9`. Use muted blue-grey
M_PANE for the windows. The street roof is medium cool grey `#777b83`
and the rear roof is charcoal-grey `#55585d`.

## 6. Ground

Keep the building line against Mazowiecka and follow the land behind it
with a lower flat rear range. Collide with the exterior perimeter. Keep
the Dowcip court and access to the detached hostel open. The street door
sits under an arch flush with the dark plinth.

## 7. Night and hours

Night check: no night photo (name and street searches yielded daytime exterior views and lit letters without a nighttime scene), family default

Family: residential grid, neon and letters

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | generic projecting HOTEL blade and small letters above the Mazowiecka arch | amber blade, warm white letters | dusk to dawn | kit_letters with M_LAMP |
| lobby | glazed doors below the Mazowiecka arch | warm cream | dusk to dawn | kit_lobby with M_PAVILION |

By day and in rain: Late light brightens the west plaster and the stone sill edges. The wet narrow pavement catches the small warm sign and entry glow.

## 8. Detail level and budget

L2 triangle budget 1325. Pre-build estimate 1178, including 270 for
massing and lobby allowance. Take a massing turntable, then review
four-side closeups when the street detail and lighting are built.

```sh
python3 -I tools/facade_budget.py casement_dressed:40 casement:24 panes:48 gateway:7 shade:10 letters:1:32 lesenes:1:10 --base=270 --budget=1325
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street range | shallow notched prism | about 32 × 14 m, 17.3 m to cornice | Mazowiecka 10 | M_STONE warm-grey plaster | Historic frontage and rear stair projection |
| attic and roof | narrow tier and shallow ridge | 19.8 m eave, 22.1 m ridge | above Mazowiecka wall | M_STONE medium grey roof | Separate attic below the grey roof |
| rear | stepped flat prisms | 5.1 and 6.7 m high | between the hotel and Dowcip court | M_STONE charcoal membrane | Broad, low rear range with lower connecting deck |
| fronts | kit_casement, kit_gateway and kit_shade | four street rows and seven arches | Mazowiecka | M_STONE, M_PANE | Dark stone foot and paired upper windows |
| sign and door | kit_letters and kit_lobby | one blade and one arch | Mazowiecka entrance | M_LAMP and M_PAVILION | Warm hotel lettering and recessed door glow |

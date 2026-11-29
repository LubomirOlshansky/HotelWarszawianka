# Feniks

## 1. Identity

The 2012 office at Żelazna 32 replaces the former Feniks department store.
Its pavement-level shops and dark curtain wall face Żelazna. A curved stone
corner with tall individual windows turns into Sienna. A slim glass band and
a projecting slab separate the plinth from the offices above.
[Project history](https://www.rp.pl/nieruchomosci/art5297191-biurowiec-feniks-zostal-sprzedany)

## 2. Massing

3D check: refs/sienna_feniks/3dtiles/sienna_feniks_top.png 2026-11-29

Map query `python3 -I tools/massing_parts.py -2095,320,-1975,472 --heights`.
Use the named OSM outline with vertex mean (-2050.3, 375.8) and world bounds
70.3 × 60.8 m. Keep the corner and the L, simplifying the close-spaced facade
steps into the facade treatment. The LoD2 bounds centre (-2048.65, 363.95)
falls in the notch and needs one explicit run marker for replacement.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Feniks at (-2050, 376) | h 34.0 m (LoD2), 120 corners, 65 × 53 m along the wing, 1601 m² | Two joined wings embracing an open service area, with a curved southwest corner | match for footprint and total height |
| Recessed foot | Included in named outline | Ground-floor shops, a narrow mezzanine ribbon and a broad projecting slab above | fixed: inset the plinth below 7.7 m |
| Office wings | LoD2 roof levels about 25 and 29 m | About eight visible levels, with a lower terrace along the Sienna return | fixed: two joined terrace levels at 25.1 and 28.9 m |
| Rooftop plant | LoD2 level about 33 m | Dark long bank behind Żelazna and a shorter raised enclosure on the east wing | fixed: separate roof housings and equipment, highest crest near 34 m |
| Sienna Center at (-2014, 420) | h 27.4 m (LoD2), 11 corners, 89 × 67 m, 3854 m² | Courtyard office across Sienna | not ours: separate Sienna Center office complex |
| Apartment slab at (-2046, 349) | h 43.9 m (LoD2), 35 × 21 m, 640 m² | Apartment slab behind the L, with its own yard | not ours: separate slab, its roof stays above the service court |
| Apartments at (-1996, 322) | h 60.4 m (LoD2), 70 × 38 m, 1323 m² | White apartment tower beyond the service court | not ours: residential tower and its own podium |
| Street row at (-2005, 365) | h 34.0 m (LoD2), 33 × 7 m, 217 m² | Narrow building between the L's tip and the pitched row | not ours: separate Sienna street building |
| Street row at (-1983, 364) | h 24.1 m (LoD2), 27 × 16 m, 403 m² | Pitched-roof continuation east along Sienna | not ours: separate Sienna street building |
| Part at (-2020, 470) and tower to its south | 4.3 m outbuilding at the query edge, taller OSM parts beyond it | Separate tower site beyond Sienna Center | not ours: southern plot and its low parts |

## 3. Facade

The photos in `refs/sienna_feniks/photos/SOURCES.md` show two
contrasting street fronts. On Żelazna use a dark, five-row curtain field
between solid stone margins, fine mullions and the pale frame around the
field. Keep shopping bays distinct below the deep canopy line, with a
recessed dark ribbon above. The top street storey is tall narrow stone bays.
On Sienna the same dark plinth ribbon wraps the curve. Above it use four
ranks of tall, narrow stone-framed panes, following the corner around.

The `kit_rhythm` on Sienna uses `[-0.3,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,-0.3]`.
Use one or two tall openings per small corner facet to continue this pitch
around the elbow. The main Żelazna retail groups are four, five and four
bays with pier gaps. Group the inner elevations as ribbons and curtain
fields with a simpler rhythm.

## 4. Roof

Use the joint top view. Charcoal plant boxes step up locally rather than
running across the lower corner terrace. Silver equipment rows on both
upper branches sit behind the rim. The service area between the two wings
stays open to the sky.

## 5. Colour

Light limestone (#c8c3b5), graphite-blue spandrels (#374650) and mid-tone
blue-grey metal mullions (#85999f). The punched stone elevations use dark
aluminium frames (#283943) and contrasting blue-grey vision glass (#7695a4).

## 6. Ground and night

Keep curbside shop glazing, the long canopy on Żelazna and separate
entrance awnings on Sienna. The glazing at the principal entrances lights
up. The street panes light in floor sections, with dark spandrels between
them. Solid-wall collision boxes leave the service yard and pavements clear.

## 7. Detail level and budget

L2, triangle budget 2250. The prebuild estimate was 2008 triangles with
about 12% reserved for corner and terrace subdivisions. One mesh shares the
existing building material.

```sh
python3 -I tools/facade_budget.py curtain:1:139 curtain:3:36 casement:100 ribbon:7:13 shopfront:18 canopy:3 panes:72 --base=330 --budget=3000
```

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinth | Inset L prism and underside strip | 7.7 m high | Ground to second storey | Limestone | Projecting office slab |
| shell | L prism with rounded chamfer | 70 × 61 m, to 25.1 m | Named outline | Limestone | Two wings and folded corner |
| terrace | Inset L and plant boxes | 25.1 to 34 m | Behind street edges | Charcoal and grey zinc | Two staggered roof banks |
| zelazna | `kit_ribbon`, `kit_lesenes`, `kit_rhythm` | Five glazed rows and a top row | West wing | Blue glazing, graphite and metal | Full-width street curtain |
| sienna | `kit_casement` and `kit_ribbon` | Four punched rows | South and curved corner | Limestone and dark frames | Tall punched windows |
| service court | `kit_curtain` and `kit_ribbon` | Four glazed rows and a top row | Inner sides of the L | Graphite and blue-grey | Continuous glazing to the service yard |
| shops | `kit_shopfront` and `kit_canopy` | Ground storey | Żelazna and Sienna | Dark frame and steel canopy | Lit shopfronts and entries |

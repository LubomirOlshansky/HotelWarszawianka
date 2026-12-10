# Strzelnica Legia

## 1. Identity

The hall at Łazienkowska 3 presents its short end to Czerniakowska. It has a long, low ochre body, a charcoal roof with a barely raised ridge, and a mostly blind wall along a planted parking court. The east end carries the sign above the pavement. [The section's history of the Łazienkowska building](https://legionisci.com/news/43313/historia-stadionu-strzelnice-legii)

## 2. Massing

3D check: refs/strzelnica_legia/3dtiles/strzelnica_legia_top.png 2026-12-01

The local render log dates the captures to 2026-12-04. The map survey uses `python3 -I tools/massing_parts.py 1300,1445,1480,1590 --heights`. Use the named six-point outline for replacement, with the long wall bearing about 2° south of east. The LoD2 run's box centre is at (1390.85, 1521.76), inside the named outline. Use a common eave and ridge for the full hall.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Strzelnica Legia hall at (1395, 1521) | Named six-corner outline, 58 × 14 m and 809 m², h 6.0 m. LoD2 roof band at about 5 m over 780 m² | One tall hall storey along the axis of the full building. Roughly one 3.7 m commercial storey plus roof structure. The long sides have the same low eave, with a shallow charcoal gable at the pavement end. The roof runs through behind the trees, with no upper setback | fixed: one shell to a 4.3 m eave with a 5.0 m ridge, using the named outline's alignment |
| Biuro Legia Sekcja Strzelecka at (1354, 1490) | Named seven-corner outline, 25 × 14 m and 345 m², h 5.0 m, LoD2 roof band at about 5 m | Separate one-storey block with a near-flat lighter grey roof on the northwest of the parking court, set at right angles to the hall | not ours: keep the separate mapped section office and its roof |
| Small part at (1349, 1478) | Four corners, 6 × 3 m and 17 m², h 4.3 m, OSM only | Small north-side footprint at the office end, screened by trees. The top view does not resolve it as part of the long hall | not ours: keep the office-side part in the city |
| Roadside sign assembly | No building outline; outside the east/south corner of the hall | Tall blue roadside panel above the hedge. Its dark shadow reaches across the roof near the road | not ours: roadside furniture outside the hall shell |
| Stadion Leguminy | Existing `legia` model west of the survey box | Tall stadium bowl and white folding canopy in the west-facing reference backgrounds | not ours: existing landmark |
| Torwar across Łazienkowska | Separate mapped sports buildings north of the survey box, including the `torwar2` model | Taller red and pale hall complex visible beyond the parking and junction | not ours: retain the mapped and modelled sports buildings |

## 3. Facade

The east end is the street face. Use `kit_rhythm` weights `[-1, 1.2, -2.8]` from its south corner for the three readable fields: a blind side return, the inset dark opening under the sign, and the broad blind painted wall. The 2026-08 street image shows one dark vertical opening and a large panel. A square `kit_gateway`, a short canopy and `kit_shade` frame this opening. The closing lobby uses two narrow fields of warm glass separated by a steel mullion. The street view leaves the original glazing uncertain.

The north parking face reads as a long blind middle field flanked by screened ends. Its street-level sightline supports one blind interval `[-1]` across the visible mid-wall. Use plain plaster until photography resolves openings at the ends. The field side and west end sit behind dense planting. Use solid walls for the visible stretches, and limit any later courtyard glazing to observed openings. Avoid copying the paint, adverts or club marks.

## 4. Roof

The top image shows a continuous dark grey membrane roof from the west planting to the east pavement. The 272° face and LoD2 cross-section show a shallow two-plane profile with roughly 0.7 m rise across 14 m. Both planes read as charcoal. One low, metre-wide vent sits near the middle of the north slope. Tree cover obscures the west end. The darker rectangle near the east end has no separate silhouette.

## 5. Colour and material

Use faded ochre plaster `#c5af77` as the wall, muted grey-olive `#6d7161` as the accent and dark steel `#3c4143` for frames. Use medium charcoal `#545a60` on the membrane. Use shared `M_STONE` for plaster, steel-work colour and roof, and `M_PANE` for any verified glazing. The paved ground and foliage supply their existing city colours.

## 6. Ground

Keep collision on the hall perimeter. The north path goes from the paver court to the wall through shrubs. The east end meets the public pavement. Leave the path, parking and perimeter planting open. Carry a simple fictional `KLUB LEGUMINY` panel over the east opening in the facade pass, using original lettering and no crest.

## 7. Night and hours

Night check: no night photo (searches returned stadium lighting and indoor or daytime photos), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Recessed east door beside Czerniakowska | Warm cream `#c4a478` | Dusk and evening, dark late | `kit_lobby` with closing hours |

By day and in rain: Low morning sun picks out the short ochre end. At dusk the door glass mirrors cooler sky against the wall. In rain a small warm pool sits at the threshold, with the roof and long planted side dark.

## 8. Detail level and budget

L1 triangle budget 205. Pre-build estimate 184, including the shell, roof fixture allowance, entrance, lettering and shade. The turntable and comparison stop at massing in Phase 1. The facade pass uses driving-zoom closeups and their dusk and night rows.

```sh
python3 -I tools/facade_budget.py gateway:1 shopfront:1 shade:3 canopy:1 letters:1:36 --base=70 --budget=205
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | Long low prism | 58 × 14 m, 4.3 m eave | Named site outline | `M_STONE` ochre plaster | One-storey hall with blind long sides |
| roof | Shallow longitudinal gable | 5.0 m at ridge | Full hall length | `M_STONE` charcoal membrane | Near-flat cap with an east gable |
| vent | Small service mass | About 1 m wide | Near the middle of the roof, on the north slope | `M_STONE` grey metal | Subtle break in the uninterrupted roof |
| entry | `kit_gateway`, `kit_lobby` and a short canopy | About 2.8 m tall | Czerniakowska end | `M_STONE`, `M_PANE` | Dark opening and warm evening threshold |
| sign | Original flat lettering | One short line over the entry | East end | `M_STONE` grey-olive and pale lettering | Fictional club name |

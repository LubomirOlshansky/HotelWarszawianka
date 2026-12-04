# Warszawski Dom Technika

## 1. Identity

Czackiego 3/5, the Association of Polish Technicians' building opened in 1905. Its recognisable front has pale stone, three projecting axes, a high central broken pediment and tall ornamented arches above a darker rusticated base. Behind it, a lower rear range and raised cross-wing make an H between two courts. [Dom Technika's history](https://www.wdtnot.pl/nasza-historia), [Geocad survey of the historic street front](https://geocad.waw.pl/realizacje/skanowanie-laserowe-warszawa-ulica-czackiego/)

## 2. Massing

Origin at the south end of the Czackiego facade (−609.8, −315.0), u running north along the street. The named outline gives the H plan. Retain the projecting street axes, the east range, west range and cross-wing. The named run is distinct from the two adjacent blocks. Use the site's named outline to remove the previous LoD2 mass and OSM shell and retire street block 28619385.

3D check: refs/dom_technika/3dtiles/dom_technika_top.png 2026-12-01

The reference capture is dated 2026-12-03 in SOURCES.md. The map survey is `python3 -I tools/massing_parts.py -680,-367,-594,-288 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dom Technika at −631, −329, east range | Named 109-corner outline, 41 × 37 m and 1223 m² for the whole site. Tag 20.8 m. High LoD2 band around 26 m | Four tall facade tiers from the pavement, then a full-width narrow fifth tier behind the parapet and a broad low-pitched slate-grey roof | fixed: 21.3 m street crest, set-back roof storey to 24.4 m and shallow pitch to about 25.4 m |
| West rear range | Same named H, west LoD2 band around 22 m | About five regular floor rows to eaves, charcoal-grey roof divided into two shallow slopes. North and south ends read as the back of the courts | fixed: rear eaves to 21.0 m with a shallow lengthwise pitch to about 22.6 m |
| Cross-wing between courts | Same named H, central higher roof strip and smaller high points | Mid-plot hall crosses between the wings. Pale west wall under a shallow grey slope over the north and south courts. A slim square tower rises beside it near the street range | fixed: hall at about 25.8 m, square tower to 28.9 m. Preserve both open courts |
| Roof plant | Isolated LoD2 peaks | Low housings on the east and west roofs, one more discernible on the north shoulder | match: four simplified low boxes and the tall square cross-wing core |
| Part at −641, −356 | Unnamed 15-corner H range, h 17.5 m, 754 m², separate LoD2 run | Modern stone grid directly north with a pale attic strip and separate courts | not ours: north office wing has its own outline and roof |
| Part at −659, −291 | h 30.7 m, long 125 × 18 m corner block, higher LoD2 band around 37 m | Tall building on Świętokrzyska, the dark glass crown that obscures Dom Technika from the south | not ours: keep the Świętokrzyska block and its street model |

## 3. Facade

Czackiego has seven principal axes, read from the south with `kit_rhythm([-0.33, 1.1, 0.95, 1.02, 1.2, 1.02, 0.95, 1.1, -0.34])`. The centre and two outer axes stand proud. A broad central doorway and two smaller arched gates punctuate the two dark stone base tiers. Tall arches above, shallow balconies on the projecting arrangement and a central broken crest make the middle five axes a single composition. The narrow attic row sits behind the street edge. Read the straight-on street photos `photos/map_385986535935095.jpg` and `photos/map_1461272524220665.jpg` with h270.

Use 14 `kit_tenement_window` heads on the two principal upper tiers, 11 `kit_casement` openings across the lower tiers after skipping the entry positions, and 24 smaller casements at the attic. Use `kit_gateway` at the three portals, `kit_lesenes` between dressed bays, three shallow `kit_balcony_run` slabs and shade under the cornice and slabs. Back and court walls use quiet punched glazing, without the Baroque surrounds.

## 4. Roof

In the top view the east roof is a long slightly pitched grey deck with a narrow recessed rim. The rear roof is a darker strip about 13 m deep. The centre hall has a roughly 10 × 12 m shallow grey cap. A small pale tower about 4 m across at its east shoulder is the high point. Keep the two court depths legible from the top.

## 5. Colour and material

Pale grey-beige ashlar `#beb9ad`, darker warm rustication accent `#827b6e`, and warm off-white frame `#f1eee4` carry the three daylight colours. Use dark neutral grey `#686b6e` for the roof, blue-grey glass and M_STONE, M_PANE and M_PAVILION.

## 6. Ground

The main entry is almost flush to the Czackiego pavement, with small thresholds at the three portals. Keep the street and parking bay clear. Use a small fictional restaurant fascia tied to the centre-left entrance band.

## 7. Night and hours

Night check: no night photo (name and address searches showed daytime facades and interiors), family default

Family: floodlit stone; screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | restored Czackiego stone, strongest at the lower axes | subdued amber | dusk to dawn | kit_flood(FLOOD_WARM) |
| lobby | main door at Czackiego | warm cream | dusk through evening | kit_lobby with closes |
| letters | small restaurant fascia along the base | warm white | dusk through evening | shared BAR glyphs on the closing pane schedule |

By day and in rain: Morning sun grazes the east face and lights the columns and central crest. Wet paving catches the small lit doors and sign, with a weaker warm wash below the stone.

## 8. Detail level and budget

L2 triangle budget 2075, rounded from 1866 triangles before the build. Review the north-up roofs and the two court openings first. Check Czackiego at driving zoom and the three night rows only after adding the facade.

```sh
python3 -I tools/facade_budget.py tenement_window:14 casement_dressed:45 panes:116 lesenes:1:12 gateway:3 balcony_run:3 shade:9 chimney:8 --base=580 --budget=2075
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street_range | stepped prism and shallow sloping roof | 36.5 × 16 m, eaves up to 24.4 m | Czackiego | M_STONE pale ashlar and grey roof | Projecting axes and set-back fifth tier |
| rear_range | range with pitched cap | 36 × 13 m, ridge at 22.6 m | west of both courts | M_STONE grey-beige wall and charcoal roof | Low rear silhouette |
| cross_wing | raised hall and square core | about 10 × 12 m, cap 25.8 m and core 28.9 m | across the middle of the H | M_STONE grey roof and pale wall | The two open courts |
| openings | kit_tenement_window, kit_casements and kit_lesenes | seven axes, 24 attic bays, 116 court panes | street and inward walls | M_STONE and M_PANE | Arches, piers and small attic |
| entries | kit_gateway, kit_balcony_run, kit_shade | three portals, three slabs, nine shade runs | Czackiego | M_STONE and M_PAVILION | Rusticated base and deep ornament |
| plants | boxes and kit_chimney | four roof boxes and up to eight small chimneys | visible roof decks | M_STONE grey | Broken roof line above the rear court |

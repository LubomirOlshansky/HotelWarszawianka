# Słoniarnia

## 1. Identity

The elephant pavilion has a faceted cream enclosure, an octagonal hall under a green-grey roof and a small raised lantern. The visitor end is a separate pale block with green frames. [Zoo plan](https://zoo.waw.pl/files/416638050/file/Wykaz_nr_4_Mapa.pdf) · [Exterior photos](https://fotopolska.eu/Warszawa/b143659,Sloniarnia.html)

## 2. Massing

Use the named 21-corner footprint. The broad volumes step up from the flat northern and eastern enclosure to the central hall and lantern. Keep the paddocks open outside the walls.

3D check: refs/zoo_sloniarnia/3dtiles/zoo_sloniarnia_top.png 2026-12-01

The capture metadata is dated 2026-12-05. Survey `python3 -I tools/massing_parts.py -100,-2705,55,-2575 --heights` found OSM tags only in this zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Słoniarnia enclosure at −23, −2643 | 52 × 54 m, 21 corners, 1859 m², OSM 4.3 m | One tall animal level with pale faceted walls and a broad dark flat lid | fixed: low wrap to 4.9 m |
| Southwest visitor block | Rectangular spur of named footprint | Cream path-facing box with a private flat lid and a tall two-tier entrance face | fixed: cap at 6.0 m |
| Main hall | Inside the same footprint | One double-height octagonal hall about two 3.7 m levels to the roof spring, broad green-grey roof with a dark eave | fixed: 33 m roof span, 7.3 m eave and 13.2 m shoulder |
| Lantern | Unmapped roof tier | Small grey-green octagonal lantern with a visible peak | fixed: 8 m shoulder and top at 15.7 m |
| Part at −80, −2625 | 34 × 20 m, 445 m², OSM 14.0 m | Separate curved structure opposite the visitor path | not ours: adjacent exhibit |
| Puszczyk Mszarny at −70, −2654 | 12 × 7 m, 68 m², OSM 6.6 m | Low enclosure behind west trees | not ours: owl enclosure |
| Part at 17, −2702 | 7 × 7 m, 44 m², OSM 6.6 m | Small detached structure beyond the paddock | not ours: far shelter |
| Part at −54, −2693 | 8 × 5 m, 42 m², OSM 4.3 m | Low separate roof northwest of the house | not ours: adjacent shelter |
| Part at −64, −2685 | 7 × 6 m, 39 m², OSM 4.3 m | Low structure by a different path | not ours: adjacent exhibit |
| Part at −69, −2694 | 8 × 5 m, 38 m², OSM 4.3 m | Small shape within northwest trees | not ours: adjacent exhibit |

## 3. Facade

Photo 1979974 shows one wide upper glazed group between two walls `[-1.0, 2.5, -0.8]` and a recessed lower door. Photo 298328 shows two broad gabled green frames and a narrower return `[1.4, 1.4, 0.75, -0.6]`. The enclosure in 1419733 has broad blank wall panels and two animal doors `[-2, 1.4, -1.3, 1.4, -2]`. Use `kit_curtain` with green mullions across the wide fields, casements for small service openings and shade at the door.

## 4. Roof

Read `refs/zoo_sloniarnia/3dtiles/zoo_sloniarnia_top.png` with the orbit views. The top shows a graphite wrap with three staggered bands of small square rooflights. Model the faceted main slope, the darker lower edge and the pale green lantern. Place the pale square rooflights in three staggered bands on the exposed enclosure deck.

## 5. Colour and material

Wall warm limestone `#d3c9b3`, accent ochre `#ab8a5e`, frame dark green `#2e5448`. Graphite deck `#4c5057`, blue-grey slope `#83959d` and pale green lantern `#a8c2b7`. M_STONE and M_PANE.

## 6. Ground

Visitors approach the southwest door from the paved path. Keep the animal paddocks on their existing grade and the route to the entrance clear.

## 7. Night and hours

Night check: no night photo (the exterior gallery and night searches showed only daytime pavilion views), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | southwest visitor door | warm cream | dusk to dawn | kit_lobby |

By day and in rain: West sun rakes the cream wing and the roof glances grey-green. A small warm door reflection falls on the wet path.

Keep any lamps and lettering brightest, followed by lit glazing, the wall wash and wet ground.

## 8. Detail level and budget

L2 triangle budget 1050. Pre-build estimate 952, including the shape and planned detail. Phase 1 uses the top and orbit comparison. Phase 2 uses the facade sheet by day, at dusk, in the evening and late at night.

```sh
python3 -I tools/facade_budget.py curtain:5:8 casement:18 shade:10 canopy:1 --base=720 --budget=1050
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wrap | faceted prism | 52 × 54 m, 4.9 m high | north and east | M_STONE limestone | Low paddock skirt |
| entry | flat cap | about 18 × 12 m, 6.0 m high | southwest | M_STONE limestone | Visitor wing |
| hall | octagonal drum and roof | 33 m roof, 7.3 m eave | centre | M_STONE grey-green | Hall silhouette |
| lantern | octagonal shoulder and peak | 8 m across, 15.7 m high | roof centre | M_STONE green-grey | Raised crown |
| rooflights | shallow square caps | 1.24 m across | enclosure deck | M_STONE grey and silver | Staggered daylight openings |
| glazing | curtain bays and casements | one tall hall row and two entry levels | visitor and paddock | M_PANE | Green frames |

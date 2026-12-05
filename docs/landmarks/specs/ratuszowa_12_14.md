# Ratuszowa 12 and 14

## 1. Identity

An eight-storey square Praga I tower rises behind the low L-shaped former
service pavilion on the Targowa turn. The tower has recessed sides, a
dark projecting cornice, a smaller roofhouse and a short entrance base.
The pavilion is a low ochre band along the tram bend.
[Praga I estate history](https://www.twoja-praga.pl/praga/ulice/1414.html)
[Street and courtyard photographs](https://fotopolska.eu/Warszawa/b364897%2CRatuszowa_14.html)

## 2. Massing

3D check: refs/ratuszowa/3dtiles/ratuszowa_top.png 2026-12-04

Survey: `python3 -I tools/massing_parts.py 484,-2602,539,-2531 --heights`.
The tower is at (508.6, −2557.7). The street pavilion is detached to
the north. Its survey-side wing and return touch along a shared wall.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 12 shaft | At 509, −2558, 17 × 17 m, 221 m², h 27.4 m, LoD2 25–29 m | Eight levels including ground, 8 × 3.2 m to a projecting roof edge. Shallow axial setbacks between the corner piers | fixed: 24.8 m wall and dark oversailing slab to 25.55 m |
| Roofhouse | Within tower outline, upper LoD2 band | Compact pale square above the cornice, charcoal cap and one small high vent | fixed: inset roofhouse to 28.1 m, cap vent to 28.8 m |
| Tower entrance | Low 4 m LoD2 band against the tower | Low masonry porch and landing at the Kameralna approach, under the tower with a flat dark lid | fixed: one low entrance volume to 3.8 m |
| No. 14 street bar at 510, −2580 | 36 × 19 m, 424 m², h 4.3 m, LoD2 roof near 5 m | One tall service level and flat grey roof. The Targowa end turns deep into the lot | match at 4.7 m along the street and larger L return |
| No. 14 east service end at 529, −2591 | 11 × 12 m, 115 m², h 4.3 m, LoD2 near 5 m | Wider low end against the bend, same grey roofline with a shallow step in plan | match at 4.7 m with a joined roof |
| Garages at 484, −2533 | 372 m², h 4.3 m, LoD2 near 3 m | Low flat detached garage roof behind No. 10 | not ours: separate Kameralna garage row |
| Utility hut at 518, −2572 | 15 m², h 4.3 m, OSM only | Small freestanding roof south of the pavilion across its loading apron | not ours: detached yard fixture |
| Utility cut at 530, −2573 | 8 m², h 4.3 m, OSM only | Low element in the separate service and metro approach | not ours: separate mapped utility |

## 3. Facade

Seven stone-faced residential rows over the entry. Street-facing tower
fronts read as `[1, 1, 1, 1, 1]` towards Ratuszowa and
`[-0.45, 1, 1, 1, 1, 1, -0.45]` towards Targowa, with a
narrower group of six on the Kameralna approach
`[0.8, 1, 1, 1, 1, 0.8]`. Set `Bars.MULLION` in ivory.
Read the stone piers and dark cornice before the joints. The rear
uses a simple three-bay grid. No. 14 has
`[-0.7, 1.15, 1, 1, 1, 1.15, 1, 1.15, 1, 0.85]`
on the Ratuszowa face, with blocked high glazing and one door in
the side return `[1, 0.75, -1]`. Use `kit_shopfront` at its
former service glazing, with shutters where visible. Any readable
business text will use an invented Polish name.

## 4. Roof

`refs/ratuszowa/3dtiles/ratuszowa_top.png` shows the tower's pale
cornice framing a set-back square grey lid. A small central
mechanical block breaks its skyline. Leave the pavilion deck low
and slightly mottled charcoal.

## 5. Colour and material

Tower wall pale limestone `#c9c1ad`, dark masonry accent `#756953`
and ivory frames `#eeece3`. Keep the pavilion wall buff ochre
`#ba9c75` and its decks dark tar grey `#4d4b4a`. Use M_STONE for
wall and roof, M_PANE for flats and M_PAVILION at the entrance.

## 6. Ground

Retain the paved tower approach and the open apron between tower and
pavilion. The 96 m² recess near (501, −2574) opens to Kameralna through
a 23 m gap in the yard survey. The street-photo sequence shows the
open end. Give the porch and pavilion separate wall collisions.

## 7. Night and hours

Night check: no night photo (available Targowa road passes do not resolve the tower or pavilion windows), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | tower entrance on the Kameralna side | warm cream | dusk to dawn | kit_lobby |
| stairwells | tower circulation along the entry side | soft amber | dusk to dawn | kit_stair_strip with flats_warm and a small M_PAVILION landing |

By day and in rain: The west limestone face takes the late sun. The entrance leaves one warm patch on wet paving and the dormant pavilion stays muted under the street lamps.

## 8. Detail level and budget

L2 triangle budget 2000. Pre-build estimate 1822. Follow the
Phase 1 turntable and comparison with facade and night closeups in Phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:112 panes:21 stair_strip:1:8 shopfront:9 canopy:1 shade:9 chimney:3 --base=260 --budget=2000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | stepped prism | 17 × 17 m, 24.8 m high | Ratuszowa 12 | M_STONE limestone | Corner piers |
| crown | projecting slab and two roof prisms | top 28.8 m | over shaft | M_STONE dark stone and grey tar | Cornice, setback roofhouse and vent |
| porch | one flat masonry volume | 3.8 m high | Kameralna approach | M_STONE stone | Ground-level entrance |
| pavilion | joined flat L-shaped shell | 4.7 m high | Ratuszowa 14 | M_STONE ochre and tar | Low turn into the yard |
| flats | kit_casements and kit_stair_strip | seven levels above the entry | tower | M_PANE | Small, deep stone openings |
| service | kit_shopfront and kit_lobby | nine strips and one entrance | pavilion and tower porch | M_PANE and M_PAVILION | Quiet service frontage and lit entry |

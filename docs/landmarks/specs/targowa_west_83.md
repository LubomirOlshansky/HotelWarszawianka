# Targowa 83, the wave house

## 1. Identity

The Syrkuses' 132 m Praga I slab bends with the tram approach. It has
four residential levels, eight brick-coloured stair shafts and
pedestrian passages below the flats. [Warsaw tourism](https://go2warsaw.pl/spacer-po-pradze-polnoc/)
[Stair and passage detail](https://fotopolska.eu/2503308,warszawa-ul-targowa-targowa-83,zdjecie.html)

## 2. Massing

3D check: refs/targowa_west/3dtiles/targowa_west_top.png 2026-12-04

Survey: `python3 -I tools/massing_parts.py 517,-2574,615,-2449 --heights`.
Use the OSM bar along Targowa, including its distinct changes of bearing.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 83 at 577, −2511 | 92 corners, 132 × 16 m envelope, 1180 m², h 14.2 m, LoD2 about 15 m | Continuous four-storey body (4 × 3.2 m plus plinth and rim). Subtle S bend, muted charcoal deck and pale rim under both long edges | match with a continuous 14.2 m deck and 14.7 m rim |
| Stair shaft 1 | Street jog at 549, −2563 | Red-brown projection near the north end, cap below the rim | fixed: separate 13.35 m volume |
| Stair shaft 2 | Street jog at 558, −2549 | Red-brown projection on the straight north reach | fixed: separate 13.35 m volume |
| Stair shaft 3 | Street jog at 567, −2535 | Red-brown projection before the central passage bay | fixed: separate 13.35 m volume |
| Stair shaft 4 | Street jog at 576, −2521 | Red-brown projection at the start of the bend | fixed: separate 13.35 m volume |
| Stair shaft 5 | Street jog at 585, −2507 | Red-brown projection along the bend | fixed: separate 13.35 m volume |
| Stair shaft 6 | Street jog at 591, −2491 | Red-brown projection at the return to a straighter bearing | fixed: separate 13.35 m volume |
| Stair shaft 7 | Street jog at 599, −2478 | Red-brown projection on the south reach | fixed: separate 13.35 m volume |
| Stair shaft 8 | Street jog at 608, −2464 | Red-brown projection near the south end | fixed: separate 13.35 m volume |
| Ground passages | Continuous mapped shell | Street closeup shows an opening between stair shafts with a support column. The green court remains visible through the pier break | fixed: one representative central pedestrian passage. Further openings are provisional |
| Roof vents | Dark flecks across the single LoD2 deck | Repeated low pale vent groups follow the long curve | fixed: principal groups only in the massing |
| Targowa 83a at 574, −2455 | 24 × 12 m, 277 m², h 14.2 m, LoD2 14 m | Separate four-row pale apartment block behind the wave | not ours: freestanding court infill |
| Targowa 83b at 555, −2483 | 24 × 12 m, 280 m², h 14.2 m, LoD2 14 m | Second freestanding flat-roof block off Kameralna | not ours: freestanding court infill |
| Targowa 83c at 534, −2512 | 24 × 12 m, 279 m², h 14.2 m, LoD2 14 m | Third freestanding court block north of 83b | not ours: freestanding court infill |
| Utility at 518, −2572 | 15 m², h 4.3 m, OSM only | Low freestanding roof near Ratuszowa 12 | not ours: service yard fixture |
| Utility at 530, −2573 | 8 m², h 4.3 m, OSM only | Low element near the turning apron | not ours: mapped utility |
| Shed at 537, −2473 | 15 m², h 4.3 m, OSM only | Very small structure deeper in court | not ours: inland service shed |

## 3. Facade

Read the Targowa face north to south with eight narrow stairs. The
visible groups are mostly the broad–narrow–broad arrangement in the
street detail. The initial rhythm, with the stairs reserved as blind
widths, is
`[1.5, 0.75, 1.35, -0.65, 1.6, 0.75, 1.6, 0.75, 1.45, -0.65, 1.6, 0.75, 1.55, 0.75, 1.5, -0.65, 1.6, 0.75, 1.6, 0.75, 1.5, -0.65, 1.6, 0.75, 1.6, 0.75, 1.5, -0.65, 1.6, 0.75, 1.6, 0.75, 1.5, -0.65, 1.6, 0.75, 1.6, 0.75, 1.5, -0.65, 1.6, 0.75, 1.6, 0.75, 1.5, -0.65, 1.4, 0.8, 1.25, 0.8]`.
The tree-screened groups follow the visible wide and narrow repeat. Set
`Bars.THIRDS` on the broad casements and `Bars.MULLION` on the narrow
ones. Keep the apartment windows shallow and give each splayed wall
segment enough clearance for its frame. The stair sashes turn to the side. Use a plain
three-bay rhythm `[1, 0.75, 1]` at either end and a quiet grid at the
rear. Shade the cornice. Reserve the open ground passage before placing
any kit openings.

## 4. Roof

`refs/targowa_west/3dtiles/targowa_west_top.png` shows one uninterrupted
grey deck curving across the whole bar. A pale perimeter surrounds it.
Small vent caps occur along both lanes of the deck, with simplified
groups at massing scale.

## 5. Colour and material

Pale warm grey wall `#c5b9a8`, terracotta brick accent `#956d62`,
white-grey frames `#edece5`. Use M_STONE for the grey deck
`#565961` and M_PANE for window glass.

## 6. Ground

Grass and low hedges stand between the sidewalk and the house.
Keep the visible pedestrian passage and its square pier. The yard
survey finds recessed open courts behind detached Kameralna bars,
with no mapped through-building passage across No. 83. The open
ground shape comes from the street photo. Any additional through-passages remain provisional.

## 7. Night and hours

Night check: no night photo (the night road sequence crops the street wall and leaves the stairs in shadow), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | side glazing of eight stairs on Targowa | warm cream | dusk to dawn | kit_stair_strip with flats_warm and a small M_PAVILION landing |

By day and in rain: The court face warms first at golden hour, and the street casements reflect cool sky. Warm stair and apartment light sits below the tram stop and street lamps on wet paving.

## 8. Detail level and budget

L2 triangle budget 3000. Pre-build estimate 2850. Take the
Phase 1 turntable and comparison before the Phase 2 closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:148 casement:20 panes:131 stair_strip:8:4 shade:18 gateway:1 chimney:17 --base=360 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bar | bent polygon prism | 132 m long, 14.2 m deck | west side of Targowa | M_STONE pale masonry and grey roof | Continuous wave |
| stairs | eight rectangular projections | about 3.1 × 1.8 m each | street edge | M_STONE brick | Eight distinct shafts |
| passage | open bay and column | about 5 m wide and 2.65 m clear | middle ground floor | M_STONE | Pedestrian opening through the bar |
| roof | thin rim and small vent blocks | 14.7 m rim | whole deck | M_STONE pale curb and grey membrane | Continuous dark top and repeated vents |
| street | kit_casements and kit_stair_strip | four rows | between street risalits | M_PANE | Wide and narrow flat windows |
| court | kit_panes | four rows | inland face | M_PANE | Small regular panes |

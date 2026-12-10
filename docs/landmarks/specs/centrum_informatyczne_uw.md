# Dawne Centrum Informatyczne UW

## 1. Identity

The university rebuilt Gmach Pokuratorski in 1953 on the same site.
The former computer centre is now Pawilon Północny. Its campus-facing
front has two equal five-bay wings, a three-bay projecting centre with
a low pediment and a darker base. The long red hipped roof and pale
chimney stacks read from above. [UW building survey](https://arch.dzp.uw.edu.pl/wp-content/uploads/2020/12/OPZ-1.pdf),
[UW building access](https://budynki.bon.uw.edu.pl/dostepnosc-budynku/46).

## 2. Massing

3D check: refs/centrum_informatyczne_uw/3dtiles/centrum_informatyczne_uw_top.png 2026-12-01

The line uses the queue reference date. The source set was rendered live on
2026-12-04. The baseline is `python3 -I tools/massing_parts.py -379,-837,-234,-730 --heights`.
Use the named ring at the north-east end of the campus lane. The front
starts at (−309.0, −809.7), with its 41.5 m axis running SSE and its
17.2 m depth extending ENE. Three full levels at 3.7 m and a raised
basement and cornice put the eave at about 13.8 m. The usable attic is
the fourth university level. The ridge reaches 19.8 m above low campus
grade. Project the central risalit about 1.35 m toward the campus lane.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Gmach Pokuratorski at −299, −791 | Named 21-point outline, 42 × 19 m, 720 m², h 10.9 m, LoD2 16 and 19 m bands | Three full wall courses and an attic under a long orange-red hip with square ends | fixed: use a 13.8 m eave and 19.8 m ridge |
| Central lane-facing risalit | Same ring, a 12 m stretch of shallow projections | Three-bay classical centre with a low red cross-gable in front of the main roof | fixed: keep the projected mass and low pediment silhouette |
| Attic hip and stacks | Same LoD2 run, absolute maximum 25.41 m | Four hips with a long ridge, groups of pale chimneys and rows of near-flush dark roof lights | match: model the main tiled hip, its cross-gable and the substantial stacks |
| Small grey shelter by northwest end | No matching named OSM part or separate LoD2 run | Light low shelter or screen on the paving just off the end wall, with its own grey cap | not ours: freestanding-looking accessory, ownership and permanence unclear |
| Auditorium Maximum at −356, −793 | h 7.6 m, 2,341 m², LoD2 11–14 m | Pale lecture building beyond the lane to the west, with a flat outer deck and raised metal roof | not ours: existing `auditorium_maximum` model |
| Pałac Kazimierzowski at −262, −732 | h 10.9 m, LoD2 17–22 m | Large pale palace with a red roof and its own axial grounds to the south-east | not ours: existing `kazimierzowski` landmark |
| Wydział Prawa i Administracji UW at −333, −742 | h 10.9 m, LoD2 14–16 m, 907 m² | Elongated grey roof past the campus lane south-west of the site | not ours: existing Gmach Poseminaryjny campus model |
| Small red roof at −378, −816 | h 7.6 m, 45 m², LoD2 roof 9–10 m | Mały Belwederek behind Auditorium Maximum at the edge of the survey | not ours: separate campus outbuilding |
| Slavic Studies low part at −368, −807 | h 4.3 m, 98 m², LoD2 sample near 2 m | Low part beside the auditorium's rear lane, mostly outside the centred images | not ours: independently mapped Slavic Studies footprint |
| Old Library and campus escarpment | Existing `stara_buw` and `uw_skarpa` sites | Separate grey and green roof across the campus approach and retaining line on the eastern slope | not ours: existing campus landmarks |

## 3. Facade

On the campus lane, use `kit_rhythm` with two runs of `[1, 1, 1, 1, 1]`
and centre `[1, 1.15, 1]`. The central bay has a taller arched door,
with side openings set in the pale brown raised base. Above, tall
white divided sashes flank the central order. Keep three horizontal
rows of openings and four axes on each short end. Use
`kit_casements`, `kit_shade` and `kit_gateway`. Use simple panes on
the wooded rear, and reproduce the classical entrance order in the
facade pass. Plain stone trim is sufficient at the quiet ends.

## 4. Roof

The top view shows a deep terracotta hip, with two long slopes and
triangular ends. The centre's cross-gable meets the west slope well
below the main ridge. Six pale stacks of varying heights stand along
or close to the ridge in two loose groups. Eight banks of flush dark
roof lights flank and rise behind the campus-facing pediment. The
wooded slope has a larger dark glazed rectangle. Defer all glazing
and small vents to the facade pass.

## 5. Colour and material

Use warm near-white plaster `#e2dac9` (M_STONE), honey-grey basement
stone `#a28a6d` as the main accent, and ivory-white painted frames
`#fffff6` (M_STONE around M_PANE). Roof tile uses `#b86a50`, with
muted clay-red on the cross-gable.

## 6. Ground

The entrance is along the campus lane. Two shallow steps and a metal
ramp lead to a recessed central doorway. Let the grass and paved path
keep their map grades. A Phase 2 plaque can use plain `Pawilon
Północny / North Pavilion` without an institutional emblem.

## 7. Night and hours

Night check: no night photo (the campus sources show daylight and Mapillary views are from below the escarpment), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | stone around the central lane entrance | soft warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) on the central projection |
| lobby | glass at the entry to the 24-hour porter's desk | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low western sun warms the campus elevation and clay slopes. An isolated warm doorway and a soft wall wash show on wet paving, below the brightest lamps and lit panes.

## 8. Detail level and budget

L2 triangle budget 1320. Pre-build estimate 1194, including the
massing allowance for the raised central order, hip, and roof glass.
Phase 1 compares the hip, pediment and full shell in the turntable.

```sh
python3 -I tools/facade_budget.py casement_dressed:51 panes:51 gateway:1 shade:8 chimney:6 --base=380 --budget=1320
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base and body | long three-storey prism on raised stone foot | 41.5 × 17.2 m, eave 13.8 m | along the campus lane | M_STONE plaster and stone | Symmetric pale teaching building |
| risalit | projected centre with cross-gable | 12 m wide, 1.35 m projection | centre of west elevation | M_STONE and clay | Classical entrance axis |
| hip | four slopes and chimney clusters | ridge 19.8 m, 6 m rise | across the full main rectangle | M_STONE clay and pale stacks | Distinct red campus roof |
| principal openings | divided sashes and a central gate | 13 axes over three rows | campus lane | M_STONE and M_PANE | Five-three-five composition |
| secondary openings | paired panes and flush attic lights | four short-end axes, long rear rhythm | end walls, wooded rear and roof | M_PANE | Smaller openings outside the entry axis |

# Wioślarze na Zaruskiego · port_wtw

## 1. Identity

A white boathouse with a cobalt fascia and a raised semicircle on the basin side, plus a blue gate with a large white hexagon and blue anchors.

## 2. Massing

3D check: refs/port_spit/3dtiles/port_spit_top.png 2026-12-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Clubhouse (1420,794) | 37 × 13 m, 14 m tag, LoD2 roof around 5 m | One storey, white, shallow blue roof, raised fascia at middle of basin face | fixed: 4.0 m eave, low blue ridge and curved front crest |
| Rear annex (1420,805) | 19 × 13 m, 14 m tag, LoD2 sparse | Lower wing behind main ridge, grey-blue flat lid | fixed: retain stepped rear outline at 3.0 m |
| Kayak shed (1395,755) | separate 24 × 12 m outline north | White hangar with its own yard | not ours: port_halls owns detached shed |

Scan 1380,738,1439,815. F's 07-wtw-from-wislostrada shows the basin front. The other four 07 photos show the gate and marker.

## 3. Facade

Basin front rhythm [1,1,1,1,2,1,1,1,1] puts the glazed entry under the curved crest. Eight paired sashes flank it. Shade the wall beneath the thick blue fascia. A wide working door and a small window break up the Zaruskiego return. The lower annex has short high panes.

## 4. Roof

The long blue roof in the port_spit top view is shallow relative to its span. Build a blue fascia and raised semicircle on the long basin face, with a lower grey-blue lid behind.

## 5. Colour and material

Walls #f0efe8, cobalt #2457a0 fascia and gate, slate #414e57 casements. Chalk white hexagon with blue shield. Shared M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Blue bar gate, white hexagonal marker and low blue anchors on slabs at Zaruskiego. Both building volumes carry wall collision.

## 7. Night and hours

Night check: no night photo (clubhouse gallery and street images are daylight), family default

Family: bridge and river

Profile: industrial

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | beneath the crest on the basin front | warm cream | dusk through evening | kit_lobby |
| letters | crest and gate badge | cool white | dusk to dawn | neon atlas |

By day and in rain: The pale front and fascia catch low sun. The entrance makes a small warm highlight by the foot of the wall.

## 8. Detail level and budget

L2 triangle budget 1400, including gate, hexagon, anchors and crest.

    python3 -I tools/facade_budget.py casement_dressed:12 panes:12 gateway:2 shade:2 --base=1160 --budget=1400

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| clubhouse | gabled prism | 37 × 13 m | basin side | M_STONE | blue roof and crest |
| annex | stepped prism | 19 × 13 m | behind main hall | M_STONE | low rear wing |
| bays | layered quads | one storey | basin front | M_PANE and M_PAVILION | four bays either side of entry |
| gate | bars, badge, anchors | about 9 m across | street | M_STONE | blue approach |

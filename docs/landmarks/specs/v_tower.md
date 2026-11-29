# V Tower (Wola)

Site key `v_tower` in `game/scripts/landmarks/wola.gd`.
[Owner's project deck, elevations and floor plans](https://vtower.pl/assets/V_Tower_presentation.pdf).
[Original owner's aerial and floor plan](https://www.globalworth.com/wp-content/uploads/2021/01/20210813-GW-Warta-Tower-Particulars.pdf).

## 1. Identity

The former Warta Tower at Chmielna 85/87. The slender dark-blue shaft
stands inside a broad stone ring of podium wings, separated by courts.
Chmielna looks into the recessed glazed link. A lower link faces the
railway and Aleje Jerozolimskie.

## 2. Massing

The named outline (centrum landmark 856) defines the approximately
72 × 78 m envelope. Use origin (−2107, 764), with u east along
(68.3, −23.6) and v perpendicular south. The owner numbers 21 storeys
through floor 20 and the podium through floor 5. The LoD2 mesh reads
near y 9.4 at street level and y 35.5 on the main podium, with interior
roof steps. The actual terrain is lower on the rail side. Model one
26.1 m podium, open courts, front and rear links and the setback
shaft crown at about 86 m over the common datum.

3D check: refs/v_tower/3dtiles/v_tower_top.png 2026-11-28

The supplied top and orbit tiles resolve only a coarse pyramid and
blurred ground. The 3D view column identifies what can be established
from the owner's aerial, street photographs and floor plans, checked
against the sampled LoD2 heights.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Shaft | Part 9030 at −2108, 764, h 82 m, 34 × 27 m, 880 m². LoD2 bands 74, 80 and 86 m | Owner's aerial shows a dark rectangular shaft with shallow ribs at the returns and a stepped mechanical crown | differs: estimate, 74.4 m shaft shoulder, 79.8 m cap step and 86.0 m screen from the LoD2 bands; re-check when the 3D tiles here load (they are a coarse placeholder mesh in Nov 2026) |
| Podium wings | Part 10242 at −2109, 759, h 10.9 m, 78 × 72 m, 3038 m², LoD2 27 m band over 2608 m² | Owner's plans show four corner wings connected around distinct open patios. The photos show continuous stone on the outside returns | differs: estimate, 26.1 m model ring uses the roof sample and leaves the four patio areas open; re-check when the 3D tiles here load (they are a coarse placeholder mesh in Nov 2026) |
| Chmielna link | Part 3413 at −2116, 740, h 10.9 m, 298 m², LoD2 20 m band | North elevation shows the tapered glazed entrance between the two broad stone wings | differs: estimate, recessed lobby with a taller glazed link to the shaft from the owner's views; re-check when the 3D tiles here load (they are a coarse placeholder mesh in Nov 2026) |
| Rail-side link | Part 3412 at −2101, 782, h 10.9 m, 132 m². LoD2 samples y 21.8 | Owner shows a low secondary entry/gallery between the inner wing and tower | differs: estimate, low glazed south link at 12.4 m from the owner's views; re-check when the 3D tiles here load (they are a coarse placeholder mesh in Nov 2026) |
| Chmielna 89 | Groups of OSM parts at x −2150 to −2171, h 4.3–47.2 m in the survey zone | Aerial shows the neighbouring angular high-tech complex and its low podium west of the ring | not ours: Chmielna 89's stepped bands and low block |

## 3. Facade, base to top

The modular outer podium has tall narrow blue glass between warm-grey
piers. Model a taller 5.1 m base and five office rows behind the broad
caps. Chmielna is two fields of twelve slots separated by the recessed
portal. The side returns group twelve narrow slots, a wider central
joint, and twelve slots. The rail-side wall has the same tall-slot
treatment and a wider entry zone. Court faces have plainer flat
ribbons. The shaft above uses a dark mirror skin and distinct vertical
returns. The crown has a darker belt and a raised mechanical enclosure.

- North wings: `[1, 1, 1, 1, 1, 1, -0.45, 1, 1, 1, 1, 1, 1]` per wing.
- West, east and south runs repeat both bands with a wider gap between
  them. The south foot replaces the inner bays with one wider portal.
- Chmielna lobby: `[1, 1.25, 1.25, 1]` under the tapered roof.
- Inner returns: one, two or four panes as the court turns around
  the small stair and service volumes.

Wall warm grey `#77716b`, accent bronze-taupe `#a38b78`, and
blue-charcoal frame `#29323c` sit beside the dark navy shaft glass
`#253b58`. The ground floor gets framed shop and lobby glazing.
Office ribbon lights follow floors. Both public entrances stay lit.

## 4. Roof

Low grey wing decks with copings and four raised service banks.
The shaft's capped glass shoulder steps into a dark mechanical ring
around a lower roof within. Two low plant banks group on the core.

## 5. Colour and material

Use `M_SKIN` mirror glass for the upper shaft and kit panes for base
offices and the crown. The podium and the crown structure use
`M_STONE`, with a lit door strip at each main entrance.

## 6. Ground and night

Use one ground datum and a buried foot. Collide the mapped outer
wall and the recessed entrance front. Preserve the rail cut south
of the building.

## 7. Detail level and budget

L3, triangle budget 4300. Pre-build allowance from `facade_budget.py`
is 3898 triangles including 730 for massing, roofs and entry volumes.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | notched horseshoe | 72 × 78 m, deck 26.1 m | around the shaft | M_STONE / M_PANE | stone piers and open inner courts |
| tower | prism with narrow vertical returns | 34 × 27 m, shoulder 74.4 m | centre | M_SKIN | dark mirror glass |
| links | tapered lobby and rectangular gallery | 19.8 m north, 12.4 m south | across two courts | M_STONE / M_PANE | entrances to Chmielna and rail side |
| crown | setback mechanical tiers | up to 86 m | shaft roof | M_STONE / M_PANE | dark inset service enclosure |

## 9. Left out

Tenant lettering, ductwork, patio furniture and the interior reception
plans. Detailed patio edges and crown equipment are approximate.

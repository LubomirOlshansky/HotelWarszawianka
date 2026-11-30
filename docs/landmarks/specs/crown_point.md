# Crown Point (Wola)

Site key `crown_point`. The group street elevation shows the rounded
building at the left. The Prosta entrance photo shows the pale stone
surround and glass lobby. The local 3D Tiles obliques show the roof recess,
and GUGiK roof levels supply the terrace elevations.
[Group street elevation](https://finne.pl/offices/warszawa/crown-square)
[Entrance photo](https://www.hamilton-commercial.pl/office/lease/warszawa/wola/crown-point-%2C63.html)
[Developer project page](https://ghelamco.com/projects/poland/crown-point/)

## 1. Identity

The lower, long building at Prosta 70. Its rounded east prow turns from
Prosta into Przyokopowa under a shallow oval canopy. Pale stone breaks
the long bands of glass on Prosta, and the north elevation has a recessed middle.

## 2. Massing

Centrum building 2776 spans x −3040.1 to −2961.6 and z 426.5 to 466.7.
Use origin (−3000.85, 446.6), u along (64, −16) eastwards and v
perpendicular south. The envelope is about 78 by 24 m in this frame. The
west wall steps around the neighbouring building, and the east corner bows
round onto the long south face. Ground is about y 11.07 and the map tag is
24.1 m. GUGiK run 1004 gives y 33.0 at the west shoulder, y 36.5 at the
main terrace and y 39.8 for the upper decks. These set the levels at 21.9,
25.4 and 28.7 m. The highest measured roof feature reaches about +30.7 m.


3D check: refs/crown_point/3dtiles/crown_point_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Crown Point 2776 | h 24.1 m (LoD2), 59 corners, 78 × 24 m, 1646 m² | Long west-to-east body with a stepped north edge and rounded east prow | match mapped outline |
| West shoulder | LoD2 23 m band, 141 m² | Short shoulder beside the stone neighbour | match 21.9 m model shoulder |
| Main terrace | LoD2 26 m band, 262 m² | Long body with a recessed north middle | match 25.4 m model deck |
| Setback floor | LoD2 30 m band, 388 m², reaches onto the roof | Upper storey inset below the continuous silver wrap | match 27.2 m eave |
| Upper roof and channel | LoD2 31 m band, 856 m² | Silver wrap around a long open service channel, p50 29.8 m and p90 30.6 m | match main roof at 28.7 m |
| Eastern vent | Within 2776, no separate map height | Raised round vent in the broad end of the prow, sampled max 32.0 m | match model vent at 30.7 m |
| Pale west building and Crown Tower north | Adjacent outlines outside 2776 | West wall abuts a separate older stone building. Crown Tower across the lane has its own silver roof. | not ours: west neighbour and Crown Tower |

## 3. Facade, base to top

Prosta’s long elevation is divided west to east into four fields at
0–47%, 47–59%, 59–72% and 72–100% of the wall. The ground floor and
main storeys use `[1, 1, 1, 1]`, `[1, 1, 1, 1]`, `[1, 1]` and
`[1, 1, 1, 1, 1, 1, 1, 1]`. The second bay of the second field
has the canopied lobby. The 4.4 m ground floor and three rows above
it have central mullions, giving way to flat panes at the higher
levels. The raised top deck follows the same axes across its narrower
footprint. The glazed prow turns from a six-bay long face to single
bays on the short facets. The upper prow facets use one ribbon
`[1]` per facet. On the north return the wide–narrow–narrow rhythm
uses 5.1, 2.1 and 2.1 m panes with 0.6 m piers. The west stone step
is mostly blank and the short returns use single flat panes.

Use warm-grey wall `#bcbab3`, aluminium accent `#aab2b7`, dark
`#404d54` frames and a darker `#655f57` plinth. Green-blue glass sits
under the shaded fascia and canopy. The red ribbon wraps the prow’s
ground-floor head. Offices light by row on each face, and the Prosta
lobby has lit door glass.

## 4. Roof

Flat grey decks, with a low west terrace and a setback top floor carrying
small service boxes. A shallow silver roof wraps the rounded prow and the recessed service
channel. A raised vent about 9 m across meets the +30.7 m roof envelope.

## 5. Colour and material

Blue-grey glass with darker metal at the prow, light warm-grey stone on
the long frontage and dark steel on the thin roof edge. Existing stone
and kit pane codes cover the whole building.

## 6. Ground and night

Use one terrain datum and sink the wall feet 0.7 m. Collide the full mapped
ring and replace GUGiK run 1004 and photo front `b2776`. Use kit pane lighting.

## 7. Detail level and budget

L3, triangle budget 4000. Frame the street base and preserve the fine bands
and curved corner.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | rounded, stepped prism | 78 by 24 m envelope | ground and south entry | M_STONE / M_PANE | pale entrance and projecting canopy |
| wings | two joined stepped tiers | 21.9 and 25.4 m | west wing and bowed east prow | M_STONE / M_PANE | long stone and glass ribbons |
| roof | setback floor, sloped wrap and plant | decks at 28.7 m, vent at 30.7 m | long roof and east corner | M_STONE / M_PANE | shallow eave above the corner |

## 9. Left out

Tenant lettering, window fittings and minor rooftop equipment. The
roof rim profile and lobby depth are estimated from the references,
and the hard-to-see rear bay spacing follows the mapped frontage.

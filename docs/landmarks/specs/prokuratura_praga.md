# Prokuratura Rejonowa Warszawa-Praga Północ

## 1. Identity

The former meat exchange at Jagiellońska 5 is an olive-stone corner block
with pale vertical stair slots, a low charcoal hip and a high basement band.
The prosecutor's office occupies this plot. The Różycki tenement at
Kłopotowskiego 30 has [its own spec](kamienica_rozyckiego.md).
[Prosecutor's office address](https://www.gov.pl/web/po-warszawa-praga/prokuratura-rejonowa-warszawa-praga-polnoc-w-warszawie),
[Praga architectural inventory](https://kubaczajkowski.pl/zabytki-warszawa/praga-polnoc/)

## 2. Massing

3D check: refs/prokuratura_praga/3dtiles/prokuratura_praga_top.png 2026-12-01

The date is the lane's reference label. The local images were captured on 5
December. Survey: `python3 -I tools/massing_parts.py 850,-1792,980,-1668 --heights`.
The long wall follows the north-east edge of the named outline along Jagiellońska.
The north corner opens out at an angle and the west side touches a residential block.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Former meat exchange at 909, −1723 | h 12.5 m, 28 corners, 37 × 19 m, 575 m², LoD2 roof about 16 m | Three full rows (3 × 3.7 m) above a raised, partly exposed base. Olive walls and a splayed northern end | fixed: keep the splay and set the eave at 12.9 m |
| Hipped roof and stacks | Same LoD2 run, most samples near 16 m | Low elongated slate hip and multiple small pale flues. Hip shortens the ridge at both ends | match: roof crest 15.9 m and a few plain chimney groups |
| Part at 887, −1705 | h 17.5 m, 497 m², LoD2 15–18 m | Adjacent salmon-white flats with stepped flat deck | not ours: separate residential block |
| Part at 943, −1757 | h 20.8 m, 1137 m² | Large pale apartment block on the other side of Jagiellońska | not ours: across the road |
| Part at 970, −1706 | h 34 m, 495 m², OSM only | Taller later building past the end of the Jagiellońska frontage | not ours: separate plot |
| Part at 950, −1782 | h 17.5 m, 270 m², LoD2 about 23–24 m | Taller frontage behind the pale corner block | not ours: across the street |
| Part at 975, −1781 | h 17.5 m, 157 m², LoD2 17–18 m | Short roof behind the buildings toward the northeast | not ours: separate plot |
| Part at 970, −1773 | h 4.3 m, 132 m² | Low court structure behind the eastern buildings | not ours: across Jagiellońska |
| Warzywa owoce at 887, −1748 | h 4.3 m, 27 m² | Small corner footprint across the junction | not ours: across the junction |
| Part at 877, −1768 | h 4.0 m, 73 m² | Low part beyond the north corner, almost level in LoD2 | not ours: outside the office plot |

## 3. Facade

The long Jagiellońska elevation has two narrow stair fields between groups of
punched openings, read in orbit 225 and from the northbound street frames.
Start with `kit_rhythm` `[1, 0.8, 1, 1, 1, 1, 0.8, 1]`, with paired
narrow lites in the stair fields. The open end toward the crossing shows
four main axes `[0.85, 1, 1, 0.85]`. The courtyard row has six apparent
axes; use simple panes and keep the attachment wall blind. Under the main
three rows, use a shorter plinth row. Pale reveals and small concrete lintels
appear in the olive plaster. Add a narrow overhang shadow at the eave.

## 4. Roof

The top render shows a dark cool grey hip with a long, straight ridge and
shorter slopes across the north and south ends. Eight visible pale chimney
groups in the top view break the roof. Represent the largest groups as solid
boxes and dress the smaller ones in Phase 2.

## 5. Colour and material

Use olive-buff plaster `#a79b6e`, limestone accents and base `#d0c3a6`,
and pale painted frames `#eeece1`. Roof charcoal is `#515866`. Use shared
M_STONE and M_PANE.

## 6. Ground

The pale plinth meets the sidewalk and exposes smaller lower lites in places.
Keep the corner approach clear and add a collision ring on the office outline.
Keep the attached apartment wing and its shop activity.

## 7. Night and hours

Night check: no night photo (the address search returned daylight and unrelated designs), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | principal Jagiellońska entrance | subdued warm white | dusk through evening | kit_lobby |
| stairwells | the two long-face stair fields | muted neutral white | evening | kit_stair_strip with public_dark |

By day and in rain: The olive wall warms on its exposed corner. The pale
plinth and entrance reflect weakly in the wet sidewalk.

## 8. Detail level and budget

L2 triangle budget 1250. Pre-build plan 1104, including 160 for the shell.

```sh
python3 -I tools/facade_budget.py casement_dressed:57 casement:14 panes:24 lesenes:2:4 shade:8 chimney:8 --base=160 --budget=1250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| exchange | splayed prism | 37 × 19 m, eave 12.9 m | Jagiellońska outline | M_STONE olive plaster | Raised basement and broad corners |
| roof | low elongated hip | crest 15.9 m | whole office | M_STONE charcoal | Slate cap with small light flues |
| fronts | kit_casements, kit_rhythm, kit_stair_strip | three tall rows, one plinth run | exposed faces | M_PANE and M_STONE | Stone window flanks and stair slots |
| entry | kit_lobby | narrow doorway | Jagiellońska | M_PAVILION | Modest warm pool at dusk |

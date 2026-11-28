# Crown Square (Wola)

Site key `crown_square`. The local 3D Tiles obliques and the street
elevation show the pale landward wings behind the dark glass face on
Przyokopowa. The building was completed in 2010.
[Street elevation](https://finne.pl/offices/warszawa/crown-square)
[Developer project page](https://ghelamco.com/projects/poland/crown-square/)

## 1. Identity

The tall north block at Przyokopowa 31. A silver grid and a dark diagonal
joint mark the street curtain wall. The west and south wings step down
towards the lane and the gap beside Crown Tower.

## 2. Massing

Centrum building 4389 spans x −3027.5 to −2968.0 and z 337.7 to 381.3.
Use origin (−2997.75, 359.5), u along (57.6, −10.5) eastwards and v
perpendicular south. The footprint is about 59 by 38 m in this frame,
with a notched south side and an inset west return. The ground datum is
about y 11.17. The map tag is 43.9 m. GUGiK run 1003 has roofs around
y 37, 54.5 and 57.85, corresponding to heights of 25.8, 43.3 and 46.7 m.
The 25.8 m wing keeps the west and southeast terraces. Above it the
tall street bar stays forward, while the northwest and south returns step in.


3D check: refs/crown_square/3dtiles/crown_square_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Crown Square 4389 | h 43.9 m (LoD2), 19 corners, 41 × 58 m, 1829 m² | Tall street bar and stepped lane wings on one indented footprint | match mapped edge and notch |
| West terrace | LoD2 27 m band, 179 m², near −3018, 352 | Lower deck behind the northwest setback | match 25.8 m model deck |
| Southeast terrace | LoD2 27 m band, 280 m², near −2996, 361 | Lower roof beside the notch south of the street bar | match 25.8 m model deck |
| Middle return | LoD2 44 m band, 243 m² | Middle terrace rises behind the side street | match 43.3 m model deck |
| High street bar | LoD2 48 m band, 551 m² | Taller Przyokopowa volume with a thin street-edge screen, sampled p90 49.0 m | match 46.7 m model deck and screen |
| Service stack | LoD2 50 m band, 194 m² | Inset plant and service deck, sampled max 52.0 m | match service stack reaches 51.2 m |
| Crown Tower and western neighbours | Part 2770 and separate parcels outside the box | Green curtain wall and silver canopy across the lane, and low buildings beyond | not ours: Crown Tower and the adjoining parcels |

## 3. Facade, base to top

On Przyokopowa, a 4.7 m lobby `[1, 1, 1, 1, 1.4, 1, 1, 1]`
has the fifth bay as the canopied door. The east street grid uses
`[1, 1, 1.3, 1, 1, 1, 1.3, 1, 1, 1, 1, 1]` across the main field,
followed by the dark north curtain strip `[1]`. The diagonally rising
seam crosses the grid. Base and first three office rows have a central
mullion. The five middle rows and the upper band retain the curtain
wall, with real casements again in the top east field. The north bar
uses `[1, 1, 1, 1, 1, 1, 1, 1]` below its setback and
`[1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` above it. Two or three large panes
with `-0.24` gaps form the south and lane-side ribbons. The west
ends are largely blank with one offset stair bay `[-6, 1]`.

- **Ground-floor ring in plan order**
  0 `[1, 1, 1, 1, 1, -1, 1, 1, 1]` · 1 `[]` · 2 `[1]` · 3 `[1, 1, 1, 1, 1.4, 1, 1, 1]` ·
  4 `[1, 1, 1, 1, 1]` · 5 `[1]` · 6 `[]` · 7 `[1]` · 8 `[1]` · 9 `[1]` · 10 `[1, 1, 1]` ·
  11 `[1, 1, 1]` · 12 `[1]` · 13 `[1, 1, 1]`.

Light warm-grey wall `#bcbab3`, aluminium accent `#aab2b7` and
charcoal frames `#404d54` sit above the deep taupe `#655f57` plinth.
The east canopy and cornice each cast a shade band. Office glazing lights
by row on each face, with the entrance separately lit.

## 4. Roof

Flat grey terraces and a small back roofhouse. The setback equipment rises
to about +51.2 m (GUGiK y 62.35). A curved, open horizontal screen sits along
the east parapet, as seen in the street photo. The screen profile and four
slats approximate the photographed framework.

## 5. Colour and material

Cool slate and blue glass with pale aluminium, light grey stone and dark
steel. Use existing stone codes for backing, parapets and canopy, and kit
pane codes for all glazing.

## 6. Ground and night

One terrain datum, with the base sunk 0.7 m and collision on the full mapped
ring. The named outline replaces GUGiK run 1003 and photo front `b4389`.
Illumination comes from the kit's pane variation.

## 7. Detail level and budget

L3, triangle budget 4000. Retain the east curtain strips and roof screen,
with dressed openings at the pedestrian frontage and crown.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | notched prism and canopy | mapped ring, 4.7 m high | ground and east entry | M_STONE / M_PANE | glazed lobby |
| wings | two stepped prisms | terraces at 25.8 and 43.3 m | west and south | M_STONE / M_PANE | pale stone and horizontal window bands |
| street bar | glass-clad prism | rises to 46.7 m | east street frontage | M_STONE / M_PANE | expressed grid and diagonal joint |
| roof | open screen and plant | highest about 51.2 m | main roof and terraces | M_STONE | slatted screen and grouped services |

## 9. Left out

Tenant signs, individual louvres and rooftop duct runs. Bay widths, canopy
depth and parapet height are estimated from the references.

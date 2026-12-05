# Wydział „Artes Liberales” UW, Biała Willa

## 1. Identity

Dobra 72, beside the University Library garden. The White Villa has a bright
historic teaching house beneath red tile, a small entrance cross-gable, and
two lower cream wings with grey-green metal roofs that frame an open court.
The faculty also uses Dobra 55. This map outline identifies the Dobra 72 site.
[Faculty locations](https://al.uw.edu.pl/o-wydziale/),
[UW description of the two annexes](https://arch.dzp.uw.edu.pl/wp-content/uploads/2021/07/OPZ-3.pdf)

## 2. Massing

Dobra is west of the courtyard entrance. The villa closes the east end while
the annex roofs point towards the street. Use the 76-corner outline and its
enclosed court part to remove the old LoD2 and OSM shells. The court is a
negative space with a low west-to-east approach, side planting voids and a
hard terrace along the villa, with clear separation from the BUW gardens.

3D check: refs/uw_dziennikarstwo/artes_liberales/3dtiles/artes_liberales_top.png 2026-12-01

The reference uses the lane's 1 Dec label. The local images were
recaptured on 5 Dec. Map survey: `python3 -I tools/massing_parts.py -113,-1136,1,-1035 --heights`.
Heights below use the lowest ground at the wings, about 2.6 m below the highest
villa-side terrain.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named Artes Liberales at −60, −1090 | h 7.6 m LoD2, 76 corners, 52 × 33 m, 655 m². Roof bands 8 and 10 m | White-villa roof behind a U-shaped approach and two low tin roofs | fixed: split the outline into the masses and steps below |
| Courtyard part at −63, −1090 | Unnamed internal outline, h 7.6 m, 34 corners, 21 × 7 m, 110 m². LoD2 sample near 0 m | Paved transverse terrace at the villa end. Central narrow paved approach over a lower court. Clear of the annex eaves | fixed: the court remains open with a paved terrace, a narrow deck and a small landing towards the street |
| North street annex | Included in named outline, own LoD2 run, top y ≈ −8.8 m | Long skewed wing about 20 × 8 m, one full storey and a lower band to the court, shallow grey-green gable | fixed: eave 5.45 m and ridge 7.55 m, retain the skew |
| South street annex | Included in named outline, own LoD2 run, top y ≈ −8.9 m | Long wing about 20 × 8 m, one readable level by the court with a lower footing, shallow grey-green gable | fixed: eave 5.45 m and ridge 7.55 m |
| North return | Small turn near the north end of the terrace within named outline | Low connection at the inner end of the north annex, strongly screened by the trees | differs: use a low flat connector under the terrace line where the cover is unclear |
| South return | Offset six-sided part beside the south wing, own LoD2 run to about 4.4 m above local ground | Low pale wall and a short green-grey hipped roof turning the corner into the villa | fixed: keep the angled 6 m link and a low hip |
| Villa and court gable | Main 10 × 14 m body within named outline, roof band near 10 m | Two levels × 3.7 m on the low side. Tall red gable and a smaller gable facing the court over the entry. Rooflights on the red pitch | fixed: villa eave 7.3 m, ridge 10.75 m. Keep the court gable as a projecting volume |
| Villa dormers | Part of the main LoD2 run | Three broad raised gables on the slope towards the garden | fixed: group three plain tiled dormer volumes below the main ridge |
| Garden link and east pavilion | Two low LoD2 runs within the named eastern hook | Narrow dark roof slice below the main red roof, a short tiled span and a second red gable set farther into the garden | fixed: a 6.6 m low link with a short tiled pitch and an east pavilion capping at 9.2 m |
| Dom Ogrodnika at −15, −1134 | h 10.9 m LoD2, 8 corners, 26 × 13 m, 302 m² | Detached green-roofed neighbour beyond the trees | not ours: leave Dom Ogrodnika to the city |
| Part at −106, −1134 | OSM tag 7.6 m, 5 corners, 11 × 7 m, 70 m² | Small street-side mass around the bend with little visible through the tree line | not ours: separate footprint across the approach |
| Part at −106, −1072 | OSM tag 4.3 m, 4 corners, 6 × 4 m, 24 m² | Small structure outside the compound, screened in the orbits | not ours: west of the annex court |

The University Library roof, the pavilion at its garden edge and the hospital
buildings beyond Karowa are city context outside the replacement.

## 3. Facade

Start at Dobra. The short annex ends show a narrow opening beside a broad,
mostly blind end field. Use `[1, -1.2]` for the north end and
`[-1.2, 1]` for the south end as the current reading through the trees.
Court-facing wings have low strips of small casements under the long eave.
Use `[1, 1, 1, 1, 1, 1]` on each as the visible rhythm. Use
`kit_casements` with `Bars.MULLION` and `kit_shade` at the eave.
Carry the small mullioned openings and a short stone base band onto the
outer long faces beside the garden.

At the terrace, the white villa front reads as a wider entry axis between
narrower side bays. Use `[1, 1.4, 1]`, carrying the middle axis into the
gable. Use `kit_gateway` plus lean stone-topped windows with `Bars.CROSS`.
On the garden-facing return read the taller villa, a low link, then a
small terminal gable. Use `[1, 1, 1.25]`, `[1, -0.6, 1]` and `[1, 1]`
respectively. Use `kit_panes` on the hidden walls and give the two annexes
the same restrained eave shade. Tree cover makes the street-end counts
provisional. The Dobra Mapillary frame shows the gate and foliage from the
road. [Dobra street reference](https://www.mapillary.com/app/?pKey=513101426725066)

## 4. Roof

`refs/uw_dziennikarstwo/artes_liberales/3dtiles/artes_liberales_top.png` shows the two long
grey-green ridges diverging towards Dobra, a short hip on the south connection,
and the warm red tile ridge of the villa. The smaller red garden gable stands
at the east end. The other slope has three broad dormers above the garden
link. Two small rooflights are visible on the main slope facing the
terrace. Small pale stacks break the tile ridge and the east end. Carry three
stack groups and the rooflights in the Phase 2 allowance. One small dark
casement dresses each garden dormer. Keep the dark grey garden link low
and exposed.

## 5. Colour and material

The villa wall is warm white plaster `#e3dfd2`, with a darker stone accent
`#aaa698` and dark bronze-grey window frames `#464b49`. Use cream-grey
`#c6c3b7` for the lower wings with muted olive-grey metal `#7e887d`.
Tile is muted red `#a85d4d`. Shared `M_STONE` carries the shell and
roof colours and `M_PANE` carries the sparse windows in Phase 2.

## 6. Ground

Keep the open approach between the annexes. A narrow raised deck runs from
the street side to the villa-side terrace with planting below it. Thin iron
railings follow the deck edge. The planting voids stay open around the deck
and the terrain keeps its grade and collision. If signage is legible use “Biała Willa” as a plain place label without
the University logo.

## 7. Night and hours

Night check: no night photo (Dobra 72 and Biała Willa searches found daytime or archival views, and the local street frame points down Dobra), family default

Family: office tower

Profile: office_rows

The teaching rooms thin out after evening classes. At ground level the
terrace entrance is the lone warm point in the garden.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Villa threshold on the transverse terrace behind the annexes | Warm cream 3000 K | dusk to 01:00 | kit_lobby with its closing pane schedule |

By day and in rain: Low sun warms the west-facing white entrance and flashes across the annex metal. A wet terrace catches a small warm lobby reflection.

## 8. Detail level and budget

L2 triangle budget 1350. Pre-build estimate 1192 triangles including the
roof and the entrance allowance. Phase 1 takes the top and orbit comparisons.
Phase 2 takes the driving-zoom facade sheet in day, dusk, night and dead of night.

```sh
python3 -I tools/facade_budget.py casement_dressed:26 tenement_window:14 panes:38 shade:8 gateway:1 chimney:3 --base=460 --budget=1350
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street-annexes | two shallow gabled masses | about 20 × 8 m each | west arms by Dobra | M_STONE cream with grey-green metal | Twin low ridges with an open court |
| court | low landing and ramp deck | about 19 × 4 m landing and 2 m deck | across the court approach | M_STONE pale paving | Access between wings and main entrance |
| returns | low flat north link and low hipped south link | about 6 m each | at villa ends of annexes | M_STONE cream and grey-green | Height break from annex to villa |
| villa | tall gabled body with cross-gable and three dormers | about 10 × 14 m at main block | east end of court | M_STONE ivory and red tile | Villa silhouette over the wings |
| garden-end | low link and terminal gabled block | about 16 × 11 m together | east of villa | M_STONE charcoal and red tile | Recess and second red ridge |
| openings | kit_rhythm, kit_casements, kit_tenement_window and kit_gateway | 0.8–1.4 m openings and 1.9 m gateway | Dobra, court and garden | M_PANE and M_STONE | Small annex bays against finer villa sashes |
| roof-detail | kit_chimney and rooflights | three stacks and two lights | terracotta slopes | M_STONE and M_PANE | Breaks in the small red roof |
| lobby | kit_lobby with closes enabled | about 2 m wide | west door of the villa | scheduled pane | Modest terrace glow |

# Kamienica Roeslera i Hurtiga

## 1. Identity

The red-pink house opposite St Anne's is Krakowskie Przedmieście 79, at
Miodowa 2. The street block `30302033` covers the tall corner house and its
lower Miodowa wing. The ten-bay front has cream window dressings, two iron
balconies and a deep cornice below a zinc roof. Nos. 81 and 83 are separate
houses farther north. [Heritage register](https://zabytek.pl/pl/obiekty/g-234823)
[Nos. 81 and 83](https://fotopolska.eu/340504,foto.html)

## 2. Massing

3D check: refs/kp81/3dtiles/kp81_top.png 2026-12-06

Survey: `python3 -I tools/massing_parts.py -770,-1390,-722,-1342 --heights`.
Use the named 17-point outline for replacement. The two volumes share one
site and enclose the north side of the small Miodowa forecourt while the
larger service court stays open behind them. Heights are above grade.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Roeslera corner house at −747, −1368 | In the 17-corner, 42 × 33 m, 678 m² named outline. Mapped wall 14 m, upper roof bands 21/22 m | Four masonry levels including the shop floor. One shallow zinc roof along Krakowskie Przedmieście, with a hipped Miodowa end and a short cross ridge over its west return | fixed: 19.6 m eave, 22.5 m main ridge and shared valley at the inside corner |
| Miodowa wing at −754, −1374 | Western 140 m² of the same outline, with the 16 m roof band | Three masonry levels and a lower, shallow grey roof into the back of the corner house. Four axes on the forecourt face | fixed: 13.8 m eave, 15.5 m ridge, hipped at the palace end and closed against the taller wall |
| No. 81 at −742, −1386 | Separate 8-corner part, 18 × 10 m, 150 m², LoD2 bands 18/20/22 m | Three bays under its own terracotta roof and a lower cornice at the north party line | not ours: Kamienica Kurowskiego keeps its roof and closes against the new gable |
| Low court side at −766, −1390 | Separate 6-corner part, 19 × 10 m, 156 m² | Behind the forecourt wing and attached to the west side of the larger courtyard | not ours: adjacent court fabric |
| Nos. 83 and 85, Prażmowskich and Johna | Separate outlines north of no. 81, outside the survey bounds | Stepped roof and cornice lines continue towards Castle Square | not ours: the last two already have whole-building sites |
| Pałac Małachowskiego | Separate named outline west of the low wing | Cream palace with a taller terracotta hip beyond the low zinc wing | not ours: the low wing ends at its party line |

## 3. Facade

Krakowskie Przedmieście uses `kit_rhythm` [1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
above a separate six-arch ground rhythm [1, 1, 1.15, 1.15, 1, 1]. Miodowa
uses [1, 1, 1, 1, 1, 1, 1] above three arched entrances, alternating with
shallower openings. The tall west return uses [1, 1]. On the forecourt the
lower wing uses [1, 1, 1, 1], with arches below two rows of sashes. The
party ends are blind. Rear court glazing uses a plain grid on its exposed
wall sections. The first-floor windows have alternating pedimented and
straight heads. The second-floor windows have flat lintels and the small
top row ends under the modillion cornice. Two iron balconies on the east
line up with bays three and eight counted from Miodowa.
[Square front, 2012](https://fotopolska.eu/340508,foto.html)
[Square and ground floor, October 2026](https://www.mapillary.com/app/?pKey=1874050886912447)

## 4. Roof

Read `kp81_top.png` with h000, h135 and h270. The tall roof is low-pitched,
with a long ridge from the party wall and a short cross ridge to the west.
The valley shares vertices with the adjacent faces. The lower wing's
ridge ends against the taller west wall, and its roof hips at the far end.
Set nine low rooflights on the square pitch, four on Miodowa and three on
the rear pitch. Put three pale masonry stacks by the high ridges and one
on the wing. Zinc flashing caps both rakes of the north party gable. Every
pitch meets its wall at the cornice line, including the rear.

## 5. Colour and material

Wall red-pink plaster `#b96860`, accent limestone `#d9c3a2`, frame dark
painted wood `#544b42`. The ground plaster is darker and the rails read
as iron. Use the Old Town zinc colours `#7d8288` and `#6a6f75` on the roofs.
M_STONE for masonry and roof, M_PANE for windows and shops.

## 6. Ground

Follow the existing square, pavement and forecourt. The shop base has a
stone plinth, tall arched entrances and intervening lower display bays.
The Miodowa wing opens onto the forecourt beside the taller house.

## 7. Night and hours

Night check: no night photo (the available street-level night runs miss the shop frontage), family default

Family: residential grid + screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | arched shops on Krakowskie Przedmieście and Miodowa | warm cream | dusk to late evening | kit_lobby |

By day and in rain: Late sun catches the Miodowa return and the low wing. Shop glass casts a warm strip on wet paving.

## 8. Detail level and budget

L2 triangle budget 2300, set from 2056 before modeling. Base includes both
shells, the joined slopes, gable, rooflights, cornices and shop glazing.

```sh
python3 -I tools/facade_budget.py tenement_window:38 casement_dressed:27 gateway:14 shopfront:7 balcony_run:2 panes:23 chimney:4 --base=600 --budget=2300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner_shell | notched prism | about 33 m on the square, 19.6 m to eave | Krakowskie Przedmieście at Miodowa | M_STONE red-pink plaster | four levels and projecting west return |
| wing_shell | skewed prism | about 23 × 8 m, 13.8 m to eave | along the Miodowa forecourt | M_STONE red-pink plaster | three levels against the palace |
| roofs | joined hips, short cross ridge and north gable | 22.5 m tall ridge, 15.5 m lower ridge | over both shells | M_STONE zinc grey | sealed valley and stepped abutment |
| upper | kit_tenement_window, kit_casements and kit_balcony_run | ten and seven bays on the tall street fronts, four on the wing | above the ground-floor string course | limestone, dark wood, iron and M_PANE | dressed windows, iron balconies and small upper sashes |
| ground | kit_gateway, kit_lobby and kit_shopfront | arched entries with lower shop bays between | square, Miodowa and wing | stone and warm glass | banded shop floor |

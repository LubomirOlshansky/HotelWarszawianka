# Katolicka Agencja Informacyjna

## 1. Identity

The map name refers to the former KAI offices in the stone building at
Skwer Kardynała Stefana Wyszyńskiego 9, on the Żytnia corner. The
photographed office has two fieldstone-grey fronts, stacks of brown
window panels, a central entrance recess and a flat rooftop set back
from the street. KAI later published its address as number 6.
[Agency address in the older release](https://www.ekai.pl/akredytacje/),
[Episcopal Conference listing](https://episkopat.pl/doc/193845.Katolicka-Agencja-Informacyjna)

## 2. Massing

Use only the named `centrum.json` outline. From (−2866.2, −680.5),
the Żytnia axis points along (0.9623, −0.2724). Keep the L-shaped rear,
the small east corner step, the cut between the two stone fronts, the
setback floor and the square mechanical room above.

3D check: refs/kai/3dtiles/kai_top.png 2026-11-30

Map measurements use `python3 -I tools/massing_parts.py -2900,-720,-2795,-635 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Former KAI office at −2844, −676 | Named 13-corner outline, 33 × 23 m, 604 m². Tag 20.8 m, LoD2 roof about 23 m over 485 m² | Ground base, four tall rows of brown slots, and a smaller setback floor. Two wings are split by the entrance recess | fixed with a 19.35 m street cornice, a setback floor to 22.65 m and the shallow entrance cut |
| Mechanical room | LoD2 band about 27 m over 117 m² | Near-square flat cap at the centre of the grey roof | match with a 26.5 m top and pale room walls |
| Dom Sióstr Uczennic Boskiego Mistrza | h 17.5 m, LoD2 about 21–22 m | Separate brick-and-stone institutional block farther west | not ours, the sisters' house on Żytnia |
| Part at −2832, −656 | h 17.5 m, 21 × 13 m, 270 m² | Lower pink residential wing along the square, adjoining the office to the south | not ours, the tenement at Skwer Wyszyńskiego 7 |
| Parts at −2853, −636 and −2862, −648 | h 4.3 m each, 252 and 93 m² | Low courtyard and podium elements behind the tenement | not ours, south courtyard |
| Rounded residential tower | Mapped around −2842, −621 at h 43.9 m, south of the survey box | White, rounded tiered residential tower above a low linked volume | not ours, Skwer Wyszyńskiego 5 housing and its podium |

Across the square stands the Sekretariat Konferencji Episkopatu Polski.
[Wyszyńskiego 7 heritage inventory](https://lapidarium.fundacja-hereditas.pl/index.php/2024/12/31/kamienica-ul-wyszynskiego-skwer-7-warszawa/),
[ARCHIwum Warszawy lat 90. on Wyszyńskiego 5](https://archiwumlat90.pl/obiekty/obiekt/?id=305&source=table)

## 3. Facade

On Żytnia, use two groups of four brown vertical fields
(`[1, 1, 1, 1]` each) separated by the narrow recessed entrance axis.
On the east return use five window fields (`[1, 1, 1, 1, 1]`) with a
narrow blind margin. The west side uses four fields at wider spacing.
In each, use four tiers of compact metal sashes, with dark brown
spandrels and the grey wall showing as piers. The small setback office
windows follow the axes on the main fronts. Use plainer punched glazing
on the sheltered rear.

The stone ground level is recessed under the office floors, with dark
posts, a transom and paired narrow sidelights in each masonry bay.
A metal canopy projects over the glazed entrance.
A small Polish flag projects above the canopy.

## 4. Roof

A grey membrane deck with light edges drops one level toward the street.
The near-square pale central room has a grey lid. Add a few small dark
vents along the deck where they appear in the top view.

## 5. Colour and material

Use pale warm pebble-dash `#c8c5bd`, darker brown spandrel fields
`#918576`, pale ground stone and dark brown-grey sashes `#4a4542`.
Use muted reflecting blue-grey glass. The flat membrane roof is
`#777875`. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

The central door is recessed under the metal canopy on Żytnia, with a
Polish flag over it. Use shallow solid boxes on the walls, with the
sidewalk clear under and in front of the canopy.

## 7. Night and hours

Night check: no night photo (name and address searches found daytime images), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed canopy entrance on Żytnia | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun picks out the east return and its dark window wells. Wet slabs catch a small warm glow below the canopy.

## 8. Detail level and budget

L2 triangle budget 1375, rounded from the pre-build estimate of 1246
for the walls, grouped windows, entrance details, flag and roof.

```sh
python3 -I tools/facade_budget.py casement_dressed:56 casement:20 panes:40 lesenes:1:30 canopy:1 --base=300 --budget=1375
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped prism | 33 × 23 m, 19.35 m cornice | Żytnia corner | M_STONE pebble-dash | Shallow recesses and projecting body |
| attic | setback prism | upper floor to 22.65 m | inside shell rim | M_STONE and M_PANE | Small office windows |
| roof | flat deck, central block and vents | plant to 26.5 m | roof centre and sides | M_STONE membrane | Mechanical room over the setback |
| fields | lesenes and casements | four full rows | stone fronts | M_STONE and M_PANE | Brown fields between grey piers |
| entry | canopy, flag and glass | central north bay | Żytnia street level | M_STONE and M_PAVILION | Recess and lit inner door |

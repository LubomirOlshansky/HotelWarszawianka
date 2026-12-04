# Kamienica „Pod Strzelcem”

## 1. Identity

The 2003 apartment block at Żelazna 41 turns the Sienna corner with a
stair-step bay and a deep cut at its foot. The buff street walls end in a
line of small attic slots. Above them sit two setbacks with pale parapets.
The copper-green figure of the archer stands on the corner of the crown.
DEMBUD records nine above-ground levels. [DEMBUD building inventory](https://www.dembud.pl/img/kurier/kurier_40.pdf#page=22),
[daylight corner and archer photographs](https://commons.wikimedia.org/wiki/Category:Kamienica_Pod_Strzelcem)

## 2. Massing

Use the named `centrum.json` outline with the quotes in the map key.
The local origin is the party line on Sienna at (−2119.0, 417.9). The
street axis points east along (0.935, −0.355). Retain the stepped corner,
the rear notch and the lower tail along Żelazna. The terrace setbacks
run along the two street faces while the tall party wall along Sienna 82
and the re-entrant court wall stay aligned.

3D check: refs/pod_strzelcem/3dtiles/pod_strzelcem_top.png 2026-12-01

The supplied capture is dated 2026-12-03 in its source log. Survey zone
`python3 -I tools/massing_parts.py -2165,369,-2083,438 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pod Strzelcem street body | Named 15-corner outline, 33 × 30 m, 691 m². Tag 30.7 m. LoD2 terrace band about 23 m | Six levels on the street, including tall shop level and slot-window attic. Buff folded corner, flat grey terrace and a lower roof at the north end | fixed: separate 22.5 m street body and keep the corner steps and the north tail |
| First residential setback | LoD2 band about 29 m | Two residential levels at roughly 3.2 m each. Recessed about 2.8 m from Sienna and 2.5 m from Żelazna, with a pale wall above the grey terrace | match: 28.8 m flat tier, with the projecting corner bay carried up through it |
| Upper residential crown | LoD2 band about 33 m | One level behind a second street setback. A grey, flat L-shaped roof with a narrower north hook. West and courtyard walls rise without a street-side setback | match: 33.0 m deck and 33.55 m rim, offset by another 1.6–2.2 m on the street runs |
| Lift room and roof plant | Part of high LoD2 roof, no separate outline | One pale square lift housing towards the west, a compact darker cluster nearer the corner and short housings toward the north arm | match: shallow flat caps, lift housing to 34.7 m |
| Instytut Pileckiego at −2141, 411 | Named tag 20.8 m, no LoD2 cover | Lower six-storey cream slab with a rust-red flat roof, immediately west on Sienna | not ours: Sienna 82 street slab, built as its own site |
| Garage at −2120, 391 | Unnamed 4.3 m tag, 281 m², LoD2 roof about 7 m | A low charcoal roof filling the space behind the corner building, below pale court walls | not ours: the institute's two-storey garage and workshop |
| Housing at −2131, 378 | Unnamed 14.2 m tag, 1385 m², LoD2 about 19–22 m | Older row to the north with dark shallow roofs and little chimneys | not ours: the Żelazna housing beyond the north end |
| Outbuilding at −2160, 388 | Unnamed 4.3 m tag, 42 m² | Small low roof near the west drive of Sienna 82, well beyond our court wall | not ours: detached yard structure |
| Housing west and south and offices across Żelazna | Rezydencja Sienna and opposite blocks, centres outside the survey | Landscaped roof west, white tower south and glazed office fronts east | not ours: buildings on the other sides of the drive and streets |

## 3. Facade

Sienna's lower main wall has seven axes, with wider paired openings in
the third and fifth bays. Use `kit_rhythm` with
`[1, 1, 1.35, 1, 1.35, 1, 1, -0.60]` towards the corner fold.
On Żelazna from the corner northwards use
`[-0.60, 1, 1.1, 1.25, 1, 1, 1.25, 1, 1, 1, 1.25]`.
The stone-clad risalit has a narrow vertical window column of its own.
Use four main sash rows and a short attic row with 14 punched slots on
Sienna and 20 on Żelazna, in pairs, plus `kit_shade` under the terrace rim. Use pale ash frames with
`Bars.MULLION` in the tall openings and omit bars in the short attic.
The first setback has six Sienna axes
`[1.3, 1, 1, 1.25, 1, 1]` and eight on Żelazna
`[1, 1, 1.25, 1, 1, 1.25, 1, 1]`. The top has six
`[1, 1, 1.25, 1, 1, 1]` and seven
`[1, 1, 1.25, 1, 1, 1.25, 1]` respectively.

Use shallow dark `kit_balcony_run` stacks at the wider bays and the
`kit_loggia` recesses on the terrace fronts. Keep the north party-wall
ends mostly blank. Use bare `kit_panes` on the court and rear walls and
slim glazed corner landings separated by solid stone between storeys.

## 4. Roof

The north-up `refs/pod_strzelcem/3dtiles/pod_strzelcem_top.png` shows
a light grey flat cap with pale rims. The lower terrace wraps both
streets and extends north of the crown. A second terrace is visible
along both street runs immediately below the crown. Set the pale
6.2 × 6.9 m lift housing close to the west re-entrant angle. On the
remaining main deck retain the darker central equipment footprint and
three small scattered vent hoods, with clear space along the narrow
north hook. The archer is a small oxidised green silhouette at the
Żelazna-facing corner, above the highest parapet.

## 5. Colour and material

Use buff stone `#c2b39e` on the main M_STONE body, warmer light
plaster `#ded6c6` on the upper tiers and grey-taupe membrane
`#827d79`. Name charcoal bronze `#655448` as the accent on
rails and shop surrounds. Use warm pale grey `#efede3` on sash frames,
with blue-grey M_PANE glass `#657178`. The archer is green bronze
`#536d5c`.

## 6. Ground

Set walls at pavement grade with a set-back foot under the folded
corner. The corner cut is deep enough to read in the silhouette. Keep
the dark shop doors and windows on the straight street runs with the
residential door on Sienna. Collide along the solid ground footprint
and leave the pavement and the institute's west drive clear.

## 7. Night and hours

Night check: no night photo (developer, Commons and address searches returned daylight views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | residential doorway on Sienna | warm cream | all night | kit_lobby |
| stairwells | narrow corner window stack | muted warm white | all night | kit_stair_strip with glass_lantern on each landing |

By day and in rain: Low sun warms the buff Sienna stone and picks out the corner folds. Wet pavement catches the door and the brightest occupied flats.

## 8. Detail level and budget

L2 triangle budget 2980. The estimate is 2708, including a massing and
archer allowance. Review the top and orbits at the massing gate, then
the two street faces and the four light phases at driving zoom.

```sh
python3 -I tools/facade_budget.py casement_dressed:138 panes:82 balcony_run:12 loggia:6 shopfront:11 shade:14 stair_strip:1:9 --base=430 --budget=2980
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | folded prism | 30 × 33 m, 22.5 m roof | Żelazna and Sienna | M_STONE buff ashlar | Six-storey corner and stepped foot |
| setbacks | two flat L-shaped prisms | 28.8 m and 33.0 m roofs | over street body | M_STONE pale plaster | Double terrace and re-entrant court |
| heads | low rectangular housings and parapet | lift housing 6.2 × 6.9 m | west of main roof centre | M_STONE cream and muted grey | Pale capped crown |
| archer | compact bronze silhouette | about 2 m tall | over folded street corner | M_STONE green bronze | Building namesake |
| fronts | kit_casements, kit_balcony_run and kit_loggia | seven and ten lower axes | street walls and setbacks | M_PANE and M_STONE | Paired openings and balcony stacks |
| base | kit_shopfront and kit_lobby | one tall floor | along both pavements | M_PAVILION and M_STONE | Dark shopfronts and warm residential door |

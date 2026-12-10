# Kamienica Lilpopów

## 1. Identity

The 1877 tenement at Zgoda 1 and Chmielna 22 has two long plaster fronts
that meet at one clipped, balcony-wide corner. Its broad rear party wall
and dark triangular roof frame two pale raised roof forms. Use the state
visible in the aerial survey, with the underlying plaster colours from
street photos. The building was raised from three to five upper floors.
[Museum of Warsaw corner photograph](https://kolekcje.muzeumwarszawy.pl/pl/obiekty/27337/)

Rezydencja Warecka shares the queue row and has its own outline and spec
at [Baczyńskiego 1](rezydencja_warecka.md).

## 2. Massing

3D check: refs/lilpopow_warecka/3dtiles/lilpopow_warecka_top.png 2026-12-01

The dated survey path above identifies the requested reference. The local
capture used here was regenerated on 2026-12-05. Survey the block with
`python3 -I tools/massing_parts.py -707,109,-606,187 --heights`. Replace the
named outline and its own LoD2 run at (−655.72, 171.11). Preserve both
streets, the clipped nose and the attached lower neighbours' roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Lilpop corner tenement at −656, 172 | 41 corners, 633 m², tag 20.8 m, LoD2 bands 26 and 28 m | Six levels (nominal 19.2 m); tall shop base and tall tenement floors give a larger overall eave. A shallow-cut nose faces the junction and a blank wide party wall faces west | fixed: simplify the outline around the main corner, with a 23.6 m eave |
| Dark triangular deck | Upper LoD2 bands inside the same outline | Dark slate-grey perimeter covers both street wings and the rear range, with a closed interior at roof level | fixed: use one continuous dark deck around the raised covers |
| Two pale covers | Included in the tenement LoD2 run | An elongated faceted cover on the wide west half and a shorter, nearly square hipped cover just east of it. Both sit behind the street edges | fixed: separate silver-grey forms, reaching 26.7 m and 26.2 m |
| −625, 147 | 456 m², tag 37.3 m, LoD2 up to 36 m | Tall pale slab with dark flat cap and red-brown base on the far side of Zgoda | not ours: the east end of the opposite frontage |
| −679, 128 | 409 m², tag 37.3 m, LoD2 35–38 m | Tall pale slab at the west end of the opposite frontage, flat top and raised service blocks | not ours: the other tower across Zgoda |
| −644, 139 | 403 m², tag 20.8 m, LoD2 26–28 m | Mid-height white range between the towers, zinc-grey street roof | not ours: the opposite street wall |
| −655, 116 | 1292 m², tag 20.8 m, LoD2 26–28 m | Red pitched roof enclosing a square open court at the back of the opposite frontage | not ours: the perimeter block north of Zgoda |
| −684, 181 | 375 m², tag 14.2 m, LoD2 16 m | Four pale levels and a low charcoal roof beside Lilpop on Chmielna | not ours: lower Chmielna neighbour |
| −691, 153 | 378 m², tag 14.2 m, LoD2 16 m | Four pale levels under a grey pitched range on the Zgoda side of the adjacent court | not ours: lower Zgoda neighbour |
| −701, 168 | 174 m², tag 14.2 m, LoD2 6 m | Low dark cross-range behind the Chmielna and Zgoda street wings | not ours: west side of the neighbouring court |
| −633, 132 | 251 m², tag 14.0 m, LoD2 26–27 m | Grey stepped roof and party-wall range behind the white frontage across Zgoda | not ours: opposite-block rear wing |
| −678, 169 | 51 m², tag 7.6 m, LoD2 mostly 5 m | Low flat-roofed infill in the west court alongside the blank party wall | not ours: low courtyard structure |
| −676, 173 | 15 m², tag 4.3 m, LoD2 at ground | Thin yard boundary at the foot of the west party wall | not ours: lower neighbour's yard edge |
| −690, 123 | 52 m², tag 4.3 m, LoD2 5 m | Low annex beside the west tower's base | not ours: across Zgoda |
| Rounded office and green roof across Chmielna | Outside the survey box | Broad pale round-ended office front with a dark raised green-roof block behind it | not ours: south of Chmielna |

## 3. Facade

From the clipped east nose toward the rear, the Chmielna elevation has
nine upper axes (`[1, 1, 1, 1, 1.2, 1, 1, 1, 1]`). Count nine on the
Zgoda elevation (`[1, 1, 1, 1, 1, 1.2, 1, 1, 1]`) where scaffolding and
protective mesh obscure the lower bays. The corner has a single wider
axis (`[1.2]`). Use `kit_tenement_window` with a lintel or hood where stone
survives, `kit_casements` with `Bars.CROSS` elsewhere, `kit_balcony_run`
at the nose, and `kit_shade` under the upper lip and tall shop lintels.
The party wall is largely blind. Use plain small yard panes only where the
rear face shows openings. On the street, unlit shop panes and the umber plinth
represent the closed ground floor. The scaffolding hides some shop divisions,
so the gate positions are approximate.

## 4. Roof

The top capture shows a charcoal triangular perimeter deck with a pale
elongated faceted roof on the west and a smaller pale hip to its east.
Keep the deck above the interior of the wedge and leave the neighbouring
court immediately west open. The measured state includes the covers from
the aerial survey.

## 5. Colour and material

Use faded warm plaster `#b8ad9b` (M_STONE), umber base and ironwork
`#6d5646` as the accent, cream sash `#e8ddc9`, and muted grey glass
`#656d73` (M_PANE). The deck is slate `#53555b` with pale zinc-grey
raised forms `#9ea9b3` and `#a9adb0` (M_STONE).

## 6. Ground

Seat wall collision on the named footprint, with the pavement clear at
all three street edges. For the facade pass, keep the tall shop plinth,
brick-red accents where render is missing, and one tall gate per long
front. Keep signage generic if shops are shown.

## 7. Night and hours

Night check: no night photo (available evening street frames show the junction and surrounding shops, with the tenement in shadow), family default

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | The vacant survey-state tenement has no lit exterior fixture in the street evidence. Use `kit_night("public_dark")` at the actual upper-floor sill heights and unlit panes in the sealed base |

By day and in rain: Low sun picks out the worn Chmielna plaster and the zinc cover. Wet paving at the nose picks up the adjoining street lights while the closed tenement remains dark.

## 8. Detail level and budget

L2 triangle budget 2075. The pre-build plan counts 1872, including 300
for the massing and the allowance for roof and entrance trim. Phase 1
review uses the lit turntable and the top-first reference sheet. Use
street closeups and the night rows when the facade is built.

```sh
python3 -I tools/facade_budget.py tenement_window:28 casement_dressed:60 balcony_run:5 shopfront:12 gateway:2 shade:12 panes:12 --base=300 --budget=2075
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wedge | clipped triangular prism | 38 × 30 m, eave 23.6 m | Zgoda and Chmielna | M_STONE warm plaster | Two long fronts converge at one bay |
| deck | flat triangular cap | upper footprint at 23.6 m | whole wedge | M_STONE charcoal | Continuous dark perimeter |
| long cover | faceted hip | about 15 × 12 m, rise 3.1 m | west half | M_STONE zinc-grey | Broad sloped cover above the rear range |
| small cover | short hip | about 8 × 7 m, rise 2.6 m | east of long cover | M_STONE pale grey | Low separate light form on the deck |
| street openings | kit_tenement_window and kit_casements | five upper rows | Zgoda, Chmielna and nose | M_PANE with cream sash | Tall punched rhythms |
| corner balconies | kit_balcony_run SCREEN | five positions including top corner sill | clipped nose | M_STONE dark iron | Corner silhouette |
| base | kit_gateway, kit_panes and kit_lesenes | street floor | two long fronts | M_STONE and M_PANE | Tall doors and shop plinth |

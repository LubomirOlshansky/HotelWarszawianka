# Pałac Marii Radziwiłłowej

## 1. Identity

The palace at Długa 26 is the pale, recessed corpus between an open forecourt
and Ogród Krasińskich. A low triangular centre faces the street gate. Two
shallow garden pavilions project under a long orange-red hip, punctuated by
small gabled dormers and tall cream chimney stacks. The palace is part of
the Institute of Art's Długa buildings. [IS PAN history](https://www.ispan.pl/instytut/o-instytucie)

## 2. Massing

3D check: refs/radziwillowa/3dtiles/radziwillowa_top.png 2026-12-01

The supplied paths were empty. The top and orbit captures were regenerated on
2026-12-04. The map survey used
`python3 -I tools/massing_parts.py -1355,-1640,-1235,-1528 --heights`.
The long axis from the southwest garden corner (−1317.7, −1572.7) runs
northeast along (0.7009, −0.7133). The forecourt is southeast of the corpus.
Heights are above the lowest terrain at the corpus. The two full visible
wall levels suggest 2 × 3.7 m before the raised base and eave. The sloped
roof contains the converted attic.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Długa 26 palace corpus | Named nine-corner, 41 × 18 m, 622 m². Tag 14 m, LoD2 bands 11, 13 and 16 m. Run centre (−1297.53, −1580.61) | Two levels under one long red hip, with the higher garden-side base visible beyond the trees | fixed: 9.6 m eave and 16.6 m main ridge above the full named corpus |
| Southwest garden pavilion | The first 7.2 m of the named rear edge, projecting 3.1 m | Pale projecting end with a transverse tiled hip meeting the main roof at a valley | match: keep the 3.1 m projection and a secondary ridge around 13.2 m |
| Northeast garden pavilion | The last 9.2 m of the named rear edge, projecting 3.1 m | Matching pale pavilion, slightly wider in plan and partly hidden by the next range | match: keep the second valley and the 13.2 m secondary ridge |
| Forecourt centre | Mapped southeast wall is a straight run | A shallow central projection under a low green-grey triangular top | fixed: 7.1 m wide, 0.55 m forward, crest at 11.4 m |
| Stacks and dormer rows | Included in the measured roof bands, no separate outlines | Two tall cream stacks, a low pale central stack and six gabled dormers on the forecourt pitch. Five placements are visible on the garden pitch | fixed: keep the three pale roof volumes. Dormer glazing and surrounds go in the facade pass |
| South forecourt range at −1297, −1540 | Separate eight-corner 689 m² shell, tag 14 m. LoD2 has two runs with 10–16 m roof bands | The terracotta southwest flank of the forecourt continues into the separate Długa 28 frontage | not ours: keep the separately mapped range, including its palace-side wing |
| North forecourt range at −1267, −1585 | Separate nine-corner 464 m² shell, tag 14 m. LoD2 has two runs with 11–19 m bands | A pitched forecourt wing on the northeast side meets the complex toward the street through a narrow join | not ours: retain both runs of the separately mapped range |
| Garden-end house at −1279, −1613 | Separate eight-corner 452 m² shell, tag 14 m. LoD2 bands 11–16 m | Taller terracotta hip just past the palace's northeast end across a narrow passage | not ours: detached house beyond the end wall |
| Komora Celna at −1247, −1611 | Named 454 m² shell, tag 14 m. LoD2 bands 12–19 m | Separate hipped customs building beyond the northeast frontage and link | not ours: Komora Celna |
| East slab at −1239, −1560 | Separate 679 m² shell, tag 14 m. LoD2 covers it | Long pale block with grey flat roof beyond Długa | not ours: opposite frontage |
| Low park part at −1328, −1536 | Separate 16 m² shell at 2.5 m, OSM only | Small park-side structure screened by trees at the southwest edge of the survey | not ours: outside the palace footprint and forecourt |

## 3. Facade

Use seven principal axes facing the Długa forecourt. Count the three bays
on each side of the slightly wider entrance axis in `h315`. Use
`kit_rhythm` with `[-0.35, 1, 1, 1, 1.23, 1, 1, 1, -0.35]`.
At the lower row put six tall `kit_tenement_window` openings with
`Head.LINTEL` around the central arched door recess. Set the smaller
mezzanine casements with single mullions below the eave. The centre has
paired lights above the arched doorway and a shallow triangular crest.
Use the shade under the wall's string course and below the eave. Use
three narrow axes on each end return where seen through the gaps
(`[-0.35, 1, 1, 1, -0.35])). Toward the garden, use simple punched panes
in two rows, with paired openings in each projecting end and the centre
opened towards the park. The forecourt photos and the ground-level gate
identify the public side. [Długa gate photo](https://www.polskiezabytki.pl/m/obiekt/7852/Warszawa_-_Palac_Marii_z_Lubomirskich_Radziwillowej/)

## 4. Roof

The north-up `radziwillowa_top.png` shows a long orange-red clay ridge
with hipped ends and two shorter hips over the garden projections.
Keep the valleys between these roofs and carry the muted red clay over
all three. The forecourt crest has a short green-grey metal cap.
Set two tall cream stacks near the ends of the main ridge and one low
broad pale stack on its forecourt slope. In the facade pass, give the
six dormers towards the forecourt and five visible on the garden slope
small tiled gables and dark inset glazing. The last garden opening is
partly masked by foliage.

## 5. Colour and material

Use warm cream plaster `#e4d7b9`, grey-beige stone accents `#a19989`,
and ivory sash frames `#f6f2e6`. Keep the attic glass soot-grey. Roof tile
is muted warm red `#a35f4b`, with patinated grey-green `#727b71` at the
centre crest and cream masonry on the stacks. Use shared M_STONE,
M_PANE and M_PAVILION.

## 6. Ground

Keep the paved court and its gaps to the side ranges open. The arched
palace doorway sits in the middle of the court front at the top of a
shallow stone threshold. The public iron gate with two stone piers is
farther forward in the forecourt. Keep the adjacent street wings and
garden path available to the city. Use collision along the solid corpus.

## 7. Night and hours

Night check: no night photo (name and Długa 26 searches yielded daylight exterior photos), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | court face toward Długa, fading up to the eave | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: Morning sun gives the court face a warm cast. After dusk the court paving catches a soft wash below the entrance with a darker roof above.

## 8. Detail level and budget

L2 triangle budget 1350. The pre-build plan is 1244, reserving the base
allowance for the joined roof, entrance crest and dormer shells.

```sh
python3 -I tools/facade_budget.py tenement_window:6 casement_dressed:30 panes:35 gateway:1 lesenes:1:6 shade:12 chimney:3 --base=610 --budget=1350
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corpus | stepped wall ring | 40 × 18 m, 9.6 m eave | named Długa 26 outline | M_STONE cream | Open space between the detached street ranges |
| garden ends | two projecting hipped pavilions | 3.1 m proud, 13.2 m ridges | garden corners | M_STONE cream and clay | Paired ends beyond the recessed garden wall |
| roof | hipped slopes and three masonry stacks | 16.6 m main ridge, tall stacks to about 18.5 m | over the full corpus | M_STONE clay and cream | Long red silhouette with two pavilion valleys |
| crest | shallow projection and metal-capped gable | 7.1 m wide, 11.4 m crest | forecourt entrance axis | M_STONE cream and grey-green | Low triangle at the centre of the principal face |
| openings | kit_tenement_window, kit_casements and kit_panes | seven court axes, two wall levels | court, end returns and garden | M_STONE and M_PANE | Tall lower openings and small mezzanine sashes |
| dormers | small gabled shells and kit_casements | six court slope, five garden slope | below the ridge | M_STONE and M_PANE | Paired roof rhythms |
| doorway | kit_gateway and threshold | arched central opening | middle of forecourt face | M_STONE dark timber | Recess on the centre axis |

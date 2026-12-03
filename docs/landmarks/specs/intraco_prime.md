# Intraco Prime

## 1. Identity

The 2022 office at Stawki 2B is the low blue glass building at the
Andersa corner. Thin beige verticals interrupt the blue window rows.
Six rows bridge a double-height portico at the southeast corner,
and dark screened enclosures are set back on the flat roof. The
turquoise high-rise across the service drive is the older Intraco.
[Owner's brochure with completed aerial](https://phnsa.pl/sites/default/files/pliki/intraco_prime_property_new_logo.pdf?7=),
[Structural designer](https://proinvest.waw.pl/)

## 2. Massing

Use the named `centrum.json` outline. Its long north and south
edges run east-northeast. The southeast office corner overhangs
a recessed two-storey ground frontage. Keep the southwest step and
the shallow entrance notch on the north at ground level. Use
29.6 m for eight floors (8 × 3.7 m) and an estimated 33.2 m overall
including the setback mechanical enclosures. The street photos in
the Warsaw reference pack show six upper rows over the southeast
recess, plus two lower levels at the west end.
[2021 topping-out report from PHN](https://phnsa.pl/pl/aktualnosc/docelowa-wysokosc-inwestycji-intraco-prime-osiagnieta?nopaging=1),
[Project team submission](https://www.modernizacjaroku.org.pl/pl/edition/2837/object/2995/intraco-prime-ul-stawki-2b-warszawa)

3D check: refs/intraco_prime/3dtiles/intraco_prime_top.png 2026-12-01

The tile shows the former car park. Read the finished volumes from the
owner's aerial and the T43 site photos. Use the supplied Tiles to verify
the position relative to Intraco and the west housing. Map survey via
`python3 -I tools/massing_parts.py -1940,-2300,-1775,-2165 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Intraco Prime main block at −1860, −2224 | Named 20-corner outline, 54 × 31 m, 1538 m², OSM 27.4 m with no LoD2 shell | Tiles show the parking rows. Finished aerial and street photos show a square-cornered blue glass block, eight usable floors with a shallower southwest step and grey flat roof | fixed: use a 29.6 m office body and retain the southwest step |
| Southeast portico | Ground recessed behind the main street alignment in finished photos, included in the mapped outline | No portico in Tiles. Street photos show the east part of Stawki and first bays on Andersa recessed behind light piers across two storeys | fixed: recess the corner 2–2.4 m behind the overhang up to 7.4 m |
| North entrance recess | Narrow notch on the north edge of the mapped outline, about 7 m wide and 2 m deep | Tiles show open parking. The rear entrance cut is visible in plan; upper alignment is estimated from the main slab | fixed: preserve the cut below the main body |
| Stawki roof screen | Included in the main footprint, no separate height | Tiles show no roof. Finished south photo shows a long charcoal screen ending short of both parapet ends, offset behind the glass edge | fixed: one inset flat enclosure with a 33.2 m top |
| North roof screen | Included in the main footprint, no separate height | Finished southeast oblique shows a shorter second charcoal box behind the first, with a slot of open deck between the two | fixed: one shorter inset enclosure to 33.2 m, with approximate back edge |
| Intraco shaft at −1863, −2279 | 12-corner elevated OSM part, 46 × 18 m, 107 m tagged, LoD2 108 and 112 m | Tall blue-green slab immediately north of the car park and the replacement office | not ours: existing `intraco` landmark |
| Intraco podium at −1861, −2256 | 9 corners, 58 × 54 m, 2988 m², 7.6 m tagged, LoD2 terraces around 7–9 m with separate tower faces above | Long green-edged dark podium and entrance canopy, across a visible strip of paving | not ours: existing `intraco` podium |
| West housing at −1933, −2251 | 7 corners, 60 × 17 m, 885 m², 28 m tagged, LoD2 28 and 30 m | Tall light slab west of the ramp, roughly eight residential levels, flat roof | not ours: west side housing |
| Small west part at −1913, −2274 | 4 corners, 10 × 7 m, 46 m², 4.3 m tagged and near-ground LoD2 | Small part by the service route west of Intraco, below the neighbours' roofs | not ours: service structure beside the west housing |

## 3. Facade

The Stawki photo shows 14 pale strips in a typical upper row. Allow
short terminal bays in the 15 openings between them. Set its
`kit_rhythm` from west to east to
`[0.35, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.4]`.
Restart the alignment at the southwest step. Andersa shows eight
pale strips and nine openings from the corner to the north, with
rhythm `[0.6, 1, 1, 1, 1, 1, 1, 1, 0.65]`. Offset the pale strips
on alternate rows and keep the frame axes beneath. Fine secondary
mullions divide the wider blue vision lights. Use `kit_curtain`
between the grouped axes and thin `kit_lesenes` for the accented
verticals. Set the height cadence at 3.7 m. Carry six full-height
glazed rows over the eastern portico. The first two rows remain
separately readable on the western end. Use simpler runs on the north
(about 14 groups) and west (about eight). The count comes from the
finished Stawki and Andersa frames in `refs/intraco_prime/photos/`
(T43-05 and T43-06). [Project team photograph](https://www.modernizacjaroku.org.pl/pl/edition/2837/object/2995/intraco-prime-ul-stawki-2b-warszawa)

The portico has pale rectangular supports and dark glazing set behind
the faces. Put one narrow shade strip along the overhang, and retail
shopfronts in the tall bays. Continue the thin horizontal spandrel
lines around the main glass body. Preserve the narrow north doorway
opening behind the main facade plane.

## 4. Roof

The tile at `refs/intraco_prime/3dtiles/intraco_prime_top.png` shows
parking. The owner's 2025 aerial and the two southeast street images
show a flat grey roof with separate charcoal technical enclosures.
Use a long enclosure towards Stawki and a shorter one to the north.
Keep a slim deck outside both, including a deeper inset at the east
corner. The exact plan of the mechanical screens and small roof objects
needs a current north-up view. [Completed aerial in the owner's brochure](https://phnsa.pl/sites/default/files/pliki/intraco_prime_property_new_logo.pdf?7=)

## 5. Colour and material

Use muted blue-grey `#4a6178` for the body, pale warm fibre cement
`#b7ac9d` as the accent, and very dark blue-charcoal `#222b35` for
window frames and roof screens. Use deck grey `#656b73`, charcoal
roof lids `#3e444a` and blue vision glass `#4b7099`.
Use M_STONE for the solid elements, M_PANE for the curtain wall and
M_PAVILION in the lobby.

## 6. Ground

Keep an approximately 32 m long two-level recess on southern Stawki
and a short return along Andersa, with pale structural piers in the
facade pass. Keep the north service drive between both Intraco
buildings open. The recess beside the old tower belongs to Prime's
own north outline.

## 7. Night and hours

Night check: refs/intraco_prime/night/intraco_prime_night_1.jpg 2026-11-28

Family: office tower

Profile: office_rows

The 16:45 late-November view from Andersa shows mostly dark office
glass, with street lights reflecting below. Plan warm ground glass at
the lobby and use the office schedule above. The tenant letters on the
south screen are clear in the daylight photo. Their lighting and
hours need a view from Stawki after dark.
[Oblique Andersa night view](https://www.mapillary.com/app/?pKey=2173714523229523)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | behind the eastern Stawki portico | warm cream | dusk to dawn | `kit_lobby` |

By day and in rain: Low sun warms the pale Stawki piers. The broad faces reflect blue sky and the older tower. Wet pavement catches warm lobby light under the overhang, with scattered office reflections early in the evening.

## 8. Detail level and budget

L2 triangle budget 1750. The completed mesh uses 1734 triangles. The
pre-build estimate is 1534, including 470 for massing, the roof screens,
piers and lobby allowance. Phase 1
uses the two-level base, upper shell and two flat roof enclosures.
Inspect the turntable from above before comparing ground and roof
setbacks. Phase 2 uses day, dusk, night and dead-of-night closeups.

```sh
python3 -I tools/facade_budget.py curtain:1:144 curtain:1:81 curtain:1:126 curtain:1:72 lesenes:1:43 shopfront:10 shade:12 --base=470 --budget=1750
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | recessed stepped prism | 7.4 m high, portico about 32 m long | Stawki and Andersa corner with north access cut | M_STONE and M_PAVILION | Double-height entrance and shop glazing under upper body |
| body | broad prism with flat lid | 54 × 31 m, deck at 29.6 m | south of the old Intraco podium | M_STONE and pane glass | Eight occupied levels and blue curtain walls |
| south screen | setback flat rectangle | about 41 × 8 m, to 33.2 m | behind the Stawki parapet | M_STONE charcoal | Long dark skyline stripe |
| north screen | setback flat rectangle | about 33 × 7 m, to 33.2 m | behind an open strip of deck | M_STONE charcoal | Shorter second roof volume |
| ports | vertical panels, curtain glass and structural piers | ground to roof edge, two levels at portico | Stawki and Andersa | M_PANE, M_PAVILION and M_STONE | Pale rhythm and corner reveal |

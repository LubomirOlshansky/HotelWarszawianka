# Dom Spółdzielczości Pracy

## 1. Identity

At Żurawia 47 the pale L-shaped office and guesthouse turns a long face onto the parking court towards Poznańska. A dark base anchors four visible rows of upper windows. The roof is shallow and slate-grey, with one pale square lift headhouse, and the court side is warmer than the street. [Façade and rooftop survey](https://si2pem.gov.pl/media/reports/WAR1223B_-_Sprawozdanie.pdf), [Cooperative bulletin, entrance photo on page 3](https://spoldzielnie.org.pl/sites/default/files/Listopad%202019.pdf#page=3)

The street references in `refs/dsp/photos/` show the corner, pale plaster and dark ground floor. The street-facing 3D views `dsp_face163.png` and `dsp_face073.png` show the rows above them.

## 2. Massing

The origin is the west street corner (−875.9, 716.6), with the Żurawia axis running towards (−853.6, 709.6). The main roof is an L with a slight chamfer at the inner elbow. Close the southern arm against the taller adjoining range while preserving that range. The public main roof measures 23.4 m along Żurawia and 36.3 m along the parking court, with a 14.7 m street wing depth and a roughly 14 m wide return.

3D check: refs/dsp/3dtiles/dsp_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -916,678,-817,774 --heights=refs/dsp/lod2.png`. The 2018 LoD2 run joins the target, the short low projection in the shared southwest seam and the taller southern building. Its bounding-box centre falls inside the target. The site replaces the run (2026-12-26): kept and trimmed, its plain walls stood over this front and over Poznańska 38; the taller southern building is now its own street front (`sf_wspolna_1529`). Supersede the old `b1532` photo front at Żurawia 47. Keep the distinct low roof east of the arm with its own city mesh.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dom Spółdzielczości Pracy at −863, 737 | Named 15-corner outline, 30 × 36 m, 666 m², h 17.5 m, LoD2 roof band 22 m | Pale L, five full levels including a tall base and slightly higher cornice, about 19–21 m at 3.7 m per level. Flat to very shallow grey roof | fixed: preserve the L, build the deck at 20.8 m and keep the side court open |
| Lift headhouse | In the LoD2 run above the 22 m band | One square pale room with a grey lid near the inside elbow. About 5.4 × 4 m and 2.8 m high | match: pale headhouse at the inside elbow, top at 23.6 m |
| Low roof vents and skylights | Small features on the same run | Several dark vents and low rooflights across both arms. A line of low oblongs follows the depth of the long wing | match: small low caps in the clusters from the top view |
| Southern range at −868, 756 | 38 × 10 m, 340 m², h 24.1 m, LoD2 near 28 m on the merged run | About seven or eight levels, higher than DSP, with a long shallow grey deck and a stair bulkhead | not ours: retain the taller mapped neighbour on the shared LoD2 run |
| Low southwest step | Tiny outline projection off the DSP arm, around 7.5 m in the shared LoD2 run | Dark low roof at the foot of the taller range, on the parking side, visible past the end of the pale arm | not ours: retain the low projection against the taller southern range |
| East building at −840, 717 | 42 × 24 m, 1000 m², h 14.2 m, LoD2 around 20 m | Older tan courtyard building, about five levels, rose-brown pitched roof with multiple chimneys round the open court | not ours: adjoining Żurawia 45 court building |
| Covered strip at −850, 734 | 19 × 10 m, 184 m², h 4.3 m, separate low LoD2 roof at about 7.5 m above local ground | Long grey flat cover below the windows between the arm and the east building | differs: retain the independent LoD2 strip pending confirmation of its party-wall boundary |
| Part at −894, 681 | 21 × 16 m, 333 m², h 4.3 m | Low part on the far side of the public street among the pale hipped-roof complex | not ours: across Żurawia |
| Hipped-roof complex and taller office to the north | Separate outlines outside the survey box | Pale lower hipped block across Żurawia, dark taller office behind | not ours: opposite side of the street |

## 3. Facade

The four full upper rows on Żurawia use nine fields, west to east as `kit_rhythm` `[-0.28, 1, 1, 0.93, 0.87, 1.24, 0.90, 1, 1, 0.92, -0.24]`. The corner to the parking court continues with fourteen fields north to south as `[-0.38, 0.88, 1, 1, 0.90, 0.82, 1, 1, 0.95, 1.02, 1.05, 0.90, 0.84, 0.90, 0.96, -0.35]`. The dark vertical accents sit under the narrow windows. Give compact white casements a simple cross and use a shorter top row tight under the cornice. Use shallow lesenes where the two early storeys share a vertical accent. Add unframed simple panes along the sheltered tan courtyard and leave the abutting south edge plain.

The street ground floor is a dark stone band with shop and office glass. The arched doorway and pale fascia at the Żurawia entrance read separately from the ordinary windows. A shallow cornice covers the top row and a shade line divides the dark base from the pale shaft.

## 4. Roof

In `refs/dsp/3dtiles/dsp_top.png`, the broad charcoal grey roof reads as one shallow plane over the L. It has a pale edge and a central square grey-lidded headhouse at about 8.3 m along Żurawia and 12.6 m in. Keep six low vent and hatch blocks spread over the arms and four dark low rooflights in two groups near the street and beside the elbow. Leave the neighbouring brown courtyard slopes and the higher southern roof visible in the city.

## 5. Colour and material

Use pale limestone plaster `#d9d1b9` for the wall, charcoal green-grey `#4b4c46` for the accent and ground band, and warm white `#f1f0e4` for the window frames. The inner walls are dusty buff `#bca88c`. Use M_STONE for the plaster and slate-grey roof `#60666d`, M_PANE for the muted neutral glazing, and M_PAVILION for the warm inner door.

## 6. Ground

The arched Żurawia entrance sits within the dark base, with a small address plaque and a recessed vestibule. Keep the footway and the parking-court throat clear. The proposed fascia text is “DOM WSPÓLNEJ PRACY”. Use plain shop fascia bands.

## 7. Night and hours

Night check: no night photo (venue and address search returned daylight views of Żurawia 47), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | behind the Żurawia entrance, within the ground-floor band | warm cream | all night | kit_lobby |

By day and in rain: The long west wall brightens in late sun and the small sashes pick up cool sky. Wet paving near the door catches the warm lobby light.

## 8. Detail level and budget

L2 triangle budget 2100. The 1860-triangle pre-build plan counts 23 dressed fields over four rows, simple panes in the court, and the ground floor, roof pieces and lobby. Review the top and orbit comparisons first. After approval, review the facade at driving zoom across day, dusk, evening and dead of night.

```sh
python3 -I tools/facade_budget.py casement_dressed:92 panes:42 lesenes:1:15 shade:10 shopfront:9 gateway:1 chimney:10 --base=400 --budget=2100
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | L-shaped prism and shallow roof | 23.4 × 36.3 × 20.8 m extents | Żurawia and parking court | M_STONE plaster and grey roof | Pale face and open re-entrant court |
| headhouse | flat prism | 5.4 × 4.0 × 2.8 m | near the inside elbow | M_STONE pale walls and grey lid | Pale box on the grey roof |
| roof pieces | low blocks and rooflights | ten visible pieces, about 0.3–0.6 m high | spread over the two arms | M_STONE grey | Broken-up roof surface |
| window rows | kit_casements, kit_lesenes and kit_shade | nine and fourteen fields, four rows | Żurawia and the parking court | M_STONE and M_PANE | Distinct white sashes and dark vertical accents |
| foot | kit_gateway, kit_shopfront and kit_lobby | one arched entrance in a dark ground band | Żurawia pavement | M_STONE and M_PAVILION | Glazed base under the pale shaft |

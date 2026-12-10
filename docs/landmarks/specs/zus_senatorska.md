# Zakład Ubezpieczeń Społecznych on Senatorska

## 1. Identity

The ZUS branch at Senatorska 6/8 occupies connected ranges alongside the
Palace of the Kraków Bishops. Two red-roofed street ranges flank a flat-roofed
central range and its cross-links. Seen from above, the courtyards and the
difference between the red roof pitches and grey interior decks identify the
site. [ZUS address and building information](https://www.zus.pl/web/biuletyn-informacji-publicznej/oferty-pracy/-/erecruiter-job-offers/12/stanowisko-ds_-obslugi-dokumentacji/20641),
[Senatorska frontage photograph](https://commons.wikimedia.org/wiki/Category:6,_Senatorska_Street_in_Warsaw)

## 2. Massing

3D check: refs/zus_senatorska/3dtiles/zus_senatorska_top.png 2026-12-01

The date is the lane's reference label. The local images were captured on 5
December. Survey: `python3 -I tools/massing_parts.py -943,-1385,-808,-1250 --heights`.
The named envelope is a guide to the five mapped parts. Replace by part and
leave the other end of each court, the existing palace and adjoining houses
outside the replacement.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West pavilion range at −887, −1325 | h 14 m, 20 corners, 70 × 14 m. LoD2 bands 18–22 m | Long orange-red roof and a small hip at each end. Four tall levels (4 × 3.7 m including the lower/exposed base) with a line of dormers facing the court | fixed: eave 15.4 m, central ridge 21.9 m, low end hips |
| West link at −877, −1317 | h 14 m, four corners, 178 m², unreliable LoD2 at the court floor | Short pale link below the western eave. Its darker northern side opens into the court | fixed: use the southern segment for the 13.7 m deck and preserve the gap to the north |
| Central bar at −869, −1313 | h 14 m, eight corners, 32 × 11 m, LoD2 23 m | Four main visible rows (4 × 3.7 m) and a short top band over a recessed ground edge. Dark flat roof about 32 m long | fixed: 21.1 m grey deck and lower set-back base |
| East connector at −860, −1308 | h 14 m, four corners, 24 × 11 m, LoD2 12 m over part | Lower cross-piece towards Senatorska, with a dark rectangular roof just south of the open court | fixed: use lower 13.4 m cap, set back from the north edge of the mapped part |
| Senatorska range at −848, −1300 | h 14 m, five corners, 25 × 15 m, LoD2 around 20–22 m | Light narrow street wing with three tall rows and a steep red roof. The adjoining roofs continue the street | fixed: eave 15.2 m, main ridge 21.6 m, match the red roof break at the party wall |
| Part at −859, −1356 | h 3.0 m, 65 m², LoD2 5–6 m | Low structure beside the palace return near the northern end of the court | not ours: retain adjacent structure |
| Pałac Biskupów Krakowskich at −834, −1352 | h 14 m, named 15-corner LoD2 outline, bands 14–19 m | Palace's pale green cap and adjoining red stretch of roof on the east | not ours: existing palace site |
| Kamienica Małachowskiego at −860, −1281 | h 14 m, five corners, 315 m², LoD2 19–22 m | Further white street frontage under the tiled roof band south along Senatorska | not ours: distinct street house |
| Biuro Rent Zagranicznych at −876, −1261 | h 14 m, 421 m², LoD2 18–22 m | Further street-range section on the southwest end | not ours: separate mapped outline |
| Part at −902, −1255 | h 14 m, 1363 m², LoD2 14–19 m | Lower continuation beyond the southwest park range with its own court edges | not ours: beyond the five target parts |
| Part at −900, −1275 | h 4.3 m, 46 m², LoD2 3–4 m | Tiny court structure below the western tile eaves | not ours: detached court structure |

## 3. Facade

Senatorska street views show three broad upper and lower alignment bands,
with nine window axes and a wider doorway group. The return is
`[1, 1, 1, 1.05]` and the run with the door is `[1.3, 1.05, 1, 1, 1]`.
Use dressed upright casements with
pale stone heads and a muted stone base. On the park side, read the long
west range as `[1.2, 1, 1, 1, 1, 1.1, 1, 1, 1, 1, 1.1, 1, 1, 1, 1, 1.2]`,
keeping the end pavilions distinct. The raised central bar and the links use
smaller regular courtyard casements with dark side joints and shadow under
the deck. Distinguish the compact top row from the main office windows.

## 4. Roof

The top view and south orbit show separate red-orange pitches on the outside
ranges and slate-grey decks at different levels inside. The long western
roof has turned end hips. The Senatorska range shares a roof seam with its
neighbours. Preserve it along the existing outline without extending over a
party wall. Eleven court-side dormers mark the western pitch and four look
out from the street range. The small end hips stay bare.

## 5. Colour and material

Use warm sandstone walls `#d6c6a5`, a deeper buff accent `#9c876b`,
cream frames `#efebe0`, red tile `#a2574b` and flat slate `#505760`.
Use M_STONE for the pale ranges, M_PANE for upper openings and M_PAVILION
for the lobby.

## 6. Ground

Retain open paving in the north courtyard and the lower planted court to
the south. The links join the side faces away from the main pavement.
Follow the walls for collision and avoid extending into the adjoining palace.

## 7. Night and hours

Night check: no night photo (the address search yielded daylight frontage and other ZUS premises), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Senatorska entrance | warm neutral | dusk through evening | kit_lobby |
| stairwells | exposed end of the central bar | neutral white | evening | kit_stair_strip with office_rows |

By day and in rain: The courtyard exposes warm sandstone in low sun and
the tiles remain red above the darker links. Rain catches the street
entrance and occasional lit office panes.

## 8. Detail level and budget

L2 triangle budget 2650. Pre-build plan 2406, with 570 for the five massing
parts and roof volumes.

```sh
python3 -I tools/facade_budget.py tenement_window:33 casement_dressed:65 casement:26 panes:54 gateway:1 shade:18 chimney:7 --base=570 --budget=2650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west range | prism and hipped red roof | about 70 × 14 m, crest 21.9 m | park-side outline | M_STONE sandstone and tile | Long roof with small turned ends |
| links | shallow flat-capped prisms | decks 13.7 m and 13.4 m | west and east of centre bar | M_STONE sandstone and slate | The courts remain legible |
| central bar | taller flat block over a recessed base | 32 × 11 m, top 21.1 m | middle of the compound | M_STONE buff and slate | Grey spine rises over both links |
| street range | prism and steep red roof | 25 × 15 m, crest 21.6 m | Senatorska | M_STONE sandstone and tile | Joins the roofscape at the party walls |
| street and park faces | kit_rhythm, kit_tenement_window and kit_casements | nine and sixteen axes | outside edges | M_PANE and M_STONE | Tall light street elevations |
| entrance and stair | kit_lobby and kit_stair_strip | one opening and one stair column | street and inner bar | M_PAVILION and M_PANE | Subdued office light |

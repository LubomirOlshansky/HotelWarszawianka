# Dziekanka

## 1. Identity

The former inn at Krakowskie Przedmieście 56 has a tall salmon street house with a carriage arch, a steep clay gable marked by white chimneys, and much lower wings around an open court. It was rebuilt after the war as a residence for students of the arts. [Museum of Warsaw](https://kolekcje.muzeumwarszawy.pl/pl/teksty/miasto-od-a-do-z/dziekanka-akademik-i-zabytkowa-kamienica-przy-krakowskim-przedmiesciu)

## 2. Massing

3D check: refs/dziekanka/3dtiles/dziekanka_top.png 2026-12-01

The reference manifest dates the capture to 2026-12-03. Use the named 16-corner outline as the replacement zone. The street frame starts at (−595.4, −1115.4) and points south along (0.4162, 0.9093). The four street rows at 3.2 m nominal sit over high base openings and under taller heritage floor bands. LoD2 boundary heights and the reference proportions give a 17.1 m eave and 21.9 m ridge above street grade. The court remains open through the roof and down to its own grade.

Map survey: `python3 -I tools/massing_parts.py -616,-1151,-540,-1076 --heights`. The adjacent wings of the block also appear in the wider survey at `-638,-1201,-530,-1015`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dziekanka street house | Named 16-corner outline, 35 × 44 m, 1154 m², tagged 17.5 m. Front LoD2 bands at 17, 20 and 22 m | Four rows facing the street. Tall salmon gables at the short ends, straight terracotta ridge above the 34 m front. Pale chimney stacks punctuate the ridge | fixed: split the tall 34 × 11 m street house from the wing system, with 17.1 m eave and 21.9 m ridge |
| North entrance range | North rectangle within the outline. Lower LoD2 bands at about 11–13 m | Three small openings across the street end, two or three visible rows as ground drops. Low burnt-clay roof behind the slight front step | fixed: 9.2 m eave and low pitched roof at the nose, joining the north wing |
| East courtyard wing | Broad back side within the named outline, LoD2 11–13 m bands | Low three-row range with clay roof, perpendicular to the north segment where the hips meet. Narrower than the street house | fixed: bring the clay hip around the east edge with a ridge near 13.7 m |
| South closing range | Narrow diagonal band inside the outline | Low sloping roof joins the east wing back to the main house, following the angled south edge | fixed: narrow clay shed over the diagonal range, keeping the court open |
| Inner court | Outer OSM polygon fills in the hole | Open paved space about 20 × 13 m inside the four ranges | fixed: keep the court void and separate collision around its inner perimeter |
| Nowa Dziekanka | Named north neighbour | Cream and rose street slab, green hip and flat court wing | not ours: its own whole-building site |
| Seminary ranges near −531, −1098 | 120-corner polygon with LoD2 bands at 20–25 m | Grey steep roofs with dormers immediately south and southeast | not ours: seminary city geometry between the inn and the church |
| Carmelite church and low annex | Named church at −582, −1036, separate annex at −537, −1037 | Tall green church roof behind the grey seminary range, with lower structures around its east end | not ours: church and seminary plots beyond the inn |
| Bednarska houses at −598, −1181 and −573, −1185 | Separate h 14.2 m plots | Pink and pale wings behind Nowa Dziekanka | not ours: both street blocks retain their own profiles |
| Bednarska continuation at −562, −1197 | Separate h 14.2 m plot, LoD2 15–16 m | Short piece of roof on the north edge behind the dormitory | not ours: separate Bednarska property |
| Garden building at −547, −1163 | Separate h 20.8 m plot | Part of the built edge beyond the landscaped court | not ours: beyond the east bounds of the inn |
| Pavilion at −637, −1149 | h 4.3 m, LoD2 about 4 m | Long red lid across the street near the inn's forecourt | not ours: public-square pavilion |

The site supersedes photo front `b12660` and the matching LoD2 and OSM shell. Keep the seminary and Nowa Dziekanka separate.

## 3. Facade

The west orbit `dziekanka_h060.png` and May 2026 photos in `refs/dziekanka/photos/` show 11 upper axes. Use `kit_rhythm` `[1, 1, 1, 1, 1, 1, 1.15, 1, 1, 1, 1]` from north to south. Below the top row allow `[1, 1, 1, 1, -2.35, 1, 1, 1, 1]` for the tall central arch. Use `kit_gateway` with an arched head in the deep salmon carriage recess, with the smaller doorway set into its back. Keep the mouldings simple: `kit_casement` with `Bars.CROSS`, warm white frames and light sills. Add shade under the cornice and fine courses at the floor bands.

The north link faces the same street with `[1, 1.15, 1]` across its stepped frontage. Its windows are smaller. The short south gable shows two lower axes `[1, 1]` and one small opening high in the gable. Use simple panes on the inward court and garden-facing walls. The west elevation has a carriage recess and compact openings instead of continuous retail glass.

## 4. Roof

`refs/dziekanka/3dtiles/dziekanka_top.png` shows a straight terracotta ridge with plastered gables on the tall house, a continuous lower red roof over the north and east ranges, and the diagonal single-slope south closure. The model uses six pale main chimney groups, with paired stacks represented by a single wider block. Three low dark vents sit on the street slope and five small stacks sit on the low ranges.

## 5. Colour and material

The main plaster is warm salmon `#d49a80`, with deeper brick-salmon `#a36453` at the arch and plinth, and near-ivory painted sash `#f2eadc`. Use the Krakowskie clay range at `#b95c40` and a slightly deeper low roof accent. Walls and roofs share M_STONE and windows use M_PANE.

## 6. Ground

Keep the carriage recess square to the cobbled approach, with its smaller arched door below. The courtyard falls away from the street. Collision follows the street, side and court walls, leaving the court itself clear.

## 7. Night and hours

Night check: no night photo (the identified Commons night file could not be retrieved from this workspace), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed overlight of the inner doorway in the carriage recess | warm amber | dusk to dawn | kit_crown_band with M_PAVILION |
| stairwells | north return inside the court | muted warm white | all night | kit_stair_strip |

By day and in rain: West light warms the salmon wall and the clay ridges, leaving the carriage arch in shade. At night the entrance and a few lit rooms reflect as small warm patches on wet paving.

## 8. Detail level and budget

L2 triangle budget 1150. The full plan estimates 1032 triangles including allowances for the shell, the court and the carriage recess. Review the roof and open court from the top and orbits in Phase 1, then the day and night facade sheet in Phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:43 gateway:1 panes:50 shade:6 chimney:11 --base=260 --budget=1150
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street house | prism and two-sided gable | 34 × 11 m, ridge 21.9 m | Krakowskie edge | M_STONE salmon and terracotta | Tall ridge and carriage-house silhouette |
| north wing | low range with street setback and pitched roof | about 32 m across plot | north of court | M_STONE terracotta and salmon plaster | Step down from the tall house |
| east wing | shallow hipped range | about 30 × 8 m | downhill edge | M_STONE terracotta and salmon plaster | Broad low roof edge behind court |
| south range | diagonal shed | about 3–5 m deep | between the main house and east wing | M_STONE clay | Closed courtyard corner |
| court | open void | about 20 × 13 m | inside the four ranges | existing paving at map grade | Distinct enclosed court |
| facade | casement rows, shadow courses and gateway | 11 upper axes and an enlarged arch | Krakowskie frontage | M_STONE and M_PANE | Central arch and compact windows |

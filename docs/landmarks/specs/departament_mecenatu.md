# Departament Mecenatu

## 1. Identity

The mapped building is the corner block at Krakowskie Przedmieście 21/23 and Trębacka, the site of Kino Kultura. The long apricot wall has a pale stone base, tall windows in a regular cadence and a red roof that turns the corner toward Krakowskie. The department's current contact page gives Senatorska 27 as its location. The site key follows the requested map label, using the outline at 21/23. [Ministry property register](https://bip.mkidn.gov.pl/media/docs/2025_pliki/20250618_Zal._1_Opis_nieruchomosci_na_31_05_2025.pdf#page=1), [Department contact page](https://www.gov.pl/web/kultura/departament-mecenatu-panstwa)

## 2. Massing

3D check: refs/departament_mecenatu/3dtiles/departament_mecenatu_top.png 2026-12-01

The supplied folder was missing. The replacement capture was taken on 2026-12-03 with the full mapped name. Use the 12-corner outline named `Departament Mecenatu Państwa Ministerstwa Kultury i Dziedzictwa Narodowego` for replacement. The Trębacka frame starts at (−667.5, −1048.7) and points west along (−0.9526, 0.3042). Three street levels at 3.7 m nominal, a tall stone base and deep cornice zone support the taller LoD2 eave. A shallow pitched roof contains the skylight level.

Map survey: `python3 -I tools/massing_parts.py -727,-1063,-641,-1008 --heights`. The wider `-742,-1100,-630,-980` survey identifies the rest of the block.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Trębacka range | Named 12-corner outline, 46 × 21 m, 704 m², tagged 14.0 m. LoD2 bands at 18–19 m | Long three-storey wall with a shallow red roof and rows of skylights. A flat gable closes the west end | fixed: three principal floors to a 17.1 m eave and a 20.6 m ridge, following the 45 m street edge |
| Krakowskie corner return | Short deeper end of the same outline, extending about 7 m beyond the courtyard side of the long range | Same eave height and warm plaster. The roof turns the corner with an outside hip and a valley over the offset courtyard wall | match: continuous clay ridge round the corner and a short south end at the party wall |
| Krakowskie 19 courtyard range at −672, −1018 | Separate 19-corner, 301 m² footprint, h 14.2 m. LoD2 bands at 18–21 m | Adjoining pitched tile roof and smaller court volumes south of the seam | not ours: keep photo-front entry `b308` and its city shell |
| Krakowskie 19 main range at −667, −1000 | Separate 10-corner, 677 m² footprint. LoD2 bands at 17–19 m | Paler building with a grey metal roof farther south | not ours: photo front `b307` |
| Office block at −714, −1014 | Separate ten-corner, 540 m² footprint, flat at about 21 m LoD2 | Taller grey modern block across the narrow yard to the west | not ours: city geometry |
| Pałac Wesslów | Named palace at −699, −1072, LoD2 15–19 m | Pale palace with red hips and a curved corner across Trębacka | not ours: palace north of the intersection |
| Street house at −685, −1096 | Six corners, 120 m², LoD2 15–16 m | Red pitched town house above the palace in the north orbit | not ours: separate frontage further north |
| Rear range at −705, −1094 | Fifteen corners, 310 m², LoD2 14–16 m | Lower roof behind the north frontage | not ours: separate rear plot |
| Kołacze at −675, −1100 | Separate 10 m² outline tagged 2.8 m | Small street kiosk beyond the palace | not ours: separate street object |

The named outline replaces a generic LoD2 and OSM shell. The existing `departament` skin is the military health department near Karowa and keeps its own site.

## 3. Facade

The October 2026 Mapillary panos in `refs/departament_mecenatu/photos/` show the cinema corner and masonry base. The north oblique `departament_mecenatu_h180.png` shows three groups of 3, 7 and 3 upper axes. Along Trębacka from the east corner, use `kit_rhythm` `[1, 1, 1, -0.2, 1, 1, 1, 1, 1, 1, 1, -0.2, 1, 1, 1]`. The east oblique `departament_mecenatu_h270.png` shows seven axes on Krakowskie. Use `[1.05, 1, 1, 1, 1, 1, 1.05]`. The west gable has a narrow pair toward the court side and a broad blind margin, `[-2.2, 1, 1]`, where exposed. On the backs use aligned plain bays.

Use cross-bar casements in the two upper bands, with a taller principal row. Use lean `kit_tenement_window` lintels over the stone surrounds and `kit_shade` below the cornice and over the glazed base. Carry the ash-grey stone base around the corner, with rounded Trębacka openings and dark cinema doors at the street corner. Keep the exterior sign above the cinema door as warm lamp lettering in the facade mesh.

## 4. Roof

`refs/departament_mecenatu/3dtiles/departament_mecenatu_top.png` shows red standing seams and a clean valley where the corner range turns. Allow eleven skylight positions on the Trębacka slope, about eight on the long court slope, six on Krakowskie and one over the short court return. Several positions hold paired panes. The western end has a pale gable below the ridge. Keep the pitch and colour continuous on both halves. Use flat panes for the skylights and plain pale stack blocks in the detail pass.

## 5. Colour and material

The long main range is muted apricot plaster `#cfaa89`, with weathered ash-grey base stone `#87847d` and a light warm sash `#f2eadb`. Use a slightly yellower plaster on the return only if required after the facade review. Use route terracotta `#b75b44` for the roof. Use M_STONE for the body, M_PANE for the offices and M_PAVILION for lit corner entrance glazing.

## 6. Ground

The cinema entrance belongs to the Krakowskie end by the intersection. Keep the Trębacka pavement, recessed rear service court and the adjacent building's entrances clear. Collision follows the mapped wall perimeter.

## 7. Night and hours

Night check: no night photo (cinema and address searches yielded usable daylight views and event listings), family default

Family: neon and letters, screens and shop glass

Profile: public_dark

The cinema shop bays use the kit's sparser ground-floor schedule, with the closing lobby on its own pane. The upper windows retain the public-building schedule.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Kino Kultura entrance at the Krakowskie end | warm neutral | dusk to late evening | kit_lobby with closing schedule |
| letters | fascia over the cinema entrance | warm white | all night | emissive cinema letters in M_LAMP |

By day and in rain: Low sun warms the east corner plaster and catches the red ridge. At night wet paving catches the short line of the cinema fascia and the light from its doors. Upper office panes stay mostly dark.

## 8. Detail level and budget

L2 triangle budget 1300. The complete plan estimates 1156 triangles. Review the ridge, valley and two visible roof ends in the Phase 1 turntable, then the window rhythm and night facade in Phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:42 tenement_window:8 gateway:2 shopfront:6 panes:29 shade:10 chimney:5 --base=270 --budget=1300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| long range | three-storey shell and pitched roof | 45 × 14 m, ridge 20.6 m | Trębacka | M_STONE apricot plaster and clay red | Long uninterrupted eave |
| return | short wing with a mitred roof turn | 11 × 7 m addition | Krakowskie corner | M_STONE apricot plaster and clay red | Corner hip and inner valley |
| fenestration | cross-bar casements, lintels and shade | 13 long-front axes and seven corner-return axes | Trębacka and Krakowskie | M_PANE and M_STONE | Distinct first-floor windows |
| base | shallow stone base and arched gateways | two entries and six glazed bays | street level at the corner | M_STONE and M_PAVILION | Cinema entrance and stone wrap |
| signed entry | letters and lit doors | one fascia field | above the cinema entrance | M_LAMP and M_PAVILION | Night identity at the corner |

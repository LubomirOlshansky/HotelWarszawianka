# Gmach Szkoły Biznesu

## 1. Identity

The Warsaw University of Technology Business School at Koszykowa 79 is a long, pale teaching block on Krzywickiego. The cornice steps up toward the south where the fourth floor carries the lecture hall. A low-roofed return reaches into the court. [University site plan](https://www.bip.pw.edu.pl/content/download/42881/419757/file/z44_2020_karty%201-33.pdf#page=30), [school building description](https://biznes.edu.pl/wp-content/uploads/2023/01/IBP-Gmach-Szkoly-Biznesu-ul.-Koszykowa-79-2023rdoc.pdf#page=10)

## 2. Massing

3D check: refs/szkola_biznesu/3dtiles/szkola_biznesu_top.png 2026-12-01

The line follows the lane's reference date. The supplied and refreshed captures dated December 4 resolve only the terrain. Volume dimensions and roof profiles come from the named OSM outline and GUGiK roof survey, with heights checked against the street photos and the school's floor description. Map survey: `python3 -I tools/massing_parts.py -1670,1175,-1510,1290 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| School, north teaching range | Named outline at −1592, 1227, 891 m², 50 × 29 m overall. OSM 14.2 m, LoD2 14–16 m here | Tiles unresolved. Three rows on the north street end, including a high ground storey. The survey gives a shallow north-range ridge and a short northeast projection | fixed: 31 m long, 13.6 m eaves and 16.5 m ridge |
| Northeast projection | First 6 m of the east wall in the same outline, 1.5 m proud of the main wall | Tiles unresolved. A small strip of roof follows the north range | differs: a flat cap at 13.45 m simplifies the single shallow plane |
| East stair projection | Same outline, 5 × 0.95 m at about 15 m from the north end | Tiles unresolved. Shallow roof break along the courtyard wall in GUGiK | fixed: carry the stair projection at 13.4 m |
| South lecture-hall range | South 18 m of the same outline. LoD2 band 20 m | Tiles unresolved. School records a partial fourth floor. The surveyed street cornice is one storey higher here with a taller gable | fixed: eaves at 17.5 m and ridge at 21.1 m |
| Southeast return | Same ring, 7.5 m wide, projects 12.6 m into the court | Tiles unresolved. The survey shows a low link and a shallow shed plane climbing toward the east end | fixed: 13.3 m link and low sloping roof to 14.6 m |
| East courtyard part at −1565, 1214 | 39 m², OSM 4.3 m. Separate from the named ring | Tiles unresolved. The part sits against a separate east range in open data | not ours: east across the court |
| Southeast part at −1523, 1277 | 963 m², OSM 10.9 m, separate LoD2 roof at about 10 m | Tiles unresolved. Distinct courtyard range in the survey | not ours: across the courtyard |
| Filtry service house at −1663, 1208 | 263 m², LoD2 band about 8 m | Tiles unresolved. Low freestanding brick service house beyond Krzywickiego | not ours: part of the existing Filtry model |
| South continuation of Krzywickiego frontage | OSM shell at −1604, 1318, h 14.2 m. Separate 135 m LoD2 run centred at −1604, 1317 | Tiles unresolved. Street photos show the facade continuing south. The school's fire-safety document describes a 92.7 m extent, longer than the named 50 m footprint | not ours: keep the continuous adjacent run until the exact shared property seam is verified |
| Clinic across Koszykowa | LoD2 centre −1681, 1152, just north of this survey box | Tiles unresolved. Long, low street block west of the junction | not ours: its own lane site |

## 3. Facade

On Krzywickiego the October 2020 Mapillary sequence (including `photos/map_320279049533978.jpg`) resolves the raised base, tall cross-barred sashes, plaster heads and the cadence around the southern height break. Use north-to-south `kit_rhythm` groups `[1.15, 1, 1, 1, 1, 1, 1, 1.15]` and `[1.2, 1, 1, 1, 1.2]`. Use `[1, 1.15, 1]` across the Koszykowa end, which is visible obliquely in `photos/map_994833627926495.jpg`. The tree line and perspective obscure the far end. The end counts are the best estimate from overlapping views. Give the first upper row projecting heads and the raised ground floor a darker plinth and shallow joints. Use ivory cross bars on the taller openings. The fourth floor belongs to the southern range. The court uses simple rectangular panes and a warm doorway near the north approach. The official accessibility declaration confirms two low steps at the entrance.

## 4. Roof

The LoD2 roof survey shows two grey ridges running parallel to Krzywickiego. The northern bar has a lower ridge, the south range has a steeper roof and a visible step at their join. A shallow projecting roof turns east at the south end. Carry the ridge and the small northeast projection in massing. The signed roof carries the two ridges and their projections. Chimney positions need a readable roof photograph.

## 5. Colour and material

Wall warm pale plaster `#c9c2ab`, accent grey stone base `#827b6a`, frames ivory `#eeeae1`. Use M_STONE for the plaster and dark zinc-grey roofs `#65696d`, M_PANE for recessed casements and M_PAVILION at the entrance.

## 6. Ground

Keep the pavement on Krzywickiego clear and leave the courtyard approach open. Two short steps at the entrance follow the school's accessibility description. A small unlit plaque marks the entry. The INFO card gives its name in Polish and English. Add collision along the wall ring.

## 7. Night and hours

Night check: no night photo (name and address searches returned daylight entrance and campus images), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main door on the courtyard approach | warm cream | dusk to dawn | kit_lobby |

By day and in rain: The Krzywickiego plaster warms in west sun. At night the glazed entry makes a small warm patch on wet paving and the teaching rooms thin out after classes.

## 8. Detail level and budget

L2 triangle budget 1400. The estimate is 1250 before the build. Phase 1 takes the top and orbit views. Phase 2 adds facade and night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:48 tenement_window:12 panes:29 shade:10 gateway:2 chimney:6 --base=260 --budget=1400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north | shallow gabled bar | 31 × 16 m, ridge 16.5 m | Krzywickiego north end | M_STONE | Three-storey teaching range |
| south | taller gabled bar | 18 × 16 m, ridge 21.1 m | Krzywickiego south end | M_STONE | Fourth floor and roof step |
| court return | link and shed | about 7 × 13 m, up to 14.6 m | southeast | M_STONE | Low projection into the court |
| street | kit_casements and kit_tenement_window | grouped bays over three and four storeys | Krzywickiego and Koszykowa end | M_STONE, M_PANE | Dressed teaching frontage |
| entry | kit_gateway and kit_lobby | one vestibule | courtyard approach | M_STONE, M_PAVILION | Recessed door and warm light |

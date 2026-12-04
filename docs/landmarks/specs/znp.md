# Związek Nauczycielstwa Polskiego

## 1. Identity

The 1930–33 headquarters at Smulikowskiego 6/8 and Wybrzeże Kościuszkowskie 35 has an open forecourt framed by low wings, a tall central stair lantern between stepped office shoulders and a long assembly hall leading to the river frontage. The interwar building was designed by Teodor Bursche and Antoni Kowalski. [Original project publication](https://bcpw.bg.pw.edu.pl/dlibra/publication/25373/edition/24414), [Warszawa 1939 site history](https://www.warszawa1939.pl/obiekt/smulikowskiego-6)

## 2. Massing

3D check: refs/znp/3dtiles/znp_top.png 2026-12-01

The supplied top, four face renders and the 240° and 300° orbits are blank. The usable 0°, 60°, 120° and 180° orbits show the block from both sides. The project pack's north-up M635 aerial at `refs/znp/photos/` shows the courtyard, stairs and the roof steps. Heights combine those images with `python3 -I tools/massing_parts.py 444,-486,583,-357 --heights`. The supplied capture manifest dates the files 2026-12-04.

The Smulikowskiego frame starts at (483.4, −421.5), running southeast along (0.778, 0.628). The U is 35.2 m across and 38.8 m deep. The hall and ceremonial block are physically joined to the U and share its LoD2 run centred at (520.47, −441.53). The model follows that continuous run through to the river. The parcel across Smulikowskiego and the Jaracza hotel and theatre have independent footprints.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Office tower, named footprint at (508, −425) | Tag 27.4 m, 36 corners, 920 m². Main LoD2 band about 29 m | Ground plus seven office levels, about 8 × 3.7 m. Flat near-black top over a projecting centre with a continuous stair strip | fixed: centre at 29.6 m, with the shallow stair projection kept |
| Northwest office shoulder | Part of the named footprint, 24 m LoD2 band | About six levels at 3.7 m plus parapet. Grey flat deck along left side of forecourt tower | fixed: shoulder at 23.8 m |
| Southeast office shoulder | Part of the named footprint, 24 m LoD2 band | Six levels and grey flat roof in the opposite shoulder. Nearly aligned with the northwest shoulder | fixed: shoulder at 23.8 m |
| Northwest Smulikowskiego wing and court return | Named footprint, shares the 14–16 m bands with the other wing | Five visible rows including the partly exposed base, at roughly 3.2 m. Broad end block and a narrower slightly lower court return | fixed: 16.0 m end and 14.2 m return |
| Southeast Smulikowskiego wing and court return | Named footprint, same 14–16 m bands | Matching five-row end block, the open court visible between the wings. Dark flat roof | fixed: 16.0 m end and 14.2 m return |
| Stair heads on the courtyard wings | Small rises in the 16 m band, no separately mapped outline | One low rounded cap per wing where end block meets return, confirmed by the M635 aerial | fixed: two D-shaped stair heads to 17.2 m |
| Tower lift house and vents | LoD2 cap band at 32 m, 59 m² | Squared pale lift house with a flat zinc-grey top, short adjoining raised head and small exhausts | fixed: grouped boxes to 32.7 m |
| Assembly hall at (530, −445) | Tag 4.3 m, 599 m². LoD2 at 18 m over 388 m² | Long grey auditorium lid behind the tower above four tall rows, with a shallow ridge in the LoD2 bands | fixed: 16.8 m eaves and 17.8 m ridge |
| Lower side of the assembly hall | Same outline, about 172 m² in the 8 m LoD2 band | Low side strip below the hall and next to the gap toward the southeast apartment wing | fixed: low flat strip at 8.0 m |
| Riverfront block at (544, −470) | Tag 14.2 m, 534 m², 32 corners. LoD2 bands at 11, 18, 26 and 27 m | Long pale ceremonial front, five building levels from the original project. Its angled frontage steps up to a wider pale central deck between its narrower ends | fixed: 11 m apron, 18.4 m street mass and roof stage to 25.7 m |
| Setback plant on riverfront block | Small part of the 27 m band | Low equipment over grey roof, below the office tower silhouette | match: small lid to 27.0 m |
| Part at (576, −417) | Tag 47.2 m, LoD2 26 and 46–48 m bands | Long riverfront slab and visibly tall hotel tower with a green vertical window stripe | not ours: hotel and Ateneum block by Jaracza |
| Part at (535, −411) | Tag 24.1 m, 571 m², mostly outside LoD2 | Newer adjoining apartments with flat roofs southeast of the forecourt wing and across the gap from the hall | not ours: independent Smulikowskiego 10 frontage |
| Part at (533, −372) | Tag 20.8 m, 23 m LoD2 roof | Narrow dark-roof wing beyond the intersection | not ours: Jaracza block |
| Part at (555, −359) | Tag 20.8 m, LoD2 at 26–28 m | Large masonry ranges farther south with their own courtyard and patched roofs | not ours: beyond Jaracza |
| Part at (580, −383) | Tag 20.8 m, 25 m LoD2 band | Corner piece at the south end of the long riverfront block | not ours: existing Ateneum site |
| Part at (444, −467) | Tag 14.2 m, 16 m LoD2 band | Distant low flat and pitched roof sequence along Smulikowskiego | not ours: separate parcel northwest |
| Part at (462, −414) | Tag 14.2 m, LoD2 at 17–19 m | Pale, low grey-roof block opposite the ZNP frontage | not ours: across Smulikowskiego |
| Part at (463, −452) | Tag 14.2 m, 16 m LoD2 band | Mid-block continuation farther west along the street | not ours: separate plot |
| Part at (479, −394) | Tag 14.2 m, LoD2 at 7, 17 and 20 m | Former hostel and boarding house, with a gated courtyard and flat roof steps | not ours: separate building opposite the forecourt |
| Part at (482, −435) | Tag 14.2 m, 17–18 m LoD2 bands | Pale attached row with a roof seam against the northwest end wing | not ours: party-wall neighbour |
| Part at (496, −482) | Tag 14.2 m, LoD2 at 23–28 m | Broad light building with its own yard and tall pitched grey roof | not ours: separate block north of the hall |
| Part at (502, −452) | Tag 14.2 m, LoD2 at 14–16 m | Small warm-sided house with a red pitched roof alongside the tower flank | not ours: independent roof and footprint |
| Part at (549, −410) | Tag 14.2 m, 16 m LoD2 band | Small light block across the side gap from the hall | not ours: southeast residential parcel |
| Part at (518, −362) | Tag 4.3 m, about 2 m LoD2 roof | Small yard structure beyond the south street edge, obscured in the closer orbits | not ours: another parcel |
| Part at (520, −463) | Tag 4.3 m, 4 m LoD2 band | Low service strip against the north yard boundary | not ours: detached garage |
| Part at (573, −388) | Tag 4.3 m, LoD2 coverage too small for a band | Low element by the outer southeast street edge | not ours: in the Ateneum block |
| Part at (575, −410) | Tag 4.3 m, LoD2 coverage too small for a band | Low apron beside the long riverfront hotel wing | not ours: hotel block |

## 3. Facade

On Smulikowskiego the two end blocks each have three punched residential bays, `kit_rhythm` `[1, 1, 1]`. Read the smaller plinth windows separately from four upper rows. The sheltered returns use plain panes in a narrower four-bay group `[1, 0.8, 1, 1]` on each flank with fewer openings in the lower portions. Use lean `kit_casements` with pale mullions. The tower towards the court reads as two paired groups separated by the stair bay, `[1, 1, -1.5, 1, 1]` across the upper body and shoulders. The continuous vertical glass is three narrow columns in a single stair panel. Use `kit_stair_strip`, with warm accent stone at the office doors and `kit_shade` under the canopy. Plain rectangular windows wrap the rear and shoulders.

The ceremonial street front has eleven axes. Group them `[1, 1, 1, 1, 1, 1.2, 1, 1, 1, 1, 1]`, with the middle bay emphasising the entrance and the tall vertical openings above. Use `kit_casements` in the upper fields, `kit_lesenes` on the tall piers and a restrained wrap of darker stone at the base. The hall's side windows form tall paired fields above the low strip. Use plain panes on the sheltered return. The low side windows stay dark so the river entrance carries the night view.

## 4. Roof

The M635 overhead and the usable ZNP orbits show flat charcoal membranes on the two wings, each with a rounded stair cap and a sprinkling of vents. Keep both roof terraces below the tower. The shoulders frame a dark square office roof with a raised zinc-grey lift house. The hall has a broad shallow grey lid. The river wing has a layered grey roof running diagonally behind its river frontage.

## 5. Colour and material

Use warm limestone plaster `#c5bfb2`, muted brown-grey base stone `#746858` and pale painted frames `#eeeae1`, with desaturated blue-grey glass. Use charcoal membrane `#51545a` for the office and wings, a lightly cooler grey `#696e71` on the long hall and subdued zinc on the lift house. Use M_STONE, M_PANE and M_PAVILION.

## 6. Ground

Keep the Smulikowskiego forecourt open to the street. Place the office threshold at the foot of the central stair window, with shallow steps and a short projecting canopy. Set the river lobby at the central landing on Wybrzeże Kościuszkowskie. Use perimeter collision where the walls meet the ground. Any text uses a fictional inscription such as “DOM PEDAGOGÓW” on the Smulikowskiego threshold.

## 7. Night and hours

Night check: no night photo (only a 1933 special-illumination archive listing surfaced and the image host blocked download), family default

Family: office tower, residential grid

Profile: office_rows

The tower follows office rows and the residential wings use `flats_warm`. The river hall's upper walls and rooms read as `public_dark` outside events.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Smulikowskiego court threshold under the central stair | soft warm amber | dusk to dawn | kit_lobby with M_PAVILION |
| stairwells | projecting centre of the tower, above the court door | warm ivory | dusk to dawn, subdued late | kit_stair_strip with office_rows and a warm kit_crown_band at the first landing |
| lobby | main entrance in the riverfront base | warm cream | dusk to dawn | kit_lobby with M_PAVILION |

By day and in rain: Low western sun catches the pale forecourt wings. Rain carries the entrance light into the court in a small warm reflection.

## 8. Detail level and budget

L2 triangle budget 2150. The pre-build estimate is 1914, including shells, the staggered roof volumes and a reserve for lobby geometry. Review the top and orbit comparison in phase 1. Review dusk, night and late night from the street zoom during phase 2.

```sh
python3 -I tools/facade_budget.py casement:146 casement_dressed:24 panes:74 stair_strip:1:8 canopy:2 shade:28 --base=500 --budget=2150
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | two stepped prisms | 12 m frontage each, 14.2 and 16 m roofs | each side of open Smulikowskiego court | M_STONE limestone and charcoal | Clear U and widening courtyard |
| stairs | two rounded caps | about 4 m across | over the courtyard wing steps | M_STONE charcoal and limestone | Rounded roofheads |
| tower | flat prism, two shoulders, lift boxes | about 35 × 15 m including shoulders, roof 29.6 m | northeast of the court | M_STONE limestone and zinc | Tall stair axis, two setbacks |
| hall | main and side prisms | about 26 × 24 m, ridge at 17.8 m and side roof at 8 m | northeast link | M_STONE limestone and grey | Continuous hall behind the tower |
| river | angled prism, roof stage and plant | 34 m wide, stages to 27 m | Wybrzeże Kościuszkowskie | M_STONE limestone and grey | Ceremonial front and rooftop step |
| office face | kit_casements, kit_stair_strip, kit_lobby | eight levels and three-column stair window | towards Smulikowskiego | M_STONE, M_PANE and M_PAVILION | Vertical glazed centre |
| street faces | kit_casements, kit_lesenes and kit_lobby | three axes per wing, eleven along the river | Smulikowskiego and river frontage | M_STONE, M_PANE and M_PAVILION | Flanking flats and ceremonial entrance |

# Gmach Aerodynamiki

## Identity

Karol Jankowski and Franciszek Lilpop's 1925–27 laboratory at Nowowiejska 24 was built around the early wind tunnels. A wide low laboratory roof sits against a narrower, taller teaching wing. Grey cement brick, a low horizontal base and tall slot-like laboratory windows distinguish the campus-facing elevations. The adjoining former residential range now houses the PW museum and reads as a smaller separate pavilion from Nowowiejska. [PW campus profile](https://www.pw.edu.pl/kampus/gmach-aerodynamiki)

## Massing

3D check: refs/pw_aerodynamiki/3dtiles/pw_aerodynamiki_top.png 2026-12-01

Survey box `-1255,1435,-1188,1508`. Top and east-side views show two long adjoining dark decks and a lighter edge on the high bar. The tile seam takes the west wall and some of the broad deck. PW documents two levels in the original lab and a later raised teaching range. Two equivalent 3.7 m levels plus extra hall clearance give a 12–14 m hall section. Four working levels at 3.7 m give 14.8 m before the raised base and attic. Use the LoD2 section and the street-side photographs for the rise obscured by the seam.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Gmach Aerodynamiki at −1225, 1474 | 14-corner named shell, 44 × 25 m, 1069 m², tag 14.2 m, within shared LoD2 run | Paired roofs in the top view. Narrow raised bar on the east, broad court lab on the west | fixed: separate the two masses and keep the north notch beside the link |
| West laboratory hall | LoD2 band about 14 m over 639 m² | Broad cool grey deck. Part is hidden by the seam. Street photograph shows tall laboratory bays above a low base | fixed: keep the 12.3 m west edge, rising gently to 13.5 m along the bar |
| East teaching bar | LoD2 band about 20 m over 382 m² | A narrow charcoal roof with a thin pale rim, a shallow notch and three heads near the middle | fixed: 18.4 m roof with visible pale perimeter and one grouped set of shallow plant heads |
| Muzeum Politechniki Warszawskiej at −1223, 1503 | 12-corner named part, 14 × 15 m, 196 m², tag 7.6 m and LoD2 band near 12 m on the same run | Small grey hipped pavilion at the south end, visible beyond both decks with a separate street face | not ours: keep the museum portion of the shared LoD2 run |
| Gmach Lotniczy at −1251, 1440 | 18 corners, 1466 m², tag 14.2 m, same LoD2 run | Lower connector and cross-wing approach the north wall. Most of the avenue wing is hidden | not ours: north link and return belong to `pw_lotniczy` |
| Shed at −1252, 1469 | 4 corners, 9 × 5 m and 41 m², its own LoD2 run | Low independent shed west of the lab, under the seam | not ours: separate campus service building |
| Part at −1203, 1448 | 4 corners, 5 × 4 m, 20 m², tag 2 m, OSM only | Small service object lost against the trees in the east yard | not ours: keep the city shell |
| Teaching block east of the garden | Large separate L-shaped outline and independent LoD2 run | Hipped grey roof to the east across a visible garden lane | not ours: preserve the gap and its city mesh |

Preserve the museum at the southern party line while cutting the aviation geometry below grade. The east and west parts of Aerodynamiki meet above the museum's roof.

## Facade

Nowowiejska faces the lower museum first. Keep the exposed south shoulders of the lab and teaching bar around it. On the visible lab shoulder use `[1.3,1.3,1.3,-0.65]`, with tall white sashes. On the east wing use `[1,1,1,-0.7,1,1,1,1,1,1]` along the garden and `[1,-0.6,1]` on the short exposed return. The west laboratory flank reads as seven vertical fields separated by masonry `[1,1,1,-0.55,1,1,1,1]` on oblique street references. Trees and the tile seam make the last two counts provisional. Use tall mullioned casements on the laboratory’s long flank and `kit_pier_windows` on the short return, `kit_casements` with a white mullion on the east bar, and `kit_tenement_window` on the few dressed historic openings. Keep the heavy brick base and thin continuous lines. Use plain panes around the service court. The Mapillary pair `map_1411185972582463.jpg` and `map_297431815278557.jpg` shows the three-window field and tall side slots above the base.

## Roof

`refs/pw_aerodynamiki/3dtiles/pw_aerodynamiki_top.png` shows the long pale-edged deck above a broad blank grey deck. A pale coping about 0.5 m wide follows the high deck, with three compact flat heads visible at mid-roof. The lower surface rises slightly toward the high bar, following the open-data roof plane beneath the seam. Leave the museum's shallow hipped dark roof under its own city geometry.

## Colour and material

Muted grey cement brick `#8e8275`, pale cement stone edges `#c5bead`, light grey-white frames `#e2dfd4` and dusty blue glass `#63757f`. Roof membranes are charcoal `#545961` on the hall and `#4d535a` on the teaching wing. Use `M_STONE` for the mass and `M_PANE` for the windows.

## Ground

Keep the garden separation and allow space for the campus-side approach. The shared public access is through Lotniczy. Use the historic side door as a minor entrance, with a plain bilingual directory plaque in original lettering if needed.

## Night and hours

Night check: no night photo (name and address searches returned archival daylight images and an event listing without usable exterior lighting evidence), family default

Family: office tower

Profile: public_dark

The campus closes at 22:00 on weekdays and 20:00 on teaching weekends. The low laboratory flank uses the industrial workroom ranks within the public_dark teaching block.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed campus-side door in the higher bar | warm cream | dusk until closing | kit_lobby with closing rank |

By day and in rain: The east side catches early sun along the pale coping and mullions. At dusk wet garden paving picks up the door light and the street remains quiet beyond the museum.

## Detail level and budget

L2 triangle budget 1300. The signed massing used 77 triangles. The Phase 1 estimate was 1182 triangles and the Phase 2 mesh uses 767.

```sh
python3 -I tools/facade_budget.py casement_dressed:52 tenement_window:9 pier_windows:5:7 panes:26 gateway:1 shade:12 chimney:5 --base=160 --budget=1300
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | low prism with shallow deck pitch | about 16 × 44 m, 12.3 to 13.5 m high | west half | M_STONE cement brick and charcoal | broad laboratory roof |
| teaching | flat capped prism | about 9 × 44 m, 18.4 m high | high east half | M_STONE grey brick and dark membrane | narrow higher silhouette |
| plant | three small caps and roof rim | up to 1.1 m over deck | middle and perimeter of the east roof | M_STONE grey and pale coping | clear distinction between roof levels |
| slots | kit_pier_windows and kit_casements | tall lab fields and four teaching levels | west and east fronts | M_PANE cool grey and pale sash | workshop and teaching glass |
| trim | kit_tenement_window and kit_shade | dressed stone around the main windows and base | street end and garden face | M_STONE pale cement | narrow light accents |
| entry | kit_gateway and kit_lobby | recessed single bay | east campus approach | M_STONE and closing-rank M_PANE | separate side entry |

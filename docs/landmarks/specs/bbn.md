# Biuro Bezpieczeństwa Narodowego

## 1. Identity

The office at Karowa 10 stands below the Presidential Palace gardens. Its long green-grey stone walls, stacked horizontal glazing, dark flat roof with a landing deck and pale rooftop block give it a low profile on the river side of the escarpment. [BBN address](https://bip.bbn.gov.pl/bip/dane-kontaktowe/44,Kontakt.html), [2018 exterior photograph](https://commons.wikimedia.org/wiki/File:Budynek_Biura_Bezpiecze%C5%84stwa_Narodowego_2018.jpg)

## 2. Massing

Use the named outline only. From the southwest notch at (−381.4, −1044.8), the long axis runs east-northeast along (0.842, −0.539). Keep the notch and the full width of the deck on the downhill end. Set the main roof at 10.6 m above the lowest footprint grade and the raised block at 13.3 m. Three visual registers on the south front give a nominal 11.1 m at 3.7 m each. The rising ground hides part of the base to the west.

3D check: refs/bbn/3dtiles/bbn_top.png 2026-12-01

The local render log records the supplied capture on 2026-12-04. Map survey used `python3 -I tools/massing_parts.py -443,-1130,-297,-1004 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| BBN main body at −365, −1054 | Seven-point named shell, 54 × 27 m, 1228 m², tagged 7.6 m. LoD2 roof band 11 m over 1010 m² | Two horizontal office bands above a ground level. Long flat warm-grey deck, thin pale rim, and an L-shaped southwest notch | fixed: retain the mapped step and raise the main roof to 10.6 m |
| Setback rooftop block | Upper LoD2 band 13 m over 188 m² | Pale flat-roofed service block across the western third, with a grey lid and a darker low plant bay at its south end | match: raise the setback block to 13.3 m and keep the secondary plant bay below its lid |
| Garden pavilion at −362, −1100 | Tagged 4.3 m, 25 × 8 m, LoD2 6–7 m | Separate low pale garden building with glazed pitches, north of the deck beyond a gap | not ours: Presidential Palace garden pavilion |
| Outbuilding at −392, −1050 | Tagged 4.3 m, 24 × 9 m, LoD2 8–10 m | Narrow pitched roof among trees beyond the southwest notch, with daylight between it and the office | not ours: separate building uphill of the office |
| Part at −407, −1028 | Tagged 4.3 m, 18 × 6 m, LoD2 roof band around 0 m | Low ground-level edge among trees south-west of the office, without a readable upper roof | not ours: separate low map part |
| Part at −424, −1090 | Tagged 4.3 m, 13 × 9 m, OSM only | Tree canopy masks a small outline west of the palace lawn | not ours: detached garden part outside the office boundary |

The upper garden terraces, palace, and tall street backs farther uphill stay in their city models.

## 3. Facade

Use the 2025 Mapillary panoramas and `bbn_face327.png` for the south arrival. Read it as two bands of low windows over a recessed ground group at the west and a raised lawn along its east bays. From west to east use a five-bay run `[1.15, 1, 1, 1, 1.15]`, a blind division `[-0.75]`, then eleven modules `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`. Give the taller ground glass its own recessed field. The east end along the lower street reads as nine narrow modules `[1, 1, 1, 1, 1, 1, 1, 1, 1]` with broader stone margins. The north garden elevation uses nine broad repeats `[1.1, 1, 1, 1, -0.65, 1, 1, 1, 1, 1.1]` and a plainer lower wall. Treat the screened west return and inner notch with spare panes, using the cast shadows and the existing grade.

Use `kit_rhythm` to locate the horizontal groups, `kit_ribbon` for the long strips and narrow casements for the slots between piers. Break the ribbon at the structural piers with `kit_lesenes`. Add shade over the ground glazing and under the roof edge. A framed recess and shallow slate canopy shelter the south arrival.

## 4. Roof

The top view shows a broad flat deck and a slightly brighter edge. Use a warm charcoal-grey surface and a low mineral-grey rim around the slate-grey setback block and plant bay. Mark the broad deck with a muted unlit rectangle and simple landing symbol. Keep the two roof heights readable against the garden pavilion's pitched glass roof.

## 5. Colour and material

Wall is green-grey stone `#7e9488`, the accent is deep green slate `#53635b`, and the window frames are pale mineral grey `#b8c7c0`. Use muted blue-grey glass, warm grey deck `#848080`, a cool grey service roof `#686e72` and service block walls `#afb5ae`. The 2021 Mapillary views through the trees show the green-grey wall, and the orbit views show the cool roof box against the warmer deck. Use M_STONE for opaque surfaces, M_PANE for office glazing and M_PAVILION for the lobby.

## 6. Ground

Follow the original outline for car collision. Let the base sink into the uphill bank and keep the arrival paving, lawn, road and garden paths on their existing grades. The entrance uses a shallow glazed recess. Any sign uses a plain in-world office plaque.

## 7. Night and hours

Night check: no night photo (name and address searches found daytime exteriors and separate palace illuminations), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | low on the forecourt stone and along the south approach | soft warm cream | dusk to dawn | kit_flood(FLOOD_WARM) |
| lobby | recessed south arrival | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Late sun warms the south wall while the glazing reflects the sky. After dark the wet approach picks up a narrow amber strip below the door. Keep the lobby brighter than the wall and the wall brighter than the ground.

## 8. Detail level and budget

L2 triangle budget 600. The detailed facade plan estimates 571 triangles with the signed shell, roof markings and entry allowances. The turntable checks the slab, setback box and notch. Driving-zoom closeups cover day, dusk, evening and late night.

```sh
python3 -I tools/facade_budget.py casement:40 ribbon:2:5 ribbon:2:9 curtain:1:12 lesenes:1:16 panes:10 canopy:1 gateway:1 shade:5 --base=145 --budget=600
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | notched flat prism | 54 × 27 m envelope, 10.6 m roof | named ring | M_STONE green-grey stone | Three low visual registers |
| roof | flat deck with a low rim | 0.3 m rim | main body | M_STONE warm grey | Broad uninterrupted slab |
| service | two inset roof blocks | main block about 10 × 21 m, rises 2.7 m | western third of deck | M_STONE cool grey | Pale walls and darker plant end |
| glazing | kit_ribbon and kit_lesenes | two office bands | south, east and north | M_PANE, M_STONE | Long horizontal runs with stone breaks |
| lobby | kit_curtain and kit_lobby | one base group | west half of the south approach | M_PAVILION and M_STONE | Recessed arrival |

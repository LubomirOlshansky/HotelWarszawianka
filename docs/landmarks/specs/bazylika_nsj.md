# Bazylika Najświętszego Serca Jezusowego

## 1. Identity

The Salesian basilica at Kawęczyńska 53 in Praga-Północ was built in
1907–1923 after Rome’s San Paolo fuori le Mura. A broad stair and columned
entrance lead to the long, high nave. A copper dome rises off the north
aisle, and one 65 m bell tower stands on the south flank, set back from
the portico. The roof reads as pale oxidised green in daylight.
[Diocese of Warsaw-Praga](https://diecezja.waw.pl/parafia/warszawa-parafia-najswietszego-serca-jezusowego/)
[Skarbiec Mazowiecki](https://skarbiecmazowiecki.pl/obiekty/bazylika-najswietszego-serca-jezusowego-praski-warszawa-kaweczynska-53-27,1.html)

## 2. Massing

3D check: refs/bazylika_nsj/3dtiles/bazylika_nsj_top.png 2026-12-04

The replacement capture is centred at 52.258800 N, 21.059550 E. The
supplied capture at 52.254700 N, 21.049600 E is of a different block.
`python3 -I tools/massing_parts.py 2320,-2830,2530,-2650 --heights` returned
zero mapped parts. The checkout and the documented graft both stop at
x 2181.7. Public OSM identifies the church as way 26174597 at about
(2426, −2747). Its baked outline, LoD2 coverage and ground are unavailable
here. The dimensions below are estimates from the new top and orbit
views, the published 65 × 30 m church dimensions, and street photos.
[OSM way lookup](https://mapcarta.com/W26174597)

Use a local origin at the middle of the portico leading edge
(2396.8, −2729.7), u along the nave towards the apse (0.904, −0.427)
and v towards Kawęczyńska (0.427, 0.904). Heights are above local grade.
The church has a raised lower level, one tall sanctuary level and a
clerestory band. The tower's tall open stages use its published height
and visible setbacks.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main nave and upper entrance gable | Church way 26174597, outside baked data | Long rectangular clerestory and shallow pale-green gable roof, with a triangular front above the portico | fixed: 56.5 × 16.4 m nave, eaves at 22.0 m, ridge at 26.1 m |
| WSW portico and stair | Part of church, footprint unavailable | Full-width stair and shallow dark flat portico deck tucked below the tall gable | fixed: 30 m wide raised entrance, deck 6.5 m deep and 12.6 m high, open under the deck |
| North aisle | Part of church, footprint unavailable | Lower wing and subdued grey-green shed roof below the arched clerestory, partly covered by chapel and trees | fixed: outer eave 11.8 m, high join 15.7 m, steps round the chapel |
| South aisle | Part of church, footprint unavailable | Lower green shed roof against the clerestory, broken by the tower and rear return | fixed: same eave and join heights, with the tower set beyond the wall line |
| East sanctuary apse | Part of church, footprint unavailable | Short semicircular rear projection under a green half-cone, lower than the end gable | fixed: 5.5 m radius, spring 15.8 m, peak 21 m |
| Two rear aisle apses | Part of church, footprint unavailable | Two small round lobes flank the tall central apse, each with its own low green roof | fixed: 3.1 m radius each, spring 10.5 m and cap to 13.0 m |
| North chapel and drum | Part of church, footprint unavailable | Squared shoulder near the east end of the north aisle, round pale drum, ribbed green dome and small lantern | fixed: 17 × 13 m chapel shoulder, 6.1 m radius drum, crown and lantern to 32 m |
| Chapel apsidiole | Part of church, footprint unavailable | Lower round lobe projects north from the chapel shoulder under its own green cap | fixed: 3.7 m radius, cornice at 12.1 m and cap to 14.8 m |
| South bell tower | Outline hierarchy unavailable | One square five-stage tower beside the south aisle, wrapped in scaffolding in the tiles. Aerial street photo shows the actual narrowing stages and open belfry | fixed: street-photo profile, one 65 m tower about 37 m back from the front and 21 m south of the nave axis |
| Southeast aisle return behind tower | Outline hierarchy unavailable | Three bands of openings on a pale ochre return. Its green roof continues the lower church roof up to the south rear apse | fixed: build the return as far as the rear apse when the named church outline covers its centre. The detached flat-roof school lies across the gap |
| Salesian school ranges to rear and southeast | No baked parts | Long green-roofed wing at the rear court and long grey flat-roofed wing along Kawęczyńska, both roughly three floors | not ours: school wings beside the church |
| Low grey range north of chapel | No baked part | Flat dark roof across the small rear court, about two levels | not ours: separate court-side range |
| Small service shelters at the tower forecourt | No baked parts | Two low light-roofed boxes along the green strip | not ours: separate forecourt structures |
| Houses across the streets and beyond the court | No baked parts | Three- to five-storey blocks with their own hipped and flat roofs | not ours: neighbouring buildings across the street or behind the school |

## 3. Facade

The WSW upper entrance has three tall openings in one central recess.
Use the rhythm `[-1.4, 1, 1, 1, -1.4]` with two dividing stone piers.
Ten Corinthian columns carry the level entablature and frame the
`[1, 1.35, 1]` recessed portals above the wide stair. A shallow stone
tympanum fills the upper gable.

In the square-on views, the south clerestory has fifteen bays, with
four positions behind the campanile. The south rhythm is
`[-0.65, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.65]`.
The north view shows eleven clear openings west of the chapel. Five
positions continue behind and beyond it, using sixteen unit bays between
the same blind margins. Use the round window kit for the arch silhouette
and dressed stone, with a charcoal mullion on the street side. Model the
blind aisle wall over a low crypt rhythm of four south arches before the
tower and six north arches. The north drum repeats a round-headed opening
on alternating facets. The southeast return has three rows of five
openings in a `[0.8, 1, 1, 1, 0.9]` rhythm where the church outline
includes it, with pale painted sashes visible against the stone.

The unwrapped aerial photo shows three tall arched fields below the
clock, an open arched belfry and a small patinated lantern. Give the
Kawęczyńska and east faces the clock field and stack of three openings.
The other two faces carry the same arch and band vocabulary in a
simpler treatment. The ENE sanctuary wall keeps its small grouped
vent openings high in the gable and broad blind apse below.

## 4. Roof

`refs/bazylika_nsj/3dtiles/bazylika_nsj_top.png` shows one uninterrupted
gable on the nave, a lean-to on each aisle and a slate-grey strip over
the front colonnade. The north chapel has a shallow green shoulder roof,
a round copper dome rising above it and a small domed lantern. The
chapel lobe and rear apse each have their own smaller green cap.
Small roof vents and ribs are below the driving view’s detail scale. The bell tower’s tiering
comes from the unwrapped aerial street photo, with a short dark cupola
and finial above the square belfry.

## 5. Colour and material

Use muted warm plaster `#d7cbab`, stone accent `#a18d70` and charcoal
wood and metal frames `#484a44`. The nave’s patinated copper is
`#91a78d`, the aisle roofs are darker with the north roof shifted
towards `#59676b`, and the dome is bluer green `#6c9e95`. Use
`#545a60` for the portico deck, shared M_STONE for the walls and
M_PANE for the glazing.

## 6. Ground

Keep the broad WSW stone stair, the landing above the pavement, and the
passage under the portico as the pedestrian approach. Use simple
collision along the church and the tower walls and below the raised
landing. The forecourt and Kawęczyńska pavement remain open. The entry uses six
coarse stair risers and three dark portals. The fine risers and
forecourt sculpture are omitted at driving scale.

## 7. Night and hours

Night check: no night photo (the identified on-site evening photograph was refused by the download proxy), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | entry portico and west gable stone | soft warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| aviation | top of the 65 m south bell tower | steady red | dusk to dawn | kit_aviation |

By day and in rain: Low sun warms the portico and west gable. Wet stone
below the entry catches the warm wash in subdued patches, below the
red marker and any lit glass in the brightness ladder.
[Identified evening photo](https://warszawa.wyborcza.pl/rewitalizacjapragi/7,159698,22765090,szmulowizna-wieczorowa-pora-czyli-ogladanie-rewitalizacji-po.html)

## 8. Detail level and budget

L2 triangle budget 1950, fixed in phase 1. The phase 2 plan estimates
1928 triangles. The base allowance includes the massing, ten shared-kit
columns, round-headed glazing, campanile arch spandrels and clocks,
and the aviation marker. The gateway and dressed-casement entries use
the budget tool’s larger defaults for the square portals and mullioned
upper openings.

```sh
python3 -I tools/facade_budget.py casement:15 casement_dressed:3 gateway:3 shade:14 lesenes:2:7 --base=1710 --budget=1950
```

Phase 1 uses the massing turntable and 3D comparison. Phase 2 needs a
facade sheet at the driving camera by day, dusk, night and late night.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave | rectangular shell and gable | 56.5 × 16.4 m, 26.1 m ridge | u 6.5–63, v 0 | M_STONE plaster and green copper | Long high clerestory |
| aisles | two shed-roofed wings | each about 54 × 6.7 m | each side of nave | M_STONE plaster and green-grey copper | Paired setbacks under clerestory |
| portico | flat deck and raised landing, with kit colonnade | about 30 × 6.5 m, 12.6 m roof | WSW front | M_STONE cream and slate | Broad open stair approach |
| apse | half drum and semi-conical cap | 5.5 m radius, 21 m peak | ENE gable end | M_STONE and green copper | Rounded rear silhouette |
| rear aisle apses | two half drums with low copper caps | 3.1 m radius each, 13 m peaks | either side of main apse | M_STONE and green copper | Three-part sanctuary end |
| chapel | box shoulder, round drum, dome and lantern | about 17 × 13 m, 32 m top | north flank near the apse | M_STONE and verdigris copper | Off-axis chapel dome |
| apsidiole | low round lobe with swept cap | 3.7 m radius, 14.8 m cap | outer side of north chapel | M_STONE and green copper | Small curve below dome |
| tower | stepped square shaft, open belfry and cupola | 8.5 m square base, 65 m total | south aisle setback | M_STONE cream and dark green metal | Single tall bell tower |
| glazing | kit casements, arch surrounds and panes | one clerestory row per long face | tall nave, entry and chapel | M_PANE dark frames, M_STONE trim | Round-headed rhythm |
| night | cream wash and aviation marker | stone faces and one red marker | forecourt wall and tower top | M_STONE and M_LAMP | Warm entrance and distant tower |

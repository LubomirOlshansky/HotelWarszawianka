# Dom Związku Pracowników Samorządu Terytorialnego · Aleje Jerozolimskie 91

## 1. Identity

Bohdan Krzemieniewski and Leon Suzin's building opened in 1936. The avenue
façade has closely spaced beige stone ribs, two strong cornices and a
low glazed attic. A relief over the central portal interrupts the ground
row. A lower range crosses the rear court.
[Contemporary description, Architektura i Budownictwo](https://bcpw.bg.pw.edu.pl/Content/2262/download/#page=5).

## 2. Massing

3D check: refs/kemal3/3dtiles/kemal3_top.png 2026-12-03

The December 3 survey returned no ground sample in three runs. LoD2 gives
the roof levels and shows the link to the rear range. Street View and
Mapillary read the cornices and the recessed top.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Avenue house at (−1693, 787) | 104-corner OSM footprint, 34 × 16 m. LoD2 has a 26 m strip and a 30 m main band | Tiles blurry here. LoD2 roof levels + Street View show the setback and the light attic above the main cornice | fixed as a simpler wall ring with the measured avenue ribs reinstated in relief |
| Rear range at (−1681, 826) | 14-corner footprint shares the LoD2 run with the avenue house. Roofs around 7 and 11 m | Tiles blurry here. LoD2 roof levels + Street View context place the low volumes behind the tall façade. The 1936 plan confirms a cross range | match the lower T, with the 11 m middle spine and shallow roofs on the wings |
| Outbuilding at (−1671, 808) | Separate LoD2 run about 4 m high inside the open court | Tiles blurry here. LoD2 roof levels + street context show a separate shed | not ours, retain its existing LoD2 geometry |
| Raised fragment at (−1711, 788) | Area about 3 m², 6.6 m minimum height, touching No. 93's return | Tiles blurry here. LoD2 roof levels + Street View put the fragment at the edge of the adjoining glass-fronted block | not ours, keep it with No. 93 |
| No. 89 and WKD | Slab and station have independent footprints | Tiles blurry here. LoD2 roof levels + Street View separate the modern slab and the cutting | not ours, preserve both existing sites |

## 3. Facade

Read the front from east to west. Sixteen equal window bays sit between
blank shoulders, `[-1.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1.45]`.
The main portal spans the ground positions beneath the eighth and ninth
windows. Its central rib begins above the relief.
The profile has five full rows above the base and a short sixth row behind the
upper cornice. The first three rows have tall pale casements and the top
two regular rows have shorter lights. Carry the stone ribs up to the upper
cornice and step them at the intermediate cornice. The east return looks
into the No. 89 gap and reads as mostly blind flank (`[-1]`). The west
party wall faces No. 93. Courtyard elevations use simpler panes against darker terracotta and keep
the main spine and wings distinct. The evidence shows office windows and
an attic setback throughout, with no projecting balconies.

## 4. Roof

Charcoal terrace and a low 30 m attic behind the 26 m cornice. Preserve the
long central ridge of the rear wing and shoulders from the 7–11 m roof survey.
Small vents on the rear range are unresolved.

## 5. Colour and material

Use honey-beige stone `#cbb795`, rose-brown granite `#956c64` and
pale grey window frames `#dededa`. Use darker slate blue glass, small
blue office signs and a deep brown portal.

## 6. Ground

The slightly wider central portal has a carved cream panel illustrated by
simple relief shapes. Rows of narrow barred office windows and blue tenant
panels sit on either side. Use a tall secondary door at the west end, with
a low granite plinth and a darker kicker across the wall.

## 7. Night and hours

Night check: no night photo (the street drive-by resolves the neighbouring No. 93 lighting but leaves No. 91 in deep shadow), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | centre of the avenue façade beneath the relief | warm white | all night | kit_lobby |
| stairwells | court return by the rear spine | soft white | with the offices | kit_stair_strip |

By day and in rain: The ribs cast narrow shadows and the warm cornices
catch low sun. In rain the portal and office glazing supply points of
colour over the wetted frontage.

## 8. Detail level and budget

L2 triangle budget 2900, fixed before build from a 2642-triangle plan.
The base includes the lower T roof, extra stone ribs and the portal relief.

```sh
python3 -I tools/facade_budget.py casement:90 casement_dressed:85 panes:155 gateway:2 shade:18 lesenes:1:16 --base=680 --budget=2900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front_house | stepped prisms | 34 × 16 m, to 30 m | avenue footprint | M_STONE | strong cornice and glazed setback |
| ribs | kit_pilaster and kit_casements | sixteen stone ribs | north face | M_STONE, M_PANE | five full upper rows |
| portal | kit_gateway and kit_lobby | two doors and relief | pavement | M_STONE, M_PAVILION | central stone panel and dark doors |
| rear | low prisms and ridge | 7–11 m roof bands | courtyard | M_STONE | linked T with stepped roofs |

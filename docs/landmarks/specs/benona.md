# Kościół św. Benona

## 1. Identity

The small church at Piesza 1 has a pale Baroque gable, a copper bell turret, a rounded eastern apse and a short south chapel at right angles to the nave. The current building was reconstructed after the Second World War following a long period of industrial use. The detached Redemptorist house sits beside it on the north. [Mazovian church inventory](https://skarbiecmazowiecki.pl/obiekty/kosciol-pw-sw-benona-staromiejski-warszawa-piesza-1-63,1.html)

## 2. Massing

Use the named church and house outlines at (−980, −2164) and (−984, −2186). The nave points along (0.949, −0.315) away from Piesza. Keep the gap between church and house. Heights use the church or house's local grade. The nave is a single tall space with two visible opening tiers, so its height follows the LoD2 eaves and the gable proportions. The house shows about three domestic levels at 3.2 m per floor.

3D check: refs/benona/3dtiles/benona_top.png 2026-12-04

Map survey used `python3 -I tools/massing_parts.py --heights -- -1040,-2220,-949,-2128`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Church, main nave and west front | Named 48-corner outline, 360 m², 25 × 24 m, OSM 14 m. LoD2 14–19 m bands | Narrow cream nave with two opening tiers and a high dark brown gable roof. Its front rises from broad shoulders to a narrower pale pediment | fixed: nave eaves 13.9 m, ridge 20.1 m, keep the shaped street gable |
| Bell turret | Same LoD2 run, narrow apex about 31 m above the lowest foot | Small waisted green copper belfry over the Piesza end of the nave | fixed: shaped lantern and cap with cross to 30.6 m |
| East presbytery and apse | Rounded east end in the church ring | Lower narrow presbytery and curved east wall, roof merging into a fan of brown slopes | fixed: separate rounded end at 11.5 m eave and 16.8 m ridge |
| South chapel | Square south leg of the same outline | Full-height chapel reaching across the nave axis, with a brown ridge joining the nave, a hip at the free end and a blind south wall | fixed: transverse volume at 12.3 m eave and 17.0 m ridge |
| North sacristy | Low north projection at the apse junction, LoD2 roof near 11 m | Low cream rectangle and shallow dark roof, set back along the nave | fixed: sacristy 7.4 m at eave and 9.8 m at roof |
| Klasztor Ojców Redemptorystów, −984, −2186 | Named 19 × 10 m, 186 m², OSM 10.9 m. Standalone LoD2 run reaches 13.7 m above its foot | Detached pale house with three domestic levels and a grey-green roof, screened partly by trees | fixed: 10.4 m eaves and 13.4 m hip, retain open separation from the church |
| −970, −2160 | 55 m², OSM 4.3 m, LoD2 roof about 6 m | Small red hipped garden outbuilding, distinct from the church's apse and the named house | not ours: detached outbuilding |
| −970, −2154 | 6 m², OSM 3.5 m | Tiny separate shade or yard part by the garden | not ours: outside the church outline |
| −1002, −2151 | 89 m², OSM 6.6 m, no LoD2 | Small walled corner across the lane | not ours: separate courtyard corner |
| −1028, −2182 | 1003 m², LoD2 11–13 m | Large red-roof perimeter block across the approach | not ours: New Town housing |
| −1031, −2158 | 280 m², LoD2 about 14–19 m | Taller red-roof roofline behind the lane | not ours: west tenement |
| −1022, −2142 | 93 m², OSM 6.6 m, LoD2 sample at grade | Small yard element west of the church, obscured in the close views | not ours: tenement grounds |
| −1031, −2135 | 127 m², LoD2 about 9–10 m | Low annex beyond the south-west edge of the approach | not ours: off-site annex |
| −1039, −2131 | 47 m², LoD2 patches about 14–22 m | Higher roof fragment at the southwest edge | not ours: off-site roof |
| −1020, −2128 | 84 m², LoD2 mostly around 9 m | Low building fragment beyond the south edge | not ours: off-site building |

## 3. Facade

The Piesza front has a single wide axis between blind fields,
`kit_rhythm [-0.7, 1.4, -0.7]`, with paired Tuscan pilasters to
either side. The centre has a timber door under a triangular
stone cap, one tall segment-headed window and a smaller upper
one above the entablature. A small relief of the Redemptorist
emblem sits in the upper pediment. [National Heritage Institute](https://zabytek.pl/pl/obiekty/srodmiescie-kosciol-klasztorny-bennonitow-ob-redemptorystow-p)

The north nave face has three upper openings `[1, 1, 1]` and a
smaller lower opening toward the west. One tall arched opening
marks the lower sacristy. The south chapel has a blind end `[-1]`
and a two-tier axis on each side. The apse has two high openings
and a small lower niche. On the detached house, use four bays
`[1.0, 1.1, 1.1, 1.0]` along Piesza and two bays `[1, 1]`
toward the church, with light casements. The Piesza sash has cross-bars
and the church-facing sash has a single mullion. Keep the courtyard
and park returns plain. The 3D face views and orbits
supply the counts and an approximate dormer arrangement where
the street coverage is too distant.

## 4. Roof

In `benona_top.png` the nave has a dark russet gable and the south chapel has a perpendicular ridge that meets the nave slope and ends in a south hip. The presbytery ridge drops and the roof fans around the apse. The shallow sacristy roof is darker grey-brown. The west belfry is copper, with a tapered base, waisted middle and small cap under the cross. The house has a separate desaturated grey-green hip, with raised dormers on the approach and church-facing slopes.

## 5. Colour and material

Use warm pale cream wall `#e6dcc8`, warm stone accent `#ab987e`, weathered cream frames `#c7bba4` and dark brown entry timber. Nave and chapel roofs use weathered brown tile `#765953`. The copper bell cap is `#668c81`, the house roof is `#79847c`, and its plaster is pale grey-beige `#c7bda8`. Use M_STONE on the shells and M_PANE on the glazing.

## 6. Ground

The entrance sits just above cobbles at the bend on Piesza, with a shallow stone step. The garden falls away toward the river. Carry the solids down to grade and keep the passage between the church and the Redemptorist house open. Keep the garden outbuilding and retaining walls with the city.

## 7. Night and hours

Night check: no night photo (Piesza and church-name searches for night and illumination found daytime exteriors), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Piesza entrance face and western chapel return | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: Low sun warms the west gable over Piesza. Wet cobbles carry a muted sky sheen below the brighter entrance and chapel wash.

## 8. Detail level and budget

L2 triangle budget 1050. The Phase 2 estimate is 1003 triangles,
including the envelope, stepped gable, pilasters, lantern, apse
and the house with roof dormers. The Phase 1 budget limit governs
both passes.

```sh
python3 -I tools/facade_budget.py casement_dressed:25 panes:22 tenement_window:3 gateway:1 shade:14 chimney:2 --base=535 --budget=1050
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave | rectangular prism and gable | about 17 × 12 m, 20.1 m ridge | west to east | M_STONE plaster and tile | Compact long roof and narrow raised front |
| bell turret | faceted plinth, lantern and cap | about 3 m across, 30.6 m total height | west end of nave ridge | M_STONE copper and dark metal | Waisted vertical silhouette |
| presbytery | faceted rounded prism and fan roof | about 8 × 8 m, 16.8 m ridge | east of nave | M_STONE plaster and tile | Low rounded chevet |
| chapel | rectangular prism and hip | about 9 × 12 m, 17.0 m ridge | south of nave | M_STONE plaster and tile | Crosswise projection |
| sacristy | low prism and shallow hip | about 7 × 4 m, 9.8 m ridge | north-east side | M_STONE plaster and dark tile | One-storey stub beside the apse |
| house | detached prism with hip | about 19 × 10 m, 13.4 m ridge | across the north gap | M_STONE plaster and metal roof | Redemptorist house volume |
| front order | kit_pilaster, kit_ledge and kit_pediment | four pilasters, shallow relief | Piesza gable and portal | M_STONE | Paired Tuscan pilasters and single-axis gable |
| openings | kit_gateway, kit_tenement_window and kit_casements | single centre on Piesza, three upper north nave bays | approach and returns | M_STONE and M_PANE | Small Baroque frontage and side rhythm |

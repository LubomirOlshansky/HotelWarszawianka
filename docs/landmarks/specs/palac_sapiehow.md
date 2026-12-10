# Pałac Sapiehów

## 1. Identity

Jan Zygmunt Deybel's late-Baroque palace at Zakroczymska 6 reads from the
street as a recessed peach corps de logis with three projections,
a sculpted central pediment and red-roofed wings at either side. The
main roof is low, grey-green metal and the forecourt opens onto the
street. [National Heritage Institute](https://zabytek.pl/pl/obiekty/g-234935?langset=true),
[Warsaw historical and architectural guide](https://www.surdushistory.org.pl/wp-content/uploads/2019/12/Przewodnik-po-G%C5%82uchej-Warszawie-cz.-III-mini.pdf#page=36)

## 2. Massing

Use the 29-corner palace outline. The local origin is (−1209, −2280).
The long axis points south-southeast along (0.337, 0.942). The street
edge measures about 135 m with unequal wings. The main wall sits well
behind the wing fronts, with the outer pavilions stepping toward the
court. The main block reads as three tiers at about 3.7 m per school
floor plus base, with about 14 m to the eave. The street wings show two
or three rows with the changing grade.

3D check: refs/palac_sapiehow/3dtiles/palac_sapiehow_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py -1250,-2338,-1148,-2195 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace, −1191, −2262 | One named 29-corner outline, 135 × 30 m, 2080 m², tagged 10.9 m | Continuous three-wing complex with a recessed main block and asymmetrical red ranges | fixed: split the outline into the main block and the lower ranges around the open forecourt |
| Corps de logis | LoD2 about 16 m over the higher central volume | About 52 m long, three facade tiers, low grey-green roof with a small break in pitch | match: main eave at 14.3 m and shallow mansard to 17.4 m |
| North end pavilion | Broadening at the northwest corner of the main block | Hip facet projects toward the forecourt above the deeper wall end | fixed: keep its roughly 4 m projection and the angled shoulder |
| South end pavilion | Mirrored broadening at the southwest corner | Matching hip facet and shoulder at the other end of the main block | fixed: keep the projection at the south end |
| Central avant-corps and crown | Shallow break on the court edge of the main block | Central triangular front crown over entrance and balcony, and a low rear roof projection | fixed: add the shallow central volume and front roof crown |
| North entrance link | Westward elbow in the named ring, LoD2 about 12–13 m | Red-tiled pavilion joins the north wing to the taller main range | match: narrow connector with pitched red roof |
| Long north range | Long street wall in same outline, LoD2 about 12–13 m | Long red ridge parallel to Zakroczymska, with a front roof gable and a street-line step near the court | match: 10.4 m eave and 14.8 m ridge, with the street-line step retained |
| North corner return | Short return of the same ring | Red hip turning inland at the far north end | match: keep the short return and its hip |
| South entrance link | Second westward elbow off the main block | Short red-tiled pavilion by the south limit of the forecourt | match: short link at the lower wing height |
| South range | Southern extremity within named ring, independent LoD2 run | Short red street roof with front gables by the link and the adjacent house | match: keep the shorter wing and the end of the named ring |
| −1168, −2196 | 14.2 m tag, LoD2 14–16 m | Separate roof south of the palace on Zakroczymska | not ours: street neighbour |
| −1246, −2309 | 14 m tag, LoD2 14–16 m | Red end of the terrace opposite the north return | not ours: across Zakroczymska |
| −1237, −2300 | 10.9 m tag, LoD2 14–16 m | Narrow tile segment of the opposite terrace | not ours: separate street house |
| −1233, −2286 | 10.9 m tag, LoD2 14–16 m | Second narrow tile segment in that terrace | not ours: separate street house |
| −1226, −2273 | 10.9 m tag, anomalous LoD2 height band | Red roof in the opposite terrace | not ours: across Zakroczymska |
| −1223, −2258 | 10.9 m tag, anomalous LoD2 height band | Red roof in the opposite terrace | not ours: across Zakroczymska |
| −1219, −2249 | 10.9 m tag, LoD2 14–16 m | Narrow red tile and chimney bay in the opposite terrace | not ours: across Zakroczymska |
| −1214, −2237 | 10.9 m tag, anomalous LoD2 height band | Red-tiled south end of the opposite terrace | not ours: separate street house |
| −1210, −2224 | 6.6 m tag, anomalous LoD2 height band | Low end of the separate group opposite the south connector | not ours: across the street |
| −1151, −2236 | 4.3 m tag, 57 m², OSM only | Low garden-side structure among trees | not ours: detached from the palace |

## 3. Facade

Use the fifteen-axis court front. From north to south the grouping is
3 + 3 + 3 + 3 + 3, with the center three projecting beneath the
pediment and the outer three at each end turning toward the street.
Use `kit_rhythm([1, 1, 1, 1, 1, 1, 1, 1.25, 1, 1, 1, 1, 1, 1, 1])`.
The door replaces the central ground opening. Use cross-barred white
casements, tall first-floor windows with stone heads, smaller top
windows, a balcony on the center axis and shallow vertical bands
around the three projections. Put `kit_shade` at the eave and between
the larger tiers. Use `kit_tenement_window` on the fifteen dressed
openings and `kit_casements` for the plainer sash rows.

The oblique street orbit shows about 22 narrow window axes along the
north wing in four runs around the street projections. Use
`[1, 1, 1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1, 1]`,
`[1, 1, 1, 1, 1, 1]` and `[1, 1.25, 1]` as the `kit_rhythm` runs.
On the south wing use `[1, 1.25]`, `[1, 1, 1, 1, 1]` and `[1, 1]`.
The north corner return has three sashes and a blind stretch by the
street corner, `[-0.55, 1, 1, 1, -2.2]` in the 120° and 180° orbits.
The wider axes contain the door bays near the connector ends. Keep the garden elevation plainer
and the ends of the side ranges in small regular panes. The angled
court shoulders use narrower stone heads to preserve the small piers.
[Street photo](https://commons.wikimedia.org/wiki/File:Pa%C5%82ac_Sapieh%C3%B3w_w_Warszawie_elewacja_frontowa_20202.jpg)

## 4. Roof

The top view shows a continuous grey-green roof on the corps de logis
with a light edge, low central roof ridge and deeper hip facets at the
court pavilions. Keep the break in pitch shallow, like the current roof.
The longer north and shorter south roofs use red tiles, with hips at
the north end return and the two court links. Six small ridge stacks
appear along the tall range. Their silhouette can be simplified to
short rectangular masses. A small dormer and two stacks break the long north roof. The street
crown uses three stone silhouettes above the restored pediment.

## 5. Colour and material

Use pale peach plaster `#dcc2a6` on the main block, warm ochre
`#d2b598` on the lower wings, sandstone accent `#ad947b` and
light sash frames `#f4eee3`. Main roof metal is grey-green
`#818b84` and the wings use clay tile `#aa5947`. Use M_STONE
for painted walls and roofs, M_PANE for sashes.

## 6. Ground

Keep the deep front court open to Zakroczymska and the garden-facing
drop clear of extra building masses. Set shallow wall colliders along
the outlined volumes. Phase 2 adds the central steps and dark timber
door below the balcony. Read the fence as the forecourt edge where the
city already maps it.

## 7. Night and hours

Night check: no night photo (name, address and illumination searches found daylight references), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | recessed central street front and pediment | soft cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: The west-facing court front turns gold late in the day. In rain its paving catches soft cream near the steps, with the ordinary upper windows mostly dark.

## 8. Detail level and budget

L2 triangle budget 2250. The pre-build estimate is 2014, including
450 for the roof and massing. Review the top and orbit pairs
first, then take a street-scale facade sheet at all four hours after
the facade pass.

```sh
python3 -I tools/facade_budget.py tenement_window:15 casement_dressed:45 casement:78 panes:64 gateway:1 lesenes:2:14 balcony_run:1 shade:20 --base=450 --budget=2250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corps | stepped prism and shallow mansard | 52 × 16 m, ridge 17.4 m | recessed east side of street court | M_STONE peach and grey-green | Low metal roof behind the front |
| pavilions | angled shoulders and two hipped flares | court projections about 4 m | north and south ends of the corps | M_STONE peach and grey-green | The deep ends of the main frontage |
| crown | shallow avant-corps and triangular roof crown | three axes, about 10 m across | middle of court front | M_STONE peach and grey-green | Raised central pediment |
| north_wing | pitched street range, hip return and pitched link | 69 m street run, eave 10.4 m | north of the forecourt | M_STONE ochre and red tile | Long low roof ending in a turn |
| south_wing | pitched street range and short link | 32 m street run, eave 10.4 m | south of the forecourt | M_STONE ochre and red tile | Short lower counterwing |
| windows | kit_tenement_window and kit_casements | 15 main axes and lower wing groups | court and street | M_STONE and M_PANE | Dressed tall windows and plainer sashes |
| portal | kit_door, kit_ledge and kit_balcony_run | single middle axis | court | M_STONE sandstone and dark iron | Entrance and balcony under the pediment |

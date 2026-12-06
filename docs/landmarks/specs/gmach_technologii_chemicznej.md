# Gmach Technologii Chemicznej

## 1. Identity

At Koszykowa 75, a low, flat-roofed brick range follows al. Niepodległości.
A taller brown-brick block rises behind it on Koszykowa. Long laboratory
volumes, plain vertical groups of bright sashes and a raised internal
block make up the rest of the complex. The faded dove panel marks the
Koszykowa elevation. This survey is parked pending usable shape evidence
for the whole building.
[Warsaw University of Technology campus entry](https://www.pw.edu.pl/kampus/gmach-technologii-chemicznej)
[University Museum on the dove](https://muzeum.pw.edu.pl/Aktualnosci/Wokol-muzeum/Nieznane-fakty-z-zycia-PW-cz.-3.-Tajemnica-orla-na-fasadzie-Gmachu-Technologii-Chemicznej-Unknown-facts-from-the-life-of-WUT-part-3.-The-Mystery-of-the-eagle-on-the-facade-of-the-Chemical-Technology-Building)

## 2. Massing

3D check: refs/gmach_technologii_chemicznej/3dtiles/gmach_technologii_chemicznej_top.png 2026-12-01

The capture manifest dates the files December 5. Survey
`python3 -I tools/massing_parts.py -1285,1225,-1170,1325 --heights`.
The university outline spans the west wing, central ranges and east
tail. The top shows an east-side roof plan beside the redaction seam.
In all six orbits the west wing is blurred, and the readable portion
of the campus is flattened. The heights below are GUGiK and street-photo
evidence and remain provisional. Models of the separate Gmach Chemii
and Gmach Elektrotechniki already exist farther into the campus.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West street range at −1273, 1278 | 63 × 34 m, h 10.9 m, LoD2 at 5, 10, 15 and 17 m | Blurred. West street photos show three high window tiers, about 11 m at 3.7 m per tier, with a taller block to the east | differs: verify the LoD2 steps and roofs against an unmasked aerial before replacing |
| Central ranges at −1226, 1279 | 48 × 56 m, h 14.2 m, LoD2 at 10, 16, 19 and 24 m | Flat dark roofs wrap the visible court. The highest part is split by the blur seam | differs: 16–24 m survey levels require aerial corroboration |
| East tail at −1199, 1289 | 36 × 14 m, h 14.2 m, LoD2 at 18 and 19 m | Long flat charcoal cap with a small brown south end. Flattened side elevations | differs: 18–19 m LoD2 estimate, street-level storey count unresolved |
| Northeast low part at −1204, 1258 | 11 × 9 m, h 4.3 m, LoD2 at 4 m | Paired pale roof panels on the north end of the east range | differs: one storey, roof joint and height provisional |
| North low part at −1210, 1257 | 9 × 9 m, h 4.3 m, no raised LoD2 plane | Second pale roof panel in the northeast pair | differs: the flattened mesh does not settle its height |
| North yard part at −1210, 1246 | 21 × 9 m, h 4.3 m, LoD2 at 5 m | Low dark slab near Koszykowa separated from the two pale roof panels | not ours: freestanding yard structure outside the named outline |
| Court strip at −1213, 1276 | 13 × 3 m, h 4.3 m, no raised LoD2 plane | Short dark strip on the court rim, with the sunken court next to it | differs: roofed strip versus open walkway requires confirmation |
| North frontage part at −1245, 1254 | 39 × 14 m, h 4.3 m, OSM only | Straddles the blur edge next to the Koszykowa fence | not ours: separate frontage outline beyond the main building |
| East bin shelter at −1183, 1272 | 5 × 4 m, h 2.0 m, OSM only | Small yard feature, roof indistinct | not ours: freestanding bin shelter |
| East bin shelter at −1195, 1275 | 5 × 4 m, h 2.0 m, OSM only | Small yard feature at the edge of the longer range | not ours: freestanding bin shelter beside the east wing |
| Central raised stack | 24 m LoD2 band near −1241, 1278 | Tallest survey band crosses the blurred edge of the orbit and top views | differs: verify outline and clear height above adjoining decks |
| East angular university neighbour | Named mathematics building east of the survey box | Long angular flats of exposed plant with a glazed ridge and a lane separating it from the target | not ours: a separate university building |

## 3. Facade

The street captures in `refs/gmach_technologii_chemicznej/photos/` show
the three-tier western brick frontage and the recessed groups at the
corner. Its provisional rhythm from south to north is a long lead-in
group `[1, 1, 1, 1, 1, 1, 1]`, a shaded narrow break and the corner
group `[1, 1, 1, -0.6, 1, 1]`. Street trees and the camera's oblique
position hide parts of both runs. Use simple bright `Bars.TEE`
sashes on the long west run and keep the blind panels muted green.
For Koszykowa, use the visible `[1, 1, -1.3, 1, 1]` of the taller
entrance bay as a provisional group. Center the dove panel in the wider
blind bay. Recount its returns and the entire street rhythm before build.
Use plain rows in the rear court and grouped `kit_ribbon` glazing where
the laboratory opening spans multiple mullions.

## 4. Roof

The readable eastern half of the top view shows stepped charcoal decks,
a brown south end piece, two pale rectangular roofs at the north end and
small groups of grey plant around the court. The west roof lies inside
the blurred area. The west street photos show a flat parapet with a higher
volume behind it. Retain the distinct decks and the open court when the
plant and the west roof can be confirmed.

## 5. Colour and material

Use muted buff-brown brick `#a6967f`, darker grey-green accent
`#5f6c5b` and pale sash frames `#e6e4d7`. The masonry foot is greyed
stone and the visible flat decks dark charcoal `#555960`. Use M_STONE
for the shell, M_PANE for most sashes and M_PAVILION at the entrance.

## 6. Ground

Keep the mapped campus fence, pavement and gate clear. Put the main
threshold at the photographed recess. A low wall base should bring the
brick volume down to grade along al. Niepodległości. Set signs as neutral
campus directions in the future facade pass.

## 7. Night and hours

Night check: refs/gmach_technologii_chemicznej/night/gmach_technologii_chemicznej_night_1.jpg 2020-10-23

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main recessed campus threshold, a family default for the unseen entrance | muted warm white | dusk to dawn | kit_lobby |

By day and in rain: Late sun warms the west brick. The night photo shows the west wall mostly dark under the street lamps. In rain, the threshold should add a short reflection beside the stronger street lamps.

## 8. Detail level and budget

L2 triangle budget 2550 from the provisional count of 2324. The model
stays parked pending review of the roof survey. Use the top and orbit
pairs for shape review, then the facade and night rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:72 casement:84 panes:120 ribbon:3:10 shopfront:3 shade:17 --base=580 --budget=2550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| west | stepped flat prism | 63 × 34 m, 5–17 m LoD2 | al. Niepodległości | M_STONE buff brick | Three-tier street wing and higher background |
| centre | joined ring and raised boxes | 48 × 56 m, 10–24 m LoD2 | Koszykowa and central court | M_STONE buff brick and charcoal | Stepped roof and open court |
| east | long tail and two low volumes | 36 × 14 m tail, 18–19 m LoD2 | campus side lane | M_STONE brick and charcoal | Flat east deck and two small upper roofs |
| west-windows | kit_casements and kit_shade | three window tiers | west wing | M_PANE and M_STONE | Pale sashes in brick bays |
| campus-windows | kit_ribbon and kit_panes | grouped laboratory glazing | sheltered returns | M_PANE | Long laboratory openings |
| base | kit_shopfront at glazed threshold | one recessed entrance group | Koszykowa | M_PAVILION and M_STONE | Dark entrance with a warm inner door |

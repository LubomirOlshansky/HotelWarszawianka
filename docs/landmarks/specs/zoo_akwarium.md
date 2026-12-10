# Akwarium

## 1. Identity

The historic standalone aquarium is a pale single-storey pavilion behind a circular zoo garden bed. Two garden bays and a long silver roof identify it from above. [Zoo history](https://zoo.waw.pl/o-nas/95-lecie-warszawskiego-zoo/malpiarnia) · [Garden photo](https://fotopolska.eu/2885582,foto.html)

## 2. Massing

Use the named 42 m length and both garden projections. Preserve the shorter flat end cap beside Jagiellońska and the separate buildings across the north drive.

3D check: refs/zoo_akwarium/3dtiles/zoo_akwarium_top.png 2026-12-01

The capture metadata is dated 2026-12-05. Survey `python3 -I tools/massing_parts.py 125,-2460,234,-2350 --heights` found OSM tags only in this zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main aquarium at 179, −2408 | 42 × 13 m, 22 corners, 460 m², OSM 4.3 m | One tall storey with long silver sloping shoulders and a pale upper deck | fixed: 4.2 m eave and 6.4 m roof |
| Two garden bays | Two projections in named footprint | Matched glazed bays each with a small silver hip | fixed: garden bay tops to 5.7 m |
| Street end and rear pad | Short ends of named footprint | Lower dark cap on each end, one with roof plant | fixed: flat roofs to 3.8 m |
| Małpiarnia at 152, −2443 | 16 × 17 m, 216 m², OSM 14.0 m | Separate pavilion in nearby zoo grounds | not ours: old monkey house |
| Part at 193, −2449 | 35 × 14 m, 445 m², OSM 10.9 m | Long pale detached wing at north drive | not ours: north neighbour |
| Part at 201, −2437 | 7 × 6 m, 32 m², OSM 10.9 m | Small intermediate projection on the pale north building | not ours: north neighbour |
| Part at 207, −2436 | 31 × 15 m, 424 m², OSM 10.9 m | Prominent multi-storey pale hipped block toward Jagiellońska | not ours: street neighbour |
| Part at 228, −2459 | 41 × 17 m, 512 m², OSM 7.6 m | Further roof behind the street block | not ours: north complex |
| Part at 153, −2399 | 6 × 4 m, 25 m², OSM 4.3 m | Small hut across garden path | not ours: garden structure |
| Circular island | Open garden | Round planting bed in front of the garden facade | differs: retain city garden at grade |

## 3. Facade

Garden photos 1415049 and 2885582 show two wide glazed garden bays around four tall narrow central bays `[2.2, -0.65, 1, 1, 1, 1, -0.65, 2.2]`. Use `kit_curtain` on the projections and pale `kit_casements` with transoms in the centre. Face324 shows three slimmer openings across the Jagiellońska end `[0.75, 1, 0.75]`. The sheltered rear has sparse punched openings.

## 4. Roof

Read `refs/zoo_akwarium/3dtiles/zoo_akwarium_top.png` with the orbit views. The top shows a pale upper deck and silver-grey sloping shoulders. Short garden hips interrupt the face and the two end sections have dark lower flat roofs.

## 5. Colour and material

Wall chalk `#d9d3c5`, accent olive-grey `#82877c`, frame white `#f6f0df`. Roof shoulder `#a0aaba`, upper deck `#c6cbd0`, end caps `#575a5e`. M_STONE and M_PANE.

## 6. Ground

The entrance looks onto the circular garden. Keep the sidewalk and zoo paving clear, with collision on the building ring.

## 7. Night and hours

Night check: no night photo (opening and night searches yielded indoor aquaria, while the facade gallery is daylight), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | garden entrance by southeast projecting bay | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low sun grazes the garden facade and silver roofs. Wet path near the garden entrance catches a warm reflection.

Keep any lamps and lettering brightest, followed by lit glazing, the wall wash and wet ground.

## 8. Detail level and budget

L2 triangle budget 450. Pre-build estimate 409, including the shape and planned detail. Phase 1 uses the top and orbit comparison. Phase 2 uses the facade sheet by day, at dusk, in the evening and late at night.

```sh
python3 -I tools/facade_budget.py curtain:2:6 casement:18 shade:12 canopy:1 --base=235 --budget=450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | long one-storey body | 42 × 13 m, 4.2 m eave | named footprint | M_STONE plaster | Pale long pavilion |
| roof | truncated hip | 6.4 m top | main range | M_STONE metal | Pale lid and silver sides |
| bays | two projecting hips | about 4 × 3 m each | garden front | M_STONE and M_PANE | Glazed outstands |
| ends | flat end pads | 3.8 m high | road and service ends | M_STONE dark deck | Low caps |
| garden_glass | curtain and casements | two end groups and four centre bays | garden | M_PANE and M_PAVILION | Tall windows and entry |

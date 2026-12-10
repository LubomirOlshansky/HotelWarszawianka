# Ptaszarnia

## 1. Identity

The aviary is a low, pale complex around the taller polygonal Hala Wolnych Lotów, with rust-coloured frames, a flat service wing and an open grass slot between its ranges. [Zoo visitor map](https://zoo.waw.pl/wizyta-w-zoo/mapa-zoo-zimowa) · [Exterior and entrance photos](https://fotopolska.eu/Miejski-Ogrod-Zoologiczny-Ptaszarnia)

## 2. Massing

Use the named hooked footprint. Distinguish the main low deck, raised flight hall, connecting range and northeast service wing. Retain the open strip between wings.

3D check: refs/zoo_ptaszarnia/3dtiles/zoo_ptaszarnia_top.png 2026-12-01

The capture metadata is dated 2026-12-05. Survey `python3 -I tools/massing_parts.py 18,-2580,140,-2460 --heights` found OSM tags only in this zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Low exhibition range at 84, −2520 | Part of a 46 × 65 m outline, 55 corners, 1837 m² total, OSM 14.0 m | Dark flat lid around the hall, one 3.7 m visitor level plus parapet and service depth | fixed: low roof at 4.8 m |
| Flight hall | Inside west reach of the same outline | Raised octagon, about two displayed levels on the exposed garden side, with dark clerestory and shallow light-grey and taupe cap | fixed: 23 m across, 8.0 m eave and 10.0 m crown, with low shoulder at 5.65 m |
| Northeast wing | Northeast spur of named outline | Separate one-storey pale range under dark cap, beyond a grass slot | fixed: cap at 4.5 m |
| Connecting range | Narrow join in the outline | Longer blue-grey strip set below both main roofs | fixed: 3.7 m connector with narrow roof strip to 4.05 m, slot stays open |
| Żuraw mandżurski at 41, −2551 | 15 × 5 m, 73 m², OSM 6.6 m | Low enclosure along northwest path | not ours: crane exhibit |
| Part at 125, −2504 | 7 × 4 m, 26 m², OSM 4.3 m | Detached low shape east of wing | not ours: service plot |
| Part at 128, −2500 | 7 × 6 m, 40 m², OSM 4.3 m | Detached low structure amid foliage | not ours: service plot |
| Part at 132, −2468 | 17 × 8 m, 107 m², OSM 4.3 m | Separate low roof beyond south path | not ours: south exhibit |
| Part at 139, −2516 | 31 × 8 m, 233 m², OSM 4.3 m | Long detached roof across the east path | not ours: east range |
| Part at 49, −2489 | 8 × 5 m, 34 m², OSM 3.5 m | Small separate structure under trees | not ours: southwest path |
| Part at 54, −2561 | 7 × 5 m, 32 m², OSM 3.5 m | Small detached roof beyond the crane enclosure | not ours: north path |

## 3. Facade

The hall in 2248680 shows three tall glazed fields each across the two main visible facets. Use `[0.8, 1.2, 0.8]` for each public facet and divide the broad lights with `kit_curtain`. Continue the three-field rhythm below the drum on the two exposed visitor faces. The entry in 2464495 has glazed flanks and a pale central door face `[1.4, 1.4, -0.65, 1.8, -0.65, 1.4, 1.4]`. The visible service face has five openings `[0.7, 1, 1, -1.4, 0.8, 0.8]`. Keep plainer glazing behind the house where trees obscure the view.

## 4. Roof

Read `refs/zoo_ptaszarnia/3dtiles/zoo_ptaszarnia_top.png` with the orbit views. The top has a dark low deck, a narrow blue-grey link and a shallow octagonal cap with alternating pale and muted tan-grey facets. Keep the roof slot and the exposed low shoulder legible.

## 5. Colour and material

Wall pale cream-grey `#c6c2b8`, accent grey-brown `#746859`, frame rust-brown `#754436`. Deck `#4e535c`, hall facets slate silver `#a9b0b6` and putty `#858279`. M_STONE and M_PANE.

## 6. Ground

Keep the path to the recessed vestibule and the open grass slot. Collision follows the mapped perimeter around both.

## 7. Night and hours

Night check: no night photo (the gallery and evening searches gave daylight exteriors and interior exhibits), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | door of recessed entrance court | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low sun warms the pale hall posts and the high glass reflects the sky. A small warm door reflection sits on the wet court.

Keep any lamps and lettering brightest, followed by lit glazing, the wall wash and wet ground.

## 8. Detail level and budget

L2 triangle budget 900. Pre-build estimate 806, including the shape and planned detail. Phase 1 uses the top and orbit comparison. Phase 2 uses the facade sheet by day, at dusk, in the evening and late at night.

```sh
python3 -I tools/facade_budget.py curtain:8:6 casement:26 shade:12 canopy:1 --base=500 --budget=900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | low hooked prism | 4.8 m high | flight hall surrounds | M_STONE plaster | Low shoulder |
| wing | flat pavilion | 24 × 12 m, 4.5 m high | northeast | M_STONE plaster | Wing beyond grass |
| link | narrow flat range | 4.05 m to roof strip | between ranges | M_STONE blue-grey | Low connector |
| hall | octagonal hall with shallow cap | 23 m wide, 10 m high | west range | M_STONE and M_PANE | Glazed octagon |
| entrance | recessed vestibule | one visitor level | entry court | M_PAVILION | Glazed arrival |

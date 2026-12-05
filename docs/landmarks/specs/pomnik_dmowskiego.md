# Pomnik Romana Dmowskiego

## 1. Identity

The 2006 bronze rises directly out of its own dark block. The overcoat opens on one side and the figure holds a document and a hat. [Polish Radio account of the sculpture](https://polskieradio24.pl/artykul/3068383,pomnik-romana-dmowskiego-miejscem-pamieci-o-wielkim-polaku)

## 2. Massing

OSM point (70.49, 1712.29), facing west-northwest toward Plac Na Rozdrożu. The bronze extends roughly 5 m from the shallower stone landing.

3D check: refs/pomnik_dmowskiego/3dtiles/pomnik_dmowskiego_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py 63,1705,78,1719 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Landing | Statue point only | Blurred 3D pavement. Project photo pack shows a thin pinkish granite square | fixed: slab 3.5 × 3.5 m and 0.16 m high |
| Lower bronze and coat | Generic high stone plinth and figure | Tile relief unreadable. Project photos show the bronze skirt flaring out of a dark rectangular block | fixed: make an uninterrupted bronze form above the thin slab |
| Upper statue | Generic standing figure | Tile relief unreadable. Project photos show one bent arm with a document and one low with a hat | fixed: asymmetric shoulders, coat fold and hands |

## 3. Facade

Four shallow engraving strokes on the front of the bronze mark the inscription field. The coat edge, document and hat take their outline from the signed casting. The sculpture has no window bays.

## 4. Roof

The shoulders slope to a small head with no separate crown. The top capture loses the figure in coarse triangles. Project front and oblique photos establish its shape.

## 5. Colour and material

Use bronze #55554a, the dark lower bronze #484a41 and muted pink-grey granite #a18c83. The lit coat planes remain bronze.

## 6. Ground

The platform sits at path grade. Keep the surrounding paving and underpass approach clear. The ground photo shows a flush rectangular light in the paving out from the plinth.

## 7. Night and hours

Night check: no night photo (the project pool shows the flush lamp by day and available night panoramas do not resolve its wash), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | at the front of the shallow slab, from the inset paving fixture | cream | all night | kit_flood(FLOOD_CREAM) and a flush M_LAMP face |

By day and in rain: Low west light separates the flared coat from the base. The small paving fixture can catch on wet granite next to the slab.

## 8. Detail level and budget

L1 triangle budget 280. The pre-build count includes 205 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=205 --budget=280
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| landing | flat rectangular slab | 3.5 × 3.5 m | under bronze | M_STONE granite | Thin pad |
| casting | tapered base and coat with asymmetric limbs | 5 m high | mid-slab | M_STONE bronze | Figure emerging from the block |
| lamp | flush lens | one recessed rectangle | front approach | M_LAMP cream | Cream night lighting |

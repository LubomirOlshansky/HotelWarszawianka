# Pomnik Ronalda Reagana

## 1. Identity

The 2011 sculpture opposite the US Embassy shows a speaker behind a stone lectern. The dark upper body projects above a reddish slab, with both hands at the speaking surface. [Warsaw public art catalogue](https://puszka.waw.pl/pomnik_ronalda_reagana-projekt-pl-2942.html)

## 2. Massing

OSM point (11.16, 1034.21), facing west toward Aleje Ujazdowskie. The base, lectern and figure together reach about 3.5 m.

3D check: refs/pomnik_reagana/3dtiles/pomnik_reagana_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py 5,1028,17,1041 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Stepped pad | Statue point, no building or LoD2 outline | Blurred pavement. Public photos show a shallow square stone pad | fixed: separate shallow pad, about 2.7 × 2.6 m |
| Lectern and base | Generic figure on a pedestal | Tile relief unreadable. Red polished granite rises as a tall flat-front lectern in publication photos | fixed: red stone upright to about 2.55 m |
| Speaker | Generic standing figure | Tile relief unreadable. Bronze shoulders and head rise above the lectern, forearms forward in public photos | fixed: upper-body silhouette with hands on the lectern |

## 3. Facade

A dark circular seal with a muted brass centre sits on the red stone lectern. Two low engraving strokes stand in for the fine inscription. The rear shows the bronze back and horizontal stone lip. The sculpture has no window bays.

## 4. Roof

The top is the flat stone lip with a bronze head and shoulders above it. The blurred top render does not resolve these edges. The street photo establishes their arrangement.

## 5. Colour and material

Use reddish granite #8d6058, muted ground stone #a79b91 and dark bronze #4b4940 in M_STONE. The warm granite stays distinct from the dark figure.

## 6. Ground

Follow the garden-side paving. Keep the garden hedge, adjacent path and roadway open. Collision covers only the upright and figure footprint.

## 7. Night and hours

Night check: no night photo (the avenue panoramas show street lamps with the sculpture indistinct), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Public sculpture lit by the surrounding city |

By day and in rain: Low sun warms the west-facing stone. Wet paving picks up the existing avenue lamps.

## 8. Detail level and budget

L1 triangle budget 240. The pre-build count includes 180 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=180 --budget=240
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pad | shallow rectangular tiers | 2.7 × 2.6 m | garden path | M_STONE granite | Stepped transition |
| lectern | upright and cap | 2.55 m top | west-facing | M_STONE red granite | Speaker's platform |
| speaker | faceted bust and bent forearms | 3.5 m total top | behind lectern | M_STONE bronze | Upper-body silhouette |

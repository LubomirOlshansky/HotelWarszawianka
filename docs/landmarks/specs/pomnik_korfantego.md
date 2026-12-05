# Pomnik Wojciecha Korfantego

## 1. Identity

At Agrykola, a dark bronze standing figure rests its arm beside a polished black block. Both sit on the upper of three shallow terraces. [Presidential Chancellery inauguration](https://www.prezydent.pl/kancelaria/archiwum/andrzej-duda/aktualnosci/wydarzenia/prezydent-odsloniecie-pomnik-wojciech-korfanty,1541)

## 2. Massing

OSM point (136.03, 1711.67), facing north-northeast toward Agrykola. The installation description gives a 2.5 m casting, a 9 m² top step and a roughly 70 m² first level.

3D check: refs/pomnik_korfantego/3dtiles/pomnik_korfantego_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py 129,1705,143,1718 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Three shallow platforms | Statue point only | Local 3D mesh blurs the step edges. Installation record gives roughly 70 m² at grade and 9 m² at the top | fixed: three stepped granite levels, 8.4, 5.4 and 3.0 m across |
| Black inscription block | No volume of its own | Orbit does not resolve it. Opening photos show a black block beside the figure, chest-high | fixed: 1.5 m granite block alongside the statue |
| Standing bronze | Generic statue | Tile relief unreadable. Official photo shows a full leaning figure in a coat | fixed: separate 2.5 m casting and angled arm |
| Rear garden wall | No building part in this box | Tree line is blurred. Installation record specifies a low 12 m wall on the botanical garden side | fixed: low rear edge of the terrace |

## 3. Facade

Five engraving bands articulate the polished black block beside the leaning bronze. The terrace lighting uses eight low apron lenses and seven closer to the casting. A slim dark post stands toward the right rear edge. The sculpture has no window bays.

## 4. Roof

Use the flat black block, the lighter granite steps and a gap between the head and the top corner. The 3D top does not resolve the small terrace.

## 5. Colour and material

Use grey step stone #a5a19a, polished charcoal granite #343536 and patinated bronze #514e40 in M_STONE.

## 6. Ground

Use the three steps around the approximately square plan. The surrounding paths and garden fence remain open and the rear low curb marks the terrace edge.

## 7. Night and hours

Night check: no night photo (no legible night photo of the statue was found, but the installation record lists the fittings), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | flush LEDs on the first and third terrace around the group | neutral cream | all night | kit_flood(FLOOD_CREAM) and M_LAMP flush faces |
| flood | black 4 m post with lamps along the terrace edge | neutral cream | all night | M_LAMP heads and kit_flood(FLOOD_CREAM) |

By day and in rain: Side light separates the polished black block from the bronze. Wet granite catches the flush points and lamp heads.

[Installation and lighting details](https://spchd.lca.pl/strony/pliki/historia/W%20Warszawie%20ods%C5%82onieto%20Pomnik%20W.%20Korfantego.pdf)

## 8. Detail level and budget

L1 triangle budget 420. The pre-build count includes 302 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=302 --budget=420
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| terraces | three rectangular steps | 8.4 m widest, 3.0 m upper | centred on sculpture group | M_STONE grey granite | Low stacked silhouette |
| stone | polished rectangular block | 1.5 m high | beside figure | M_STONE charcoal | Dark inscription mass |
| figure | faceted standing bronze | 2.5 m high | one side of block | M_STONE bronze | Leaning pose |
| curb | low retaining edge | 12 × 0.3 × 0.45 m | rear of terrace | M_STONE granite | Garden boundary |
| lighting | one post plus flush lenses | 4 m post, 15 in-ground LEDs | terrace edge and two levels | M_LAMP neutral cream | Cream night lighting |

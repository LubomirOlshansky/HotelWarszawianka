# Pomnik Ignacego Daszyńskiego

## 1. Identity

A 4.5 m bronze speaker at Plac Na Rozdrożu, with a tall bronze lectern merged into the torso mass and a thin reddish stone foot. [Ministry announcement](https://www.gov.pl/web/sport/pomnik-ignacego-daszynskiego-stanal-na-placu-na-rozdrozu) · [Inauguration photograph and height](https://warszawa.gosc.pl/doc/5148259.Pomnik-Ignacego-Daszynskiego-odsloniety-przy-pl-Na-Rozdrozu)

## 2. Massing

OSM point (−15.32, 1703.67). The lectern faces northwest from the green verge toward the paved path. Use a 0.30 m granite pad and a 4.5 m bronze casting above it.

3D check: refs/pomnik_daszynskiego/3dtiles/pomnik_daszynskiego_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py -22,1697,-8,1711 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Thin red pad | Statue point only | Tile geometry merges into the verge. Project photos show a square polished stone foot | fixed: shallow pad about 2 m across |
| Lectern and coat skirt | Generic raised figure | 3D relief unreadable. Project photos show the full-height skirt and dark tapering lectern | fixed: front lectern rising to elbow level with a back coat plane |
| Upper speaker | Generic standing figure | 3D relief unreadable. Project photos show one hand forward and the other resting on the lectern | fixed: tilted forearm, forward torso and small head |

## 3. Facade

The name field reads as three subdued lines on the tapered bronze lectern. A separate grey information plaque on a narrow post stands ahead and off to one side. The sculpture has no window bays.

## 4. Roof

The lecturer's shoulders appear above the shallow lectern top, with a small gap behind the raised hand. Use the project photo pack to supplement the blurred top view.

## 5. Colour and material

Use dark warm bronze #555049, bronze high planes #686056 and reddish granite #846359 in M_STONE.

## 6. Ground

The metal mass sits back from the path in lawn. Preserve the hedge and path around the approach. Keep collision tight to the solid base.

## 7. Night and hours

Night check: no night photo (the project references show daylight only and street panoramas do not resolve dedicated light), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Public sculpture lit by the surrounding city |

By day and in rain: Low light outlines the sloping coat and lectern edge. The polished foot faintly reflects the surrounding street lights in rain.

## 8. Detail level and budget

L1 triangle budget 280. The pre-build count includes 205 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=205 --budget=280
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pad | flat granite block | 2.15 × 1.85 × 0.30 m | on lawn | M_STONE red granite | Low reddish course |
| lectern | tapered bronze upright | about 2.45 m high above pad | in front of speaker | M_STONE bronze | Tall straight face |
| speaker | faceted coat and bent arms | 4.5 m high above pad | behind lectern | M_STONE bronze | Speaking pose |

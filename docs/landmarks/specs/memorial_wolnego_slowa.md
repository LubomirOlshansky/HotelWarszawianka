# Memoriał Wolnego Słowa

## 1. Identity

A long black line embedded in Mysia's paving tilts up like a sheet of paper. Pale cubes and longer stone seats flank the end. [Project profile with designers' description](https://architektura.muratorplus.pl/realizacje/memorial-wolnego-slowa-w-warszawie-aa-tEkJ-ySqg-CjS4.html)

## 2. Massing

The generic artwork marker is (−270.42, 400.18). The folded west end rises near (−274, 402). The wide top view follows the ribbon east-northeast to the opening at Nowy Świat. Use about 87 m including the raised end, consistent with the public listing of a 90 m memorial, and a top around 3.9 m based on the photo proportions. [Public memorial listing](https://www.dziswwarszawie.pl/atrakcje/memorial-wolnego-slowa)

3D check: refs/memorial_wolnego_slowa/3dtiles/memorial_wolnego_slowa_top.png 2026-12-05

Map survey: `python3 -I tools/massing_parts.py -280,348,-191,418 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Paving ribbon | Generic sculpture point | The top shows a long, narrow dark strip following the paved square from the raised west end toward the northeast | fixed: extend the flush 1.9 m band to both ends of the plaza, passing north of the low east part |
| Raised steel tip | Generic three upright slabs | Top shows a wider dark end, and the north-looking orbit shows a fin. The street photos show a single smooth curving plate lifting at the west end | fixed: one swept ribbon with the taller curling tip |
| Granite seats | No building volumes | Small pale blocks are mixed with the existing furniture in the orbit; project photos show scattered low seats flanking the strip | fixed: three low stone seat masses near the tip |
| Liberty Corner at −252, 416 | Neighbouring building, h 27.4 m LoD2, 880 m² | Pale office wall and its rooftop are visible on the southeast edge of the captures | not ours: leave its shell and LoD2 intact |
| Mysia 3 at −227, 389 | Neighboring 567 m² shell, h 14.2 m, LoD2 roof about 17 m | Lower roof on the southeast flank of the wider view | not ours: separate southern frontage |
| Part at −192, 371 | 652 m² shell, h 10.9 m, LoD2 about 14–16 m | Pitched roof by the Nowy Świat end | not ours: separate corner building |
| Part at −207, 363 | 31 m² part, h 3.0 m, OSM only | Low object by the opening, difficult to separate from shade | not ours: the ribbon clears its footprint on the north |

## 3. Facade

A narrow line in the dark concrete follows the same grade as the paving band. Each pale seat has a smaller inset face. The rising steel retains an uninterrupted dark surface. The sculpture has no window bays.

## 4. Roof

The top view shows the ribbon aligned to Mysia, then flaring toward the upturned end. Build a steel plate with a thin dark underside and a softly angled top edge.

## 5. Colour and material

Use blue-black steel #353a40, coarse black paving #45484a and pale granite #a6a298.

## 6. Ground

The long strip closely follows the grade. The raised end has localized collision and is where the player opens the landmark card. The crossing stays open around it. Leave Liberty Corner and the kerbs in the city.

## 7. Night and hours

Night check: no night photo (daytime photos show the ribbon and no memorial fixture could be verified), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Public sculpture lit by the surrounding city |

By day and in rain: Low sun catches the side of the tilted steel. The thin lip catches a soft street-light reflection in rain, and the flush black strip stays dark.

## 8. Detail level and budget

L1 triangle budget 170. The pre-build count includes 112 triangles for massing and small sculptural details. The signed budget includes the surface and lighting pass.

```sh
python3 -I tools/facade_budget.py --base=112 --budget=170
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ribbon | terrain-following narrow strip | 83 × 1.9 m | east-northeast along Mysia | M_STONE black floor | Continuous dark line |
| curl | swept faceted plate | 3.9 m tip, 0.1 m thick | west end of ribbon | M_STONE bluish steel | Uplifted metal paper |
| seats | three low rectangular blocks | 0.45 m high | near raised end | M_STONE pale granite | Small stone masses at ground |

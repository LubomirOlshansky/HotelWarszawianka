# Ogrodowa 65 and 67

## 1. Identity

Ogrodowa 65 (−2857, −315) and 67 (−2880, −306) stand on the south side of Ogrodowa facing north, across from the curved glass office. The side view in refs/wola_nord/street/ identifies No. 65 by the dark mural gable, with the olive frontage at No. 67 immediately to the west. [Address photos](https://commons.wikimedia.org/wiki/Category:67_Ogrodowa_Street_in_Warsaw)

## 2. Massing

3D check: refs/wola_north/3dtiles/ (top view) 2026-12-26

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 67, 7360 | 31 points, 810 m², h 17.5 m | Five-storey olive street block with a hooked west and south return, a pitched grey-green roof and a narrow open inner yard | fixed: retain the returns and lower 17.55 m eave |
| No. 65, 7368 | 65 points, 731 m², h 20.8 m | White front block, deeper east side and hooked rear wing around the same open court. The street photo shows the higher front gable | fixed: retain the 19.45 m front eave and drop the rear eaves to 15.6 m |
| No. 65 roof floor | Within 7368 | Set back from the street, under a shallow roof | match: keep the additional storey and street terrace as a separate volume above the four ribbon floors |
| Works return, 7358 | 11 points, 448 m², h 7.6 m | Slim court-side workshop against the blind east wall | fixed: keep the lower 6.45 m roof and raised strip |
| End block, 7357 | 8 points, 259 m², h 4.3 m | Wider, lower volume continuing the same range south | fixed: keep the broad 5.40 m roof |
| Curved glazed office | Opposite side of Ogrodowa | Independent office volume | not ours: the existing site across the street |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| No. 65 north | Ogrodowa | 180 | refs/wola_nord/street/ (Mapillary 1041336826675086), refs/wola_nord/street/ (Mapillary 398586581778907) | yes | Four close-set bands over dark clinker shop bays, with an additional recessed roof floor |
| No. 65 east | Factory court | 270 | refs/wola_nord/street/ (Mapillary 824215251570347) | no | Nearly blind white end with the Cykliści mural above the low works |
| No. 67 north | Ogrodowa | 180 | refs/wola_nord/street/ (Mapillary 960454391473653), refs/wola_nord/street/ (Mapillary 106650491642777) | yes | Olive and ochre, four housing rows, two recessed stacks and divided ground shops |
| No. 67 west | Park toward Towarowa | 90 | none (street sequence approaches from the east) | no | Plain end silhouette in the orbit with pitched roof behind it |
| Rear wings and annexes | Open and service courts | 0 | none (street photos end at the front ranges) | no | The orbit shows two hooks, shallow roof lines and the annex volumes |

No. 67 uses `[1.15,-1.85,1,1,1,1,-1.85,1.15]` for the ordinary windows between the real depth of two loggia stacks. No. 65 uses close mullions in four bands of about fifteen panels each. The artwork on the east gable is an open item for the look review.

The 2017 renovation coverage identifies the added roof floor and its balconies. [Renovation photographs](https://www.bryla.pl/bryla/7,85301,21696516,metamorfoza-warszawskiej-kamienicy.html)

## 4. Roof

Keep the stepped skyline across the pair. No. 67 is green-grey and No. 65 is dark grey, with its front eave and terrace higher than the rear wings. Narrow chimney stacks sit behind the north eaves. The works roofs are simple grey surfaces with one raised strip.

## 5. Colour and material

No. 67 is olive `#a5aa87` with ochre `#bea474` reveals and pale balcony fronts. No. 65 is off-white `#dddcd6` above brown-black clinker `#524743`, with matching dark window strips.

## 6. Ground

Both shop levels face Ogrodowa. Retain the indoor setback of the upper loggias and the open court behind the pair. Each mapped body has a terrain-grounded collision ring.

## 7. Night and hours

Night check: no night photo (available street sequence is daytime), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shop glass on both Ogrodowa fronts | warm neutral | evening, scattered later glass | kit_shop_band and kit_shopfront |

By day and in rain: Low sun catches the ochre cheeks of the recessed balconies. Rain takes broken warm reflections from the ground-level glass on Ogrodowa.

## 8. Detail level and budget

L2 triangle budget 1545. Prioritise the recessed loggias, stepped roof heights and dark ground-level material breaks.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| block_67 | hooked body | 57 × 26 m envelope | west end | M_STONE | Olive north face and grey-green roof |
| loggias | real wall recesses | two stacks across four rows | No. 67 street face | M_STONE and M_PANE | Ochre cheeks and pale guards |
| block_65 | hooked body | 41 × 25 m envelope | against No. 67 | M_STONE | White horizontal bands and blank mural gable |
| terrace_65 | inset roof floor and low rails | 1.05 m setback | No. 65 street wing | M_STONE and M_PANE | Added storey over the ribbon rows |
| shops | divided glazing | ground floor | both Ogrodowa fronts | M_PANE and M_STONE | Dark brick and low lintels |
| annexes | flat blocks | 6.45 and 5.40 m high | east and south of No. 65 | M_STONE | Low stepped industrial roofs |

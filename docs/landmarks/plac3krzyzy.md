# Plac Trzech Krzyży · frontage and street furniture survey

The frontage survey uses the six square-wide 3D Tiles orbits from 8 December 2026, the available 2014–2024 Street View panoramas and the Godot site export at the start of the task. Coordinates are game metres, with east along +x and south along +z. The fixture inventory uses a 100 m radius around `(-100, 590)`. The frontage survey also includes the ends of the square beyond that circle.

## Frontages

| Sector | Front | What the references show and how the game covers it |
| --- | --- | --- |
| East, Książęca | Ethos | `ethos` models the long stone-and-glass front, round north head and stepped roof wings around the court. The square's pale, repetitive upper bays and dark lower glazing are part of the model. See orbits h000, h090 and the 2015 views from the north and centre. |
| East, Prusa | Sheraton, Prusa 2 | `sheraton` models the white banded hotel with the glazed round corner and flat set-back top. Its square corner is visible in h135 and the 2024 east-facing panorama. The small forecourt pavilion is a known omission in the hotel spec. |
| East, Konopnickiej and Prusa | Instytut Głuchoniemych, Plac Trzech Krzyży 4/6 and the low neighbours | Four separate exported street blocks cover the pale red-roof range, the lower return and the buildings behind: `blk_1026730950`, `blk_1026730948`, `blk_31400104`, `blk_1026730947`. The 2024 north/east-facing panorama and h090/h225 show separate roofs across the cluster. The YMCA building itself is several hundred metres east at Konopnickiej 6 and has no named site in the export. [Institute address](https://instytut.eduwarszawa.pl/deklaracja-dostepnosci) · [Studio Buffo in the YMCA building](https://www.studiobuffo.pl/strona/Teatr) |
| West, Żurawia to Hoża | Ministry of Development and Technology | `ministerstwo_rozwoju` covers the long stone west front with the open ground arcade and two court voids. The grey roofs and long arcade dominate h045, h090 and the 2015 west-facing panorama. The smaller corner house at Żurawia 1A `(-197.9, 533.4)` still uses the generic city treatment. [Żurawia 1A frontage](https://fotopolska.eu/Zurawia_1a_Warszawa) |
| North, Bracka | Kamienica pod Gryfami, Plac Trzech Krzyży 18 | `pod_gryfami` models the higher articulated corner, two wings and zinc roof with three pale drums. The streets on either side remain separately mapped. See h000/h180 and the 2015 panorama from north of the church. |
| North, Nowy Świat | Plac Trzech Krzyży 16, Nowy Świat 1 and 2 | All three main faces are photo-fronted (`pf_b6926`, `pf_b4508`, `pf_b9156`). Plac Trzech Krzyży 16A, immediately west of No. 16, uses the base city treatment. |
| Northeast, Książęca | No. 6, Centrum Giełdowe, Nos. 19 and 21 | `centrum_gieldowe` covers the exchange. No. 6 is the generic adjoining tenement around `(-83.2, 434.4)`, behind the photo-fronted Nowy Świat 2 corner. Nos. 19 and 21 are generic neighbours behind the square's east frontage, near `(-2.8, 524.1)` and `(-19.1, 473.4)`. The latter is the separate small palace east of Ethos's tall round head. [Książęca 6 heritage record and 2024 photos](https://prod.zabytek.pl/pl/obiekty/g-272183?setlang=1) |
| South, Hoża and Mokotowska | Kamienica Sukertów, Hoża 1 | The six-storey corner with projecting window stacks and a low grey roof edge was generic at export. The 2020 east-facing and 2024 west-facing panoramas show its square return. Its mapped centre is `(-127.3, 687.3)`. The lower brick Mokotowska 73 next door is already photo-fronted by `pf_b9090` and has its own outline. |
| South, Mokotowska and Aleje Ujazdowskie | Kamienica Lucińskiego, Plac Trzech Krzyży 3 | The pale three-storey point with a low grey roof, pedimented windows, dark balconies and shops is generic at its mapped centre `(-87.8, 706.6)`. The 2024 south-facing view shows its square face and the near Ujazdowskie return. `pf_b9129` and `pf_b9130` cover the buildings farther back. Across Aleje Ujazdowskie the corner row uses `pf_b2101` and `pf_145110262`. [Kamienica Lucińskiego heritage area](https://prod.zabytek.pl/en/obiekty/g-216254) |
| Beyond the square | Indigo and Pałac Brzozowskich | Both are bespoke sites. `indigo` is at Smolna 40 `(-187.5, 140.9)` and `brzozowski` at Bracka 20 `(-458.5, 202.3)`. Neither address forms the square's perimeter. |

Hoża 1 is the strongest generic backdrop in a southwest view through the monuments. Plac Trzech Krzyży 3 sits behind them in a south-facing view. A north-facing shot from the south foreground instead has the church, Ethos and the existing northern fronts in frame.

## Night

The refit lights St Alexander's drum warm white and keeps the porticoes warmer. A dim wash picks out the copper dome beneath the dark iron cross. The stone monuments receive a softer wash. Sheraton's lower west glazing and round corner glow continuously with a few rooms lit above. Ethos keeps two lower display runs and its entrances lit, with darker office rows upstairs. Selected display windows hold warm light at Plac Trzech Krzyży 16 and at the Nowy Świat 1 and 2 corners.

The church photograph and night aerial give the overall distribution of light. The older Ethos showroom and Sheraton dusk views establish the relative placement of the display and lobby glow. The photo hosts blocked the original image downloads. Contemporary after-midnight shop hours and the strength of any dedicated monument uplights still need a ground-level reference. [Church night photograph](https://www.warszawa.pl/warszawskie-iluminacje/plac-trzech-krzyzy/) · [2025 aerial](https://polandonair.com/warszawa-z-nieba-noca-2025/) · [Ethos showroom](https://www.behance.net/gallery/80302765/Audi-City-Warszawa) · [Sheraton dusk exterior](https://www.mojekonferencje.pl/warszawa/sheraton-grand-warsaw)

## Lamps

The August 2024 views show black cast-iron pastorałki with ornamental feet and curled single or twin arms over hanging heads. The near southern island and the Prusa approach show twin heads, while several kerb poles carry a single head. The 2015 south view of the church also shows a twin head at the east edge of its forecourt. The 2014 pano includes straight poles with two shoebox heads, so it records a different fixture mix.

The bake has **29 mapped lamp positions** in the circle and **zero** supplementary lamp positions from `lights.bin`. All 29 take the generic single-arm look in `map_builder.gd`. The historic look on Nowy Świat starts outside this circle because the square's named road segments fall outside the Royal Route lamp list. Approximate photo-to-map matches are the single on the west edge of the southern island around `(-95.2, 648.7)`, the double by the Prusa approach around `(-55.6, 667.7)` and the next single at `(-45.9, 670.7)`. The August 2024 camera positions and foreground views support those matches. Distant and hidden poles lack a full photographic count. ZDM planned 65 decorative poles and 80 heads for the wider square works in 2014. [ZDM lighting programme](https://zdm.waw.pl/aktualnosci/inteligentne-oswietlenie-w-pasie-drogowym-zarzadu-drog-miejskich/)

The mapped outer east sequence from `(-75.8, 542.4)` to `(-22.7, 643.8)` has 35.6, 24.5, 31.5 and 26.5 m between successive poles. The west carriageway sequence from `(-126.7, 559.6)` to `(-95.8, 673.2)` has 35.6, 35.5, 24.1 and 24.5 m between poles. Across the full fixture inventory, the median nearest-neighbour distance is 19.4 m and the closest pair is 4.5 m at the northwest road fork.

The light bake uses Warsaw's 3000 K warm-white street channel for the 29 mapped lamps, with a 12.5 m pool radius and 0.78 peak. The radius and strength are visual estimates. The 2014 fixture plan records four ornamental pole types and projector brackets on three poles near the monuments. A 2017 survey of the wider square counted 36 singles, ten doubles, one wall-mounted pastorał and two sodium road lamps. [ZDM street LED specification](https://zdm.waw.pl/aktualnosci/latarnie-jak-punkty-do-ladowania-elektrycznych-rowerow-i-hulajnog-mozliwosci-jest-znacznie-wiecej/) · [ZDM fixture plan, pp. 54–55](https://zdm.waw.pl/wp-content/uploads/2018/07/2014-05-27_DZP_46_PN_44_14_3_STWiORB.pdf#page=54) · [2017 field inventory](https://placewarszawy.pl/pl/barwy-faktury-i-swiatlocien/parametr/9)

| Position group | Count | Baked positions |
| --- | ---: | --- |
| Church and northwest entry, z < 560 | 13 | `(-116.7, 507.6)`, `(-138.2, 510.4)`, `(-110.5, 513.6)`, `(-99.1, 520.8)`, `(-178.7, 529.6)`, `(-143.5, 530.5)`, `(-157.9, 532.3)`, `(-131.8, 540.9)`, `(-75.8, 542.4)`, `(-148.1, 545.3)`, `(-153.2, 550.4)`, `(-151.9, 554.7)`, `(-126.7, 559.6)` |
| Middle crossings, z 560–620 | 7 | `(-67.8, 577.1)`, `(-110.5, 591.3)`, `(-48.0, 591.6)`, `(-81.3, 596.5)`, `(-60.7, 610.2)`, `(-62.1, 618.5)`, `(-34.1, 619.9)` |
| Monument and southern exit, z ≥ 620 | 9 | `(-78.4, 622.9)`, `(-99.3, 625.0)`, `(-59.2, 640.1)`, `(-22.7, 643.8)`, `(-95.2, 648.7)`, `(-55.6, 667.7)`, `(-45.9, 670.7)`, `(-95.8, 673.2)`, `(-75.8, 684.4)` |

## Trees

There are **19 baked GUGiK crowns** and zero fallback tree entries in the same circle. The east-side Institute garden accounts for much of the visible canopy in the 3D views and 2024 panoramas, and the bake has trees there. The central monument island has a single mapped crown near Nepomuk.

| Position group | Count | Baked positions |
| --- | ---: | --- |
| East and rear gardens, x > −50 | 14 | `(-23.2, 528.2)`, `(-19.3, 534.3)`, `(-21.4, 535.2)`, `(-21.0, 548.4)`, `(-8.2, 558.5)`, `(-15.0, 559.2)`, `(-28.5, 575.8)`, `(-34.8, 585.8)`, `(-32.1, 593.6)`, `(-27.4, 607.6)`, `(-12.5, 610.0)`, `(-11.5, 610.1)`, `(-42.1, 636.1)`, `(-31.8, 654.2)` |
| Central island | 1 | `(-79.3, 642.0)` |
| West | 4 | `(-150.1, 529.7)`, `(-134.7, 622.6)`, `(-131.9, 663.4)`, `(-144.9, 667.0)` |

ZDM records 28 new trees in 2023, including seven limes before Książęca along the east frontage (approximate planting strip `x -93…-65, z 465…555`) and new planting in the Bracka/Żurawia triangle (roughly `x -180…-133, z 490…536`). The bake has a blank run by Ethos and scattered crowns near the triangle instead of the new rows. ZDM records ten more limes in 2025 in front of the ministry and one in the last phase, for 39 new trees across the works. The west strip (roughly `x -162…-130, z 550…665`) has only isolated points in the bake. The 2024 photos predate that west-side planting. The position ranges identify planting areas and the municipal account gives the tree counts. Individual new stems still need field positions. [ZDM completion and planting counts](https://zdm.waw.pl/aktualnosci/bylo-betonowo-jest-zielono-skonczylismy-metamorfoze-placu-trzech-krzyzy/)

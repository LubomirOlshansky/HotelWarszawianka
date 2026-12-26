# Miodowa: palaces and churches, spec

East side in `game/scripts/landmarks/miodowa_wschod.gd`: `branickich`, `szaniawski`, `mlodziejowski`,
`biskupow_krakowskich`, `senatorska_srebrny`. West side in `miodowa_zachod.gd`: `paca`, `chodkiewicz`,
`church_kapucyni`, `church_kapucyni_klasztor`, `church_bazylianie`, `church_cerkiew`. Rebuilt 2026-12-26 from the
mapped walls and the laser roofs; before that they were painted blocks with one modelled front. The archbishops'
palace (`arcybiskupi`) and Collegium Nobilium (`nobilium`) keep their painted blocks.
This file replaces the five separate specs of the churches, the monasteries and the bishops' palace.

## 1. Identity

A curved street of palaces, green copper on the west side and red tiles on the east.

1. Branickich: a 60 m cream front of 21 windows, pink pilasters at the ends and in the middle, a stone balustrade with groups of figures, five scrolled dormers.
2. Szaniawskich and Młodziejowskiego: white and cream wings with round-topped gables at the street, a court with a pediment between them.
3. Bishops of Kraków: the tall corner house under a copper mansard, with a coat of arms over Miodowa.
4. Paca: a round gate court under mint copper, two low wings to the street, vines on the yard walls.
5. Kapucyni: a salmon church front under one gable, a long green roof, low aisles and a cloister behind.
6. The grey-metal office on Senatorska with two steep heads.

## 2. Massing

3D check: refs/ot_miodowa/3dtiles/ot_miodowa_top.png 2026-12-26, refs/ot_senatorska/3dtiles/ot_senatorska_top.png 2026-12-26, and their sixteen orbit views. Heights above each house's lowest ground, from the laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Branickich: street wing | painted block, modelled front | eaves 10.9 m, ridge 15.9 m, hipped ends | fixed: roof, five dormers |
| Branickich: two long yard wings | one block | eaves 10.8 m, ridges 15.6 m, 55 m deep to Podwale | fixed: two wings, open yard |
| Branickich: portico | flat | low link with columns in the yard | fixed: own height |
| Szaniawskich: street wing and side wing | painted block | eaves 9.2 m, ridges 15.6 and 13.3 m, a segment gable | fixed: roofs, gable |
| Młodziejowskiego: main house | painted block | eaves 12.2 m, ridge 18.2 m, pediment to the court | fixed: roof, pediment |
| Młodziejowskiego: street wings | painted block | eaves 11.1 m, ridges 14.9 m, round-topped heads | fixed: heads, hips |
| Młodziejowskiego: Podwale houses | painted block | eaves 12 m, ridges 18 m, three roofs | fixed: roofs |
| Bishops: corner house | painted block | eaves 14.2 m, copper to 20.7 m | fixed: mansard, dormers |
| Bishops: Senatorska wing | painted block | eaves 13.8 m, tiles to 19.2 m | fixed: roof |
| Office on Senatorska | plain block | metal roof to 17.9 m, two steep heads, flat stone annexe 12.9 m | fixed: whole house, new site |
| Paca: gate court and wings | painted block | round court, low copper wings, ridge 16.2 m | fixed: court open, vault |
| Paca: main house | painted block | ridge 22.1 m, raised middle | fixed: roof, attic |
| Chodkiewiczów | painted block | long house, copper roof to 20.6 m, round dormers | fixed: roof, dormers |
| Kapucyni: nave, aisles, choir | modelled hall | high nave, lean-to aisles both sides, lower choir | fixed: section, choir |
| Kapucyni: monastery | modelled block | four low wings round a cloister | fixed: open cloister |
| Bazylianie | modelled wing | long wing with the church's front in the middle, ridge about 20.5 m | fixed: wings, front |
| Cerkiew | modelled hall | hall behind the wing, one roof | fixed: roof to 27.5 m |
| arcybiskupi, nobilium | painted blocks | copper roofs, courts | differs: kept as painted blocks in this change, next in line |
| houses on Kapitulna and Podwale | houses | tiled rows | not ours: stare_miasto_houses.md dresses them |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Branickich street | Miodowa, south-west | 225 | refs/ot_miodowa/street/map_467201064551418.jpg | yes | 21 bays, two floors, pink pilasters and frames, a balustrade with figures over a tile strip |
| Szaniawskich and Młodziejowskiego street | Miodowa, south-west | 225 | refs/ot_miodowa/street/map_1056573032837531.jpg; refs/ot_miodowa/street/map_1039185791175316.jpg; refs/ot_miodowa/street/map_26481026058178851.jpg | yes | white and cream wings, round-topped gables, balconies, dormers, the court between |
| Bishops' corner | Miodowa and Senatorska | 180 | refs/ot_miodowa/street/map_1692763105392683.jpg | yes | three tall floors, coat of arms, stone frames |
| Paca and Chodkiewiczów street | Miodowa, north-east | 45 | refs/ot_miodowa/street/map_1242459897836946.jpg; refs/ot_miodowa/street/map_1350101720415398.jpg | yes | cream walls, round gate, copper roofs |
| Kapucyni front | Miodowa, north-east | 45 | refs/ot_miodowa/street/map_1228102218365987.jpg | yes | salmon-pink field, cream pilasters, one gable, statues in niches |
| Office on Senatorska | Senatorska, south-east | 135 | refs/ot_senatorska/street/map_1067244138107479.jpg; refs/ot_senatorska/street/map_1270674337428696.jpg | yes | pale stone grid, dark tall windows, metal roof |
| Bazylianie and the church | Miodowa, north-east | 45 | refs/ot_miodowa/street/map_1055119626139099.jpg | no | pale plaster wing, plain bays |
| Yards and Podwale side | courts, north-east | 45 | none (closed courts; read from the 3D view) | no | sand plaster, rows of plain windows, vines at Paca |

## 4. Roof

West side: standing-seam copper in mint and sage, hipped, round dormers on Chodkiewiczów. East side: tiles,
hipped wings, lead dormers with scrolls on Branickich; copper on the bishops' corner; grey metal with seams on the office.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| Branickich walls, pilasters, stone | #f0e3bd, #d99c8d, #aaa598 | plaster, stone |
| Szaniawskich, Młodziejowskiego | #f2efe6, #ece6d8 | plaster |
| Bishops | #e3d3c4 with #cdb58f | plaster, stone |
| Office | #e9e7e1, #aeb9c1, #202931 | stone, metal, glass |
| Paca, Chodkiewiczów | #ece8dc, #efece2 | plaster |
| Copper | #a9d5cf, #8ccbb0, #93b98a, #7fa58f | metal |
| Kapucyni front | #cc7362 | plaster |

No new material or draw call.

## 6. Ground

Every palace is solid. The courts of Młodziejowskiego and Paca are open; a car can stand in the first one.

## 7. Night and hours

Night check: no night photo (none in the open street sets), family default

Family: floodlit stone, residential grid

Profile: palace_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | rooms and street lamps light the fronts; a wash waits for a night photo of Miodowa |

By day and in rain: late sun lights the east side's cream fronts and the figures against the sky; wet asphalt mirrors the lamps.

## 8. Detail level and budget

L2, eleven sites, triangle budget 1650 to 9000 a site, an exception to the L2 cap because each palace is three to six wings round its courts. Budgets: branickich 6500, szaniawski 2500, mlodziejowski 7000, biskupow_krakowskich 5500, senatorska_srebrny 6500, paca 9000, chodkiewicz 4500, church_kapucyni 2600, church_kapucyni_klasztor 2900, church_bazylianie 3350, church_cerkiew 1650.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| branickich balustrade | base, posts, rail, figures | 60 m long, 1 m high | over the street cornice | stone | 1 |
| branickich dormers | five boxes with scrolls | 1.7 x 2.7 m | street roof | stone, lead | 1 |
| round-topped gables | curved walls | about 8 m wide | street ends of both palaces | plaster | 2 |
| court pediment | triangle on a risalit | 11 m wide | Młodziejowskiego's main house | plaster | 2 |
| copper mansard | hipped planes | 47 x 15 m | the bishops' corner | copper | 3 |
| gate court | arc of arches | about 20 m across | Paca | plaster, copper | 4 |
| church front | field, pilasters, gable | about 21 m wide | Kapucyni | plaster | 5 |
| metal heads | two steep hipped caps | up to 17.9 m | the office | metal | 6 |

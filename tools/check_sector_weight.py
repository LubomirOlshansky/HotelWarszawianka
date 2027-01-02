#!/usr/bin/env python3
"""The sector weight ratchet (architecture audit C3, PR-E, 2026-11-30).

The phone's frame and its load hitches grow with what a prebuilt sector holds, so every sector's
weight is recorded and a change that makes one heavier by more than 10 % fails here, on purpose
only: the change that means it records the new numbers in the same pull request.

tools/bake_city.gd (the prebuilt city) prints a line per sector and writes the same numbers to
game/map/sectors/weights.json (derived, never committed): nodes in the scene, its own saved
pieces (meshes, multimeshes, collider shapes in map/sectors/s_<i>_<j>/), and its bytes on disk
(the scene plus the pieces' folder) as saved with 4 KiB blocks, before the final packing pass.
The editor's zstd level 19 can make those files lighter than the existing level 3 record.
Lighter sectors still only produce a note, so the record can stay in place. This compares
them with tools/sector_weight.json:

  heavier   above max(recorded * 1.10, recorded + SLACK) in any number: FAIL
  lighter   below recorded * 0.90 in any number: a NOTE (record it, so the ratchet tightens)
  new       a sector the record doesn't have: FAIL (record it)
  gone      a recorded sector the bake didn't make: a NOTE

SLACK keeps a nearly empty sector from failing on one extra node (nodes 2, pieces 2, 64 KiB).

2027-01-02, map batch 5 (PR 2378, a cloud bake of the joined branch): 17 sectors, nodes and pieces only, recorded only where they
passed the limit. The kerbside cars are back (one batch and one collider each), the modelled ground floors need the glass and
sign materials in sectors that had none, and the cubes stand as models. All 120 sectors: 8919 -> 9000 nodes, 7052 -> 7135 pieces,
264.1 of 285.8 MB.

2027-01-01, street shops (PR 2371, a cloud bake of the branch on batch 4): two sectors at the edge, bytes mostly. The walls of
ordinary houses carry their shops' boards, signs and own windows: s_3_-5 2044157 -> 2299679, s_3_-6 945948 -> 1041915. No new
pieces: all 120 sectors 7052 -> 7036.

2027-01-01, map batch 4 (PR 2341, a cloud bake of the joined branch): 15 sectors, mostly nodes and pieces, recorded only where
they passed the limit. Every sector with street ads draws them in one mesh more; the new bins, racks and bollards are one
batch for each kind; and ground that was just under chunked_surface.gd's LIGHT line (10,000 corners) is now over it, so a
256 m block becomes four of 128 m (s_1_-4: ground 7 -> 13 meshes). s_-5_-2 also grew to 2596682 bytes. All 120 sectors:
8523 -> 8919 nodes, 6662 -> 7052 pieces, and fewer bytes than the record (257.4 of 285.2 MB).

2027-01-01, things in things (PR 2324, a cloud bake of the whole city on batch 3): a light sector at the edge, pieces only.
s_3_-6 38 pieces (from 34), drawn as batches of their own in a sector with few others; its bytes stay under the record.

2027-01-01, facade batches 1 to 11 (a cloud bake of the joined branch): s_0_2 93 nodes and 75 pieces (from 86 and 67), bytes
unchanged. It weighs the same before batches 9 to 11, which add triangles to meshes that are there. All 120 sectors: 6754 pieces.

2027-01-01, batch 3 (PR 2331, a cloud bake of the joined branch): a light sector at the edge, nodes and pieces only.
s_-3_3 48 nodes and 36 pieces (from 45 and 33): new ground floors in three materials.

2026-12-31, places seen from behind the car (PR 2314, a cloud bake of the whole city): s_-6_0 recorded at 103 nodes and
86 pieces (from 97 and 78), bytes unchanged. Bar a Buu got a model of its own and Plac Europejski's offices real ground
floors, a garage ramp and planters, each with its colliders. The other 119 sectors stay inside the record's slack.

2026-12-27, house batch 2 joined on batch 1 (#2194, #2216, #2217, #2219, #2221, #2224, #2222; a cloud bake of the joined
branch): the sectors it touched are recorded again as they bake together. All 120 sectors go 8580 -> 8578 nodes, 6703 ->
6703 pieces, 290.3 -> 302.4 MB. The largest rises over batch 1: s_-2_1 4456291 -> 6576805 bytes (Aleje and Nowy Swiat's
streets share it), s_-1_-2 4832284 -> 6082330, s_-1_0 6407982 -> 7475354, s_-1_1 4608099 -> 5650547.

2026-12-27, house batch 1 joined on the squares' ground (#2180, #2187, #2190, #2192, #2195, #2205, #2212, #2215 on
#2197; a cloud bake of the joined branch): each house PR had recorded its sectors without the ground and without its
neighbours, so the twenty it touched are recorded again as they bake together. All 120 sectors go 8553 -> 8580 nodes,
6675 -> 6703 pieces, 272.2 -> 290.3 MB. Over the old records: s_3_-1 99/80/5232576 (Saska Kepa's and the stadium's
houses each recorded it alone, 4598094 and 2959756 bytes), s_3_0 64/52/3140472, s_4_0 52/39/1462947.

2026-12-26: recorded in bytes only s_-1_-3 at 3504361 (from 2597534), s_-2_-3 at 6205343 (from 5037078) and s_-2_-4 at
7348431 (from 4987773): the Old Town's 208 houses, the Barbican and Miodowa's palaces join the sectors' landmark meshes
in place of plain blocks. Nodes and pieces stay inside the record's slack.

2026-12-26, Stadion Narodowy, Most Poniatowskiego and 49 houses behind its ramp: recorded in bytes only (a cloud bake),
s_1_-1 3363643 -> 3723454, s_2_-1 2334820 -> 2615374, s_3_-1 2538673 -> 2959756. The new geometry sits in the sectors'
shared building surfaces, so nodes and pieces stay inside the slack.

2026-12-24: s_-1_3 recorded at 67 nodes, 50 pieces, 1698354 bytes (from 61, 44, 1651779) and s_-6_-4 at
75, 60, 1970580 (from 69, 54). The wheel tracks and gutters are now cut to the asphalt, so they have more
triangles; a ground block in each sector passes the 10000 limit and is cut in four (3 more draws while in view).

2026-12-25: s_0_3 recorded in bytes only, 1636714 -> 1816204: the wheel tracks and gutters cut to the
asphalt (24 Dec review) have more triangles there.

2026-12-27, western Wola by the Uprising Museum (squares A7 to A9): five sectors recorded in bytes only (a cloud
bake of the branch): s_-6_1 2778148 -> 4152086 (+49 %: 19. Dzielnica, the NOHO strip and the Towarowa Towers),
s_-6_0 3112141 -> 3882880 (+25 %), s_-6_-1 2706405 -> 3209797 (+19 %), s_-7_-1 289011 -> 410360 and s_-7_0
266748 -> 381981. Plain blocks became houses with windows, balconies and roofs of their own. Nodes and pieces
grow by 6 at most and stay within the record's 10 %.

2026-12-27, the squares' ground, batch 3 (a cloud bake of the joined branch), nodes/pieces/bytes: parked cars,
trees, garden and yard surfaces of fifteen places, in batches cut by 256 m cells. All 120 sectors together go
8356 -> 8557 nodes and 6494 -> 6677 pieces, 249.7 -> 259.3 MB. Over 10 %:
  s_-1_-2 108/88/3810578 -> 109/89/4202644
  s_-1_-3 86/66/2597534 -> 93/73/2842923
  s_-2_-2 91/74/3330387 -> 99/82/3383028
  s_-2_0 103/84/9391019 -> 114/92/9978564
  s_-2_1 101/81/4247312 -> 114/93/4458478
  s_-5_-6 44/31/731464 -> 46/32/828687
  s_-7_0 39/27/266748 -> 45/32/278124
  s_3_-1 81/62/2538673 -> 88/69/2867537
  s_3_0 52/41/1675797 -> 58/47/1895002
  s_4_-1 33/24/505287 -> 35/26/643125
  s_4_0 40/29/619792 -> 45/33/722077

2026-12-26, Zachęta and Plac Grzybowski (squares F6, E7; a cloud bake): s_-2_-1 at 91 nodes, 74 pieces, 4720782
bytes (from 4006988) and s_-3_-1 at 99, 81, 4251100 (from 3522658): fifty houses with windows, balconies and roofs of
their own in place of plain blocks, no more pieces. s_-2_-2 at 99, 82, 3593523 (from 91, 74, 3330387): main itself
had grown to 97, 80 there before these houses. --probe shows no new draw calls.

2026-12-26, Francuska, Saska Kępa and Rondo Waszyngtona (347 houses in 11 street sets, #2187), a cloud bake of these
sectors on the branch: s_3_-1 2538673 -> 4598094 bytes (+81 %), s_4_-1 505287 -> 1493873, s_3_0 1675797 -> 2947178,
s_4_0 619792 -> 1373621. Windows, balconies and roofs of their own in place of plain LoD2 walls; 5 to 7 nodes and
pieces more in each, because the heavy house blocks are cut in more 128 m tiles.

2026-12-23, ADR-0053: every sector re-recorded (6234 -> 8319 nodes, 4367 -> 6451 pieces, 242.1 ->
241.3 MB). Heavy house and ground blocks are cut in 128 m tiles and heavy tree, lamp and parked-car
batches in 256 m cells, so there are more and smaller pieces (the 95th centile 272 -> 156 KB); the
streamer loads two a frame. What a frame draws goes down: the numbers are in the record.

2026-12-26, lower Powiśle's houses (street sets powisle_*, #2190) and the ground that goes with them: five sectors
recorded in bytes only, from a cloud bake of the place with both: s_-1_-1 5273530 -> 6053280, s_-1_-2 3810578 -> 4810617,
s_0_-1 2905105 -> 5161563 (+78 %), s_0_-2 3733357 -> 4671978, s_1_-1 3363643 -> 3920421. 236 houses have windows,
balconies and roofs of their own in place of plain walls; nodes and pieces stay inside the slack. Load time on the
phone is not measured.

2026-12-27, Nowy Świat, Chmielna, Szpitalna, Krucza, Wspólna and Hoża (173 street-set houses and the Ministry of
Agriculture): five sectors recorded in bytes only, a cloud bake: s_-1_-1 5273530 -> 5955989, s_-1_0 6115583 -> 7415542,
s_-1_1 4483250 -> 5586295, s_-2_0 9391019 -> 10408608, s_-2_1 4247312 -> 5735723 (+11 to +35 %): roofs, windows and
balconies of their own in place of plain LoD2 walls. Nodes and pieces stay within the record.

2026-12-26, Arkadia and Dworzec Gdański: three sectors recorded in bytes only (a cloud bake): s_-4_-6 1207785 -> 1346030,
s_-5_-5 2363780 -> 2659844, s_-5_-6 731464 -> 966118. The mall's real roof, the station, Słomińskiego's houses and the
Inflancka estate stand there in place of plain walls. At most two pieces more each; --probe: 156 -> 162 draw calls by
Gdański Business Center, 153 -> 157 by the station.

2026-12-25, the first race's houses (street set nowogrodzka, #2087): s_-1_0 recorded in bytes only, 5278887 -> 6115583
(+16 %, CI's bake): Bracka and the east half of Nowogrodzka with windows, balconies and roofs of their own in place
of plain LoD2 walls. One node and one piece more (106 and 87), inside the slack; --probe shows no new draw calls.

2026-12-26, the Marszałkowska squares (#2194): s_-4_0 recorded in bytes only, 4191498 -> 4654036 (+11 %, CI's
bake): Złota west of Jana Pawła II with windows, balconies and roofs of its own in place of plain LoD2 walls.
Nodes and pieces stay inside the slack.

2026-12-24, Karowa and the riverbank joined: s_0_-3 recorded in bytes only, 1483196 -> 1637554 (+10 %, a cloud
bake of the joined branch): the glass front of Elektrownia, the bank at Skwer Cubryny and the two Leszczyńska
houses. Nodes 73 and pieces 55, one more of each than before them.

2026-12-27, the houses of Plac Bankowy, Senatorska, Elektoralna and Orla (a cloud bake of main, the squares' ground
batch 3 and these houses), nodes/pieces/bytes: windows, balconies and roofs of their own in place of plain LoD2 walls,
the Mniszech palace and the Reformed church. --probe: 0 to 4 more draw calls in three views, load memory unchanged.
  s_-3_-2 92/73/2645609 -> 97/78/3104451 (96/77/2890280 of it without the houses)
  s_-3_-3 94/74/3150574 -> 98/78/4014199 (98/78/3320775 without)
  s_-4_-2 74/60/2825163 -> 85/71/4175054 (80/66/3054639 without)
  s_-4_-3 81/63/2927005 -> 84/66/3341112 (84/66/2972247 without)

2026-12-23, the boulevard by the Syrenka (site bulwar_syrenka): s_1_-2 recorded in bytes only,
1488890 -> 2066109 (+39 %, a cloud bake of that sector on the merged branch); nodes 67 and pieces 51
are under the record, so no new draw calls. The bytes are the plaza's 32 paving areas, the steps' and
walls' 4.7k triangles and the finer ground cells round the sunken rings.

2026-12-03: recorded s_-7_-4 at 27 nodes, 18 pieces and 163400 bytes (up from 23, 16
and 149594). Vizja Park's perimeter adds a landmark body and shape, and its INFO card
activates the landmark guard for the nearby fence, adding a hard fence body and shape.

2026-12-03: recorded s_-4_1 at 4014849 bytes (up from 3366344, +19 %; nodes 68 and pieces 48
unchanged, so no new draw calls). The WKD slot by Varso is now a cutting: its floor, walls and the
ground round it are drawn in the cutting's 2 m pieces (~82k vertices), the car park's four lots
lie on the grid as asphalt (~25k) and 723 bay lines (~4k), all in the sector's existing ground and
marking meshes (PR #1289).

2026-12-03: recorded s_-2_-2 at 3011280 bytes (up from 2454305, nodes and pieces unchanged).
The Brühl palace dig on Plac Piłsudskiego (bruhl_dig, 2918 triangles) joins the sector's
landmark mesh, and the square's granite lawn edge adds 40 triangles to the masts.

2026-12-04, row 79: the fresh integrated bake measured s_-3_2 at 56 nodes, 40 pieces and
2127009 bytes (up from 54, 39 and 2025208). The campus sector packs the Elektrotechniki,
Fizyki and Nowa Kreślarnia replacement meshes, including their facade and night geometry.
2026-12-27, Krakowskie Przedmieście by Copernicus and the University (a cloud bake): s_-1_-2 3810578 -> 5399689 bytes
(+42 %), s_-2_-1 4006988 -> 4578373 (+14 %), s_-2_-2 3330387 -> 3688443 (+11 %), s_-2_-3 5037078 -> 5730017 (+14 %).
The street's palaces, tenements and campus houses are whole models in the sectors' landmark meshes in place of LoD2
walls with a window grid; one to five nodes and pieces more each, inside the slack.

2026-12-04: recorded s_-3_3 at 40 nodes (up from 36; pieces and bytes within the record). The low
walls (tools/object_types.py v7, PR #1302) class two of its lines S, a plaster wall at (-1274, 1728)
and a tram railing at (-1296, 1621): a wall the game can break is built as its own breakable body,
not inside the sector's static collider (city_barriers.gd SOFT_CLASSES). Measured by CI's prebuilt bake.

2026-12-04: the north-east area (PR #1319, docs/design/ne-corner.md) recorded: row -6 is new
(s_-3_-6 .. s_4_-6, 14-44 nodes, 0.15-0.78 MB) and row -5 goes from the empty cut corner (1-10
nodes) to full city (28-57 nodes, 0.37-2.0 MB); s_-4_-5 (+48 % bytes) and s_-4_-6 (+34 %) gain
the corner's part of their cells. A new sector has the same 14-15 MultiMeshInstance3D and 8
MeshInstance3D as the old row south of the seam (the GUGiK trees add instances to the per-sector
tree MultiMeshes, not nodes), so no sector draws more than an old one. Old sectors' bytes move by
a few KB (within the ratchet; not re-recorded).

2026-12-24 (joined map batch 2): recorded s_-1_1 at 4483250 bytes (up from 4022268, +11 %; 99 nodes and 82 pieces for
98 and 81): Plac Trzech Krzyży's rebuilt square, on top of Plac Konstytucji's in the same sector.

2026-12-24: recorded s_-6_-5 at 3285400 bytes (up from 2447810; 91 nodes and 74 pieces for 90 and 72,
within the record) and s_-6_-6 at 1156120 (up from 940179). Rondo Radosława as a reel place: the estate at
Dzika 6 (28036 triangles) and Burakowska 16 (24778) join the sectors' landmark meshes in place of
plain blocks, with the roundabout's 208 trees.

2026-12-06, rows 220, 221: recorded s_-1_-6 at 42 nodes (up from 38; pieces and bytes within the record).
The zoo's five pavilions (Słoniarnia, Ptaszarnia, Małpy człekokształtne, Akwarium, Willa Żabińskich) join the
sector as landmark sites, each a landmark mesh and a collision body (PR #1398). Measured by CI's prebuilt bake.

2026-12-05, the walls look switched on (barrier_look panels, F): every sector re-recorded from a
fresh cloud bake in the new default look (5314 -> 5552 nodes, 3720 -> 3897 pieces, 199.0 -> 200.4
MB). Of that, the panels look itself: against main's classic bake of the same commit (5424 nodes,
3769 pieces, 199.2 MB) +128 nodes and pieces, a sector's `Panels` MultiMesh (W4) and
its `Slogans` mesh where it has a painted slogan or banner (W9), +1.2 MB; the rest is main's drift
since the last record (main's own classic bake was within 10 % of it). Eight sectors went over
+10 % this way: six in nodes or pieces (s_-1_-4, s_-3_3, s_-4_-3, s_-5_-5, s_4_3, s_-7_-6: one or
two nodes each on small counts) and two in bytes only (s_-7_-4, s_3_3).

2026-12-05, the north-east buildings (PR #1385, 73 sites on Praga and Nowe Miasto): seven sectors
recorded in bytes only, their nodes and pieces within the record (no new draw calls): s_1_-6
779577 -> 1196622 (+53 %), s_1_-5 2019531 -> 2635263 (+30 %), s_2_-6 807955 -> 1018805 (+26 %),
s_2_-5 1670765 -> 2016371 (+21 %), s_3_-6 765921 -> 882936 (+15 %), s_3_-5 1449064 -> 1638158
(+13 %), s_-3_-5 1470397 -> 1651401 (+12 %). The new landmark and street-front meshes (Koneser,
Galeria Wileńska, the Sobór, the Praga tenements; the New Town churches and blocks in s_-3_-5)
join each sector's existing landmark mesh. Every site stays inside its check_mesh_quality budget.

2026-12-05, the street-fronts pipeline's Dobra pilot (PR #1394, 13 houses in Powiśle built whole by
`_mf_site`): s_0_-1 recorded in bytes only, 2202164 -> 2456989 (+12 %, CI's prebuilt bake), nodes
and pieces unchanged (the houses join the sector's landmark mesh: no new draw calls). Each house
is inside its check_fronts.gd budget.

2026-12-06, rows 230 and 231. Recorded increases from the fresh 120-sector panels bake.
The replacement facade meshes add bytes at Krucza (s_-1_0 and s_-1_1), Świętokrzyska
(s_-2_-1), the ministry (s_-3_2), Stawki (s_-5_-4 and s_-5_-5), Grójecka (s_-5_2)
and the Prosta return (s_-6_1). Spark B spans a sector seam. Its facade and replacement
perimeter add bytes, two nodes and one saved piece in s_-7_-1 (32 to 34 nodes, 23 to 24
pieces, 248111 to 265486 bytes). The existing record already covers the M1 sectors and
the other half of Spark B.

2026-12-06, rows 232, 233: recorded increases against main's fresh 120-sector panels bake.
The replacement geometry adds bytes at Kłopotowskiego (s_1_-4), Stawki (s_-6_-4),
Dobra (s_0_-2), Leszno (s_-6_-2 and s_-6_-1), Niepodległości (s_-3_2), Targowa (s_1_-6),
Raszyńska (s_-5_2), Słomińskiego (s_-4_-6), Nieporęcka (s_2_-5 and s_3_-5), and
Krucza (s_-1_1). The Monopol and ministry perimeters add scene nodes and saved pieces.
The local bake measured some sectors lighter than CI's does (a scoped bake of the north-east cells), so
those decreases are NOT recorded: main's numbers stay where they were (CI measured s_1_-6 at 48 nodes).
The record also includes the remaining measured byte increases of 1 to 80 bytes,
with identical node and piece counts in those sectors.

2026-12-06, rows 234, 235: recorded increases from the fresh 120-sector panels bake.
The new landmark surfaces and collision raise the measures near Karowa (s_-1_-3), Solec
(s_0_-1), the ministry (including the extra node in s_-2_1), Jasna (s_-2_-1), Okopowa
(s_-7_-4 and s_-7_-3) and Krucza (s_-1_2). At Kijowska (s_2_-4), the merged bake reads
2397652 bytes, so the record keeps 2399387 from row 234 and main's 69 nodes and 48 pieces.
The remaining increases include sectors where the preceding local bake also read heavier
than the checked-in record and small changes in the serialized sector resources. Every
increase is recorded across 40 sectors. Lighter measurements leave the prior record intact.

2026-12-06, rows 236 and 237: recorded increases in 28 sectors from the fresh 120-sector
panels bake. The replacement meshes add bytes around Dubois, Żelazna, Żurawia, Grzybowska,
Zamoyskiego, the riverside pavilion, Grochowska, Pańska and Nowowiejska. At the Grochowska
seam, s_3_-3 and s_4_-3 gain 27625 and 12823 bytes and s_4_-4 gains two nodes, one saved
piece and 94 bytes. The M36 pavilion's fence becomes hard in s_2_-1. The other increases
are from the serialized sector resources. Every metric retains main's higher value where
the local bake reads lighter.

2026-12-06, street fronts on Jagiellońska (12 Praga houses built whole by `_mf_site`): s_1_-4
recorded in bytes only, 2729293 -> 3088602 (+13 %, a fresh cloud bake of the branch on main),
nodes and pieces unchanged (no new draw calls). Each house is inside its check_fronts.gd budget.

2026-12-11, Pawilon Tańca reel surroundings (PR #1503): s_0_-2 recorded in bytes only,
3293185 -> 3710936 (+13 %, CI's prebuilt bake of the PR merged with main), nodes and pieces
unchanged (no new draw calls). Bella Wiślana's pavilion and deck, the viewing-point steps and
the five wk_back blocks join the sector's existing landmark meshes, each inside its
check_mesh_quality budget.

2026-12-11, Pawilon Tańca reel scene (#1526): s_0_-3 recorded in bytes only, 1173224 ->
1576475 (+34 %, a fresh cloud bake of the branch on main; main's own cloud bake was 1231209),
nodes 59 -> 57 and pieces 40 -> 39 (no new draw calls). Measured against main's bake, mesh by mesh:
the ground mesh carries it (36.6k -> 104k vertices, +370 KB), all along the Bella Wiślana quay
(x 60..240, z -1200..-1040): the six lower-quay SUNKEN rings (bella_quay_low_0..5, sub 5) draw
their whole boxes in 2 m sub-cells, and a 2 m walk on a diagonal fills a ~30 x 30 m box. The
Patton quay steps add ~7k (the steps' own ground). The building meshes got lighter (the two
barges gone). Kept on purpose: the lower quay walk is F's ask; shorter pieces would cut it.
Later the same day (v7, F: the real quay is one wall straight into the river) the lower quay
and its six rings are gone; nine river-floor rings (quay_water_0..8, sub 5, the drawn ground
riverward of Bella's wall and the Patton steps laid flat at river level) took their place.
A local bake measures s_0_-3 at 1662433 (+5.5 %, inside the ratchet, so not recorded), nodes
and pieces unchanged: the rings add ~78k ground vertices (187.6k -> 266.0k in a runtime build
of the sector with and without them), no draw calls.

2026-12-12, Old Town Christmas 2026 (PR #1537): s_-2_-4 recorded in bytes only,
3513671 -> 4358475 (+24 %, CI's prebuilt bake of the PR), nodes and pieces unchanged (no new
draw calls). The Rynek rink, canopy net, stalls and tree (rynek_swieta, 53k triangles) and the
Plac Zamkowy maze and legends (zamkowy_swieta, 11k) join the sector's landmark meshes, each
inside its check_mesh_quality budget.

2026-12-19, houses pilot (PR #1642): the wall-role pilot adds no pieces or nodes to any sector (the
flat-roof coping and chimneys and the courtyard windows join the building tiles' meshes). Its district
balcony relief was one MeshInstance3D per part (s_-2_1 measured 56 pieces, record 50) and cost +2 draw
calls even merged, so F dropped it (19 Dec) and the record stays at 50.

2026-12-13, empty ground lots and lawns (PR #1343): 18 sectors recorded in bytes only, +3.0 MB
in all (+11 to +18 % each; s_-3_-2 2115334 -> 2477749 and s_-3_3 780169 -> 918369 the largest),
nodes and pieces unchanged or fewer (no new draw calls). The car parks' asphalt lies on the
sector's ground grid and their bay lines join its existing marking mesh (tools/bake_lots.py),
so only vertices grow. Measured by a local prebuilt bake on the merged main.
Then the whole record re-taken with --record (fd32b2ac + this, map pack 3 installed; the first
local bake above had a stale LoD2 pack): the north-east sectors s_-3..3_-5/-6 grow 12-21 % in
bytes now that their car parks get bays (nodes and pieces as recorded), the rest as recorded.

2026-12-14, empty ground PR 2 (car-park aisles and turn-ins): re-taken with --record on a fresh
bake of the head (map pack 3): 240.4 MB (+1.5 MB), 6238 nodes and 4371 pieces (+1 each, a lot
whose bays now fill a sector's marking mesh). 7,721 painted bays in 259 lots (was ~2,800 in 107)
join the existing marking meshes.

2026-12-20, Kino Muranów surroundings (PR #1724): s_-4_-3 recorded in bytes only, 3111615 (up from 2706778,
+15 %; nodes 60 and pieces 42, one fewer each than the record, so no new draw calls). The ground piece
grew 0.65 -> 0.98 MB: the site's 13 floor rings (map_builder.gd SUNKEN km_*) draw the cinema forecourt,
both flights' feet and the fountain in the ground's 2 m (1 m at the fountain and the south pavilion) sub-cells
instead of the 10 m grid, which is what removes the 1.4 m mound over the doors. Loaded once with the sector;
one mesh in the existing ground piece, nothing is duplicated or baked twice.

2026-12-22, missing real buildings (PR #1900): s_-3_3 1047620 (Nowowiejska 37A, +10.6 % against a
fresh bake of main d9c77f9) and s_4_-5 525050 (Kawęczyńska 16A tram depot, +17.7 %) recorded in bytes
only; nodes and pieces equal main's bake in every sector, so no new draw calls. The two sites' walls,
windows and roofs join the sector's existing landmark meshes.

2026-12-23, Plac Powstańców Warszawy (PR #1939): s_-2_-1 4006988 (up from 3381031, +19 %) recorded in
bytes only; nodes and pieces equal main's bake. Fifteen houses with real fronts, the hotel, the bank,
the pergola and 54 trees join the sector's existing meshes: no new draw calls.
2026-12-23, Dworzec Wileński (PR #1938): s_1_-5 recorded in bytes only, 3169246 (up from 2832540, +12 %,
CI's own bake). Galeria Wileńska's west end in its real tiers, the block at Cyryla i Metodego 4 and the
metro's glass entrances join the sector's existing landmark and prop meshes, so no new nodes or pieces;
the view at the crossing went from 134 to 136 draw calls.

2026-12-27, the houses behind Aleje Jerozolimskie, Centralna to Marszałkowska (PR #2219): s_-2_1 recorded in bytes
only, 4247312 -> 5005584 (+18 %, CI's bake): sixty houses with windows, balconies and roofs of their own and six
office blocks in place of plain LoD2 walls. No new nodes or pieces. Joined with map batch 3 it bakes to 5149520.
The probe at four places counts at most one draw call more in each pass.

Usage:
  python3 -I tools/check_sector_weight.py              compare (exit 0 OK, 1 heavier/new, 2 no bake)
  python3 -I tools/check_sector_weight.py --record     write the bake's numbers as the new record
  python3 -I tools/check_sector_weight.py --selftest   each rule broken once on made-up numbers
  [--weights PATH] [--record-file PATH]                other files (tests)

Prints `check_sector_weight: OK` or `check_sector_weight: FAIL ...`, and a `counts:` line.

2026-12-24, Plac Zbawiciela's church and the houses on its south side rebuilt (PR #2040): s_-1_3 1831903
bytes (up from 1651779, +11 %) and, with the square's ground (PR #2068), 49 pieces (44). The houses' triangles go into the
sector's landmark mesh; the probe on the square counts 159 draw calls before and 161 after.

2026-12-24, Mokotowska 12, 14, 19, 21 and 23 rebuilt whole, with ten leafy trees (PR #2006): s_-1_2
3481684 bytes (up from 3021557, +15 %), 99 nodes and 81 pieces (96, 78). The houses' triangles go into
the sector's two landmark tiles; the probe on the street counts 126 draw calls before and 127 after.

2026-12-23: recorded s_-3_-4 at 2784096 bytes (up from 2395643, +16 %). Plac Krasińskich: the rebuilt
Uprising monument and the houses of Długa, Miodowa and Świętojerska join the sector's landmark mesh.

2026-12-23, Fabryka Norblina rebuilt whole (PR #1941): s_-5_0 2917603 bytes (up from 2566762, +14 %),
59 nodes and 43 pieces (58, 42). The two office blocks and the old works are 19747 triangles in the
sector's one landmark mesh; the probe on the crossing counts 137 draw calls before and after by day.

2026-12-24, the houses round the POLIN museum (PR #2038): s_-5_-4 3016918 bytes, 79 nodes and 66 pieces
(up from 2148181, 71, 58) and s_-4_-4 2492411 bytes, 75 nodes and 60 pieces (up from 1881026, 72, 57),
from a bake of the branch; main's own bake of the two is within 1 % of the old record, so all of it is the
thirty dressed houses and the museum. The added pieces are the 128 m tiles their walls now fill. The probe
beside the museum (-2150, -1700) counts 114 draw calls before and 116 after, 45 in the main pass both times.

2026-12-27, the houses round Plac Teatralny (PR #2224), bytes only: s_-2_-3 5630656 (from 5037078, +12 %) and
s_-3_-2 2930565 (from 2645609, +11 %). Most of it was in main already, unrecorded because it stayed under 10 %:
main at fd2b3aae bakes to 5424528 and 2820344. The houses add 3.8 % and 3.9 % to that: windows, doors and roofs
of their own in the sectors' landmark tiles (about 10k triangles more in s_-2_-3).

2027-01-02, map batch 5 (PR #2375), 25 figures in 17 sectors over the record by 10 to 23 %, nearly all own pieces: 7137
in the city (6764 on record, 7036 with the facades of #2371 alone). What is new is the kerbside cars and benches that
batch 3 had written empty: sectors that had no parked car or street bench now carry a batch of each, and the cars'
bodies. Seen from behind the car +0 to +3 draw calls (Hoza 132 to 135, Wilcza 133 to 132) and up to 20 % more
triangles on streets lined with cars; the phones' numbers are in the PR.
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEIGHTS = os.path.join(ROOT, "game", "map", "sectors", "weights.json")
RECORD = os.path.join(ROOT, "tools", "sector_weight.json")
KEYS = ("nodes", "pieces", "bytes")
GROWTH = 1.10
SHRINK = 0.90
SLACK = {"nodes": 2, "pieces": 2, "bytes": 65536}


def limit(key: str, recorded: int) -> int:
    """The most a recorded number may grow to before the check fails."""
    return max(int(recorded * GROWTH), recorded + SLACK[key])


def compare(now: dict, rec: dict) -> tuple[list[str], list[str]]:
    """(failures, notes) for the bake's numbers `now` against the record's sectors `rec`."""
    fails: list[str] = []
    notes: list[str] = []
    for name in sorted(now):
        if name not in rec:
            fails.append("%s is new (not in tools/sector_weight.json): record it with --record" % name)
            continue
        for k in KEYS:
            n = int(now[name].get(k, 0))
            r = int(rec[name].get(k, 0))
            if n > limit(k, r):
                fails.append("%s: %s %d, recorded %d (+%.0f %%, limit %d)" % (name, k, n, r, (n / r - 1) * 100 if r else 100, limit(k, r)))
            elif r > 0 and n < r * SHRINK:
                notes.append("%s: %s %d, recorded %d (%.0f %%): lighter, record it to tighten" % (name, k, n, r, (n / r - 1) * 100))
    for name in sorted(set(rec) - set(now)):
        notes.append("%s is recorded but the bake made no such sector (record to drop it)" % name)
    return fails, notes


def totals(w: dict) -> str:
    return "%d sectors, %d nodes, %d pieces, %.1f MB" % (len(w), sum(int(v["nodes"]) for v in w.values()),
            sum(int(v["pieces"]) for v in w.values()), sum(int(v["bytes"]) for v in w.values()) / 1048576.0)


def load(path: str) -> dict | None:
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def selftest() -> int:
    rec = {"s_0_0": {"nodes": 1000, "pieces": 100, "bytes": 4000000}, "s_0_1": {"nodes": 3, "pieces": 1, "bytes": 2000}}
    cases = [
        ("same", rec, 0, 0),
        ("within 10 %", {"s_0_0": {"nodes": 1090, "pieces": 109, "bytes": 4390000}, "s_0_1": rec["s_0_1"]}, 0, 0),
        ("fattened sector", {"s_0_0": {"nodes": 1200, "pieces": 100, "bytes": 4000000}, "s_0_1": rec["s_0_1"]}, 1, 0),
        ("fattened bytes", {"s_0_0": {"nodes": 1000, "pieces": 100, "bytes": 4500000}, "s_0_1": rec["s_0_1"]}, 1, 0),
        ("tiny sector, slack", {"s_0_0": rec["s_0_0"], "s_0_1": {"nodes": 5, "pieces": 3, "bytes": 9000}}, 0, 0),
        ("new sector", dict(rec, s_9_9={"nodes": 1, "pieces": 0, "bytes": 10}), 1, 0),
        ("lighter bytes", {"s_0_0": {"nodes": 1000, "pieces": 100, "bytes": 3500000}, "s_0_1": rec["s_0_1"]}, 0, 1),
        ("gone", {"s_0_0": rec["s_0_0"]}, 0, 1),
    ]
    bad = 0
    for name, now, want_fails, want_notes in cases:
        fails, notes = compare(now, rec)
        if len(fails) != want_fails or len(notes) != want_notes:
            print("check_sector_weight selftest: FAIL %s: %d failures, %d notes (want %d, %d)" % (name, len(fails), len(notes), want_fails, want_notes))
            bad += 1
    if bad:
        return 1
    print("check_sector_weight selftest: OK (%d cases)" % len(cases))
    return 0


def main(argv: list[str]) -> int:
    weights, record, mode = WEIGHTS, RECORD, "check"
    i = 0
    while i < len(argv):
        a = argv[i]
        if a in ("--record", "--selftest"):
            mode = a[2:]
        elif a in ("--weights", "--record-file") and i + 1 < len(argv):
            i += 1
            if a == "--weights":
                weights = argv[i]
            else:
                record = argv[i]
        else:
            print(__doc__)
            return 2
        i += 1
    if mode == "selftest":
        return selftest()
    now = load(weights)
    if not isinstance(now, dict) or not now:
        print("check_sector_weight: FAIL no %s: bake the prebuilt city first (tools/setup_map.sh)" % os.path.relpath(weights, ROOT))
        return 2
    if mode == "record":
        out = {"about": "Each prebuilt sector's weight (tools/check_sector_weight.py; nodes, own pieces, bytes on disk), "
                "from game/map/sectors/weights.json. A change that makes a sector heavier on purpose records it again.",
                "sectors": {k: {key: int(now[k][key]) for key in KEYS} for k in sorted(now)}}
        with open(record, "w", encoding="utf-8") as f:
            json.dump(out, f, indent="\t", sort_keys=False)
            f.write("\n")
        print("check_sector_weight: recorded %s" % totals(now))
        return 0
    data = load(record)
    if not isinstance(data, dict) or not isinstance(data.get("sectors"), dict):
        print("check_sector_weight: FAIL no record in %s (run --record)" % os.path.relpath(record, ROOT))
        return 1
    rec = data["sectors"]
    fails, notes = compare(now, rec)
    for n in notes:
        print("note: " + n)
    for f in fails:
        print("  " + f)
    print("check_sector_weight counts: now %s; recorded %s" % (totals(now), totals(rec)))
    if fails:
        print("check_sector_weight: FAIL %d over the record (+10 %%): %s" % (len(fails), fails[0]))
        return 1
    print("check_sector_weight: OK%s" % (" (%d lighter or gone: --record tightens it)" % len(notes) if notes else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

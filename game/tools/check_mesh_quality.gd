extends SceneTree
## Mesh quality of every hand-built landmark (loop 0.1 + 0.2 of the landmarks plan, 2026-10-31):
## each site is built alone through `landmarks.gd` (a stub map with flat ground, the same way
## `check_sites.gd` does it, from the committed `map/centrum.json` only, so it runs in CI) and
## its triangles are examined, the defects a judge looking at a shot misses:
##   - triangle BUDGET per site (every site that emits triangles must have one: a new site
##     without an entry fails, so detail never goes in without a limit);
##   - draw calls: every triangle carries a landmark material code (UV2.x >= 2), so a site is
##     part of the city's one building surface and adds no draw call of its own;
##   (the examination itself lives in tools/mesh_probe.gd, shared with check_places.gd)
##   - ZFIGHT: same-facing triangles on one plane (within 2 cm) that overlap by more than
##     0.01 m^2 flicker when the camera moves;
##   - DEGENERATE: zero-area triangles (< 1e-5 m^2) and BADNORMAL: triangles whose declared
##     normal disagrees with their geometry (|cos| < 0.5), which light wrongly;
##   - FLOAT: connected parts (welded to 5 cm) that touch neither the ground (y <= 0.2) nor the
##     box of a part that does (grown 10 cm): detail hanging in the air.
##     A site in ON_ROOF stands on a mapped roof: its lowest level counts as its ground.
## The defects that exist today are a ratchet in KNOWN (counts per site and kind): the check
## fails when a count goes ABOVE it, and says so when it went below (lower the number). New
## defects fail at once. Not checked (the art-director judges them): parts inside parts, T gaps.
## Prints a line per site, then `check_mesh_quality: OK` (exit 0) or the problems (exit 1).
##   godot --headless --path game --script res://tools/check_mesh_quality.gd [-- --site=KEY]
## `--part=I/N` judges every N-th site (sorted by key, I from 1) so CI can run the sites in N jobs
## (verify steps meshq1..meshq6). Part 1 runs the cabins and kit sampler, the last part runs
## the extra era sites, and each part checks its sites' signs and SUNKEN entries. Part 1
## also catches missing SUNKEN sites. With no `--part` the run does all of it.
## `--times` prints the seconds each site took (the slowest ten at the end) to find a slow one.
## `--era=YEAR` (with `--site=`) builds the reel's era sites (1930, 2030) for their check.
## `--site=KEY` judges that one site alone (budget, defects, signs; no sampler or SUNKEN checks): the
## builder's inner loop takes seconds instead of the whole run's minutes (Ufficio Primo pilot,
## 2026-11-26: 6.5 min in the cloud). The whole run stays the gate (verify step and CI).

## Sites run by a given part of `--part=I/N` instead of the round robin (the slowest, see `--times`).
const PINNED_PART := {"jarmark": 2}
const MapBuilderRef := preload("res://scripts/map_builder.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const MeshProbe := preload("res://tools/mesh_probe.gd")
const Fakes := preload("res://tools/fakes.gd")
const Kit := preload("res://scripts/facade_kit.gd")
const Florianska := preload("res://scripts/landmarks/florianska.gd")
const Profiles := Kit.GlassProfiles
const MAPPED_ROOF_SITES := ["grzybowska63", "platinum_a", "platinum_b", "jm", "m32", "pepeo_tower"]
const MAPPED_ROOF_TOLERANCE := 2.0
# The height survey gives these LoD2 roof peaks for the retained meshes.
const LOD2_ROOF_HEIGHTS := {"m32": 31.0, "pepeo_tower": 82.0}
const CURTAIN_PROFILES := {
	"grzybowska63": [Profiles.HILTON],
	"platinum_a": [Profiles.PLATINUM_A_RECESS],
	"platinum_b": [Profiles.PLATINUM_B_RECESS],
	"jm": [Profiles.JM_OFFICES, Profiles.JM_HOTEL],
	"spire": [Profiles.SPIRE_SHAFT], "jp2_21": [Profiles.UNIT], "jp2_13": [Profiles.UNIT], "rondo1": [Profiles.UNIT], "unit": [Profiles.UNIT], "skyliner": [Profiles.SKYLINER],
	"q22": [Profiles.Q22], "cosmopolitan": [Profiles.COSMOPOLITAN_SHAFT], "plater49": [Profiles.PLATER49],
	"kit_sampler": [Profiles.PLATER49],
	"varso": [Profiles.VARSO_SHAFT], "varso_place": [Profiles.VARSO_SHAFT, Profiles.VARSO_I_OFFICES, Profiles.VARSO_II_OFFICES],
	"lim": [Profiles.LIM_OFFICES], "spektrum": [Profiles.SPEKTRUM_FIN],
	"forest": [Profiles.FOREST_WINGS], "cedet": [Profiles.CEDET_UPPER],
	"tarasy": [Profiles.SKYLIGHT_BELT],
}
const Neon := preload("res://scripts/neon_signs.gd")
## Triangles a site may hold: measured on 2026-10-31 plus about 20 % (raise on purpose only).
const BUDGET := {
	"bar_a_boo": 3800,  # Triangular shell, glazed front and terrace.
	"ratusz_stops": 6500,  # Two long vaulted shelters and two flat Andersa roofs.
	# wola_karolkowa.gd
	"wk_grzybowska85": 9660,
	"wk_grzybowska85a": 7656,
	"wk_przyokopowa35": 3058,
	"wk_przyokopowa10": 1280,
	"wk_hrubieszowska6a": 459,
	"wk_hrubieszowska7": 1606,
	"wk_hrubieszowska9": 489,
	"kp_obozna": 5500,  # 2026-12-26: the two tile ridges, arcade and dressed square bays.
	"kp_sewerynow_tall": 2400,  # 2026-12-26: stepped party walls, roof pieces and plant.
	"zamoyski": 5700,  # 2026-12-26: sheet hips, skylights, portals and the flat south range.
	"kp_nowy_swiat_69": 2100,  # 2026-12-26: two dormer rows and dressed openings. Row total: 7800.
	"departament": 4500,  # 2026-12-26: four-storey stone grid, café frontage and comb roof plant.
	"traugutta_block": 1800,  # 2026-12-26: five rows of paired office bays and raised roof plant.
		# 2026-12-26: individual roof breaks and hero fronts from Trębacka to Miodowa.
		"wessel": 4500, "kp_saxe": 3500, "kp_heyna_row": 6000,
		# Frascati and Wiejska, from the pre-build site specs.
		"frascati_3": 2300, "frascati_4": 1900, "frascati_6": 1350,
		"frascati_8_10": 1900, "frascati_8_10a": 1400, "frascati_12": 2450,
		"frascati_14": 1250, "nullo_13": 1600, "konopnickiej_3": 1600,
		"konopnickiej_5": 2000, "wiejska_12": 1300, "wiejska_12a": 1950,
		"wiejska_14": 2200, "sejm_fr_front_wing": 1250, "wiejska_10": 2850,
		"frascati_gate_north": 330, "frascati_gate_south": 330, "willa_pniewskiego": 2400,
	"m1": 3000, "m2": 2700, "m3": 2280, "m4": 2800, "m5": 2850,  # Row 230 spec budgets
	"m6": 2650, "m8": 2800, "m9": 1980, "m10": 2930,  # Row 231 spec budgets.
	"m11": 1900, "m12": 1300, "m13": 1900, "m14": 1600, "m15": 1600,  # Row 232 pre-build budgets
	"m16": 1800, "m17": 1450, "m18": 750, "m19": 1650, "m20": 4700,  # Row 233 spec budgets.
	"m21": 750, "m22": 2800, "m23": 2400, "m24": 16500, "m25": 1700,  # Row 234 spec budgets
	"m26": 1275, "m28": 1150, "m29": 900, "m30": 1375,  # Row 235 spec budgets
	"m31": 2500, "m32": 2250, "m33": 3000, "m34": 2200, "m35": 1500,  # Row 236 spec budgets.
	"m37": 1750, "m38": 800, "m39": 2950, "m40": 2550,  # Row 237 spec budgets.
	"swedecenter": 2300, "collegium_anatomicum": 3000, "park_avenue": 2200,  # Row 206
	"astoria": 3000, "centrum_jasna": 2000, "hotel_mazowiecki": 1325,  # Row 207
	"motel_one": 2500, "holiday_inn": 2450, "wise_point": 2200, "life_building": 2300,  # Row 208
	"wk_blocks_a": 15200, "wk_blocks_b": 15300, "bulwar_plac": 8500, "wk_back_a": 1160, "wk_back_b": 3480, "wk_back_c": 1500, "wk_back_d": 780, "wk_back_e": 2900,  # Wybrzeże blocks: blocks_a re-measured 3416 with the roof plant (2026-12-11), +20 %
	"lilpopow_warecka": 2075, "rezydencja_warecka": 1800, "arkada": 1480,  # Row 209 spec budgets
	"biurowiec_sklepienie": 1450, "prokuratura_praga": 1250, "kamienica_rozyckiego": 1250,
	"helvetia": 2650, "zus_senatorska": 2650, "mbpr": 3000,  # Row 210, Phase 1 spec budgets.
	"resort": 2200,  # Bielańska 1 modernist bar pavilion (docs/landmarks/specs/resort.md).
	"ibis_stare_miasto": 2650,  # Row 211, pre-build facade budget.
	"warsaw_towers": 1825, "dworzec_gdanski": 6234,  # Warszawa Gdańska L3, 5195 + 20%
	"palac_lubomirskich": 2950, "kamienica_krasinskich": 3000,  # Row 214 spec budgets
	"concept_tower": 2775, "kolmex_prime": 2700,  # Row 215 spec budgets
	"mpwik": 1450,  # Row 218, budget set in the Phase 1 spec.
	"dom_dziennikarza": 1400, "allegro": 3000, "katakumby": 800,  # Row 219 spec budgets
	"fort_legionow": 1050, "zoo_sloniarnia": 1050, "zoo_ptaszarnia": 900,
	"zoo_malpy": 820, "zoo_akwarium": 450, "zoo_zabinscy": 450,  # Row 220 pre-build specs
	"gis": 1525, "poczta_praga": 1750, "urzad_marszalkowski": 2475,  # Row 221 spec budgets
	"arte_praga": 2700, "burke": 400, "medyczna": 950,
	"pomnik_reagana": 240,
	"pomnik_dmowskiego": 280,
	"pomnik_roweckiego": 190,
	"pomnik_paderewskiego": 290,
	"pomnik_korfantego": 420,
	"pomnik_daszynskiego": 280,
	"pomnik_kosciuszki": 740,
	"pomnik_solidarnosci": 320,
	"memorial_wolnego_slowa": 170,
	"plac_zamkowy_north": 5000,
	"zaglebie_row": 4800,
	"femina_corner": 7600,
	"femina_crossing": 18000,
	"nowolipie17b": 2250,
	"kamienica_muranow": 2600,
	"pasaz_muranow": 1250,
	"plywalnia_foka": 570,
	"impan": 2000,
	"wydzial_pedagogiczny": 2100,
	"biblioteka_publiczna_sc": 2050,
	"neofilologii": 1900,
	"socjologii": 950,
	"centrum_informatyczne_uw": 1320,
	"bruhl_dig": 3000,  # 2026-12-03: the June 2026 archaeology of Pałac Brühla (Codex, measured 2995)
	"palac_saski": 8000,  # 2026-12-03 reel era 1930/2030 only (--era=): the Saxon Palace whole (measured 7852)
	"poniatowski_1930": 2500,  # 2026-12-03 reel era 1930 only (--era=): equestrian bronze and granite pedestal
	"palac_bruhla": 6000,  # 2026-12-03 reel era only: Pałac Brühla (measured 3510)
	"krolewska_1930": 3000,  # 2026-12-03 reel era only: pre-war Królewska houses and Kronenberg (measured 2728)
	"plac_north_1930": 3000,  # 2026-12-03 reel era only: pre-war north edge (measured 2010)
	"ratuszowa_10": 1350, "ratuszowa_12_14": 2000, "targowa_west_83": 3000, "targowa_west_81": 2900,
	"jagiellonska_lyceum": 2900,
	"jagiellonska_tenements_west": 3750,
	"jagiellonska_tenements_east": 3800,
	"jagiellonska_plebania": 1800,
	"cyryla_metodego_4": 2000,
	"jagiellonska_praga_i": 4150,
	"bialostocka_west": 3250,
	"bialostocka_school": 2100,
	"stalowa_north": 3400, "stalowa_south_west": 1875, "stalowa_south_east": 3775, "listopada_east": 2400, "konopacka_west": 2350, "konopacka_east": 2375,  # N18 street frontages
	"bonifraterska_10": 1780, "bonifraterska_13": 2825, "bonifraterska_15": 2600,
	"bonifraterska_10b": 2240, "bonifraterska_16": 2180, "konwiktorska_4": 2980, "konwiktorska_7": 2360, "konwiktorska_9": 1760,
	"wilenska_north_targowa": 3650, "wilenska_north_inzynierska": 3275, "wilenska_north_zaokopowa": 3350, "wilenska_north_konopacka": 5050, "wilenska_north_srodkowa": 3275, "wilenska_south_west": 2450, "wilenska_south_east": 5000, "inzynierska_west_wilenska": 4125, "inzynierska_west_listopada": 2850, "inzynierska_east_wilenska": 725, "inzynierska_east_listopada": 3050,  # N15 street frontages
	"nik": 5000,
	"scena_relax": 600,
	"smolna_36": 1250,
	"smolna_34": 1740,
	"smolna_32": 1880,
	"smolna_30": 3000,
	"smolna_20": 1300,
	"smolna_18": 1700,
	"smolna_16": 2250,
	"smolna_14": 2420,
	"smolna_12": 1250,
	"smolna_10": 3000,  # 2026-12-22: every flat window with its curtains, the corner shop and its lettering (docs/landmarks/specs/smolna_10.md)
	"szczygla_slab": 2800,  # 2026-12-22 (docs/landmarks/specs/szczygla_slab.md)
	"foksal_10": 2600,  # 2026-12-22 (docs/landmarks/specs/foksal_10.md)
	"foksal_city": 3000,  # 2026-12-22 (docs/landmarks/specs/foksal_city.md)
	"smolna_10a": 1500,  # 2026-12-22 (docs/landmarks/specs/smolna_10a.md)
	"okolnik_9": 1500,  # 2026-12-22 (docs/landmarks/specs/okolnik_9.md)
	"okolnik_9a": 1500,  # 2026-12-22 (docs/landmarks/specs/okolnik_9a.md)
	"szczygla_8": 1800,  # 2026-12-22 (docs/landmarks/specs/szczygla_8.md)
	"kopernika_6": 2600,  # 2026-12-22 (docs/landmarks/specs/kopernika_6.md)
	"the_nest": 5700,  # 2026-12-25, was 5000: the mirrored street in its glass and the lit shops (docs/landmarks/specs/the_nest.md)
	"mokotowska_12": 6000,  # 2026-12-23 (docs/landmarks/specs/mokotowska_12.md)
	"mokotowska_14": 8000,  # 2026-12-23 (docs/landmarks/specs/mokotowska_14.md)
	"mokotowska_19": 9800,  # 2026-12-23 (docs/landmarks/specs/mokotowska_19.md)
	"mokotowska_21": 3500,  # 2026-12-23 (docs/landmarks/specs/mokotowska_21.md)
	"mokotowska_23": 2500,  # 2026-12-23 (docs/landmarks/specs/mokotowska_23.md)
	"kopernika_8": 4600,  # 2026-12-22 (docs/landmarks/specs/kopernika_8.md)
	"smolna23": 4250,
	"smolna38": 2700,
	# 2026-12-25: Al. Jerozolimskie 47-63 and 83, whole houses from the 3D view and photos (measured)
	"jerozolimskie_83": 1700,
	"jerozolimskie_61": 6730, "jerozolimskie_59": 2540, "jerozolimskie57": 3760, "jerozolimskie_55": 5070,
	"jerozolimskie_53": 5560,  # Surveyed avenue fronts, 2027-01-02.
	"jerozolimskie_49": 4710, "jerozolimskie_47": 5860,
	"tides": 8000,
	"ujazdowskie47": 3000,
	"krasinski_ogrod": 900,
	"lawrynowicz": 8000,
	"szpitalna5": 8000,
	"teatr_narodowy": 6000,  # L3: named theatre with three street fronts and its own roof and court
	"adwentysci": 500,  # 2026-11-15: the Adventist church on Foksal 8 (gate, balconies, band; the mass is LoD2's)
	"elzbietanki": 400,  # 2026-11-15: the Elizabethan sisters behind Piekarska (the rounded end; the mass is LoD2's)
	"szarytki": 300,  # 2026-11-15: the Sisters of Charity's turret (the mass is LoD2's)
	"gigantami": 8200,  # 2026-12-23: rebuilt from Street View for the night reel: two different giants, the blocks, three balconies, the pavement (docs/landmarks/specs/gigantami.md)
	"filtry": 7600,  # phase-one precinct massing, including all eight lawn caps and their vent rows
	"level26_club": 6900,  # 2026-11-22: rebuilt from F's photos: the terrace round the drum, railing, lanterns, deck chairs, birches, DJ truss, bar (measured 5753)
	"church_alberta": 950,  # 2026-11-14: the whole classicist frontage on Plac Teatralny, portico and two wings, from photos (measured 818)
	"church_antoniego": 3400,  # 2026-12-10: L3 refit of St Anthony block (church, turret, chapel, flat-roofed gate pavilions, cloisters, links)
	"church_augustyn": 1900,  # 2026-11-14: the whole brick basilica and its 70 m tower, checked against photos (measured 1759)
	"church_siostry_milosierdzia_zytnia": 1200,  # 2026-11-15: the Sisters of Our Lady of Mercy's house on Żytnia from photos and LoD2 (measured 874)
	"church_kaplica_hoza": 300,  # 2026-11-15: the yard chapel behind Hoża 55 from LoD2, provisional (measured 142)
	"church_kaplica_lucka": 300,  # 2026-11-15: the yard chapel behind Łucka from LoD2, provisional (measured 112)
	"church_kaplica_florianska": 400,  # 2026-11-15: the octagonal chapel by St Florian's from photos (measured 184)
	"church_zytnia_dom_zakonny_tyl": 1500,  # 2026-11-15: the range behind the convent on Żytnia from LoD2, provisional (measured 1299)
	"church_zytnia_dom_zakonny": 900,  # 2026-11-15: the convent range on Żytnia's south side by Wolność from photos and LoD2 (measured 582)
	"church_zwycieska_klasztor": 1200,  # 2026-11-15: the monastery block beside Our Lady of Victory from LoD2, provisional (measured 850)
	"church_klopotowskiego_18": 1500,  # 2026-11-15: the church house with the window of life on Kłopotowskiego from photos and LoD2 (measured 1288)
	"church_plebania_florian": 1500,  # 2026-11-15: St Florian's presbytery on Floriańska from photos and LoD2 (measured 1352)
	"church_sluzki_dom_generalny": 1200,  # 2026-11-15: the Servants of Jesus' generalate from photos and LoD2 (measured 798)
	"church_uczennice_boskiego_mistrza": 1400,  # 2026-11-15: the Sister Disciples' convent from photos and LoD2 (measured 1179)
	"church_plebania_augustyn": 500,  # 2026-11-15: St Augustine's presbytery from LoD2 (measured 311)
	"church_plebania_katedra_polowa": 600,  # 2026-11-15: the Field Cathedral's presbytery from photos and LoD2 (measured 537)
	"church_reformaci_klasztor": 2000,  # 2026-12-10: L2 refit of Reformati friary quadrangle (4 wings, Court 49, hooded windows, portals)
	"church_wizytki_klasztor": 1400,  # 2026-12-17: sill bands and ridge chimneys added to the LoD2 convent (was 900, 2026-11-15)
	"church_sala_faustyny": 250,  # 2026-11-14: the St Faustina hall in Ochota (measured 182)
	"church_franciszkanki_piwna": 1100,  # 2026-11-14: the Franciscan Sisters' house on Piwna (measured 969)
	"church_kapucyni_klasztor": 2900,
	"church_misjonarze_radna": 600,  # 2026-11-14: the Missionaries' house on Radna (measured 514)
	"church_barbara": 220,  # 2026-11-14: St Barbara's brick chapel (measured 162)
	"church_baptysci": 200,  # 2026-11-14: the Baptists' box on Waliców (measured 146)
	"church_chrystusa_krola": 880,  # 2026-11-14: Christ the King and its chapel (measured 768)
	"church_pallotyni": 840,  # 2026-11-14: the Pallottines' modernist house (measured 726)
	"church_rodziny_maryi": 720,  # 2026-11-14: the sisters' long house, its middle block and annex (measured 622)
	"church_dominikanie": 600,  # 2026-11-14: the Dominican priory's wings round the cloister (measured 492)
	"church_bazylianie": 3350,
	"church_cerkiew": 1650,
	"church_czestochowska": 620,  # 2026-11-14: the modernist A-frame church and its pylons from photos (measured 551)
	"church_duch": 3300,  # 2026-11-14: the whole Holy Spirit church and both towers from photos (measured 3010)
	"church_dzieciatka": 1800,  # 2026-11-14: the whole brick Child Jesus church from photos (measured 1594)
	"church_jacek": 2800,  # 2026-11-14: the whole St Hyacinth church from photos (measured 2550)
	"church_jerozolimska": 1050,  # 2026-11-14: the whole brick church, its portico and the bell tower next door, from photos (measured 921)
	"church_kapucyni": 2600,
	"church_karol": 1850,  # 2026-11-14: the whole classicist church on Chłodna, two west towers and the apse, from photos (measured 1693)
	"church_katedra_polowa": 3200,  # 2026-11-14: the whole Field Cathedral from photos (measured 2917)
	"church_miloserdzie": 640,  # 2026-11-14: the whole Divine Mercy church and its bell tower from photos (measured 560)
	"church_narodzenia": 1450,  # 2026-11-14: the whole Baroque church and its clock turret from photos (measured 1305)
	"church_niepokalanego": 720,  # 2026-11-14: the whole Res Sacra Miser church from photos (measured 644)
	"church_nozykow": 2900,  # 2026-11-14: the whole Nożyk Synagogue from photos (measured 2625)
	"church_piotr_pawel": 1650,  # 2026-11-26: 3D Tiles rework: pitched transept and wings, drum balustrade, fuller dome (was 1300)
	"church_reformowany": 8000,  # L3, crossed open spire and lantern over the street gable
	"church_sw_marcin": 2400,  # 2026-11-14: the whole St Martin church and its tower from photos (measured 2043)
	"church_trojca_praga": 1600,  # 2026-12-22: 520 to 1600, the parish house (Solec 61) joins the church: 469 church less ~35 stand-ins, ~1,050 house, a tenth margin (docs/landmarks/specs/solec.md)
	"church_zielonoswiatkowy": 1000,  # 2026-11-14: the whole modernist Pentecostal hall from photos (measured 919)
	"church_zwycieska": 950,
	"jezuici": 3800,  # 2026-11-13: the whole Jesuit church replaces LoD2 (nave, roofs, front, aisle, tower, turret)
	"plac3krzyzy_crosses": 520,
	"nepomuk": 1100,
	"aleksander": 3300,  # 2026-11-13 photo rebuild: podium, upper drum windows, Corinthian porticoes; 2026-12-22 the forecourt blocks and planters (about 500)
	"barbakan": 4600,  # 2026-12-26: the open court, the lean-to ring and four towers (measured 4368)
	"piano_house": 1860,  # 2026-12-26 rebuilt from the view from the air: loggias, planted roof, plant
	"cube_house": 550,  # 2026-12-26 dark balcony stacks, brick-red roof head
	"hortus": 2600,  # 2026-12-26 stone grid, roof terraces and plant from the view from the air
	"moderna": 230,  # 2026-12-26 the frame half, loggias and penthouse
	"pomnik_powstania": 4600,  # 2026-12-23 rebuilt from the 3D view: terrace, slabs, ten fighters, wreaths, the planted bed
	"dluga_19": 3700,  # 2026-12-23 (docs/landmarks/specs/dluga_19.md)
	"dluga_22": 2700,  # 2026-12-23 (docs/landmarks/specs/dluga_22.md)
	"dluga_red_row": 4600,  # 2026-12-23 (docs/landmarks/specs/dluga_red_row.md)
	"komora_celna": 3600,  # 2026-12-23 (docs/landmarks/specs/komora_celna.md)
	"miodowa_23": 4000,  # 2026-12-23 (docs/landmarks/specs/miodowa_23.md)
	"miodowa_26": 2600,  # 2026-12-23 (docs/landmarks/specs/miodowa_26.md)
	"schillera_4": 3700,  # 2026-12-23 (docs/landmarks/specs/schillera_4.md)
	"swietojerska_9": 4700,  # 2026-12-23 (docs/landmarks/specs/swietojerska_9.md)
	"krasinski": 1810,
	"sad_najwyzszy": 8000,
	"canaletta_sw": 3000, "canaletta_se": 3000, "canaletta_n": 3000,  # 41 m towers, eight balcony stacks each (docs/landmarks/specs/canaletta_*.md)
	"senatorska_corner": 3000, "canaletta_pavilion": 700,
	"moliera2": 3000,
	"trebacka4": 3000,
	"kozia_yard": 2000,
	"trebacka_biuro": 1500,
	"moliera_yard": 1000,
	"wierzbowa_ratusz": 4000,
	"fredry6": 4000,
	"niecala_blok": 2500,
	"ratusz_biuro": 1200,
	"niecala_wieza": 3000,
	"moliera8": 3000,
	"niecala_park": 3000,
	"niecala_szkola": 900,
	"ostrogski": 870,
	"brama_uw": 4000,  # 2026-11-15: rebuilt from F's photos, banded pilasters, iron gates, lamps, flags
	"uruski": 5000,  # 2026-11-15: Pałac Uruskich's street front and the risalit over the gate, from F's photos (4342 built)
	"uw_poseminaryjny": 12500,  # 2026-12-26: walls and roof are rows of krakowskie_rows.gd now
	"uw_szkola_glowna": 9500,  # 2026-12-26: walls and roof are rows of krakowskie_rows.gd now
	"uw_porektorski": 10500,  # 2026-12-26: walls and roof are rows of krakowskie_rows.gd now
	"uw_pomuzealny": 9600,  # 2026-12-26: walls and roof are rows of krakowskie_rows.gd now
	"uw_audytoryjny": 9500,  # 2026-12-26: walls and roof are rows of krakowskie_rows.gd now
	"uw_mineralogiczny": 6000,
	"uw_jezyki": 1700,  # 2026-12-26: walls and roof are rows of krakowskie_rows.gd now
	"uw_roch": 5900,  # 2026-12-26: rebuilt whole from rows, was a skin at 5800
	"stara_buw": 7200,  # 2026-12-26: fronts all round, the body and flat roof are a row of krakowskie_rows.gd now
	"auditorium_maximum": 2750,  # 2026-11-29 from 3D Tiles, the whole building (white classical front, four-column portico, raised hall roof, wings): 2304 tris; L2 plan in docs/landmarks/specs/auditorium_maximum.md
	"dom_schichta": 8100,  # Dom Schichta, three wings and roof terraces (docs/landmarks/specs/dom_schichta.md)
	"karowa_yard": 4200,  # 2026-12-22: the convent work yard, six white ranges, shed, wood piles
	"uw_skarpa": 7000,  # 2026-11-15: the escarpment's brick wall, piers, graffiti, railing
	"uw_straz": 900,  # 2026-11-15: the guards' kiosk
	"uw_kampus": 1500,  # 2026-11-15: bollards and chains, flagpoles
	"bristol": 10500,  # 2026-12-26 v5: the Krakowskie ground floor, 900 triangles, could not be seen before; v4 of 2026-12-22 models all four sides, the court, the lift block and the low machine wing (L3 hero, spec docs/landmarks/specs/bristol.md section 8)
	"polonia": 1700,
	"ujazdowski": 7600,  # 2026-12-24: rebuilt from the 3D view: hooded windows on six fronts, 22 barrel dormers, bell caps
	"ujazdowski_lab": 1500,
	"polskie_radio": 3000,
	"dom_poselski": 5000,
	"stary_dom_poselski": 7000,
	"rembielinskiego": 2800,
	"willa_raua": 2000,
	"dziewulskich": 1600,
	"pod_karczochem": 2800,
	"ambasada_wegier": 2800,
	"leszczynskich": 2800,
	"szelechowa": 2800,
	"wielopolskich": 2400,
	"ministerstwo_sprawiedliwosci": 5000,
	"witos": 700,
	"pomnik_ak": 1300,
	"kancelaria_senatu": 4500,
	"wolf_nullo": 3000,
	"karskich": 4500,
	"lindelfelda": 5500,
	"sobieski": 1500,
	"aleje42": 11900,  # 2026-12-25 the way to Tajny klient: a 160 m block with 25 real loggias, attic, shops and the roof hoarding
	"krucza51": 6400,  # 2026-12-25 two open tiers of columns on two streets, the attic and the pub
	"bracka16": 3800,  # 2026-12-25 the corner office with the openwork globe and letter boxes
	"aleje30_32": 2750,  # 2026-12-25 the brown brick pair with the milk bar
	"aleje21_33": 13400,  # 2026-12-25 seven houses in one row, 185 m: balconies, no. 27's columns and arches, attics, shops
	"aleje11_19": 9500,  # 2026-12-25 105 m: 48 balconies, five roof studios, canopy, posters
	"vitkac": 2950,  # 2026-12-25 +360 the plant all over its roof (the game looks down on it); 2026-11-21 teaser 4 (F's photo): rounded granite corners, glass ribbons, shop glass and mullions, the glass top storey and its bar terrace: 2403 tris
	"jablkowscy": 1450,
	"sheraton": 2400,
	"bgk": 2700,
	"ufficio_primo": 4400,  # 2026-11-26: the whole stone cube, doors, bronze guardians; L2 exception: the roof (dome, 71 bubbles, roof lights) is its identity from the camera
	"foksal": 3000,
	"mlotek": 8000,
	"jamnik": 10500,   # 2026-12-14: one slab 506 m long, two-layer windows to hold its sector weight; docs/landmarks/specs/jamnik.md
	"kozia9": 7000,
	"karowa18a": 3900,  # 2026-12-23: every window set back over its own sill, corner windows that share one post, dishes, aerials, vents, flower boxes: 3809 tris
	"karowa_20": 3000,
	"karowa_14_16": 3000,
	"nowogrodzka31": 3200,
	"marszalkowska99": 5000,
	"cparking": 6500,
	"hotel_kasztel": 330,
	"hotel_canaletto": 330,
	"hotel_starowka": 330,
	"karmelici": 3000,
	"kordegarda": 1750,  # 2026-11-27 v2 whole gallery (Codex): 1,350 measured, ~1.3x room
	"mdm": 19300,  # 2026-12-23 (spec mdm.md section 7): 16,073 measured. Twenty-two blocks seen from above in a reel: roof windows and flues, two standing arcades, yard walls (8000 before)
	"piekna_44": 3080,  # 2026-12-23 (docs/landmarks/specs/piekna_44.md), measured 2562
	"piekna_46": 1170,  # 2026-12-23 (docs/landmarks/specs/piekna_46.md), measured 970
	"willa_struvego": 1280,  # 2026-12-23 (docs/landmarks/specs/willa_struvego.md), measured 1064
	"mokotowska_25": 1150,  # 2026-12-23 (docs/landmarks/specs/mokotowska_25.md), measured 954
	"mokotowska_13": 2000,  # 2026-12-24 (docs/landmarks/specs/mokotowska_13.md)
	"mokotowska_15": 2000,  # 2026-12-24 (docs/landmarks/specs/mokotowska_15.md)
	"mokotowska_15a": 1300,  # 2026-12-24 (docs/landmarks/specs/mokotowska_15a.md)
	"jaworzynska_4": 60, "wyzwolenia_14a": 140, "wyzwolenia_16": 80,  # 2026-12-24: only the flues on their measured roofs
	"koszykowa_35": 320,  # 2026-12-23: only the flues and dormers on its measured roof (landmarks/mdm_houses.gd)
	"mokotowska_29a": 240,  # the same
	"mdm_wyzwolenia": 3000,  # 2026-12-18 MDM Aleja Wyzwolenia (Osiedle Latawiec) pass B, docs/landmarks/specs/mdm_wyzwolenia.md.
	"mickiewicz": 1150,
	"potocki": 6500,
	"prus": 250,
	"wyszynski": 300,
	"arkadia": 30000,
	"blekitny": 4200,  # 2026-12-15 L3 ground-level remodel (docs/landmarks/specs/blekitny.md): white colonnade, 2.5-storey portals, gridded vault ends, base cafés/shops + existing shaft/roof/masts
	"bridge": 700,
	"grzybowska77": 2000,
	"buw": 14800,  # 2026-12-11 the corner rebuilt from F's Street View photos (concrete walls with framed windows and ivy, open steel-mesh dome, stone portal with steps, planters, two more umbrella tables): 14057 tris; 2026-12-11 v4 pins: east-lawn planting and paths (shrubs, clipped bushes, small trees), low ivy by the rotunda (12639 tris); 2026-12-11 Wybrzeże front: louvred shaft towers, copper frames, ivy, eave (12209 tris); 2026-12-11 Boskajola enlarged (F: nine umbrella tables, Lipowa strip and the Wybrzeże corner): 11499 tris; 2026-12-10 north-west roof planting (shrub clumps and small trees, F, the Pawilon reel): 10495 -> 11087 tris; 2026-11-29 3D Tiles refit (ribbed hall vaults, upper and lower gardens, the Collegium Iuridicum IV villa kept): 10495 tris; pass 5 was 10391
	"dziennikarstwa": 1650,
	"artes_liberales": 1350,
	"central": 340,
	"centralna": 3000,  # 2026-12-25: the folded roof and six stair roofs (2752)
	"chalubinskiego8": 1520,
	"cosmopolitan": 420,  # 2026-11-08 photo rebuild (F)
	"plac_grzybowski": 1500,  # 2026-11-08 photo build (F): 1429 tris, the cascade field is 48 blocks
	"prozna_furniture": 851,  # The existing bollards and planters along Próżna.
	"kossakowski": 3000,  # L2 street front, two hipped pavilions, gateway and the Pijalnia front, spec budget.
	"nowy_swiat15": 2500,  # L3 roof, two street fronts and the open west passage, spec budget.
	"aleje28": 3000,  # L2 footprint, stepped roof and two dressed public fronts, spec budget.
	"ns4a": 1200,  # 2026-11-26 Nowy Świat 4A from F's night photo: lobby, copper fascia, glass with lit fins, flag band, top storey, roof box, flag: 1097 tris, +0 draw calls
	"dom_partii": 14300,  # 2026-11-21 teaser 4 (F): café guests and dogs at the tables, then the courtyard by the bar (deckchairs, a stage, crowds): 13593 tris; earlier: 2026-11-12 rebuilt whole from F's photos: 5202 tris; 2026-11-19 the arcade, terrace, cafés and tables: 7225 tris, +0 draw calls
	"eon41": 2600,  # 2026-12-22 remeasured: real windows in rows, the corner block, curve, stair tower
	"asp37": 2600,  # 2026-12-22 rebuilt from the 3D view: street bar, zinc box, studio range, columned head
	"wk43": 1050,  # 2026-12-22 the stone cube at Tamka
	"deski": 3100,
	"plaza_przystan": 1850,
	"rynek": 600,  # 2026-12-23: the paving and its bands only, measured 477 (the 58 parasols went)
	"rynek_barssa": 9600,  # 2026-12-23 (docs/landmarks/specs/rynek_houses.md): 13 houses, measured 9158
	# 2026-12-24 (docs/landmarks/specs/zamkowy_houses.md): the houses round Plac Zamkowy, one row a house.
	"mariensztat_rynek": 12400,  # 12 rows, measured 11836
	"mariensztat_ulica": 15600,  # 15 rows, measured 13177
	"mariensztat_dobra": 9000,  # 8 rows, measured 8549
	"bednarska_gora": 13000,  # 10 rows, measured 12499
	"bednarska_dol": 12200,  # 15 rows, measured 11885
	"furmanska": 11900,  # 8 rows, measured 11188
	"kanonia_polnoc": 3230,  # 6 houses, measured 3076
	"kanonia_wschod": 3150,  # 5 houses, measured 2996
	"jezuicka": 6170,  # 7 houses including the long range, measured 5870
	"brzozowa_skarpa": 5130,  # 8 houses in 10 rows, measured 4883
	"brzozowa_ogrody": 5740,  # 7 houses, measured 5464
	# Podwale, Kapitulna and Senatorska, including the courtyard wings.
	"podwale_polnoc": 4060,  # 4 houses, measured 3863
	"podwale_srodek": 5170,  # 5 houses, measured 4923
	"podwale_dziedziniec": 5370,  # 4 houses, measured 5110
	"kapitulna": 5540,  # 8 houses, measured 5268
	"senatorska_rog": 5540,  # 5 houses, measured 5268
	"uw_oficyny": 1600,  # 2026-12-26
	"not_dom_technika": 7700,  # 2026-12-26: Dom Technika with its hall
	"traugutta_west": 13200,  # 2026-12-26: a whole block, 230 m of street fronts and the yard
	"czackiego_biura": 8900,  # 2026-12-26: three office houses
	"seminarium": 11500,  # 2026-12-26: 13 ranges round the garden court, 70 dormers
	"res_sacra_miser": 8000,  # 2026-12-26: 9 ranges round the court and the church's twin front
	"kp_bednarska_2": 1800,  # 2026-12-26
	"kp_row_north": 6000,  # 2026-12-26: 4 street houses and 4 yard ranges
	"kp_row_south": 7900,  # 2026-12-26: 5 street houses and 7 yard wings
	"zamkowy_pierzeja": 5100,  # 7 houses, measured 4840
	"krakowskie_57_67": 13800,  # 17 houses and 3 links, measured 13286
	"krakowskie_45_55": 7900,  # 8 houses and a link, measured 7587
	"kozia_long": 3000,  # one house of 17 bays, measured 2837
	"muzeum_karykatury": 650,  # measured 596
	# Measured Dunaj, Nowomiejska, Krzywe Koło and Rycerska rows.
	"dunaj_waski": 4860,  # measured 4628
	"dunaj_szeroki": 6870,  # measured 6539
	"nowomiejska_zachod": 5340,  # measured 5086
	"nowomiejska_wschod": 4380,  # measured 4165
	"krzywe_kolo": 8850,  # measured 8426
	"rycerska": 5740,  # measured 5464
	# Piwna and Świętojańska, measured rows and attached wings.
	"piwna_zapiecek": 8780,  # measured 8361
	"piwna_dunaj": 9490,  # measured 9033
	"piwna_kosciol": 6700,  # measured 6379
	"swietojanska_zachod": 6500,  # measured 6186
	"swietojanska_zaulek": 8540,  # measured 8130
	"swietojanska_jezuici": 1300,  # measured 1238
	"rynek_dekerta": 7000,  # 2026-12-23 (docs/landmarks/specs/rynek_houses.md): 8 houses, measured 6644
	"rynek_kollataj": 8300,  # 2026-12-23 (docs/landmarks/specs/rynek_houses.md): 10 houses, measured 7924
	"rynek_zakrzewski": 5200,  # 2026-12-23 (docs/landmarks/specs/rynek_houses.md): 7 houses, measured 4958
	"syrenka": 480,
	"syrenka_powisle": 2300,  # 2026-12-23: the kneeling figure, a rough stone wall with three arches, two sett slopes (spec syrenka_powisle.md)
	"dworzec_wodny": 310,
	"dtc": 52000,  # Sawa: two sales floors, glazed arcade, crown and street furniture.
	"europejski": 9900,  # 2026-12-11 courtyard refit from 3D Tiles (glazed skylight ridges + steel grid, facade-kit courtyard windows, glazed roof storey, east pavilion, roof HVAC; L3 exception in spec)
	"flaga": 300,  # 2026-12-23 the braced mast on its V base (284 tris; 170 was a bare pole)
	"forest": 8100,  # 2026-11-15: the real green roof (lawns, wavy corten beds, railing, pavilions, tent), measured 6739 (was 4260)
	"gpy": 2800,  # 2026-12-24: real plant floors and the roof's plant, 2500 measured; RD-3 (2026-11-06): the wings' decks, trees and tables
	"gpxz": 14000,  # Generation Park X and Z: stone-grid towers, pavement rows and garage
	"europejski_fronts": 3450,  # Wronia 31 and three white street fronts, with lower balconies
	"gaulle": 880,
	"rondo": 10307,  # 2026-12-02: Empik square kerbs, beds and paving; measured
	"sunken": 5600,  # 2026-11-05: the Patelnia and the Rotunda's stair: walls, railings, treads, two barrels
	"metro_tubes": 1500,  # 2026-11-09: Metro Centrum's two barrels by the Palace park: ribs, pink walls, escalators
	"metro_pavilion": 800,  # 2026-11-19: Metro Centrum's big glass pavilion by the Palace park: 14 ribs, glazing bars, fan end
	"defilad_ramp": 1500,  # 2026-11-09: the Plac Defilad car park ramp: two pink walls, 22 ribbed strips
	"underpass": 3000,  # 2026-11-06: the Emilii Plater underpass: five entrances, parapets, treads, two canopies
	"gbc": 6204,  # 5170 measured + 20%
	"grob": 340,
	"grzybowska63": 2150,
	"gwardii": 5450,
	"hub_b": 1100,  # 2026-12-24: the roof's plant, 913 measured; RD-4: parapet, roof plant, podium skylight; 2026-11-19 the glass crown and the street-front boards
	"hub_c": 870,  # 2026-12-24: the roof's plant, 725 measured; RD-4: parapet, roof plant; 2026-11-19 the glass crown and the HUB board
	"towarowa25a": 5200, "towarowa25": 1500,  # 2026-12-26 (docs/landmarks/specs/towarowa25.md)
	"proximo1": 2100, "proximo2": 2200, "wronia31": 1500, "kaskada_biuro": 900, "jp2_13": 300,  # 2026-12-24 (docs/landmarks/specs/proximo.md, wronia31.md)
	"ilmet": 3000,  # 2026-12-21 L2 photo rebuild (docs/landmarks/specs/ilmet.md)
	"intraco": 3000,  # 2026-11-28 Intraco (Stawki 2): mirror-glass slab shaft with end notches, crown, 2-storey green podium
	"jp2_21": 740,  # 2026-12-24: the flared glass tube and the roof's plant, 616 measured
	"kopernik": 3200,  # 2026-11-29 refit from 3D Tiles (roof garden, planetarium drum, halls): 2588 tris measured; the spec plan (facade_budget) was 2868; was 1720
	"legia": 2000,  # 2026-11-28 3D Tiles rebuild (budget set from the plan before the build): folded-plate roof ~300, upper wall ~150, podium and north shops ~120, main stand front ~520, columns, banners and stair blocks ~350, bowl and pitch ~150
	"polonia_trybuna": 700,
	"lim": 5700,  # podium from F's photos (2026-11-06) + the tower from 25 photos (2026-11-15): 2087 measured
	"loretka": 1120,
	"lucka": 1350,  # 2026-11-06: rebuilt from F's photos (white stepped block, INTERBRUK board, masts); 2026-12-22 + the garden podium, stone annexe, bowed front, terrace (spec lucka_hall.md: 683 towers + about 645 hall)
	"prosta28": 1480,  # 2026-11-06: X-braced base, stepped tree terraces, stone stack, annex (1400); 2026-12-22: the glass gate block on Prosta (spec prosta28_piece.md): 1347 measured, 1089 before
	"prosta32": 3300,  # 2026-11-06: the diamond lattice, ~480 members of six triangles
	"marszalkowska94": 1050,  # rebuilt from F's photos (2026-11-07): 402 -> 490 tris; the rondo front (F, 2026-12-01): 951
	"mariensztat": 8000,
	"mennica": 3000,
	"mirowska": 4800,  # rebuilt 2026-12-24 with gwardii and the four rows below, docs/landmarks/specs/mirowska.md, mirow_market.md, mirow_slabs.md
	"mirow_market": 4050, "mirow_stalls": 2850, "marszalkowska_111a": 6400, "graniczna_4": 6400, "jpii_32": 1250,
	# 2026-12-26: all ministry wings, two giant orders and five dressed storeys on the street fronts.
	"mf": 9500,
	"poczta": 710,
	"bez_kantow": 8000,  # 2026-11-15 Dom bez Kantów and Królewska 2 rebuilt whole from F's photos and the orthophoto: the ring, arcades, panes, cornices (measured 6679)
	"politechnika": 950,  # 2026-11-15 front from F's photos: the columned middle on Plac Politechniki, attic and figures, stairs, lamp pillars
	"gmach_chemii": 7500,  # 2026-11-28 Gmach Chemii PW on Noakowskiego: wings round courtyard, rusticated base, risalits, arched windows, hipped roofs
	"pw_elektrotechniki": 2400,
	"pw_fizyki": 2800,
	"nowa_kreslarnia": 2550,
	"pw_mechaniki": 1550,
	"pw_lotniczy": 1625,
	"pw_nowy_lotniczy": 1250,
	"pw_aerodynamiki": 1300,
	"itc": 5500,  # 2026-11-28 Instytut Techniki Cieplnej PW on Nowowiejska: 6-storey front, portal, canopies, flat back wings, courtyard industrial hall with parallel skylight strips (3D Tiles)
	"pasta": 6600,  # Recessed bays, corner turrets, loggia, stair tower and Kotwica
	"msn": 956,  # 796 measured + 20% for the framed openings, separate skylight banks and roof plant
	# 2026-12-23 the whole works from F's photos, the 3D view and LoD2 heights (measured 19779): the two
	# office blocks (finned floors, copper strips, terraces and crowns, ~12400), the row of old lane
	# houses with their own roofs, the machine hall's lantern, the rolling hall, the food hall, the
	# corner house and two pergolas. It is a whole street block, 150 x 120 m, that the lane runs through.
	"norblin": 20300,
	# Browary + the Central Garden's gravel path, café clearings and the sedum roofs (2026-11-02).
	"browary": 3900,   # 2026-11-03: paved main path and clearing edges (look check)
	"koszyki": 1900,
	"torwar": 2700,  # 2026-12-24: the whole arena in one site (it stood over a street block of its own, about 500 more): hall, vault, annexes, cooling plant, portico
	"legia_tennis": 2300, "uk_embassy": 1150,
	"torwar2": 1150,
	"ibis_styles": 1900,
	"ibis_budget": 2200,
	"sad_okregowy": 7000,
	"nbp": 1900,  # 2026-12-22 the saw-tooth roof (26 ribbed rooflights) and the glass end on Warecka added; 2026-11-16 from photos, the whole branch: the folded panel bands, the glass ground floor, the steps, the white wall with the eagle and NBP, the stair slot, planters
	"nbp_centrala": 6200,  # 2026-12-22 480 court windows as pairs of leaves with sills in place of black skin squares, the west roof's plant: 5972 tris; 2026-11-29 from 3D Tiles, the whole head office (high U and crosswing, two courts, stone north front, glazed hall, Warecka link): 2984 tris; L2 plan in docs/landmarks/specs/nbp_centrala.md
	"mostowski": 7000,  # the palace, portico and three open courts
	"radisson_coll": 2800,  # Row 43 facade plan, Grzybowska 24.
	"atelier": 2950,  # Row 43 facade plan, Bagno 2/6.
	"hotel_saski": 7200,  # whole hotel, courtyard, dormers, north stepped apron, Otto Pizzieri terrace and evening lights
	"palac_blekitny": 5600,  # 2026-12-10 L3 spec budget: five copper-roofed wings, portico, library pavilion, courtyard basin and fence
	"muzeum_niepodleglosci": 5000,
	"muzeum_etnograficzne": 4400,
	"powszechny": 6000,
	"city_gate": 3500,
	"meridian": 3500,
	"oxygen": 3500,
	"crown_square": 4000,
	"crown_tower": 4000,
	"crown_point": 4000,
	"wola_center": 5500,
	"ethos": 3000,  # L2 plan in docs/landmarks/specs/ethos.md
	"nautilus": 2500,  # L2 plan in docs/landmarks/specs/nautilus.md
	"sienna_center": 3000,
	"min_aktywow": 3000,
	"min_funduszy": 4400,
	"cyfryzacja": 3000,  # Row 45 L2 cap in docs/landmarks/specs/min_cyfryzacji.md.
	"klif": 2900,
	"feniks": 2250,
	"jer85": 2650,
	"jer87": 2650,
	"jer91": 2900,
	"kemal": 2700,
	"prosta_office": 3000,
	"zegar": 1650,
	"jana_bozego": 1250,
	"benona": 1050,
	"sanepid": 1550,
	"koneser_works": 4650,
	"kai": 1375,
	"komuna_warszawa": 1400,
	"muzeum_zoologii": 1220,
	"pod_strzelcem": 2980,
	"instytut_pileckiego": 1300,
	"moxy_city": 2125,
	# wola_okopowa.gd: measured headless mesh plus 20 percent, rounded up.
	"wo_chlodna64": 3578,
	"wo_grzybowska": 1770,
	"wo_ogrodowa": 3420,
	"wo_unia": 1250,
	"ibis_styles_city": 1550,
	"tyszkiewicz_potocki": 1950,
	"grodzicki": 2000,
	"boduen": 2400,
	"rostkowski": 3000,
	"prima_court": 1375,
	"krongold": 2850,
	"przezdziecki": 1500,
	"bibl_krasinskich": 1200,
	"bbn": 600,
	"pth_higieniczne": 3750,
	"solec_residence": 2850,
	"gfk_polonia": 2500,
	"pod_gryfami": 1900,
	"indigo": 1950,
	"brzozowski": 1450,
	"branicki_ns": 2930,
	"metropoint": 2200,
	"pauza_ochota": 2450,
	"polityka_bldg": 1600,
	"znp": 2150,
	"carpathia": 1500,
	"bfg": 1900,
	"dsp": 2100,
	"stygmatow": 1400,
	"palac_sapiehow": 2250,
	"pwpw": 5650,
	"rez_symfonia": 2900,
	"symfonia": 1300,
	"stacja_dializ": 1450,
	"pracownia_sztuk": 740,
	"usc_praga": 1290,
	"kazimierz_sakramentki": 1600,  # L2 cap in docs/landmarks/specs/kazimierz_sakramentki.md.
	"nawiedzenia_nmp": 1050,  # L2 cap in docs/landmarks/specs/nawiedzenia_nmp.md.
	"sobor_magdaleny": 6000,  # L3 cap in docs/landmarks/specs/sobor_magdaleny.md (gold refit 2026-12-19, fix round 1: 5857 measured).
	"targowa74": 10400,  # L2 exception (four bars, a spine, a portico, the garden railing): 9946 measured 2026-12-19 fix round 1, docs/landmarks/specs/targowa74.md
	"galeria_wilenska": 7500,  # L3: 319 m station and mall, its west end full detail (docs/landmarks/specs/galeria_wilenska.md)
	"dobra55": 8000,  # L2 exception (170 x 49 m university complex, 4 courtyards, docs/landmarks/specs/dobra55.md)
	"nowowiejska": 5500,  # L2 exception (86 x 83 m XIV LO Staszic school & 2021-23 Internat complex, docs/landmarks/specs/nowowiejska.md)
	"kaw": 6000,  # L2 exception (161 x 75 m tram depot hall, 4 mansard pavilions, 28 portals, 33 skylights, docs/landmarks/specs/kaw.md)
	"pwt": 2600,  # L2 cap in docs/landmarks/specs/pwt.md (Pracownia Przewrotu Kopernikańskiego, Wybrzeże Kościuszkowskie 18)
	# bazylika_nsj (1,950 tris when built) has no budget here yet: its church stands east of the
	# map edge (x 2426 > 2182), so the site finds nothing until the map grows east (2026-12-05).
	"zoo_brama": 560,
	"desa_unicum": 600,
	"vizja_park": 1900,
	"intraco_prime": 1750,
	"rez_foksal": 2700,
	"restaura_gorskiego": 3000,
	"mokotowska_square": 3000,
	"stratos": 1900,
	"norway_house": 2200,
	"rpo": 1400,
	"radziwillowa": 1350,
	"sad_rejonowy_ogrodowa": 1450,
	"nobu_hotel": 2550,
	"sww": 1200,
	"teppera_duckerta": 2175,
	"villa_bogoria": 2300,
	"bagienski": 2075,
	"tvp_powstancow": 2400,
	"nsa": 3900,
	"pw_elektroniki": 2990,
	"itb": 1580,
	"szkola_biznesu": 1400,
	"kancelaria_wum": 775,
	"klinika_dermatologiczna": 2200,
	"stolowka_pw": 770,
	"bazar_polna": 640,
	"polna_corner": 2850,
	"ambasada_wloch": 1925,
	"brain_embassy": 1875,
	"dom_technika": 2075,
	"nowa_dziekanka": 1300,
	"dziekanka": 1150,
	"departament_mecenatu": 1300,
	"bialy_palacyk": 1375,
	"rezydencja_orlowicza": 2700,
	"urzad_telekom": 2800,
	"cst": 2450,
	"dom_katolicki_roma": 2650,
	"pasaz_saski": 2650,
	"saski_park": 2700,
	"grzybowska_park": 2800,
	"min_nauki": 3000,
	"kiersnowska": 2750,
	"wsa": 1550,
	"hoserow": 5910,
	"wcc": 2100,
	"architektura": 2800,
	"inz_srodowiska": 2400,
	"krakowiacy": 1450,
	"dom_oficerski": 1800,
	"breslauer": 1400,
	"zabkowska_north_targowa": 2550, "zabkowska_north_brzeska": 1650, "zabkowska_south_targowa": 2000, "zabkowska_south_brzeska": 2750,
	"targowa_east": 6500,
	"zabkowska_east_north": 3000, "zabkowska_east_south_brzeska": 2100, "zabkowska_east_south_middle": 2500, "zabkowska_east_south_markowska": 2800,
	"brzeska_west_north": 3500, "brzeska_west_south": 5300, "brzeska_east_north": 3700, "brzeska_east_south": 4300,
	"kaweczynska_west_south": 2000,
	"kaweczynska_west_north": 2975,
	"kaweczynska_12": 825,
	"kaweczynska_depot_front": 2150,
	"kaweczynska_east_south": 2275,
	"kaweczynska_music_school": 950,
	"kaweczynska_east_north": 1075,
	"radzyminska_corner": 2425,
	"radzyminska_east_folwarczna": 2125,
	"radzyminska_wolominska": 1950,
	"radzyminska_east_north": 2825,
	"radzyminska_west_north": 2950,
	"ncs": 800,
	"padel_blonia": 1550,  # 2026-12-11 L2 spec budget: gabled membrane hall, 18 bays (58 m), legs, roof seams, doors, east fence, north sign
	"nar_wybrzeze": 2520,
	"nar_toalety": 209,
	"nar_pawilon": 426,
	"nar_wentylatornia": 725,
	"nar_brama": 504,
	"wschodnia_podm": 780,
	"atrium2": 3000,
	"mlt_west": 2400,
	"pereca": 3000,
	"v_tower": 4300,
	"dom_chlopa": 3000,  # 2026-11-16 from photos, over its street block: the wavy roof edge on every street front, GROMADKA, the HOTEL corner sign, KASYNO TRAF
	"batalion_kilinski": 1100,  # 2026-11-16 from photos: the tilted granite slab, the white step and four stelae, the white blocks, five flower bowls
	"powstancow_ramp": 1500,  # 2026-11-16: Plac Powstańców Warszawy's car park ramp: the concrete walls, 22 strips of setts
	"zyletkowiec": 2300,  # 2026-11-16 from photos (T15), over its street block: a white fin and a granite-grey pier on every bay of the street fronts, the dark overhanging roof lid
	"elektrownia": 9700,  # 2026-11-13: the whole complex (hall, halls, passage, office, old wing, gardens): 1634 -> ~6850
	"rotunda_dynasy": 1400,
	"mpw": 5429,
	"metropolitan": 8000,
	"metropolsign": 320,  # 2026-11-10: Hotel Metropol rebuilt whole from F's photos (255 measured)
	"muzeum": 7600,  # L3 roof and court refit, including the lit roof letters.
	"palace": 37661,   # Roofs, porticoes and dressed bays: 31,384 measured, plus 20%.
	"pawilony": 2100,
	"plater49": 2951,  # 2459 measured + 20% for the stepped podium, clad void and roof plant.
	"platinum_a": 1800,
	"platinum_b": 1800,
	"poniatowski": 12790,  # Four river groups, including their stairs. Measured triangles plus 20%, rounded up.
	"prezydencki": 10000,  # 2026-12-22 court slabs, dome pavilion, links, garden gallery (same material, +0 draw calls)
	"q22": 720,  # 2026-11-08 photo rebuild (top-50 T02): 607 tris
	"rondo1": 2200,  # 2026-12-24: the roof's plant and the west block's louvres, 1956 measured; 2026-11-08 photo rebuild (top-50 T03)
	"rotunda": 2799,  # 2026-12-02: plaza floor and bands; measured
	"skyliner": 1050,  # 2026-12-24: the roof's plant, 893 measured; 2026-11-19: the KANTOR and SUSHI boards toward the Rondo
	"skysawa": 440,  # 2026-12-24: the roof's plant, 368 measured
	"powstancow_blue": 100,
	"slabs": 4797,   # 2026-12-26: 3997 for loggia stacks, balcony runs and roof silhouettes, +20 %.
	"zelazna": 18000,  # 2026-12-14 photo rebuild of 11 slabs (spec zelazna.md exception: ~1,500 tris/block, +0 draw calls)
	"pokorna2": 5000,
	"slominskiego7": 7406,  # 6171 measured + 20%
	"slominskiego5": 7925,  # 6604 measured + 20%
	"roma_office": 5000, "nowogrodzka_urzad": 5000, "nowogrodzka_palac": 5000,
	"marsz136": 3240,  # 2026-12-31: framed shop bays, built signs and pavement detail (+20%).
	"marsz138": 6500,  # Two porticos, the theatre marquee and shops at the first left turn.
	"marsz140": 11399,  # Round 2 frontage: 10,857 measured, with up to 5% headroom.
	"wolf_marszalkowska": 5000, "pko_marszalkowska": 5000,  # Aleje offices, 2026-12-26
	"poznanska_office": 2600,  # 2027-01-02: measured with the roof storeys + 20%
	"marszalkowska_87": 6000, "marszalkowska_85": 6000, "wspolna_47": 4500,
	"swieto30": 5600,  # Pavilion, totem and street frontage (first_route.gd)
	"pko_branch": 4000,  # 2026-12-31, was 900: the street-level refit; 2026-12-24 refit: piers, office floors, curved top floor, roof plant; 2026-11-09 photo rebuild (F): 162 tris (granite slab, glass bays, wings, courtyard)
	"dekalog_estate": 18000,
	"inflancka_pools": 1409,  # 1174 measured + 20%
	"spektrum": 3900,  # 2026-11-13 rebuild from F's photos (3567 tris): fin, podium, crown screens, the rooftop club THE WJU and its lounge; +0 draw calls
	"spire": 12900,  # Tower, two wings and plaza, including the garage approach and revolving portals
	"tr": 6500,  # 2026-11-15 rebuild from F's 13 photos: concrete shell with red formwork and rebar, two lattice cranes, flags, yard
	"nozyce": 700,  # the gold scissors on their granite plinth (F's photo, 2026-11-15)
	"jarmark": 192000,  # 2026-11-22 the official-map rebuild with the object kit (jarmark_kit.gd: shutters, plank grooves, bulbs on every chalet, Santa's Workshop, the castle stage), 190,815 tris, still one mesh, +0 draw calls; the iPhone bench near the Palace is owed before TestFlight. Before: 2026-11-20 the finished Jarmark Warszawski 2026 (F, for the trailer), 69,003 tris: over 200 stalls, the LED tree, the 38 m tower carousel, the Venetian carousel, bulb strings over every aisle; an exception to the L3 cap, a whole 160 by 90 m market in one site, +0 draw calls (one mesh)
	"obeliski": 1900,  # the two 1955 granite obelisks by the Palace, 27 m, with the key band and garlands, and the air shaft: 1,294 (F, 2026-12-26)
	"tower_white": 3800,  # 3615 on 2026-12-24 with roof names and floor ledges and roof plant; 2026-12-22: 1009 for the two white towers (2026-12-02, measured) + about 1,030 for the glass block, passage shop and street cafe between the north tower and Poczta Glowna (spec sw27.md, L2) + a tenth of the new part
	"tower75": 2450,  # 2026-12-02: rebuilt with its two sisters (Eastern Wall); measured
	"unique": 7000,
	"the_form": 4200,  # Pańska 97 (docs/landmarks/specs/the-form.md): 9-floor rounded glass office ring with court and stepped terraces
	"cepelia": 1980,  # 2026-12-02: the reopened pavilion (ribbed band, glass storey, square floor); measured
	"tapczan": 4700,  # 2026-11-24 THE TAPCZAN pub on Sienkiewicza 4 (F's photos): street level, carved panels, sign, pallet terrace, 7 tables, 28 chairs, 2 umbrellas, planters
	"sienkiewicza4": 5300,  # 2026-11-24 the Art Nouveau tenement on Sienkiewicza 4 (F's photos): bows, friezes, canopy, windows, rear range
	"harczyk": 6800,  # 2026-11-24 Kamienica Harczyka: chamfered corner, mansard with dormers, balconies, three fronts
	"sienkiewicza3": 3200,  # 2026-11-24 the 1950s arcade block opposite: piers, arcade, balustrade, passage
	"pijana": 2200,  # 2026-11-08 PIJANA CZEREŚNIA kiosk (F): 1806 tris (octagon, drum, painted windows, deck rail, string lights)
	"zodiak": 1467,  # 2026-12-26: 1222 with the rooflight row and pale upstand, +20 %.
	"cmarsz": 5500,  # 2026-12-31, was 2500: the open arcade and shop line; 2249 on 2026-12-24 with the roof plant
	"aleje2": 3350,
	"aleje4": 2150,  # L2 pre-build allowance for the documented Smolna 11 ground-floor refit.
	"aleje4a": 1600,
	"sowa": 2300,  # L3 glass pavilion, west annex and link
	"jerozolimskie6": 1700,  # L2 white end block
	"brama": 100,  # equator and equator2 build only their signs on their street blocks (TOWERS on_block, 2026-11-26): no budget
	"wiecha": 7500,  # Round 3 fits the ribbon's panes and mullions into the wall.
	"niecala7": 13000,  # 2026-11-26 Rezydencja Opera, Niecała 7 (F): the whole block on its mapped outline, stacked round balconies, pergola; +0 draw calls. 8000 → 11500 the same day: F asked for the balconies of the photos F sent (dish bowls, posts, hoops, a stack on every arc edge), 10930 tris; 13000 for the ivy and the geranium boxes (F, 12478 tris)
	"warsztat_mirka": 10800,  # 2026-12-22 (was 4200): rebuilt on Emilii Plater (F), measured 9,013: the car tower with 17 cars, the drive-in bay, the hall with three lifts, the lot
	"rynek_swieta": 58000,  # 2026-12-12 the Rynek at Christmas 2026: rink, light net from two masts (hoops, sleeves) to gold-poled light trees with a bulb festoon, 24 stalls, light trees, 4 arches, folk-baubled tree, angel; measured 53,043 tris; +0 draw calls (one mesh)
	"zamkowy_swieta": 13000,  # 2026-12-11 Plac Zamkowy's legends 2026: WARSZAWA letters, maze + golden fish, Golden Duck, Wars i Sawa frame, book, swan sleigh; 12 Dec the maze rebuilt from F's photo (~80 framed panels, lattice egg); ~11,300 tris
	"wiecha_swieta": 27000,  # 2026-11-22 Pasaż Wiecha at Christmas (F's photos): 22 shooting stars on the masts, the gingerbread tunnel, the neon fir, bauble benches, two photo frames, LED curtains, 26,230 tris; +0 draw calls (one mesh)
	"orly": 1600,
	"hotel_warszawa": 5200,  # 2026-12-27 the ground floor for a close camera (porch, open door, niches, sorted ashlar, tubs), 4,855, same mesh; 2026-12-23 light that fades up every rib: 3,710; 2026-12-22 stepped fins and sorted slabs on the stone sides, the glass court and the barrel roof behind: 3018 tris
	"warecka_hotel": 700, "karowa_corner_pavilions": 2500, "klopotowskiego_2": 2600, "okrzei_1a": 2500, "powstancow_pergola": 1700, "powstancow_pavilion": 1500, "swietokrzyska14": 3600,
	# wola_przyokopowa.gd: measured triangles plus 20%, rounded up.
	"wp_2756": 5396, "wp_6161": 4493, "wp_6162": 6580,
	"wp_2747": 4740, "wp_2749": 4740, "wp_2753": 4740, "wp_3120": 4323,
	"wp_4380_4381": 3552, "wp_3139_3140": 1020, "wp_3118": 570,
	"wp_12045": 4880, "wp_9679": 2854, "wp_4377": 396,
	"cedet": 2300,
	"polin": 2400,
	# Krakowskie Przedmieście and Plac Piłsudskiego from photos (2026-11-02)
	"czapski": 4500,  # 2026-12-26: four metal helms, dormers and dressed court and garden fronts
	"asp_south": 3000,  # 2026-12-26: Traugutta and court facades, skylights and low entrance link
	"asp_north": 3000,  # 2026-12-26: court facades, studio roof and low entrance link
	"kp_misjonarze_dom": 3500,  # 2026-12-26: joined sheet hips, street arcade and court window rows
	"kazimierzowski": 2200,  # 2026-11-15: + the garden front, its gable and the howitzer (F's photos)
	"smolensk": 120,
	"pilsudski": 160,
	"kaczynski": 100,
	"plac_maszty": 520,
	"plac_centralny": 700,  # 2026-11-10 the field draped on the ground (no walls)
	"trybuna": 900,  # 2026-11-08 the tribune from F's photos: 751 tris
	"plac_centralny_lamps": 3500,  # 2026-11-15: the five-globe candelabras on granite columns (F's forecourt photo)
	"getto": 900,
	"nike": 200,
	"slowacki": 320,
	"starzynski": 150,
	"maly_powstaniec": 520,
	"kilinski": 200,
	"umschlagplatz": 250,
	"pomnik_wschod": 1280,
	"ochota": 1450,
	"powisle": 10800,   # 9000 measured with the hall's night interior, doors and platform lamps (2026-12-22) +20 %
	"kruczk_towers": 6600,   # the viaduct's gate over Kruczkowskiego: 4 white houses with ball parapets, arched kit windows, the café terrace, bollards (2026-12-11, 6072; one surface, no new draw call)
	"nordic_park": 3000,
	"powisle_towers": 8000,   # the viaduct's Powiśle gate towers, arcade, open gallery, end pavilion and kiosk (2026-12-22, spec powisle_towers.md, 7963)
	"barka_wieczor": 1820,
	"barka_biala": 1400,
	# "barka_marina": 2240: BARGE_GONE since 2026-12-11 (not in F's 2026 aerial); its budget comes back with it.
	"barka_rzeczna": 3600,  # build 20 M5, two hulls (3402 measured)
	"barka_kaskada": 1880,
	"houseboats": 1080,
	"bulwary_pawilony": 9500,  # capped at the site's hard limit
	"bulwary_bary": 3516,  # 2930 measured + 20%
	"bulwary_pomosty": 1450,
	"bulwary_basen": 700,
	"bulwar_kopernik": 7000, "statki_powisle": 7000,
	"bulwar_stone_a": 9000, "bulwar_stone_b": 9000,  # Stone boulevard, two quays and planted seats
	"bulwar_solec": 8000, "barki_solec": 6000,
	"bulwar_syrenka": 5600,  # 2026-12-23 (spec bulwar_syrenka.md): 400 m of seat rows, river wall and railing, plaza, tent barge
	"bulwar_syrenka_bary": 3000,  # four cabins, decks, parasols, bulbs
	"schodki_wisla": 3600,  # 2026-11-19: the seating band, ~195 m (L2): ten rows, the walking stairs, boards, coping, lamps, quay
	"punkt_widokowy": 4390,  # 2026-12-11 (spec punkt_widokowy.md): four seat flights, the landing and its stair, paving bands, planter garden, masts, sail lamps, rust poles, boulders, LED dots (3058 measured); then the Patton quay steps (two bands of nine rows, walkway, quay, two walking stairs, end walls): 3657 measured, +20 %
	"pawilon_512": 2600,  # 2026-12-18 L2 spec budget (docs/landmarks/specs/pawilon_512.md): 83.4 m banded rammed-earth wall, 10 glass door slots + roller shutter, flush NW concrete end with 512 and signage, 14-tread timber flight, grassed roof with skylight parapet and vent benches, concrete walkway and SE ramp trench walls
	# The boulevards, phase C (2026-11-19, specs pawilon_tanca.md, zachodni_brzezek.md, barki_bary.md).
	"pawilon_tanca": 4300,  # the white MUZEUM pavilion, bold line murals on 60-70 % of each wall, solid 3D letters on a steel frame, Palomka's terrace (Phase D, 2026-11-19; 3532 measured); Palomka refit from F's photos + scattered leżaki, 2026-12-10: 3800 measured
	"bella_italia": 2950,  # 2026-12-10 (spec bella_italia.md): the dark timber pavilion, glazed river front, pergola, sand deck with eight parasols (2458 measured, +20 %)
	"zachodni_brzezek": 2500,  # the grey ground floor, white letters, glass rail, the deck with palms (2016 measured)
	# "barka_nowa_falka": 3700 (3060 measured): BBC_GONE since 2026-12-11 (the Bella deck read as a barge); back with it.
	"barka_zanurzenie": 950,
	"barka_wirek": 700,
	"barka_kalmar": 1800,
	"barka_barkas": 950,
	"plyta_desantu": 1900,  # the three beach bars and the dock (1516 measured)
	"marina": 5200,
	"port_majami": 4200,
	"port_wtw": 1400,
	"port_halls": 900,
	"port_boatyard": 1800,
	"port_basin": 3650,
	"monkey_love": 2400,
	"stadion_pkp": 1900,
	"wschodnia": 7000,
	"srodmiescie": 3000,  # East-side names, larger timetable cases and a second poster on each hall.
	"lussi": 135,
	"wkd_srodmiescie": 460,
	"wkd_ochota": 650,  # the stair has up to 40 steps on the real ground (6 on the flat stub)
	"stadium": 19480,  # 16234 + 20% for the quilted roof, aisles, concourse and heavy signs (2026-12-26)
	"swieto": 1050,  # 2026-12-22 the real pylon astride the road and 48 stays in two planes, two footway shelters (measured 912)
	"ateneum": 5200,  # 2026-11-21 the whole Ateneum block from F's photos: L of two wings, rounded colonnaded corner, bays, attic, ATENEUM sign (measured 4973: up from 800 for the first single-wing version on purpose, the whole block is two wings and a corner)
	"lipowa1a": 900,  # 2026-11-21 copper storeys, loggias on Lipowa, solid copper end, roof terrace (from the BUW thread's version, F: "i like")
	"kladka": 8000,  # 2026-11-20 Kładka Abakanowicz from F's photos: 451 m deck, seating bays, rails, 7 supports (measured 5944)
	"wiadukt_markiewicza": 10000,  # 2026-12-22 from F's ask, the survey and 12 more photos: the gallery opening, carved balustrade, blocks, rusticated feet, cones, a taller group (measured 9693; bench in the PR). 2026-11-20 Wiadukt Markiewicza from F's photos: the ring, two vaults, balustrades, 8 obelisks, Syrena, the group
	"szaja": 60,  # 2026-11-20 the memorial to Krzysztof "Szaya" Szaykowski (a default until F's photo)
	"teatr": 10000,  # L3 exception for the 187 x 184 m opera with four street fronts
	# Plac Bankowy west complex (2026-12-15, L3 full models, docs/landmarks/specs/bankowy.md).
	"ratusz": 7000,
	"wojewodzki": 5000,
	"gielda": 5500,
	"mniszchow": 5600,
	"urzad_miar": 8000,
	"bankowy_east": 4500,
	"bank_marszalkowska": 3000,
	"filharmonia": 6400,  # 2026-11-24: the Jasna front from the photos (arcade, doors, inscription, balustrade); was 1450
	"teatr_polski": 760,
	"teresy": 1100,  # 2026-12-22 basilica with aisles and the chapel, from the 3D view
	"flisac": 4200,  # 2026-11-13: the grid of panes, loggias and shop glass, 3,552 triangles
	"florian": 14000,  # L3 exception: rebuilt whole 2026-12-23 (measured 13732)
	"bazar": 2210,
	"centrum_praha": 2300,  # rebuilt 2026-12-23 (measured 1832)
	"florianska_6": 9000,  # 2026-12-23, florianska_houses.md (measured 7562)
	"florianska_8": 3700,  # 2026-12-23, florianska_houses.md (measured 3109)
	"florianska_10": 3700,  # 2026-12-23, florianska_houses.md (measured 3071)
	"florianska_3a": 3500,  # 2026-12-23, florianska_houses.md (measured 2846)
	"florianska_2a": 2700,  # 2026-12-23, florianska_houses.md (measured 2229)
	"weteranow_1": 2100,  # 2026-12-23, florianska_houses.md (measured 1685)
	"weteranow_tyl": 8800,  # 2026-12-23, florianska_houses.md (measured 7408)
	"klopotowskiego_36": 8800,  # 2026-12-23, florianska_houses.md (measured 7422)
	"klopotowskiego_school": 5200,  # 2026-12-23, florianska_houses.md (measured 4356)
	"klopotowskiego_manor": 1300,  # 2026-12-23, florianska_houses.md (measured 1059)
	"hotel_hit": 2100,  # 2026-12-23, florianska_houses.md (measured 1716)
	"sor_praski": 4100,  # 2026-12-23, florianska_houses.md (measured 3384)
	"dosir": 1200,
	"szpital_praski": 3000,
	"targowa33a": 3000,
	"rainbow_center": 2500,
	"pod_sowami": 3500,
	"manufaktura_praska": 5000,
	"na_okrzei": 3500,
	"port_praski": 26600,  # 2026-11-20: the whole Port Praski district from photos: 13 tenement blocks in sections (glass balconies from kit_balcony), Krowia 6 works, the Minter hotel (measured 24161)
	"pp_basin": 8800,  # 2026-11-20: Port Praski basin: lock, tower, pump houses, sheds, boulevard, hoardings (measured 7776)
	"kosciuszkowcy": 900,  # 2026-11-20: Pomnik Kościuszkowców from the bridge-ramp photos: the 12 m soldier with the cape, the plinth, the skaters' ledges; 2026-12-24 the plaza's paving lines and band on the ground (measured 689)
	"sw_krzyz": 9000,  # 2026-12-26 L3: folded copper pitches, tower louvres, sculpted front and two stair flights
	"sejm": 1400,
	"staszic": 9500,  # 2026-12-26: L3 exception for the full palace, copper roof, court and Copernicus.
	"palac_pod_blacha": 3650,
	"biblioteka_krolewska": 1150,
	"zamek": 24500,  # 2026-11-26 pass 3: the whole castle as one model, LoD2 gone (the named exception to L3; spec section 7)
	"zamkowy": 8300,  # 2026-11-26: + the oak's granite block bench in two tiers and railing (measured 2778)
	"prymasowski": 7000,
	"jablonowskich": 7500,
	"dom_pod_krolami": 2200,
	"palac_blanka": 2250,
	"paca": 9000, "chodkiewicz": 4500,
	"petyskus": 2350,
	"reduta_bp": 1450,
	"puro_hotel": 2200,
	"biskupow_krakowskich": 5500,
	"archiwum_agad": 8500,  # 8,500 from 29 Nov: the Kilińskiego zinc wing joins the site (plan 5,418 + about 2,400)
	"mansjonaria": 2700,  # 2026-11-26: the buttressed house by the oak modelled whole (measured 2458)
	"nikidw": 2400,  # 2026-11-26: the Institute modelled whole: 12-bay two-storey arcade, wings, hipped roofs (measured 2268)
	"dom_polonii": 4000,  # 2026-12-20: Dom Polonii whole (spec dom_polonii.md, L2 exception): porch, four-storey middle block, wings, full back
	"arkady": 2600,
	"kino_muranow": 16000,  # 2026-12-18 full rebuild: 170 m complex (stepped arcaded podium, 2 stairs, 2 corner pavilions, 2 4-storey 18-bay blocks, open vaulted arch, columns, fountain)
	"zbawiciela": 8000,  # 2026-12-24: the hero of a reel, rebuilt with all four gables, both chapels and the column ring of the towers.
	"zbawiciela_plac": 12000,  # Arcades, Plan C, the retained street shells, the NW corner house and the yard walls (2026-12-11).
	"tarasy": 16091,  # Wave round 2: 13409 measured plus 20%, rounded up.
	"tarasy_plaza": 2750,  # 2026-11-11: the sunken plaza by the station: walls, shopfronts, railings, treads, umbrellas (2290)
	"mw_cen": 2100,  # 2026-11-26 (metro wells): the other stations' open wells, sunk; measured 1622 / 5530 / 2916 / 3048 / 1470 / 2353 / 824 in the order below
	"mw_onz": 10300,  # 2027-01-01: 2026-12-24's folded glass, island and three wall adverts, now with the shared street lift (seven), 10241 measured
	"mw_dasz": 4550,  # 2027-01-01: folded glass and four of the shared street lift, 4492 measured
	"mw_ratusz": 4000,
	"mw_nsu": 1900,
	"mw_poli": 3100,
	"mw_cnk": 1100,
	"mw_varso": 1200,  # the WKD entrance by Varso: two wells and the canopy (build 20 M1)
	"rondo_wells": 6000,  # 2026-11-26: Rondo Dmowskiego's twelve stairwells sunk 3.5 m: coping, railings, treads, mouths
	"trojca": 5400,  # Copper seams, twelve oculi, glazed lantern and enclosed south arm
	"unit": 1450,  # 2026-11-19: the Dragon Skin dress (green wall, MODERATO) and the corner café board
	"varso": 4300,  # 2026-11-28 night pass (3624 tris, was 3614): day-neutral M_LAMP + 0.75 red LED pier/corner lines and red-lit spire lattice; +0 draw calls
	"varso_place": 11000,  # 2026-12-24 the whole blocks, their two glass towers included (the map drew those before): black grid, terraces, atria, plant crowns, hedges
	"wcf": 1400,  # 2026-11-08 F's 13 photos: the Emilii Plater portico, piers, fins, the low roof's rail (1319)
	"wszystkich": 8000,  # Seamed nave, octagonal crossing, chancel and paired sacristies
	"wizytki": 3600,  # 2026-11-14: the whole Visitationist church replaces LoD2 (front, nave, aisles, chancel, wing, turret; measured 3248)
	"branickich": 6500,
	"senatorska_srebrny": 6500, "szaniawski": 2500, "mlodziejowski": 7000,
	"archikatedra": 1200,  # 2026-12-24: the bell tower, the chapel and the roof vents
	"sw_anna": 7800,  # 2026-11-26: the whole church (nave, presbytery, chapels, Loreto, monastery wing) and the bell tower rebuilt from photos and the 3D views (measured 7403)
	"widok": 1074,  # 895 measured + 20% for the framed podium, shaped copings and roof plant
	"pzu": 900,
	"jm": 1350,
	"babka": 9000,  # 2026-12-23 (8971 tris) the balcony row on the avenue and the roof plant, an exception: five buildings in one site; v3 2026-11-28 (spec section 7): the tower plus the three street-faced buildings of its block, dressed with the lean kit parts
	"wiktoria": 6800,  # Two 26-bay hotel bars, recessed podium, terraces and plant
	"radoslawa_osiedle": 28500,  # 2026-12-23 (specs/radoslawa_osiedle.md): an exception, four mapped buildings, 17 stepped blocks and eight towers (28036 tris)
	"slominskiego17": 5746,  # 4788 measured +20%, rounded up
	"slominskiego19": 5043,  # 4202 measured +20%, rounded up
	"inflancka_estate": 9000,
	"stawki_triangle": 4000,
	"carwash_slominskiego": 910,
	"gdanska_huts": 610,
	"gdanska_sheds": 300,
	"inflancka_small": 1500,
	"central_garden": 11717,  # 9764 measured across the two shells and plot, rounded up with 20 % headroom.
	"burakowska_16": 25000,  # 2026-12-23 (specs/burakowska_16.md): an exception, four blocks of 9 to 16 storeys with a balcony run on each floor (24778 tris)
	"klopot_hotel": 3000,  # 2026-12-23 (specs/klopot_hotel.md)
	"burakowska_yard": 1700,  # 2026-12-23 (specs/burakowska_yard.md)
	"wtt": 4060,  # stone piers and recessed crown (3383 tris + 20 %)
	# --- mazowiecka_houses ---
	"traugutta_7_9": 7000,
	"mazowiecka_14": 1760,
	"mazowiecka_12": 2290,
	"mazowiecka_11a": 1262,
	"mazowiecka_11": 1355,
	"mazowiecka_9": 1445,
	"mazowiecka_7": 1458,
	"mazowiecka_6_8": 1953,
	"mazowiecka_2_4": 2579,
	# --- malachowskiego_houses ---
	"kredytowa_2": 4000,  # measured 3695, the church side is one grid of balconies
	"kredytowa_4": 2150,  # measured 1975
	"kredytowa_8": 2450,  # measured 2130
	"plac_malachowskiego_1": 2130,  # measured 1852
	"krolewska_23": 1681,  # measured 1461
	"kredytowa_6": 1429,  # measured 1242
	# --- kredytowa_houses ---
	"kredytowa_9": 2656,
	"kredytowa_7": 1474,
	"kredytowa_5": 681,
	"plac_dabrowskiego_2_4": 1081,
	"plac_dabrowskiego_12": 6070,
	"plac_dabrowskiego_7": 2494,
	"plac_dabrowskiego_5": 2726,
	"plac_dabrowskiego_10": 444,
	"kredytowa_3a": 1063,
	"swietokrzyska_18a_wing": 332,
	"swietokrzyska_18a": 1039,
	"kredytowa_1a": 574,
	# --- prozna_houses ---
	"prozna_14": 2256,
	"prozna_12": 1506,
	"prozna_10": 1402,
	"prozna_9": 2581,
	"prozna_7": 2932,
	"prozna_5": 817,
	"zielna_41_43": 1351,
	"zielna_37": 1219,
	"zielna_37b": 888,
	"plac_grzybowski_2": 1414,
	"plac_grzybowski_6": 955,
	"krolewska_47": 2306,
	"krolewska_45": 2306,
	"zielna_45": 4130,
	# --- twarda_houses ---
	"swietokrzyska_32_34": 5804,  # 2026-12-31: east-end shop glazing, signs and terrace (+15%).
	"twarda_1": 1295,  # 1126 measured
	"emilii_plater_36": 1816,  # 1579 measured
	"bagno_7": 4553,  # 3959 measured
	"bagno_5": 4519,  # 3929 measured
	"bagno_3": 4513,  # 3924 measured
	"twarda_1_rozdzielnia": 226,  # 196 measured
	"twarda_2": 865,  # 752 measured
	"hoza_1": 3600,  # 2026-12-22 (docs/landmarks/specs/hoza_1.md)
	"mokotowska_73": 1300,  # 2026-12-22 (docs/landmarks/specs/mokotowska_73.md)
	"mokotowska_71": 3200,  # 2026-12-22 (docs/landmarks/specs/mokotowska_71.md)
	"mokotowska_67": 5400,  # 2026-12-22 (docs/landmarks/specs/mokotowska_67.md)
	"mokotowska_69": 700,  # 2026-12-22 (docs/landmarks/specs/mokotowska_69.md)
	"mokotowska_64": 5300,  # 2026-12-22 (docs/landmarks/specs/mokotowska_64.md)
	"plac3krzyzy_16": 3000,  # 2026-12-22 (docs/landmarks/specs/plac3krzyzy_16.md)
	"ksiazeca_6": 4200,  # 2026-12-23 (docs/landmarks/specs/ksiazeca_6.md)
	"nowy_swiat_2": 4000,  # 2026-12-23 (docs/landmarks/specs/nowy_swiat_2.md)
	"nowy_swiat_4": 5700,  # 2026-12-23 (docs/landmarks/specs/nowy_swiat_4.md)
	"fuel_solidarnosci100": 5000,  # 2026-12-22 petrol station pilot (spec fuel_solidarnosci100.md, L3): set before the build, the plan's range for a large shop station
	"pepeo_tower": 3000,  # 2026-12-22 whole building from photos (spec pepeo_tower.md): the L2 ceiling, set before the build
	"atlas_tower": 2100,  # 2026-12-20 photo rebuild (spec atlas-tower.md, measured 1727 tris)
	"zacheta": 7600,  # Gallery arches, portico, copper and five banks of roof glazing
	"zlota44": 1600,  # 2026-12-25 outline measured from the 3D view: 1310 measured + 20 % (spec zlota44.md; was 2740 for 2280 with the bar crown)
	"zygmunt": 320,
	# Towarowa 22 built as finished (2026-11-03): seven towers and blocks, the hall's steel frame,
	# the pavilion, the park, the drone port and the gilded crane.
	"towarowa22": 46500,  # 2026-12-24 a whole quarter from the architects' pictures: 16 houses, the hall, the park (45.9k; 5.6k while it was plain boxes)
	# The Warsaw HUB's round-ended hotel tower (the photo report, 2026-11-03).
	"crowne": 2500,  # 2026-11-19 The Roof: rail, deck, lounge, pergola, festoons, sofas, trees
	# Wola's 19. Dzielnica: open construction yard, three stepped houses, the Kolejowa estate and Asbud.
	"noho": 4919,
	"noho_strip": 8079,
	"noho_office": 520,
	"d19": 37779,
	# wola_d19_east
	"d19_east": 17892,
	"kolejowa43": 2950,
	"asbud": 24198,
	# Stacja Muzeum (the Mac's Commons photos, 2026-11-07): the arched hall, its wings, 17 engines
	# and coaches on the four sidings; Nocny Targ's two platform canopies (F's photos).
	"stacja_muzeum": 9000,
	"nocny": 7000,
	# Kolejowa's old railway warehouses, the pinball museum and the teal club (F's photos).
	"kolejowa": 2500,
	# The facade kit's test building (facade_kit.gd kit_sampler): every part and style once.
	"kit_sampler": 8750,  # Every joined branch's samples: roofs, dormers, curtains, loggias, bays, terraces and stone parts (2026-12-27, joined).
	"mik": 1550,
	"kamienica_osnosa": 2150,
	"kamienica_johna": 1700,
	"kamienica_prazmowskich": 1850,
	"kamienica_roeslera": 2300,
	"strzelnica_legia": 205,
	"wiselka": 850,
	"bursa_salezjanska": 2420,
	"graniczna_a": 2800,
	"graniczna_b": 2750,
	"dom_studencki_4": 1550,
	"bursa_6": 1700,
	"sp_210": 1750,
	"mercure_grand": 3800, "mercure_centrum": 2450,
	"pge_hq": 1850, "centrum_gieldowe": 2750,
	# Row 203
	"atrium_centrum": 2100, "atrium_plaza": 2050, "deloitte_house": 1800,
	# Row 204
	"ministerstwo_rozwoju": 3650, "urzad_miasta": 1900, "uokik": 2475,
	# Row 205
	# Opera east slab windows: 1120 tris in the new rows, replacing 248. Roof details fit the old slack.
	"opera_kameralna": 2232, "central_point": 2500, "igrek": 2490,
	"kam_brenkina": 1480, "kam_trachtenberga": 825,
	"jp2_wschod": 7600,
}
## Known defects per site: {"zfight": n, "degenerate": n, "badnormal": n, "float": n}.
## Towarowa 22's drone taxi hovers 7 m over its pad by design (the "Warsaw of the future").
## The Szarytki's turret stands on LoD2's ridge and the Adventists' balconies hang on LoD2's wall:
## the map's mass, not the site's mesh.
## port_praski "plain": its tenement sections' walls (two triangles each) take the ordinary facade
## shader's windows on purpose (UV2.x a seed 0..1 or the typed tenement 1.x), the way a street
## block's `facade` walls do (fronts.gd _build_block): they go into the same building surface, so no
## draw call of their own; any plain triangle more than that number still fails.
## kp_row_north "zfight": the ends of two sheds' gutter boards inside the wall that closes them, never seen.
## Rynek, Plac Zamkowy, Old Town lanes, Mariensztat and Krakowskie rows "plain": the roof planes take the building shader's tile and sheet
## surfaces (UV2.x 0.3, as the city's roofs do), in the same building surface.
## dom_chlopa "plain": the one wall quad (works.gd _dch_fill_front) over its south-west front, the same way.
const KNOWN := {
	# 2026-12-23: one colour over itself, so nothing flickers: the white roof kerbs fold over at the plan's short
	# notches, and wall ends of one house meet; badnormal: two slivers of a kerb at such a notch.
	"burakowska_16": {"zfight": 289, "badnormal": 2}, "radoslawa_osiedle": {"zfight": 3}, "klopot_hotel": {"zfight": 1},
	"burakowska_yard": {"zfight": 3},
	# flues and dormers that stand on the houses' own measured roofs, which are not in this mesh (2026-12-23)
	# rails of one colour crossing at the island's switches; the giant wall adverts hang on the city's own prefab blocks (2026-12-24)
	"mw_onz": {"zfight": 59, "float": 98},
	"koszykowa_35": {"float": 16}, "mokotowska_29a": {"float": 13},
	"jaworzynska_4": {"float": 3}, "wyzwolenia_14a": {"float": 10}, "wyzwolenia_16": {"float": 5},  # 2026-12-24: the same, flues on the measured roof
	"bulwar_syrenka_bary": {"float": 116},  # the bulbs on the strings over the bars' decks, which hang by design
	# Plac Zamkowy (2026-12-24): roof planes in the building shader's own tile; the cathedral's vents and blind
	# lancets stand on its measured roof and wall, which are not in this mesh
	"mariensztat_rynek": {"plain": 298}, "mariensztat_ulica": {"plain": 410, "zfight": 3}, "mariensztat_dobra": {"plain": 200},
	# mariensztat_ulica zfight 3: the front end of the office house's cornice, a hand's breadth where it dies at the tower; not traced further.
	"bednarska_gora": {"plain": 154}, "bednarska_dol": {"plain": 310}, "furmanska": {"plain": 170},
	"kanonia_polnoc": {"plain": 190}, "kanonia_wschod": {"plain": 74}, "jezuicka": {"plain": 62},
	"brzozowa_skarpa": {"plain": 94}, "brzozowa_ogrody": {"plain": 50},
	"podwale_polnoc": {"plain": 92}, "podwale_srodek": {"plain": 226},
	"podwale_dziedziniec": {"plain": 302}, "kapitulna": {"plain": 328}, "mlodziejowski": {"plain": 226}, "branickich": {"plain": 108},
	"szaniawski": {"plain": 79}, "biskupow_krakowskich": {"plain": 7}, "senatorska_rog": {"plain": 330},
	"uw_audytoryjny": {"plain": 16}, "uw_porektorski": {"plain": 16}, "uw_szkola_glowna": {"plain": 12}, "uw_oficyny": {"plain": 4},
	"uw_pomuzealny": {"plain": 48}, "uw_poseminaryjny": {"plain": 16}, "uw_jezyki": {"plain": 6}, "stara_buw": {"plain": 4}, "uruski": {"float": 1},
	"traugutta_west": {"plain": 20}, "not_dom_technika": {"plain": 22}, "czackiego_biura": {"plain": 28},
	"seminarium": {"plain": 296}, "res_sacra_miser": {"plain": 244}, "kp_bednarska_2": {"plain": 36},
	"kp_row_north": {"plain": 96, "zfight": 4}, "kp_row_south": {"plain": 108}, "uw_roch": {"plain": 98},
	"zamkowy_pierzeja": {"plain": 106}, "krakowskie_57_67": {"plain": 192}, "krakowskie_45_55": {"plain": 92},
	"kozia_long": {"plain": 5}, "muzeum_karykatury": {"plain": 8}, "archikatedra": {"plain": 10, "float": 28},
	"dunaj_waski": {"plain": 258}, "dunaj_szeroki": {"plain": 215},
	"nowomiejska_zachod": {"plain": 157}, "nowomiejska_wschod": {"plain": 102},
	"krzywe_kolo": {"plain": 224}, "rycerska": {"plain": 272},
	"piwna_zapiecek": {"plain": 207}, "piwna_dunaj": {"plain": 195}, "piwna_kosciol": {"plain": 301},
	"swietojanska_zachod": {"plain": 214}, "swietojanska_zaulek": {"plain": 172}, "swietojanska_jezuici": {"plain": 42},
	"jarmark": {"zfight": 1216, "float": 753}, "lipowa1a": {"zfight": 2}, "port_praski": {"plain": 750}, "dom_chlopa": {"plain": 2}, "rynek_barssa": {"plain": 222}, "rynek_dekerta": {"plain": 108}, "rynek_kollataj": {"plain": 236}, "rynek_zakrzewski": {"plain": 147}, "towarowa22": {"float": 5}, "szarytki": {"float": 16}, "adwentysci": {"float": 17}, "tr": {"zfight": 8}, "palace": {"zfight": 101}, "cepelia": {"float": 769}, "rondo": {"zfight": 90}, "tower75": {"zfight": 26, "float": 2}, "punkt_widokowy": {"zfight": 1}}  # lipowa1a: 2 coplanar triangles where two cornice slabs meet at the base corners (12 m up, never seen); jarmark: coplanar panels on the chalets' fronts about 1 m up (1216, sampled in rows R3 and R4; not yet traced) and the bulbs hung on strings over the aisles (753, they hang by design); tr: 8 coplanar triangles in crane 1's A-frame legs at 36 m, not found (hidden in a lattice, never seen); cepelia: 769 parts of the Empik square (its paving floor is lifted 0.26 m over the ground, above the check's 0.2 m ground line, so on the flat stub it counts as hanging; on the map it is draped on the terrain); rondo: 90 coplanar triangles left at the square's tree beds (lawn caps and kerb tops at 0.5 m, not traced; the kerb-strip overlaps are fixed, 502 before); tower75: 26 coplanar and 2 floating triangles at the crown, 78-92 m (new with the rebuild, not traced); punkt_widokowy: 1, the long seat flight's first row east of its walking stair, where the seat cap and the nosing (both at the row's top) meet edge to edge along 7 m: the probe's overlap of the two clipped slivers is float error, no surface lies over another; palace: 101 imported overlaps at the wing cornices (13), shaft belt cornice at 121.5 m (76) and clock cornice at 187.2 m (12)

var _probe: MeshProbe
var problems: Array[String] = []
var notes: Array[String] = []


## Tools that build one site load only the parts that name it (landmarks.gd `only_keys`): a named site, one
## from a data file and a metro entrance must come out as in the whole city.
func _only_keys_same(marks, map, data: Dictionary) -> void:
	var front := ""
	for s: Dictionary in marks.sites:
		if s.has("street_front"):
			front = s["key"]
			break
	for key: String in ["rotunda", front, "mw_cen"]:
		Landmarks.only_keys = [key]
		var alone = Landmarks.new(map, data)
		Landmarks.only_keys = []
		var made: Array = []
		for m in [marks, alone]:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			m.build(st, Rect2(), key)
			made.append(st.commit_to_arrays())
		if made[0][0] == null or hash(made[0]) != hash(made[1]):
			problems.append("%s built alone (only_keys) is not the city's" % key)


## Count the indexed triangles actually submitted. The toy budget includes
## the extra triangles folded into the shell, not just the moving head.
func _cabins() -> void:
	const Cabin := preload("res://scripts/cabin.gd")
	var c := Cabin.new()
	for id: String in Cabin.Models.PLAYER_BODIES:
		if not Cabin.has(id):
			problems.append("no cabin for " + id)
			continue
		for rich in [false, true]:
			var limit := [2100, 400, 80, 300, 120] if rich else [1500, 300, 40, 180, 120]  # shell, wheel, hand, boar, charm
			c.fit(id, Color.RED, Color.WHITE, false, rich)
			var shell: int = c._shell.mesh.surface_get_array_index_len(0) / 3
			for toy in [false, true]:
				c.fit(id, Color.RED, Color.WHITE, toy, rich)
				var draws := 0
				var total := 0
				for part: MeshInstance3D in c.get_children():
					if not part.visible:
						continue
					if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or part.material_override != Cabin.Models.material():
						problems.append(id + ": cabin shadow or new material")
					draws += part.mesh.get_surface_count()
					total += part.mesh.surface_get_array_index_len(0) / 3
				if draws != (4 if toy else 3) + int(c._charm.visible):
					problems.append("%s: %d draws with boar %s" % [id, draws, toy])
				var wheel: int = c._wheel.mesh.surface_get_array_index_len(0) / 3
				var hand: int = c._needle.mesh.surface_get_array_index_len(0) / 3
				var charm: int = c._charm.mesh.surface_get_array_index_len(0) / 3 if c._charm.visible else 0
				var counts := [shell, wheel, hand, total - shell - wheel - hand - charm, charm]
				for i in counts.size():
					if counts[i] > limit[i] or (counts[i] <= 0 and i != 4 and (toy or i != 3)):
						problems.append("%s: cabin triangles %s outside %s" % [id, counts, limit])
				if toy:
					print("cabin %s %s: %s = %d triangles, %d surfaces" % [id, "Medium+" if rich else "Low", counts, total, draws])
	c.free()


func _initialize() -> void:
	if "--site=cabins" in OS.get_cmdline_user_args():
		_cabins()
		for problem in problems:
			print("FAIL: " + problem)
		print("check_mesh_quality: OK" if problems.is_empty() else "check_mesh_quality: cabins failed")
		quit(0 if problems.is_empty() else 1)
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://map/centrum.json"))
	if not data is Dictionary:
		print("check_mesh_quality: 1 problem\n  map/centrum.json missing or unreadable")
		quit(1)
		return
	var map := Fakes.BuilderMap.new()
	var bounds: Array = data.get("bounds", [-3200.0, -2200.0, 3200.0, 2200.0])
	map._roof_x0 = float(bounds[0])
	map._roof_z0 = float(bounds[1])
	map._roof_nx = ceili((float(bounds[2]) - float(bounds[0])) / map.ROOF_CELL)
	map._roof_nz = ceili((float(bounds[3]) - float(bounds[1])) / map.ROOF_CELL)
	_probe = MeshProbe.new(data)
	# `--era=1930|2030` builds the reel's era sites (plac.gd `era`) for a `--site=` check of them.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--era="):
			preload("res://scripts/landmarks.gd").era = int(a.trim_prefix("--era="))
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--site="):
			only = a.trim_prefix("--site=")
			Landmarks.only_keys = [only]
	var marks = Landmarks.new(map, data)
	var part := 1
	var parts := 1
	var times := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			var pn := a.trim_prefix("--part=").split("/")
			part = int(pn[0])
			parts = maxi(1, int(pn[1])) if pn.size() > 1 else 1
		elif a == "--times":
			times = true
	Landmarks.only_keys = []
	if part == 1 and only == "":
		_cabins()
		_only_keys_same(marks, map, data)
	var keys: Array[String] = []
	for s: Dictionary in marks.sites:
		# City fabric, not landmarks: no budget of their own (a street-front house's is in its data, judged by check_fronts.gd).
		if not s.has("block") and not s.has("fronts") and not s.has("street_front"):
			if only == "" or s["key"] == only:
				keys.append(s["key"])
	keys.sort()
	var all_keys: Array[String] = keys.duplicate()
	if parts > 1:
		# Every N-th site in key order, bar the pinned ones: jarmark alone is 140 s of the 800 s whole run
		# (192k triangles) and part N also carries the era sites, so it is pinned to part 2 (2026-12-18).
		var mine: Array[String] = []
		var rest := 0
		for k in keys:
			if PINNED_PART.has(k):
				if mini(int(PINNED_PART[k]), parts) == part:
					mine.append(k)
			else:
				if rest % parts == part - 1:
					mine.append(k)
				rest += 1
		keys = mine
	if only != "":
		if only == "kit_sampler":  # the facade kit's test building: not a site, built the same way
			keys.append(only)
		if keys.is_empty():
			print("check_mesh_quality: no landmark site %s" % only)
			map.free()
			quit(1)
			return
		var one := MeshProbe.Recorder.new()
		var nf: int = marks.kit_flights.size()
		marks.build(one, Rect2(), only)
		if LIGHT_LISTS.has(only):
			_judge_lights(only, marks.site_lights, one)
		_check_profile(only, one)
		_check_mapped_roof(marks, only, one)
		if only == "stadium":
			_check_stadium_heads(marks)
		_check_centrum_praha(only, one)
		_check_obelisks(only, one)
		var one_found := _probe.examine(only, one)
		_judge(only, one_found)
		_judge_flights(only, marks.kit_flights.slice(nf))
		_judge_signs(marks.signs)
		map.free()
		for n in notes:
			print("  note: " + n)
		if problems.is_empty():
			print("check_mesh_quality: OK (site %s)" % only)
			quit(0)
		else:
			print("check_mesh_quality: %d problems" % problems.size())
			for p in problems:
				print("  " + p)
			quit(1)
		return
	var measured := {}
	var site_ms := {}
	for key in keys:
		var t0 := Time.get_ticks_msec()
		var rec := MeshProbe.Recorder.new()
		var nf: int = marks.kit_flights.size()
		marks.build(rec, Rect2(), key)
		if LIGHT_LISTS.has(key):
			_judge_lights(key, marks.site_lights, rec)
		_judge_flights(key, marks.kit_flights.slice(nf))
		_check_profile(key, rec)
		_check_mapped_roof(marks, key, rec)
		if key == "stadium":
			_check_stadium_heads(marks)
		_check_centrum_praha(key, rec)
		_check_obelisks(key, rec)
		var tris := rec.pos.size() / 3
		if tris == 0:
			continue  # a skin site: it builds nothing of its own
		var found := _probe.examine(key, rec)
		measured[key] = found
		_judge(key, found)
		site_ms[key] = Time.get_ticks_msec() - t0
	if times:
		var slow: Array = site_ms.keys()
		slow.sort_custom(func(a: String, b: String) -> bool: return site_ms[a] > site_ms[b])
		var total := 0
		for k: String in site_ms:
			total += site_ms[k]
		print("meshq times: %d sites, %.1f s" % [site_ms.size(), total / 1000.0])
		for i in mini(15, slow.size()):
			print("meshq time %s %.1f s (%d tris)" % [slow[i], site_ms[slow[i]] / 1000.0, measured[slow[i]].get("tris", 0)])
	# The facade kit's sampler (facade_kit.gd `kit_sampler`, docs/design/facade-kit.md section 6):
	# not a site, built and judged like one, so a kit part that flickers, floats or lights wrongly fails here.
	var kit_rec := MeshProbe.Recorder.new()
	if part == 1:
		marks.build(kit_rec, Rect2(), "kit_sampler")
	if kit_rec.pos.size() > 0:
		var kit_found := _probe.examine("kit_sampler", kit_rec)
		measured["kit_sampler"] = kit_found
		_judge("kit_sampler", kit_found)
	# The reel's era sites (plac.gd `era`: 1930 and 2030 only, never in the game) come from a
	# second city found in 1930, so the full run checks their budgets and defects too (their
	# budgets alone failed "builds nothing" on the 2026 city, 2026-12-03).
	var lm_script := preload("res://scripts/landmarks.gd")
	if lm_script.era == 2026 and part == parts:
		lm_script.era = 1930
		var era_map := Fakes.BuilderMap.new()
		era_map._roof_x0 = map._roof_x0
		era_map._roof_z0 = map._roof_z0
		era_map._roof_nx = map._roof_nx
		era_map._roof_nz = map._roof_nz
		var era_marks = Landmarks.new(era_map, data)
		for s: Dictionary in era_marks.sites:
			var key: String = s["key"]
			if measured.has(key) or all_keys.has(key) or s.has("block") or s.has("fronts") or s.has("street_front"):
				continue
			var rec := MeshProbe.Recorder.new()
			era_marks.build(rec, Rect2(), key)
			_check_profile(key, rec)
			if rec.pos.size() == 0:
				continue
			var found := _probe.examine(key, rec)
			measured[key] = found
			_judge(key, found)
		lm_script.era = 2026
		era_map.free()
	_judge_signs(marks.signs)
	for key: String in BUDGET:
		# In a part: its own sites, the kit sampler (part 1) and the era sites no 2026 part builds (last part).
		if parts > 1:
			var mine := keys.has(key) or (key == "kit_sampler" and part == 1) \
				or (part == parts and key != "kit_sampler" and not all_keys.has(key))
			if not mine:
				continue
		if not measured.has(key):
			problems.append("%s: has a budget but builds nothing (site gone?)" % key)
	# Every sunken ground (map_builder SUNKEN) needs its site's walls, stairs and parapets: without
	# them the ground is a bare slope (a merge dropped the site once, 2026-11-07, #495).
	for e: Dictionary in MapBuilderRef.SUNKEN:
		var site := String(e.get("site", "sunken"))
		if parts > 1 and not keys.has(site) and not (part == 1 and not all_keys.has(site)):
			continue  # another part judges it
		if not measured.has(site) and not problems.has(site + ": SUNKEN ground without its site"):
			problems.append(site + ": SUNKEN ground without its site")
	map.free()
	for n in notes:
		print("  note: " + n)
	if problems.is_empty():
		print("check_mesh_quality: OK (%d sites)" % measured.size())
		quit(0)
	else:
		print("check_mesh_quality: %d problems" % problems.size())
		for p in problems:
			print("  " + p)
		quit(1)


## Unregistered mast lights get the city's automatic red tower halos. Check the
## centres passed to that batch, including their colour after the site build.
func _check_stadium_heads(marks: RefCounted) -> void:
	var heads: PackedVector3Array = marks.aviation_for_halos()
	if heads.size() != 72:
		problems.append("stadium: expected 72 registered mast tips, got %d" % heads.size())
	for tip in heads:
		var colour: Color = marks.aviation_colours.get(tip, Color.TRANSPARENT)
		# White, at any strength: the halos are dimmed on purpose so 72 of them stay points.
		var high := maxf(colour.r, maxf(colour.g, colour.b))
		if high < 0.2 or minf(colour.r, minf(colour.g, colour.b)) < 0.8 * high:
			problems.append("stadium: expected a white mast light at %s" % tip)


## Sites that list their lights one by one (facade_kit.gd `site_lights`), with what each list must
## hold: a light of every one of these stems, or a reel that plays the list has a dark hole.
const LIGHT_LISTS := {
	"poniatowski": ["WN/lantern/walk", "WN/lantern/stair", "WS/stairwell/out", "EN/lobby/outer",
			"ES/belfry/walk", "ES/flood/out"],
	"powisle_towers": ["N/belfry/N", "N/belfry/E", "N/belfry/S", "N/belfry/W", "S/belfry/N", "S/belfry/E", "S/belfry/S", "S/belfry/W",
			"N/portal/S", "N/portal/W", "S/portal/N", "N/flood/S", "S/flood/N", "N/lantern/SW", "N/lantern/SE", "S/lantern/NW", "S/lantern/NE",
			"arcade/window/N", "arcade/lunette/W", "gallery/pendant/in"],
}


## A site's light list: ids once each, every light inside the built site, facing a plan direction,
## with a size, no two in one place, and every stem of LIGHT_LISTS there.
func _judge_lights(key: String, lights: Array[Dictionary], rec: MeshProbe.Recorder) -> void:
	var lo := Vector3.INF
	var hi := -Vector3.INF
	for p: Vector3 in rec.pos:
		lo = lo.min(p)
		hi = hi.max(p)
	var box := AABB(lo, hi - lo).grow(0.2)
	var seen := {}
	var spots := {}
	var bad: Array[String] = []
	for l: Dictionary in lights:
		var id: String = l["id"]
		if not id.begins_with(key + "/"):
			continue
		var at: Vector3 = l["at"]
		var spot := "%s %s" % [at.snappedf(0.05), (l["out"] as Vector3).snappedf(0.1)]
		if seen.has(id) or spots.has(spot):
			bad.append(id + " twice")
		if not box.has_point(at) or float(l["w"]) < 0.1 or float(l["h"]) < 0.1 or absf((l["out"] as Vector3).length() - 1.0) > 0.01:
			bad.append(id + " misplaced")
		seen[id] = true
		spots[spot] = true
	for stem: String in LIGHT_LISTS[key]:
		if not seen.has("%s/%s/0" % [key, stem]):
			bad.append(stem + " missing")
	print("check_mesh_quality: %s lists %d lights" % [key, seen.size()])
	if not bad.is_empty():
		problems.append("%s: lights %s" % [key, ", ".join(bad)])


func _judge(key: String, f: Dictionary) -> void:
	var tris: int = f["tris"]
	var known: Dictionary = KNOWN.get(key, {})
	print("check_mesh_quality: %-16s %5d tris (budget %s)  zfight %d  degenerate %d  badnormal %d  float %d  plain %d" % [
			key, tris, str(BUDGET.get(key, "NONE")), f["zfight"], f["degenerate"], f["badnormal"], f["float"], f["plain"]])
	if not BUDGET.has(key):
		problems.append("%s: %d triangles and no BUDGET entry (add one)" % [key, tris])
	elif tris > int(BUDGET[key]):
		problems.append("%s: %d triangles (budget %d)" % [key, tris, BUDGET[key]])
	if f["plain"] > int(known.get("plain", 0)):
		problems.append("%s: %d triangles without a landmark material code (a draw call of its own)" % [key, f["plain"]])
	for kind: String in ["zfight", "degenerate", "badnormal", "float"]:
		var allowed := int(known.get(kind, 0))
		if f[kind] > allowed:
			problems.append("%s: %d %s (known %d)%s" % [key, f[kind], kind, allowed, _where(f, kind)])
		elif f[kind] < allowed:
			notes.append("%s: %s is down to %d (KNOWN says %d): lower it" % [key, kind, f[kind], allowed])


## The facade kit's stair flights a site built (facade_kit.gd `kit_stair_flight` records), on the flat
## stub (2026-12-20, Kino Muranów: 0.41 m risers stacked from under the ground, rails off the treads):
## risers and goings in a walkable range, treads one rise apart from the foot's ground up to the landing
## and covering the flight end to end (no floating tread), a parapet's top and a rail a set height over
## every nosing, every post standing on a tread. No step counts: those come from the rise.
## Low outdoor steps on a gentle slope (Kino Muranów's flight 282: 0.08 m over 1.3 m) to a steep stair.
const FLIGHT_RISE := Vector2(0.06, 0.19)
const FLIGHT_GOING := Vector2(0.25, 1.4)
const FLIGHT_PARAPET := Vector2(0.8, 1.2)   # parapet top over the nosing (m)
const FLIGHT_RAIL := Vector2(0.75, 1.1)     # rail over the nosing (m)


func _judge_flights(key: String, recs: Array) -> void:
	for f: Dictionary in recs:
		var tag := "%s: flight at (%.1f, %.1f)" % [key, (f["foot"] as Vector2).x, (f["foot"] as Vector2).y]
		var rise: float = f["rise"]
		var going: float = f["going"]
		var length: float = (f["foot"] as Vector2).distance_to(f["top"])
		if rise < FLIGHT_RISE.x or rise > FLIGHT_RISE.y:
			problems.append("%s: riser %.3f m (want %.2f-%.2f)" % [tag, rise, FLIGHT_RISE.x, FLIGHT_RISE.y])
		if going < FLIGHT_GOING.x or going > FLIGHT_GOING.y:
			problems.append("%s: going %.3f m (want %.2f-%.2f)" % [tag, going, FLIGHT_GOING.x, FLIGHT_GOING.y])
		var treads: Array = f["treads"]
		var below: float = f["y0"]
		var reach := 0.0
		for t: Array in treads:
			if absf(float(t[0]) - reach) > 0.01 or float(t[2]) - below > FLIGHT_RISE.y + 0.005 or float(t[2]) <= below:
				problems.append("%s: tread at %.2f m floats or leaves a gap (%.2f over the one below)" % [tag, float(t[0]), float(t[2]) - below])
				break
			below = t[2]
			reach = t[1]
		if treads.is_empty() or absf(reach - length) > 0.01 or absf(below - float(f["y1"])) > 0.01 \
				or absf(float(f["land"]) - float(f["y1"])) > 0.03:
			problems.append("%s: the last tread (%.2f) is not the landing (%.2f) or the treads stop short" % [tag, below, float(f["land"])])
		var tread_at := func(d: float) -> float:
			for t: Array in treads:
				if d >= float(t[0]) - 0.001 and d <= float(t[1]) + 0.001:
					return float(t[2])
			return NAN
		for pp: Array in f["parapets"]:
			var over: float = float(pp[1]) - float(tread_at.call(float(pp[0])))
			if not (over >= FLIGHT_PARAPET.x and over <= FLIGHT_PARAPET.y):
				problems.append("%s: parapet %.2f m over the nosing at %.1f m" % [tag, over, float(pp[0])])
				break
		for rr: Array in f["rails"]:
			var over: float = float(rr[1]) - float(tread_at.call(float(rr[0])))
			if not (over >= FLIGHT_RAIL.x and over <= FLIGHT_RAIL.y):
				problems.append("%s: rail %.2f m over the tread at %.1f m" % [tag, over, float(rr[0])])
				break
		for po: Array in f["posts"]:
			if absf(float(po[1]) - float(tread_at.call(float(po[0])))) > 0.01:
				problems.append("%s: a post at %.1f m stands off the treads" % [tag, float(po[0])])
				break


func _where(f: Dictionary, kind: String) -> String:
	var at: Array = f["at_" + kind]
	if at.is_empty():
		return ""
	var parts: Array[String] = []
	for v in at.slice(0, 3):
		parts.append("(%.1f, %.1f, %.1f)" % [v.x, v.y, v.z])
	return " e.g. at " + ", ".join(parts)


## A tagged curtain must belong to a ledger entry approved for its site. This also
## checks that the four KEEP sites stay on their original curtain codes.
func _check_profile(key: String, rec: MeshProbe.Recorder) -> void:
	var missing := {}
	for id: int in CURTAIN_PROFILES.get(key, []):
		missing[Kit.kit_glass_mode(id)] = id
	var expected := missing.duplicate()
	for code in rec.codes:
		if int(code) != int(Kit.M_GLASS) or code == Kit.M_GLASS:
			continue
		if not expected.has(code):
			problems.append("%s: unexpected curtain profile code %s" % [key, code])
			return
		missing.erase(code)
	if not missing.is_empty():
		problems.append("%s: missing curtain profiles %s" % [key, missing.values()])


## Centrum Praha's front to the crossing: the stone grid (it stands 0.6 to 0.9 m proud of the glass) runs from
## where the glass corner ends to the far corner. It was mirrored by the other front's width and covered the glass.
func _check_centrum_praha(key: String, rec: MeshProbe.Recorder) -> void:
	if key != "centrum_praha":
		return
	var corner: Vector2 = Florianska.CP_CORNER
	var far: Vector2 = Florianska.CP_SOUTH
	var along := (far - corner).normalized()
	var out := along.orthogonal()
	if out.dot(Vector2(829.2, -1957.0) - corner) > 0.0:   # the back corner: behind the front
		out = -out
	var from := INF
	var to := -INF
	for p in rec.pos:
		var d := Vector2(p.x, p.z) - corner
		if p.y > 8.0 and p.y < 24.0 and d.dot(out) > 0.65 and d.dot(out) < 1.0:
			from = minf(from, d.dot(along))
			to = maxf(to, d.dot(along))
	var width := corner.distance_to(far)
	if absf(from - Florianska.CP_GRID_AT) > 0.1 or absf(to - width) > 0.1:
		problems.append("centrum_praha: the stone grid runs from %.2f to %.2f m along the crossing front (want %.2f to %.2f)" % [
				from, to, Florianska.CP_GRID_AT, width])


## The Palace's two obelisks stand 27.3 m over their paving and on their spots, both measured on the 3D
## mesh (2026-12-26). They were 25 m on the wrong corners, then 12 m by an unmeasured number.
const OBELISK_SPOTS := [Vector2(-1165.4, 32.5), Vector2(-1038.0, 377.6)]


func _check_obelisks(key: String, rec: MeshProbe.Recorder) -> void:
	if key != "obeliski":
		return
	for at: Vector2 in OBELISK_SPOTS:
		var low := INF
		var top := -INF
		var tip := Vector2.INF
		for p in rec.pos:
			if Vector2(p.x, p.z).distance_to(at) > 6.0:
				continue
			low = minf(low, p.y)
			if p.y > top:
				top = p.y
				tip = Vector2(p.x, p.z)
		var tall := top - low - 0.3   # the plinth goes 0.3 m into the ground
		if absf(tall - 27.3) > 1.0 or tip.distance_to(at) > 1.0:
			problems.append("obeliski: the one at %s stands %.1f m tall with its tip at %s (want 27.3 m there)" % [at, tall, tip])


## Every landmark sign's word must be a row of the neon atlas (neon_signs.gd LANDMARK_WORDS): a
## missing word draws nothing (Legia's LEGUMINA, 2026-11-01 to 2026-11-15), and a word wider than the
## atlas is cut off (HOTEL EUROPEJSKI). `signs` holds only the sites this run built, so every part
## judges its own: while part 1 alone did, two thirds of the signs went unread (KEBAB FM, 2026-12-24).
func _judge_signs(signs: Array) -> void:
	var words := Neon.all_words()
	for sign: Array in signs:
		var miss := "sign %s: not in the neon atlas (neon_signs.gd LANDMARK_WORDS)" % sign[0]
		if not words.has(sign[0]) and not problems.has(miss):
			problems.append(miss)
		var wide := "sign %s: wider than the neon atlas (neon_signs.gd ATLAS_W)" % sign[0]
		if Neon.word_width(sign[0]) + 2 * Neon.PAD > Neon.ATLAS_W and not problems.has(wide):
			problems.append(wide)


## Compare the emitted roof on flat ground against the LoD2 survey or the highest OSM part.
func _check_mapped_roof(marks: RefCounted, key: String, rec: MeshProbe.Recorder) -> void:
	if key not in MAPPED_ROOF_SITES:
		return
	var mapped: float = LOD2_ROOF_HEIGHTS.get(key, 0.0)
	if mapped == 0.0:
		var site: Dictionary = marks.sites.filter(func(s: Dictionary) -> bool: return s["key"] == key)[0]
		var parts: Array[Dictionary] = marks._parts_in(site["zone"][0], func(b: Dictionary) -> bool:
				return float(b["h"]) > float(b["mh"]))
		for part in parts:
			mapped = maxf(mapped, float(part["h"]))
	if mapped <= 0.0:
		problems.append("%s: no mapped roof height in the tower footprint" % key)
		return
	var built := -INF
	for i in rec.pos.size():
		if rec.norms[i].y > 0.5:
			built = maxf(built, rec.pos[i].y)
	print("check_mesh_quality: %s roof %.2f m, mapped %.2f m" % [key, built, mapped])
	if absf(built - mapped) > MAPPED_ROOF_TOLERANCE:
		problems.append("%s: roof %.2f m differs from the mapped %.2f m by more than %.1f m" % [
				key, built, mapped, MAPPED_ROOF_TOLERANCE])

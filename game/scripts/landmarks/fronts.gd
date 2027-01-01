extends "res://scripts/landmarks/shared.gd"
## TD-10, the landmarks split (2026-11-15): one part of landmarks.gd, the kept skins (SKINS), the
## street blocks with modelled fronts, the photo fronts and the single houses' fronts. Moved as it
## was from the one big file. landmarks.gd is the class the game makes; every file of


func _find_skins() -> void:
	for t: Dictionary in SKINS:
		var zones: Array = []
		if t.has("osm"):
			# `near` picks one of several outlines that share a name (two "Pałac Branickich")
			var outline := _landmark_near(t["osm"], t["near"], 60.0) if t.has("near") else _landmark(t["osm"])
			if outline.size() < 3:
				continue
			zones.append(outline)
			# A curved plan's centre can fall outside it (Saski Crescent).
			if t.get("hull", false):
				zones.append(Geometry2D.convex_hull(outline))
		var parts: Array = t.get("at", [])
		var outlines := zones.size()
		for at: Vector2 in parts:
			var part := _outline_at(at)
			if part.size() >= 3:
				zones.append(part)
		if zones.size() != outlines + parts.size():
			continue
		# `run`: a point inside a LoD2 model that merges this building with its neighbours, whose
		# centre falls outside the outline (Pałac Uruskich, the Tyszkiewicz palace and its annex are
		# one LoD2 run): a 2 m square there joins the zone, so `skin_at` finds that run too
		# `runs`: the same for several points (a model's other blocks: St Anne's bell tower)
		var runs: Array = t.get("runs", [])
		if t.has("run"):
			runs = runs + [t["run"]]
		for r: Array in runs:
			var c := Vector2(float(r[0]), float(r[1]))
			zones.append(PackedVector2Array([c + Vector2(-1, -1), c + Vector2(1, -1), c + Vector2(1, 1), c + Vector2(-1, 1)]))
		_add_site(t["key"], zones)
		# `model`: the whole building is a model now (it replaces LoD2); the entry keeps its place in
		# the site order (tap ids) and its wall colour for the skyline (tower_colour)
		if t.get("model", false):
			if t["key"] == "kemal":
				# The shop extension covers this one mapped tree in the gap beside No. 87.
				tree_free.append([Vector2(-1647.8, 772.7), 1.0])
			if t.has("photo_front") and not sites.is_empty() and sites[-1]["key"] == t["key"]:
				sites[-1]["replaces_photo_front"] = t["photo_front"]
			continue
		if not sites.is_empty() and sites[-1]["key"] == t["key"]:
			sites[-1]["skin"] = {"mode": M_MONUMENT_FLOOD if FLOODLIT_SITES.has(t["key"]) and t["mode"] == M_MONUMENT else t["mode"], "wall": Color(t["wall"]), "roof": Color(t["roof"])}
			if t.has("steep"):
				sites[-1]["skin"]["steep"] = t["steep"]
			if t.has("upper"):
				sites[-1]["skin"]["upper"] = {"over": float(t["upper"][0]), "wall": Color(t["upper"][1])}
			if t.has("keep"):
				sites[-1]["skin"]["keep"] = PackedVector2Array(t["keep"])
			if t.has("roof_zones"):
				# `roof_zones`: [{ring: [Vector2], roof: "#hex"}]: plan polygons whose roof faces take their
				# own colour (the Archiwum UW's red tile wing inside Uruski's green LoD2 run)
				var rz: Array = []
				for z: Dictionary in t["roof_zones"]:
					rz.append({"ring": PackedVector2Array(z["ring"]), "roof": Color(z["roof"])})
				sites[-1]["skin"]["roof_zones"] = rz


# --- Domy Towarowe Centrum (the Eastern Wall) ----------------------------------------------

## R1 (docs/design/start-area-real.md): the old Kino Relax behind Junior (Złota 8, 1970, Poland's
## first 70 mm cinema), heritage-listed and reopened as the theatre Scena Relax: its name in
## letters on the roof edge the start's camera sees. Only a sign (the building stays the map's).
const RELAX_RED := Color(0.86, 0.1, 0.16)  # the red word on the yellow banner
## The word in a 3 x 5 grid, row by row from the top.
const RELAX_GLYPHS := ["110101110101101", "111100110100111", "100100100100111", "010101111101101", "101101010101101"]


# --- Plac Małachowskiego and the Presidential Palace (2026-10-31) ------------------------------

# --- street blocks with modelled fronts ------------------------------------------------------

const BLOCKS_DIR := "res://data/street_blocks"

## game/data/street_blocks/index.json lists each modelled block's id and our outline: a site
## "blk_<id>" over it. `extra` claims an L-shaped LoD2 block's box centre, which falls outside the
## outline. A skin on the same outline stays (its card and name); only the block's LoD2 goes.


# --- The Dekalog estate and the Inflancka pools (F's photos, 2026-11-07) -------------------------

## The street blocks (game/data/street_blocks) that stood in for four of them: the site builds those.
const DE_BLOCKS := ["118344657", "118344539", "279988290", "138607846"]
## The Institute next to St Anne's (Krakowskie Przedmieście 66): a model of its own since
## 2026-11-26 (churches.gd `_build_nikidw`), its street block no longer stands in for it.
const NIKIDW_BLOCK := "43281056"
## The Mansjonaria on Plac Zamkowy, likewise (old_town.gd `_build_mansjonaria`, 2026-11-26).
const MANSJONARIA_BLOCK := "101331240"

## Street blocks that stood under a landmark built whole, so the building was drawn twice (z-fighting
## walls, two roofs; check_sites lists the pairs). Looked at in the city one by one (2026-11-26):
## the landmark reads better in each, so the block goes.
const LM_BLOCKS := [
	"24881929", "24881931", "24881932", "24881933", "24881936", "23555922", "422341753",  # University houses round the yard: built whole (krakowskie_rows.gd).
	"137087743",  # Bednarska 2: built whole (krakowskie_rows.gd).
	"50228695",  # Czackiego 3/5, Dom Technika NOT: built whole (czackiego_rows.gd).
	"30621661",  # Kaskada: glass, stone screens and turret are built whole in daszynski.gd
	"151852496", "151852497",  # Plac Zamkowy by Piwna: the coloured fronts, built whole (zamkowy_rows.gd).
	"157249691",  # Kopernika 8/18: built whole with its balconies (landmarks/okolnik.gd).
	"28108685",  # Al. Jerozolimskie 32: built whole with no. 30 (aleje_mid.gd).
	"34627283", "34627284", "34627285",  # Plac Mirowski 10 and 14: built whole with their ribbon windows (street_fronts/mirowska.json).
	"29021434", "29021436", "29021440", "29021444", "29021448", "29021449", "29021451",
	"19286168", "324334230", "30611696",  # Chmielna, Złota and Emilii Plater (street_fronts/chmielna_plater.json).
	"977512065",  # Fabryka Norblina's food hall is built whole in norblin.gd
	"238169923",  # The PEPEO ŻUBR tower: shaft, glass side and base are built whole in pepeo_tower.gd
	"27568844",  # Nowy Świat 15/17: both wings and the connector take the place of this block.
	"27568846",  # Pałac Kossakowskich: the built palace takes the place of this block.
	"28126427",  # Al. Jerozolimskie 28: the avenue range and east return are built whole.
	"28513084", "28251553", "28923906",  # Pałac Branickich at Nowy Świat and its two pavilions.
	"2983925",  # Smolna 30 now owns the school quadrangle and its roof.
	"30302024", "30302026",  # Kamienica Johna and Kamienica Prażmowskich: rebuilt whole (old_town fronts fix, 2026-12-05).
	"30302033",  # Kamienica Roeslera i Hurtiga: rebuilt whole.
	"389854111",  # Prime Corporate Center is rebuilt from its shaft, wing and crown.
	"239291184",  # Warsaw Towers replaces this street-block model.
	"306124863",  # Astoria's whole office replaces this partial street block.
	"242689576", "32125677",  # Wise Point and LIFE Building: rebuilt from podium to roof.
	"1503421", "221747819", "28892242",  # ministry, city offices and competition office (row 204)
	"118254319",  # Dom Katolicki Roma: rebuilt whole in srodmiescie.gd.
	"961448731",  # Kancelaria WUM: rebuilt whole in srodmiescie.gd.
	"30620658",  # Pod Gryfami: the named whole-building mass owns this roof and corner.
	"28894937",  # Królewska 27: the ministry replaces its street block
	"13743480",  # Ministerstwo Aktywów Państwowych: whole model with an open court
	"13743479",  # Wspólna 2/4: whole model with three courts
	"1026418146",  # Wspólna 1/3: the ministry is built whole (`min_nauki`)
	"32131003",  # Nowogrodzka 45: replaced by the Telegraph Office model
	"320248206",  # Grzybowska Park: the curved office and rear wing are built whole
	"6947575",  # Atelier Residence: whole podium, terraces and attached core
	"13679068", "260448423",  # Sienna Center and Feniks: replaced by their whole models
	"140371558",  # Prosta Office Center: replaced by its whole model
	"6831881", "947208936",  # Chłodna 20 and Żelazna 79: replaced by their whole models
	"217950024",  # Słupecka 6: both wings and the link are built whole in ujazdow.gd
	"14557466", "154718759",  # Rezydencja Foksal and Restaura Górskiego
	"29021441",  # The wedge-shaped tenement at Zgoda 1 is built whole.
	"28895071", "30258364",  # Mokotowska Square and Stratos: replaced by their whole models
	"118255654",  # Nobu Hotel Warsaw: both hotel wings are built in srodmiescie.gd
	"118252397", "13384786",  # Komuna Warszawa and Wilcza 64: replaced by their whole models
	"238605131",  # Warszawa Wschodnia's suburban hall: the folded roof and service block
	"25844884", "25844922",  # Torwar II's rink and the Torwar arena, both built whole
	"28010955", "28010954", "44190667", "44190669",  # Aleje Jerozolimskie 57-63: the four houses, built whole
	"1027411715", "32132422",  # Hoserów and Warsaw Corporate Centre, rebuilt whole
	"1456269648", "1149651967",  # Prosta 28: the tower and its annex from the photos
	"1186516012", "1186516013",  # Towarowa Towers (asbud): the quarter is rebuilt whole
	"32129912",  # the blue glass tower on Plac Powstańców: its LoD2 mesh is open (see-through)
	"338542425",  # Marszałkowska 99's white slab
	"1429046485", "237168197",  # WKD entrance by Varso: the canopy and the buried station (site mw_varso, M1)
	"6520917",  # Grzybowska 77 (Bellona): the brick house from F's photos
	"905863487",  # Unique Tower's north and shoulder outline, rebuilt by the unique site
	"43281055",  # Dom Polonii (Krakowskie Przedmieście 64): built whole in churches.gd (`dom_polonii`)
	"924778878",  # Central Point's own podium and tower use one landmark site
	"147009436",  # The two Trachtenberg ranges and the courtyard link are built whole
	"141043447",  # Kino Muranów: whole complex (podium + residential blocks) rebuilt in muranow.gd
	"1871615",  # Sądy na Lesznie: the whole court model includes the façades and roofs
	"1371716",  # Pałac Mostowskich: the whole palace and its roofs are built in muranow.gd
	"50228689",  # Kredytowa 1: the whole ethnographic museum is built in plac.gd
	"28619385",  # Czackiego 3/5: Dom Technika is built whole in plac.gd
	"295124092", "699441160",  # Generation Park X and Z: rebuilt whole in wola.gd (`gpxz`)
	"947208951",  # Meridian: the whole office model includes its street front (wola.gd `meridian`)
	"2892939",  # Oxygen: the whole office ring is built in wola.gd (`oxygen`)
	"947207781",  # City Gate: the whole curved office is built in wola.gd (`city_gate`)
	"964367459",  # Stary Dom Poselski: rebuilt whole in ujazdow.gd (`stary_dom_poselski`)
	"29092781",  # Pałacyk Rembielińskiego: rebuilt whole in ujazdow.gd (`rembielinskiego`)
	"29042523",  # Willa Raua: rebuilt whole in ujazdow.gd (`willa_raua`)
	"29042524",  # Pałacyk Dziewulskich: rebuilt whole in ujazdow.gd (`dziewulskich`)
	"221947049",  # Pałac pod Karczochem: rebuilt whole in ujazdow.gd (`pod_karczochem`)
	"2387794",  # Gmach Chemii PW: rebuilt whole in srodmiescie.gd (`gmach_chemii`)
	"23486005",  # Gmach Fizyki PW: the whole model includes its roof and auditorium.
	"961448762",  # Collegium Anatomicum: both street wings are rebuilt as one volume.
	"6182253",  # Centrala NBP: replaced by the whole headquarters model
	"29092778",  # Ambasada Węgier: rebuilt whole in ujazdow.gd (`ambasada_wegier`)
	"29092777",  # Pałacyk Leszczyńskich: rebuilt whole in ujazdow.gd (`leszczynskich`)
	"996681677",  # Kamienica Szelechowa: rebuilt whole in ujazdow.gd (`szelechowa`)
	"138607835",  # Apartamenty Murano: the whole estate is built in muranow.gd (`pokorna2`)
	"238560043",  # Intraco: whole tower and podium rebuilt in muranow.gd (`intraco`)
	"1076972425",  # Intraco Prime: the separate Stawki 2B block is built whole
	"2070907",  # Kamienica Jakuba Lindelfelda: rebuilt whole in ujazdow.gd (`lindelfelda`)
	"630544014", "194448938", "12966425",  # Mokotowska 57, Myśliwiecka 11 and Górnośląska 22
	"235884187", "235884189",  # Eastern Wall: the white tower is built whole (`tower_white`)
	"84866914",  # Pałac Blanka is built whole in old_town.gd.
	"45169196", "127717716", "156960831", "27469112",  # the returns and north approach rebuilt by MDM
	"263930393",  # NSA's Boduena 3/5 wing and podium are built whole.
	"1312753929", "449271424",  # Moxy Warsaw City and ibis Styles Warszawa City in wola.gd
	"24881939",  # Pałac Tyszkiewiczów-Potockich in old_town.gd
	"1899148",  # Kamienica Wolfa Krongolda in wola.gd
	"2055160", "34627281",  # The whole Krasiński block and Lubomirski Palace.
	"b7812",  # The waterworks headquarters at Plac Starynkiewicza 5.
	# Filtry owns the precinct buildings, lawns and chamber entrances as one site.
	"44943727", "166221163", "166221164", "166221165", "166221166", "166221167",
	"166221168", "166221169", "166221170", "166221171", "166221172", "166221173",
	"166221174", "166221175", "166221176", "166221178", "177269376", "177269377",
	"177269381", "177567248", "177567249", "177567251", "217940670", "217940731",
	"217940787", "217940804", "217940835", "217941031", "217941033", "236889025",
	"236889026", "236889027", "236889028", "236893461", "236894778", "241532608",
	"241533508", "241559851", "241559852", "241559964", "319117623", "900170183",
	"900170184", "900170185", "900170186", "900170194", "900170202", "900170203",
	"900170204", "900170213", "900170225", "900170228", "900170253", "900170254",
	"900345737", "900345738", "961534266", "961534267", "961534268", "961534269",
	"961534270", "961534271", "961534272", "961541125", "961541128", "961541129",
	"961541130", "961541132", "961541141", "961541143", "961541154", "961541155",
	"961541157", "961541158", "961541159", "961541161", "961541162", "961543814",
	"961543816", "961543818", "961543820", "961543822", "961543824", "961549074",
	"961549077", "961549078", "961549079", "961549081", "961549083", "961549085",
	"961549087", "961549089", "961549090", "961549092", "961549095",
]


# Office blocks without a separate TOWERS entry.
const OFFICE_BLOCKS := ["238772839", "105154470", "947207791", "947207792"]


## Built whole by jerozolimskie.gd: Aleje Jerozolimskie 57, 53 and 49.
const JZ_BLOCKS := ["44190665", "28513067", "1630491"]

## Whole buildings modelled in nowogrodzka_offices.gd.
const NOWOGRODZKA_BLOCKS := ["32132419", "118252374", "28823435"]


func _find_blocks(tower_uses: Dictionary) -> void:
	if not FileAccess.file_exists(BLOCKS_DIR + "/index.json"):
		return
	var list = JSON.parse_string(FileAccess.get_file_as_string(BLOCKS_DIR + "/index.json"))
	if not list is Array:
		return
	# Keep the blocks available to older sector indexes that lack the new sites' outline parts.
	var replaced := {}
	for site: Dictionary in sites:
		if site.has("replaces_block"):
			replaced[site["replaces_block"]] = true
	var built := {}   # blocks a street set builds whole (a house's `blocks`)
	for doc: Dictionary in _sf_docs():
		for house: Dictionary in doc.get("houses", []):
			for id: String in house.get("blocks", []):
				built[id] = true
	for d: Dictionary in list:
		var q := _pts(d["outline"])
		if q.size() < 3 or built.has(str(d["id"])):
			continue
		var id := str(d["id"])
		if replaced.has(id) or id in DE_BLOCKS or id in LM_BLOCKS \
				or id in [CM_BLOCK, MP_BLOCK, UP_BLOCK, NIKIDW_BLOCK, MANSJONARIA_BLOCK, ZAMOYSKI_BLOCK] or id in JZ_BLOCKS or id in NOWOGRODZKA_BLOCKS:
			continue
		var key := "blk_" + id
		var zone: Array = [_largest(Geometry2D.offset_polygon(q, 1.0, Geometry2D.JOIN_MITER))]
		for e: Array in d.get("extra", []):
			var c := Vector2(e[0], e[1])
			zone.append(PackedVector2Array([c + Vector2(-2, -2), c + Vector2(2, -2), c + Vector2(2, 2), c + Vector2(-2, 2)]))
		_add_site(key, zone)
		if not sites.is_empty() and sites[-1]["key"] == key:
			sites[-1]["ring"] = q
			sites[-1]["raw"] = q
			sites[-1]["block"] = id
			sites[-1]["use"] = tower_uses.get(id, "office" if id in OFFICE_BLOCKS else "")
			if d.get("lawn", false):
				sites[-1]["lawn"] = true
			if d.has("cap"):
				sites[-1]["cap"] = d["cap"]
			if d.get("roof", false):
				sites[-1]["lod2_roof"] = true
				if d.has("eaves") and (d["eaves"] as Array).size() == q.size():
					sites[-1]["eaves"] = d["eaves"]
			if d.has("plain"):
				sites[-1]["plain"] = d["plain"]


## A covered filter bed: a flat grass plateau over the outline, lifted clear of the terrain under
## it (the real beds are raised lawns), and the block's vents and chambers stand on top of it.
func _block_lawn(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["raw"]
	var box := _box_of([ring])
	var hi := _g
	var x := box.position.x
	while x < box.end.x:
		var z := box.position.y
		while z < box.end.y:
			if Geometry2D.is_point_in_polygon(Vector2(x, z), ring):
				hi = maxf(hi, map.terrain_height(x, z))
			z += 6.0
		x += 6.0
	var lawn := Color("#7ca057")
	_prism(ring, _g - 1.0, hi + 0.35, lawn.darkened(0.12), lawn, M_STONE, M_STONE)
	_g = hi - 1.9  # their lawn lies at about 2.5 m, about the plateau's top


## A modelled block: its triangles as they are, on our ground. Walls and trim are plain stone in
## their own colours, the real panes are M_PANE (lit one by one at night), a `facade` wall takes the
## ordinary building shader's windows, roofs take the roof material. One gzipped file per block:
## u32 header size, the JSON header, then per group int16 centimetres from (ox, oz) and, for glass,
## one byte per triangle, the pane's number. Read only when its sector is built.
func _build_block(site: Dictionary) -> void:
	var raw := FileAccess.get_file_as_bytes(BLOCKS_DIR + "/" + site["block"] + ".bin")
	if raw.is_empty():
		return
	var data := raw.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var head_size := data.decode_u32(0)
	var d = JSON.parse_string(data.slice(4, 4 + head_size).get_string_from_utf8())
	var at := 4 + head_size
	_g = _ground_under(site["raw"])
	_block_lift = _stand_lift(PackedVector2Array(site["raw"]))
	_block_top = maxf(float(d["top"]), 1.0)
	var seed := fposmod(float(str(site["block"]).hash() % 1000) / 1000.0, 1.0) * 0.98 + 0.01
	if site.has("lawn"):
		_block_lawn(site)
	if site.has("cap"):  # a hall whose model leaves its middle open: a slate roof over the outline
		var slate := Color("#4f5558")
		_prism(_largest(Geometry2D.offset_polygon(site["raw"], -0.4, Geometry2D.JOIN_MITER)), _g + float(site["cap"]) - 0.4, _g + float(site["cap"]), slate, slate, M_STONE, M_STONE)
	var keep := _mode
	var office: bool = site.get("use", "") == "office"
	var pane_class := PANE_OFFICE_ROOM if office else PANE_HOME
	var ox: float = d["ox"]
	var oz: float = d["oz"]
	var top: float = d["top"]
	var piure: bool = site["block"] == PIURE_BLOCK
	# index.json `plain` (tools/block_eaves.py): the facade walls with the model's own panes in front
	var plain := {}
	for k in site.get("plain", []):
		plain[int(k)] = true
	var facade_i := -1
	var piure_wins: Array = []
	# The measured roof over the model's walls (block_fit.gd), when this block keeps one.
	var fit: BlockFit.Block = fit_block(site)
	var stood_out := PackedVector3Array()  # what the lift brought up to a bumper outside the outline
	if fit != null:
		_fit_open(site, fit, d, data, at)
	var axes := _block_axes(d, data, at, plain, HouseTypes.bay_width(-seed if office else seed))
	var row_faces := {}
	var bounds: Rect2 = site["box"]
	var street_rows: bool = map.has_method(&"street_rows_near") and map.street_rows_near(bounds.position, bounds.end)
	var wall_col := {}  # plaster colour -> area, for the pieces that close a gap under the roof
	for grp: Dictionary in d["groups"]:
		var col := Color(grp["color"])
		var role: String = grp["role"]
		var tris: int = grp["n"]
		var panes := at + tris * 18
		var wins: bool = piure and str(grp["color"]).to_lower() == PIURE_WINDOW
		for i in tris:
			if role == "facade":
				facade_i += 1  # counted before any skip: block_eaves.py numbers every facade triangle
			var q: Array[Vector3] = []
			for k in 3:
				var o := at + i * 18 + k * 6
				q.append(Vector3(data.decode_s16(o) * 0.01 + ox, _block_y(data.decode_s16(o + 2) * 0.01), data.decode_s16(o + 4) * 0.01 + oz))
			var n := (q[1] - q[0]).cross(q[2] - q[0])
			if n.length_squared() < 1e-8:
				continue
			n = n.normalized()
			if n.y < -0.3:
				n = -n
			if fit != null and not _fit_tri(fit, q, n):
				continue
			if role != "facade" and role != "glass" and plain.is_empty() and _foot_band(q, n, site["raw"]):
				continue  # before the colliders: a band nobody sees must not stop a car
			if _block_lift > 0.0 and absf(n.y) < 0.3 and _meets_bumper(q, site["raw"]):
				stood_out.append_array(q)
			if fit != null and absf(n.y) < 0.3 and role != "glass":
				wall_col[col] = float(wall_col.get(col, 0.0)) + (q[1] - q[0]).cross(q[2] - q[0]).length()
			if wins and absf(n.y) < 0.3:
				piure_wins.append([q[0], q[1], q[2], n])
			if role == "roof":
				_mode = seed
				_tri(q[0], q[1], q[2], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), 0.0)
				continue
			if absf(n.y) >= 0.3:
				_mode = M_STONE
				_tri(q[0], q[1], q[2], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), 0.0)
				continue
			var t := Vector2(-n.z, n.x).normalized()
			var ua := Vector2(Vector2(q[0].x, q[0].z).dot(t), q[0].y - _g - _block_lift)
			var ub := Vector2(Vector2(q[1].x, q[1].z).dot(t), q[1].y - _g - _block_lift)
			var uc := Vector2(Vector2(q[2].x, q[2].z).dot(t), q[2].y - _g - _block_lift)
			if role == "facade" and plain.has(facade_i):
				_mode = M_STONE  # its own modelled windows only (index.json `plain`)
				_tri(q[0], q[1], q[2], n, col, ua, ub, uc, 0.0, false)
			elif role == "facade":
				_mode = -seed if office else seed
				var axis: Array = axes.get(facade_i, [])
				if not axis.is_empty():
					if street_rows:
						_note_block_row(row_faces, axis, q, col)
					ua.x = axis[1] + Vector2(q[0].x, q[0].z).dot(axis[0]) * axis[2]
					ub.x = axis[1] + Vector2(q[1].x, q[1].z).dot(axis[0]) * axis[2]
					uc.x = axis[1] + Vector2(q[2].x, q[2].z).dot(axis[0]) * axis[2]
				_tri(q[0], q[1], q[2], n, col, ua, ub, uc, top - _block_lift, false)
			else:
				_mode = pack_pane(pane_class, data[panes + i] / 256.0, fposmod(data[panes + i] * 0.618034, 1.0)) if role == "glass" else M_STONE
				_tri(q[0], q[1], q[2], n, col, ua, ub, uc, 0.0, false)
		at = panes + (tris if role == "glass" else 0)
	if street_rows:
		_offer_block_rows(row_faces, -seed if office else seed)
	if piure:
		_piure_strips(piure_wins)
	if not plain.is_empty():
		_glaze_block(str(site["block"]), ox, oz, seed, pane_class, fit)
	if fit != null:
		_fit_skirts(fit, wall_col)
	_mode = keep
	_collide_raw(site)
	if fit != null:
		_collide_out(site, fit)
	if not stood_out.is_empty():
		map._solid(&"landmark", stood_out, _r2)


## Whether a triangle belongs to the stone band a block's model runs along the foot of its walls. The facade walls
## behind it draw doors and shops down to the pavement, and the band, over a metre high, hid their lower half
## (Filtrowa, 2027-01-01); the walls draw a plinth of their own.
func _foot_band(q: Array[Vector3], n: Vector3, ring: PackedVector2Array) -> bool:
	var level := _g + _block_lift
	var high := maxf(q[0].y, maxf(q[1].y, q[2].y)) - level
	var low := minf(q[0].y, minf(q[1].y, q[2].y)) - level
	if high < 0.5 or high > 2.2 or (low > 0.3 if absf(n.y) < 0.3 else absf(n.y) < 0.9):
		return false
	var flat: Array[Vector2] = []
	var length := 0.0
	for k in 3:
		flat.append(Vector2(q[k].x, q[k].z))
	for k in 3:
		length = maxf(length, flat[k].distance_to(flat[(k + 1) % 3]))
	var reach := 0.3 if length >= 3.0 else 0.15  # a step, a pier and a porch's cheek stand further out
	for p in flat:
		var away := INF
		for i in ring.size():
			away = minf(away, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])))
		if away > reach:
			return false  # a terrace or a ramp in front of the house
	return true


## Whether an upright triangle stands at a bumper's height outside the outline's own collider: a porch or a terrace
## that lay in the ground before the block was raised to its pavement, and that a car would now drive into.
func _meets_bumper(q: Array[Vector3], ring: PackedVector2Array) -> bool:
	var mid := (q[0] + q[1] + q[2]) / 3.0
	var ground: float = map.ground_height(mid.x, mid.z)
	if minf(q[0].y, minf(q[1].y, q[2].y)) > ground + BUMPER or maxf(q[0].y, maxf(q[1].y, q[2].y)) < ground + 0.35:
		return false
	return not Geometry2D.is_point_in_polygon(Vector2(mid.x, mid.z), ring)


## How far (m) past a block's outline one of LoD2's walls stands before the outline's own collider
## leaves a car room in front of it, and how high over the ground a car is stopped.
const OUT_WALL := 0.5
const BUMPER := 1.2


## How far the block being built stands over its lowest corner (`_stand_lift`), and its model's height.
var _block_lift := 0.0
var _block_top := 1.0


## Where the window axes of a block's facade walls stand: facade triangle -> [the wall's direction, UV.x at its
## zero, UV.x a metre]. Each flat stretch of wall gets a whole number of axes, as the measured houses do
## (map_builder.gd `_bay_fit`). They used to stand on the map's own metres, so a corner cut through whatever
## window was there and the window went on round it (F, 2027-01-01).
func _block_axes(d: Dictionary, data: PackedByteArray, at: int, plain: Dictionary, bay: float) -> Dictionary:
	var out := {}
	if bay <= 0.0:
		return out
	var origin := Vector2(float(d["ox"]), float(d["oz"]))
	var planes: Array = []  # [normal, distance along it, [[triangle, from, to], ...]]
	var i := -1
	for grp: Dictionary in d["groups"]:
		var tris: int = grp["n"]
		for k in tris if grp["role"] == "facade" else 0:
			i += 1
			if plain.has(i):
				continue
			var q: Array[Vector3] = []
			for c in 3:
				var o := at + k * 18 + c * 6
				q.append(Vector3(data.decode_s16(o) * 0.01 + origin.x, data.decode_s16(o + 2) * 0.01, data.decode_s16(o + 4) * 0.01 + origin.y))
			var up := (q[1] - q[0]).cross(q[2] - q[0])
			if up.length_squared() < 1e-8 or absf(up.normalized().y) >= 0.3:
				continue
			var n := Vector2(up.x, up.z).normalized()
			var away := Vector2(q[0].x, q[0].z).dot(n)
			var plane: Array = []
			for other: Array in planes:
				if n.dot(other[0]) > 0.9995 and absf(Vector2(q[0].x, q[0].z).dot(other[0]) - float(other[1])) < 0.12:
					plane = other
					break
			if plane.is_empty():
				plane = [n, away, []]
				planes.append(plane)
			var along := Vector2(-(plane[0] as Vector2).y, (plane[0] as Vector2).x)
			var span := Vector2(INF, -INF)
			for v in q:
				var s := Vector2(v.x, v.z).dot(along)
				span = Vector2(minf(span.x, s), maxf(span.y, s))
			(plane[2] as Array).append([i, span.x, span.y])
		at += tris * (19 if grp["role"] == "glass" else 18)
	for plane: Array in planes:
		var along := Vector2(-(plane[0] as Vector2).y, (plane[0] as Vector2).x)
		var rows: Array = plane[2]
		rows.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
		var first := 0
		while first < rows.size():
			var last := first + 1
			var end: float = rows[first][2]
			while last < rows.size() and float(rows[last][1]) <= end + 0.3:
				end = maxf(end, rows[last][2])
				last += 1
			var start: float = rows[first][1]
			var fit: Vector2 = map._bay_fit(absf(start) + absf(plane[1]), end - start, bay)
			for r in range(first, last):
				out[int(rows[r][0])] = [along, fit.x - start * fit.y, fit.y, Vector2(plane[1], start)]
			first = last
	return out


## Keep only model triangles that were drawn, after the measured roof's clipping rules.
func _note_block_row(faces: Dictionary, axis: Array, q: Array[Vector3], col: Color) -> void:
	var dir: Vector2 = axis[0]
	var n := Vector2(dir.y, -dir.x)
	var key := Vector4(dir.x, dir.y, axis[3].x, axis[3].y)
	var span: Array = faces.get_or_add(key, [INF, -INF, INF, -INF, INF, -INF, col])
	for v in q:
		var p := Vector2(v.x, v.z)
		var u := p.dot(dir)
		var away := p.dot(n)
		span[0] = minf(span[0], u)
		span[1] = maxf(span[1], u)
		span[2] = minf(span[2], v.y)
		span[3] = maxf(span[3], v.y)
		span[4] = minf(span[4], away)
		span[5] = maxf(span[5], away)


## Block UV.y counts from the model's lifted foot, so use that same first-floor datum.
func _offer_block_rows(faces: Dictionary, style: float) -> void:
	var level := _g + _block_lift
	var no_covers: Array[Rect2] = []
	for key: Vector4 in faces:
		var span: Array = faces[key]
		if span[2] > level + 0.3:
			continue
		var dir := Vector2(key.x, key.y)
		var n := Vector2(dir.y, -dir.x)
		var a := dir * float(span[0]) + n * float(span[5])
		map.offer_street_wall(a, dir, n, span[1] - span[0], level, style, span[3], span[5] - span[4], "block", no_covers, -INF, [[0.0, span[1] - span[0], span[6]]])


## The height of a block model's point `h` over its own foot. The model was drawn on flat ground and stood
## on the lowest corner of its outline, so on a slope its ground floor lay under the pavement (Marszałkowska 76
## on Hoża: 1.7 m). Its storeys now start at the pavement and close up a little so that the roof stays
## where it was measured; the foot of its walls stays in the ground.
func _block_y(h: float) -> float:
	if _block_lift == 0.0 or h < 0.1:
		return _g + h
	return _g + h + _block_lift * (1.0 - clampf(h / _block_top, 0.0, 1.0))


## LoD2's walls are no longer drawn or solid once the block's model has them (map_builder.gd
## `_give_block`), and the block's collider is its outline from the map. Where a wall stands out past
## that outline (a bay, a deeper wing, or a measured wall the model lacks, drawn by `_fit_skirts`), the
## measured one stays solid, so a car does not drive into the front (check_colliders.gd kind T).
func _collide_out(site: Dictionary, fit: BlockFit.Block) -> void:
	var ring: PackedVector2Array = site["raw"]
	var faces := PackedVector3Array()
	for q in fit.out_walls(ring, OUT_WALL):
		var low := minf(q[0].y, minf(q[1].y, q[2].y))
		var mid := (q[0] + q[1] + q[2]) / 3.0
		if low < map.ground_height(mid.x, mid.z) + BUMPER:
			faces.append_array(q)
	if not faces.is_empty():
		map._solid(&"landmark", faces, _r2)


## The measured roof over a modelled block that keeps one, or null (its own roof, or none here).
func fit_block(site: Dictionary) -> BlockFit.Block:
	return block_fit.block((site["zone"] as Array)[0]) if block_fit != null and site.has("lod2_roof") else null


## Reads the model once before it is drawn, for its towers (BlockFit.Block.cap) and
## for the wings nothing roofs (close_open).
func _fit_open(site: Dictionary, fit: BlockFit.Block, d: Dictionary, data: PackedByteArray, at: int) -> void:
	var up: Array = []
	var lids: Array[PackedVector2Array] = []
	for grp: Dictionary in d["groups"]:
		var tris: int = grp["n"]
		for i in tris if grp["role"] != "glass" else 0:
			var q: Array[Vector3] = []
			for k in 3:
				var o := at + i * 18 + k * 6
				q.append(Vector3(data.decode_s16(o) * 0.01 + float(d["ox"]), _block_y(data.decode_s16(o + 2) * 0.01),
						data.decode_s16(o + 4) * 0.01 + float(d["oz"])))
			var c := (q[1] - q[0]).cross(q[2] - q[0])
			if c.length_squared() < 1e-8:
				continue
			var n := c.normalized()
			if absf(n.y) < 0.3:
				up.append([q[0], q[1], q[2], n])
				fit.note(q)
			elif c.length() > 2.0 and minf(q[0].y, minf(q[1].y, q[2].y)) > _g + 2.0:
				lids.append(PackedVector2Array([Vector2(q[0].x, q[0].z), Vector2(q[1].x, q[1].z), Vector2(q[2].x, q[2].z)]))
		at += tris * (19 if grp["role"] == "glass" else 18)
	var slate := Color("#5a5f66")
	_mode = M_STONE
	for q: Array[Vector3] in fit.close_open(site["raw"], up, lids):
		_tri(q[0], q[1], q[2], Vector3.UP, slate, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), 0.0)


## A model triangle brought down to the roof over it (`q` changes). False when nothing of it is
## left to draw: an upright one pressed flat.
static func _fit_tri(fit: BlockFit.Block, q: Array[Vector3], n: Vector3) -> bool:
	var moved := 0
	for k in 3:
		var y := fit.cap(q[k])
		if y < q[k].y - 0.001:
			q[k].y = y
			moved += 1
	if absf(n.y) < 0.3:
		if moved > 0:
			var m := (q[1] - q[0]).cross(q[2] - q[0])
			if m.length() < 0.004 or absf(m.normalized().y) > 0.7:
				return false
		fit.drawn(q)
	return true


func _fit_skirts(fit: BlockFit.Block, wall_col: Dictionary) -> void:
	var col := Color("#b8ada0")
	var most := 0.0
	for c: Color in wall_col:
		if float(wall_col[c]) > most:
			most = wall_col[c]
			col = c
	_mode = M_STONE
	for s: Array in fit.skirts():
		_tri(s[0], s[1], s[2], s[3], col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), 0.0, false)


## game/data/street_blocks/panes.json (tools/block_eaves.py), read once when the first block is built.
static var _pane_map: Dictionary = {}
static var _pane_map_read := false
static var _pane_lock := Mutex.new()


## The glass behind the model's own window frames on its `plain` walls: one M_PANE quad per frame box,
## lit at night like the kit's panes, in front of the wall and behind the frames. Without it the
## frames stood on blank plaster; before 2026-12-05 the building shader's own windows stood there,
## out of step with the frames (F's Plac Zamkowy shot).
func _glaze_block(id: String, ox: float, oz: float, seed: float, pane_class: int, fit: BlockFit.Block = null) -> void:
	_pane_lock.lock()  # sectors build on the streamer's worker
	if not _pane_map_read:
		_pane_map_read = true
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(BLOCKS_DIR + "/panes.json"))
		if parsed is Dictionary:
			_pane_map = parsed
	var list: Array = _pane_map.get(id, [])
	_pane_lock.unlock()
	var glass := Color("#2f3b44")
	for i in range(0, list.size() - 7, 8):
		var a := Vector2(float(list[i]) + ox, float(list[i + 1]) + oz)
		var b := Vector2(float(list[i + 2]) + ox, float(list[i + 3]) + oz)
		var y0 := _block_y(float(list[i + 4]))
		var y1 := _block_y(float(list[i + 5]))
		if fit != null:
			y1 = minf(fit.cap(Vector3(a.x, y1, a.y)), fit.cap(Vector3(b.x, y1, b.y)))
			if y1 - y0 < 0.3:
				continue  # its frame lies under the roof now
		var n := Vector3(float(list[i + 6]), 0.0, float(list[i + 7]))
		_mode = pack_pane(pane_class, fposmod(seed * 7.31 + i * 0.1373, 1.0), fposmod(seed * 3.17 + i * 0.618034, 1.0))
		_quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n, glass)


## Block fronts with the model's own windows: their `facade` walls took the building shader's
## windows too, two grids of different panes and sills over each other (F, 2026-11-26, Kamienica
## Roesslera i Hurtiga opposite St Anne's: "some have artifacts"; again 2026-12-05, Kamienica Johna
## on Plac Zamkowy: "badly overlaid fronts"). The first fix listed one block by hand; the cause was
## that nothing looked for the model's panes. tools/block_eaves.py now finds every such wall and
## writes it into index.json `plain` (verify step blockeaves fails when stale); they are plain plaster.


## HOTEL PIURE (Widok 9, F's photos 2026-11-11): the street block's white panel fronts carry a
## beige textured strip beside every window, lit from below at dusk, on the window's right on one
## floor and its left on the next, so the fronts read as the real staggered weave. Built from the
## block's own window boxes on its two long fronts (LORETKA's frame, `loretka_plan`): a strip
## stands on the window's outer face, beside it, unless another window is there.
const PIURE_BLOCK := "28759008"
const PIURE_WINDOW := "#55717b"
const PIURE_STRIP := Color("#e2d3b2")
const PIURE_STRIP_W := 0.55
const PIURE_STRIP_GAP := 0.05
const PIURE_FLOOR := 3.8   # the block's storey (its windows start at 4.68 m and repeat every 3.8 m)


func _piure_strips(wins: Array) -> void:
	var plan := loretka_plan(data)
	if plan.is_empty() or wins.is_empty():
		return
	_o = plan["o"]
	_a = plan["a"]
	_b = plan["b"]
	var mid := (float(plan["v1"]) + 1.3) * 0.5
	# Each window box's outer face on a long front: [front (-1 the frame's own side, +1 the far
	# one), u0, u1, y0, y1, v of the face], keyed by its rectangle (a quad's two triangles share it).
	var rects := {}
	for w: Array in wins:
		var n: Vector3 = w[3]
		var along_b := Vector2(n.x, n.z).dot(_b)
		if absf(along_b) < 0.9:
			continue
		var us := PackedFloat32Array()
		var vs := 0.0
		var y0 := INF
		var y1 := -INF
		for k in 3:
			var p: Vector3 = w[k]
			var d := Vector2(p.x, p.z) - _o
			us.append(d.dot(_a))
			vs += d.dot(_b) / 3.0
			y0 = minf(y0, p.y)
			y1 = maxf(y1, p.y)
		var front := -1 if vs < mid else 1
		if (along_b > 0.0) != (front > 0):
			continue  # the box's inner face
		var u0 := minf(us[0], minf(us[1], us[2]))
		var u1 := maxf(us[0], maxf(us[1], us[2]))
		if u1 - u0 < 0.8 or y1 - y0 < 1.5 or y1 - y0 > 3.5:
			continue
		var key := "%d:%.1f:%.1f:%.1f" % [front, u0, u1, y0]
		var r: Array = rects.get(key, [front, u0, u1, y0, y1, vs])
		r[5] = minf(float(r[5]), vs) if front < 0 else maxf(float(r[5]), vs)
		rects[key] = r
	var list := rects.values()
	_mode = M_LAMP
	for r: Array in list:
		var front: int = r[0]
		var u0: float = r[1]
		var u1: float = r[2]
		var y0: float = r[3]
		var y1: float = r[4]
		var floor_i := roundi((y0 - _g) / PIURE_FLOOR)
		var right := floor_i % 2 == 0
		for attempt in 2:
			var su := u1 + PIURE_STRIP_GAP + PIURE_STRIP_W * 0.5 if right else u0 - PIURE_STRIP_GAP - PIURE_STRIP_W * 0.5
			if not _piure_free(list, r, su, y0, y1):
				right = not right
				continue
			# 10 cm proud of the window's face (outwards is -_b on the near front, +_b on the far
			# one), 4 cm into it.
			var cv := float(r[5]) + 0.03 * front
			_lbox(su, cv, PIURE_STRIP_W * 0.5, 0.07, y0, y1, PIURE_STRIP, M_LAMP, PIURE_STRIP)
			break
	_mode = M_STONE


## Whether a strip centred at `su` from y0 to y1 on `own`'s front keeps clear of every other window.
func _piure_free(list: Array, own: Array, su: float, y0: float, y1: float) -> bool:
	var h := PIURE_STRIP_W * 0.5 + 0.05
	for r: Array in list:
		if r == own or int(r[0]) != int(own[0]):
			continue
		if float(r[4]) <= y0 + 0.1 or float(r[3]) >= y1 - 0.1:
			continue
		if float(r[2]) > su - h and float(r[1]) < su + h:
			return false
	return true
const GG_N := Vector2(-32.1, 763.1)  # the street front's north corner, on Aleje Ujazdowskie
const GG_S := Vector2(-27.7, 793.6)
const GG_BASE := Color("#b3ada0")    # the smooth plinth and the gate's plain stone
const GG_BLOCK := Color("#a89b84")   # the vermiculated blocks of the two lower storeys
const GG_JOINT := Color("#7d7260")   # the joints between them
const GG_UPPER := Color("#bdb5a4")   # the smooth ashlar of the three upper storeys
const GG_PALE := Color("#cfc8b8")
const GG_FRAME := Color("#e9e8e3")
const GG_GLASS := Color("#2e3840")
const GG_IRON := Color("#25272a")
const GG_WOOD := Color("#4a2c20")
const GG_MARBLE := Color("#f0ede6")  # the atlantes are the palest thing on the street
const GG_BAY := 3.42
## Heights over the pavement, measured on the June 2026 Street View panorama (pano YQ6Nc, 16.7 m from
## the front): the plinth, the ground windows, the first floor's, the long balcony, the upper sills.
const GG_PLINTH := 1.85
const GG_GATE_SPRING := 4.3
const GG_GATE_R := 1.23
const GG_SMALL_SLAB := 6.9
const GG_LONG_SLAB := 12.45
const GG_UPPER_ROWS := [[13.0, 3.1], [17.85, 2.7], [22.6, 2.65]]  # [sill, height]
const GG_CORNICE := 27.5
const GG_GIANT_U := 2.1  # a giant's plinth from the gate's middle


## A point on the front: `u` along it, `y` over the ground, `v` out of the wall.
func _gg_at(u: float, y: float, v: float) -> Vector3:
	var p := _w(u, v)
	return Vector3(p.x, _g + y, p.y)


## A limb, a trunk or a fold of cloth: `n`-sided rings along `pts` (each Vector3(u, y, v) on the front),
## `radii` the half width and half depth at each, closed at both ends. The faces carry wall coordinates,
## so the floodlight takes them (a `_beam` has none: the old giants' arms stayed black at night), and
## a tone by which way they face, as marble lit from the pavement: chests bright, undersides deep, and
## the sides still pale (at 0.78 the men turned charcoal seen along the street).
func _gg_tube(pts: Array[Vector3], radii: Array[Vector2], n: int, col: Color) -> void:
	var rings: Array[PackedVector3Array] = []
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var ref := Vector3(0, 0, 1) if absf(t.z) < 0.85 else Vector3(0, 1, 0)
		var x := t.cross(ref).normalized()
		var z := x.cross(t).normalized()
		var ring := PackedVector3Array()
		for k in n:
			var a := TAU * (k + 0.5) / n
			ring.append(pts[i] + x * cos(a) * radii[i].x + z * sin(a) * radii[i].y)
		rings.append(ring)
	for i in rings.size() - 1:
		var mid := (pts[i] + pts[i + 1]) * 0.5
		for k in n:
			var q := (k + 1) % n
			_gg_face(rings[i][k], rings[i][q], rings[i + 1][q], mid, col)
			_gg_face(rings[i][k], rings[i + 1][q], rings[i + 1][k], mid, col)
	for i: int in [0, rings.size() - 1]:
		var inner := pts[1] if i == 0 else pts[i - 1]
		for k in range(1, n - 1):
			_gg_face(rings[i][0], rings[i][k], rings[i][k + 1], inner, col)


## One face of a giant, a, b, c in (u, y, v), turned away from `inside`.
func _gg_face(a: Vector3, b: Vector3, c: Vector3, inside: Vector3, col: Color) -> void:
	var nl := (b - a).cross(c - a)
	if nl.length_squared() < 1e-9:
		return
	nl = nl.normalized()
	if nl.dot((a + b + c) / 3.0 - inside) < 0.0:
		nl = -nl
	var lit := clampf(0.5 + 0.5 * nl.dot(Vector3(0.35, 0.12, 0.93)), 0.0, 1.0)
	var tone := col.darkened(0.55 * (1.0 - lit))
	var n := Vector3(_a.x * nl.x + _b.x * nl.z, nl.y, _a.y * nl.x + _b.y * nl.z)
	_tri(_gg_at(a.x, a.y, a.z), _gg_at(b.x, b.y, b.z), _gg_at(c.x, c.y, c.z), n, tone,
			Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y), 12.0, false)


## `_gg_tube` for a giant at `u`, points given as [towards the gate, height, out of the wall, half width, half
## depth]; `s` is 1 when the gate is on +u.
func _gg_part(u: float, s: float, rows: Array, n: int, col: Color) -> void:
	var pts: Array[Vector3] = []
	var radii: Array[Vector2] = []
	for r: Array in rows:
		pts.append(Vector3(u + s * float(r[0]), float(r[1]), _face + float(r[2])))
		radii.append(Vector2(float(r[3]), float(r[4])))
	_gg_tube(pts, radii, n, col)


## One of the two atlantes, 4.4 m from the plinth to the block on their hands. They are two different
## men (Street View close-ups, June 2026): the north one (`north`) twists away with his bearded head out
## over the pavement, one arm wrapped across his chest, his knee up on a beast's head; the south one
## stands square, both elbows raised and the head thrown back between them, a cloth falling from his hip.
func _gg_giant(u: float, s: float, north: bool) -> void:
	var m := GG_MARBLE
	var cloth := GG_MARBLE.darkened(0.06)
	var rock := GG_MARBLE.darkened(0.14)
	if north:
		_gg_part(u, s, [[0.1, 1.75, 0.85, 0.78, 0.62], [0.2, 2.1, 0.85, 0.66, 0.55], [0.38, 2.5, 0.9, 0.44, 0.42], [0.42, 2.85, 0.95, 0.3, 0.32]], 7, rock)
		_gg_part(u, s, [[0.5, 2.62, 1.2, 0.2, 0.2], [0.42, 2.45, 1.5, 0.15, 0.15], [0.4, 2.36, 1.66, 0.09, 0.08]], 6, rock)  # the beast's muzzle
		# hips, waist, ribs, shoulders: an S from the gate side up and outwards
		_gg_part(u, s, [[0.3, 3.7, 0.86, 0.3, 0.28], [0.32, 4.0, 0.86, 0.42, 0.35], [0.28, 4.35, 0.85, 0.36, 0.29], [0.16, 4.7, 0.9, 0.42, 0.33],
				[0.0, 5.1, 0.95, 0.55, 0.38], [-0.08, 5.4, 0.92, 0.56, 0.32], [-0.14, 5.62, 0.9, 0.3, 0.22]], 9, m)
		# the outer leg, long and straight down to the plinth's corner
		_gg_part(u, s, [[0.14, 3.95, 0.92, 0.29, 0.29], [-0.06, 3.55, 1.05, 0.27, 0.28], [-0.26, 3.15, 1.12, 0.19, 0.2], [-0.4, 2.8, 1.02, 0.2, 0.21],
				[-0.58, 2.3, 0.96, 0.12, 0.13], [-0.64, 1.98, 0.96, 0.12, 0.13]], 7, m)
		_gg_part(u, s, [[-0.62, 1.86, 0.86, 0.13, 0.11], [-0.7, 1.87, 1.12, 0.14, 0.11], [-0.75, 1.82, 1.38, 0.13, 0.06]], 6, m)
		# the gate-side knee up on the beast
		_gg_part(u, s, [[0.38, 3.9, 0.92, 0.3, 0.29], [0.62, 3.6, 1.2, 0.27, 0.27], [0.78, 3.28, 1.42, 0.2, 0.2], [0.76, 3.02, 1.22, 0.18, 0.18],
				[0.66, 2.7, 0.95, 0.13, 0.13], [0.6, 2.55, 0.82, 0.1, 0.1]], 7, m)
		# the cloth over the hip
		_gg_part(u, s, [[0.4, 4.12, 0.84, 0.42, 0.37], [0.5, 3.86, 0.86, 0.42, 0.4], [0.66, 3.5, 0.84, 0.3, 0.3], [0.74, 2.95, 0.72, 0.18, 0.2], [0.7, 2.6, 0.66, 0.1, 0.12]], 7, cloth)
		# the gate-side arm: up, elbow out, the hand on the block
		_gg_part(u, s, [[0.3, 5.42, 0.92, 0.2, 0.2], [0.6, 5.66, 1.02, 0.18, 0.18], [0.84, 5.92, 1.02, 0.15, 0.15], [0.6, 6.02, 1.05, 0.13, 0.13], [0.3, 6.2, 1.0, 0.1, 0.1]], 6, m)
		# the outer arm across the chest, its forearm standing up by the face
		_gg_part(u, s, [[-0.52, 5.4, 0.98, 0.2, 0.2], [-0.62, 5.08, 1.24, 0.18, 0.18], [-0.44, 4.86, 1.46, 0.15, 0.15], [-0.02, 5.08, 1.46, 0.14, 0.14],
				[0.2, 5.5, 1.32, 0.12, 0.12], [0.24, 5.9, 1.2, 0.1, 0.1], [0.18, 6.2, 1.1, 0.1, 0.09]], 6, m)
		# the head, bowed out over the street, with its beard and hair
		_gg_part(u, s, [[-0.16, 5.55, 0.98, 0.15, 0.15], [-0.3, 5.62, 1.18, 0.17, 0.19], [-0.36, 5.84, 1.2, 0.22, 0.25], [-0.34, 6.06, 1.14, 0.2, 0.22], [-0.3, 6.18, 1.08, 0.1, 0.11]], 8, m)
		_gg_part(u, s, [[-0.36, 5.74, 1.36, 0.13, 0.09], [-0.36, 5.56, 1.38, 0.1, 0.09], [-0.34, 5.42, 1.34, 0.04, 0.04]], 5, cloth)
		return
	_gg_part(u, s, [[0.05, 1.75, 0.85, 0.72, 0.6], [0.1, 2.0, 0.85, 0.6, 0.5], [0.18, 2.35, 0.8, 0.4, 0.36], [0.22, 2.75, 0.76, 0.22, 0.22]], 7, rock)
	_gg_part(u, s, [[0.02, 3.68, 0.86, 0.3, 0.27], [0.02, 3.95, 0.87, 0.42, 0.33], [0.1, 4.3, 0.88, 0.35, 0.28], [0.18, 4.65, 0.93, 0.42, 0.33],
			[0.24, 5.05, 0.98, 0.54, 0.38], [0.2, 5.38, 0.96, 0.58, 0.32], [0.14, 5.62, 0.9, 0.32, 0.22]], 9, m)
	# the outer leg carries the weight, striding away from the gate
	_gg_part(u, s, [[-0.12, 3.92, 0.92, 0.29, 0.29], [-0.18, 3.55, 1.08, 0.27, 0.28], [-0.26, 3.16, 1.16, 0.19, 0.2], [-0.36, 2.8, 1.06, 0.2, 0.21],
			[-0.5, 2.3, 0.98, 0.12, 0.13], [-0.54, 1.98, 0.98, 0.12, 0.13]], 7, m)
	_gg_part(u, s, [[-0.52, 1.86, 0.88, 0.13, 0.11], [-0.58, 1.87, 1.14, 0.14, 0.11], [-0.62, 1.82, 1.4, 0.13, 0.06]], 6, m)
	# the gate-side thigh forward, its shin folded back on the rock
	_gg_part(u, s, [[0.2, 3.9, 0.92, 0.29, 0.28], [0.42, 3.62, 1.16, 0.26, 0.26], [0.56, 3.34, 1.32, 0.2, 0.2], [0.54, 3.05, 1.12, 0.17, 0.18],
			[0.46, 2.65, 0.86, 0.13, 0.14], [0.42, 2.4, 0.76, 0.1, 0.1]], 7, m)
	# the cloth: a roll round the hips and the long fall between the legs
	_gg_part(u, s, [[-0.36, 3.98, 1.0, 0.13, 0.13], [0.02, 3.88, 1.24, 0.13, 0.12], [0.38, 4.04, 1.08, 0.12, 0.12]], 5, cloth)
	_gg_part(u, s, [[0.08, 3.98, 1.12, 0.2, 0.12], [0.1, 3.5, 1.2, 0.17, 0.12], [0.16, 2.9, 1.16, 0.2, 0.13], [0.2, 2.3, 1.1, 0.26, 0.17], [0.22, 1.9, 1.08, 0.3, 0.2]], 6, cloth)
	# both elbows high, the hands meeting behind the head under the block
	_gg_part(u, s, [[0.66, 5.36, 0.94, 0.2, 0.2], [0.8, 5.68, 1.06, 0.19, 0.19], [0.82, 5.98, 1.14, 0.15, 0.15], [0.58, 6.1, 1.0, 0.13, 0.13], [0.3, 6.18, 0.84, 0.1, 0.1]], 6, m)
	_gg_part(u, s, [[-0.26, 5.38, 0.96, 0.21, 0.21], [-0.32, 5.72, 1.14, 0.19, 0.19], [-0.24, 6.02, 1.28, 0.15, 0.15], [-0.04, 6.12, 1.08, 0.13, 0.13], [0.12, 6.18, 0.86, 0.1, 0.1]], 6, m)
	_gg_part(u, s, [[0.2, 5.55, 0.94, 0.15, 0.15], [0.24, 5.7, 1.08, 0.18, 0.2], [0.26, 5.92, 1.08, 0.2, 0.22], [0.24, 6.12, 1.0, 0.13, 0.14]], 8, m)
	# the beast's skin over the outer shoulder
	_gg_part(u, s, [[-0.3, 5.7, 0.78, 0.2, 0.2], [-0.4, 5.4, 0.8, 0.27, 0.2], [-0.3, 5.05, 0.78, 0.24, 0.18], [-0.32, 4.65, 0.76, 0.2, 0.15], [-0.2, 4.2, 0.76, 0.18, 0.14], [-0.3, 3.8, 0.74, 0.1, 0.1]], 6, cloth)


## The vermiculated blocks between two u from y0 to y1 (over the ground), one course every 0.6 m:
## each a face proud of the joints with a worm-eaten patch a tone darker or lighter by its place.
func _gg_blocks(u0: float, u1: float, y0: float, y1: float) -> void:
	var courses := maxi(1, roundi((y1 - y0) / 0.6))
	var h := (y1 - y0) / courses
	for c in courses:
		var y := _g + y0 + c * h
		var r := _hash01(u0 + c * 0.37, y0 + c)
		var tone := GG_BLOCK.lightened(0.1 * r) if r > 0.45 else GG_BLOCK.darkened(0.16 * (0.45 - r))
		_kquad(u0 + 0.04, u1 - 0.04, y + 0.045, y + h - 0.045, _face + 0.045, tone)
		# the relief: short worm marks in two rows, shifted from block to block
		var w := u1 - u0 - 0.3
		var marks := maxi(3, roundi(w / 0.24))
		for m in marks:
			var a := u0 + 0.15 + w * (m + 0.4 * _hash01(u0 + m * 1.7, y)) / marks
			var up := y + h * (0.2 if m % 2 == 0 else 0.55) + h * 0.16 * _hash01(y + m * 2.3, u0)
			_kquad(a, a + w * 0.62 / marks, up, up + 0.075, _face + 0.07, tone.darkened(0.17))


## A black scroll console under an iron balcony, one plate 0.26 m wide: deep at the top, its nose rounded,
## then sweeping back to the wall in a curl. `y` absolute, the balcony's underside.
func _gg_console(u: float, y: float, drop: float, depth: float) -> void:
	var iron := GG_IRON.lightened(0.18)
	var side: Array[Vector2] = []  # [out of the wall, under the balcony], in shares of depth and drop
	for q: Array in [[1.0, 0.0], [1.0, 0.16], [0.84, 0.32], [0.52, 0.42], [0.36, 0.62], [0.36, 0.84], [0.2, 1.0], [0.0, 1.0]]:
		side.append(Vector2(_face + depth * float(q[0]), y - _g - drop * float(q[1])))
	var root := Vector2(_face, y - _g)
	var inside := Vector3(u, root.y - drop * 0.2, _face + depth * 0.2)
	for i in side.size() - 1:
		var a := side[i]
		var b := side[i + 1]
		for d: float in [-0.13, 0.13]:
			_gg_face(Vector3(u + d, root.y, root.x), Vector3(u + d, a.y, a.x), Vector3(u + d, b.y, b.x), inside, iron)
		_gg_face(Vector3(u - 0.13, a.y, a.x), Vector3(u + 0.13, a.y, a.x), Vector3(u + 0.13, b.y, b.x), inside, iron)
		_gg_face(Vector3(u - 0.13, a.y, a.x), Vector3(u + 0.13, b.y, b.x), Vector3(u - 0.13, b.y, b.x), inside, iron)


## An ornate iron rail on the front plane at `v`, from u0 to u1, foot at y (absolute): rails, bars and,
## with `rich`, a scroll band of lozenges and a round medallion in the middle of every bay.
func _gg_rail(u0: float, u1: float, y: float, v: float, rich: bool) -> void:
	var h := 1.15
	for r: float in [0.04, h - 0.26, h - 0.06]:
		_kquad(u0, u1, y + r, y + r + 0.07, v + 0.02, GG_IRON)
	var step := 0.19
	var n := maxi(2, roundi((u1 - u0) / step))
	for k in n + 1:
		var u := lerpf(u0, u1, float(k) / n)
		_kquad(u - 0.024, u + 0.024, y, y + h, v, GG_IRON)
	if not rich:
		return
	var m := maxi(2, roundi((u1 - u0) / 0.55))
	for k in m:
		var a := lerpf(u0, u1, float(k) / m)
		var b := lerpf(u0, u1, float(k + 1) / m)
		_kdiag(a, y + 0.1, b, y + h - 0.26, 0.035, v + 0.03, GG_IRON)
		_kdiag(a, y + h - 0.26, b, y + 0.1, 0.035, v + 0.03, GG_IRON)


## A round iron medallion on a rail, `r` in radius.
func _gg_medal(u: float, y: float, v: float, r: float) -> void:
	for ring: Array in [[1.0, GG_IRON, 0.055], [0.74, GG_IRON.lightened(0.3), 0.08], [0.5, GG_IRON, 0.105]]:
		for k in 8:
			var a0 := TAU * k / 8.0
			var a1 := TAU * (k + 1) / 8.0
			_ktri(u, y, u + cos(a0) * r * ring[0], y + sin(a0) * r * ring[0], u + cos(a1) * r * ring[0], y + sin(a1) * r * ring[0], v + ring[2], ring[1])


## The street front on Aleje Ujazdowskie 24, 30.8 m and nine bays, from the June 2026 panoramas: a smooth
## plinth with cellar lights, two tall storeys of vermiculated blocks, the iron balcony along the whole
## front on black scrolls, three storeys of smooth stone with four fluted giant pilasters round the
## middle, two iron balconies, the deep bracketed cornice, and the gate between its two giants.
func _build_gigantami(site: Dictionary) -> void:
	_o = GG_N
	_a = (GG_S - GG_N).normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the front
	kit_face(0.44)  # LoD2's own wall leans out to 0.39 m at the north end
	kit_night("flats_warm", 27.0)
	var width := GG_N.distance_to(GG_S)
	var mid := width * 0.5
	_g = _ground_under(_pts(GG_OUTLINE))
	var g := _g
	kit_wall(0.0, width, g - 0.3, g + GG_PLINTH, GG_BASE.darkened(0.2))  # street lamps wash its foot at night
	kit_wall(0.0, width, g + GG_PLINTH, g + GG_LONG_SLAB - 0.35, GG_JOINT)
	kit_wall(0.0, width, g + GG_LONG_SLAB - 0.35, g + GG_CORNICE, GG_UPPER)
	var hw := 0.88
	var gate_half := 2.3  # the gate's plain stone each side of its middle
	kit_ledge(0.0, mid - gate_half, g + GG_PLINTH - 0.12, 0.12, GG_BASE.lightened(0.08), 0.06)
	kit_ledge(mid + gate_half, width, g + GG_PLINTH - 0.12, 0.12, GG_BASE.lightened(0.08), 0.06)
	# Each pier is one block wide from window to window, as on the real house; a bay draws the pier on its
	# right (the first bay also the end pier on its left).
	for k in 9:
		var u := mid + (k - 4) * GG_BAY
		var near := absi(k - 4) == 1  # the plain stone of the gate takes their inner pier
		var right := width if k == 8 else u + GG_BAY - hw - 0.2
		_gg_blocks(u + hw + 0.2, right, 8.0, GG_LONG_SLAB - 0.4)
		_gg_blocks(u - hw - 0.2, u + hw + 0.2, 11.35, GG_LONG_SLAB - 0.4)
		if k == 4:
			kit_casement(u, g + 7.35, 3.75, 0.85, GG_FRAME, GG_GLASS, Bars.TEE, false, GG_BASE)
			continue
		if k == 0:
			_gg_blocks(0.0, u - hw - 0.2, GG_PLINTH, 8.0)
			_gg_blocks(0.0, u - hw - 0.2, 8.0, GG_LONG_SLAB - 0.4)
		if k != 3:
			_gg_blocks(u + hw + 0.2, right, GG_PLINTH, 8.0)
		if not near:
			_kquad(u - 0.5, u + 0.5, g + 0.72, g + 1.32, _face + 0.03, GG_JOINT.darkened(0.55))  # a cellar light
		_gg_blocks(u - hw - 0.2, u + hw + 0.2, 6.15, 8.0)
		# the tall ground window, its barred transom and the iron tray at its foot; the first floor's
		# (never lit beside the gate: a bright pane there swallows the giant before it)
		kit_casement(u, g + 1.98, 3.95, hw, GG_FRAME, GG_GLASS, Bars.TEE, false, GG_BASE, not near)
		for q: float in [-0.66, -0.33, 0.33, 0.66]:
			_kquad(u + q * hw - 0.018, u + q * hw + 0.018, g + 4.62, g + 5.76, _face + 0.13, GG_FRAME)
		_kquad(u - hw, u + hw, g + 5.16, g + 5.2, _face + 0.135, GG_FRAME)
		_kbox(u - hw - 0.06, u + hw + 0.06, _face, _face + 0.24, g + 1.95, g + 2.42, GG_IRON)
		kit_casement(u, g + 8.2, 2.95, 0.85, GG_FRAME, GG_GLASS, Bars.TEE, false, GG_BASE, not near)
		kit_ledge(u - 1.1, u + 1.1, g + 7.95, 0.16, GG_BASE, 0.18)
	# The upper storeys: ashlar joints, plain framed windows, reliefs under the middle three.
	var y := GG_LONG_SLAB + 0.6
	while y < GG_CORNICE - 1.4:
		_kquad(0.0, width, g + y, g + y + 0.045, _face + 0.028, GG_UPPER.darkened(0.16))
		y += 0.62
	# (each layer stands over 2 cm off the one behind it, or it flickers from across the street)
	var ashlar := _face
	kit_face(ashlar + 0.03)
	for k in 9:
		var u := mid + (k - 4) * GG_BAY
		for r: Array in GG_UPPER_ROWS:
			kit_casement(u, g + float(r[0]), r[1], 0.8, GG_FRAME, GG_GLASS, Bars.TEE, true, GG_PALE)
		if absi(k - 4) <= 1:  # the carved trophies
			kit_cartouche(u, g + 16.45, 1.5, 1.05, GG_PALE)
			_kquad(u - 1.05, u + 1.05, g + 16.7, g + 17.1, ashlar + 0.055, GG_PALE.darkened(0.12))
			kit_cartouche(u, g + 21.2, 1.0, 0.7, GG_PALE.darkened(0.05))
	kit_face(ashlar)
	var axes := [mid - 1.5 * GG_BAY, mid - 0.5 * GG_BAY, mid + 0.5 * GG_BAY, mid + 1.5 * GG_BAY]
	kit_fluted_lesenes(axes, g + GG_LONG_SLAB, g + 26.4, 1.15, GG_PALE, 5, 0.22)
	for u: float in axes:  # the composite capitals: a bell, two leaf rows and the abacus
		_kbox(u - 0.66, u + 0.66, _face, _face + 0.34, g + 25.15, g + 25.35, GG_PALE)
		_kbox(u - 0.62, u + 0.62, _face, _face + 0.38, g + 25.35, g + 25.85, GG_PALE.darkened(0.2))
		_kbox(u - 0.76, u + 0.76, _face, _face + 0.46, g + 25.85, g + 26.15, GG_PALE.darkened(0.08))
		_kbox(u - 0.84, u + 0.84, _face, _face + 0.42, g + 26.15, g + 26.4, GG_PALE.lightened(0.05))
	# The balcony along the whole front; its middle, round the pilasters, stands out further.
	var rich := GG_BAY * 1.68
	var slab := g + GG_LONG_SLAB
	_kbox(0.15, width - 0.15, _face, _face + 1.0, slab - 0.3, slab, GG_PALE.darkened(0.1))
	_kbox(mid - rich, mid + rich, _face, _face + 1.35, slab - 0.34, slab + 0.02, GG_PALE)
	for part: Array in [[mid * 0.5 - rich * 0.5 + 0.075, mid * 0.5 - rich * 0.5 - 0.075, 1.0, 0.3], [mid, rich, 1.35, 0.34], [width - mid * 0.5 + rich * 0.5 - 0.075, mid * 0.5 - rich * 0.5 - 0.075, 1.0, 0.3]]:
		_soffit(_rect(part[0], _face + float(part[2]) * 0.5, part[1], float(part[2]) * 0.5), slab - float(part[3]), GG_PALE.darkened(0.45))
	_gg_rail(0.2, mid - rich, slab, _face + 0.95, false)
	_gg_rail(mid + rich, width - 0.2, slab, _face + 0.95, false)
	_gg_rail(mid - rich, mid + rich, slab, _face + 1.3, true)
	for k in 3:
		_gg_medal(mid + (k - 1) * GG_BAY, slab + 0.6, _face + 1.3, 0.5)
	for u: float in axes:
		_kbox(u - 0.09, u + 0.09, _face + 1.22, _face + 1.38, slab, slab + 1.3, GG_IRON)
		for d: float in [-0.3, 0.3]:
			_gg_console(u + d, slab - 0.34, 1.5, 1.15)
	for k: float in [-3.5, -2.5, 2.5, 3.5]:
		_gg_console(mid + k * GG_BAY, slab - 0.3, 0.7, 0.8)
	for u: float in [0.2, width - 0.2]:  # the ends of the rail back to the wall
		_kbox(u - 0.03, u + 0.03, _face, _face + 0.95, slab + 1.05, slab + 1.13, GG_IRON)
	for k: int in [-3, 3]:
		var u: float = mid + k * GG_BAY
		var sy := g + 17.55
		_kbox(u - 1.75, u + 1.75, _face, _face + 1.05, sy - 0.26, sy, GG_PALE.darkened(0.1))
		_soffit(_rect(u, _face + 0.525, 1.75, 0.525), sy - 0.26, GG_PALE.darkened(0.45))
		_gg_rail(u - 1.7, u + 1.7, sy, _face + 1.0, true)
		for d: float in [-1.4, 1.4]:
			_gg_console(u + d, sy - 0.26, 1.35, 0.9)
	# Frieze, brackets, the slab and the low attic.
	_kbox(0.0, width, _face, _face + 0.12, g + 26.4, g + 26.6, GG_PALE)
	_kbox(0.0, width, _face, _face + 0.2, g + 27.15, g + 27.4, GG_PALE.darkened(0.06))
	var brackets := 36
	for k in brackets + 1:
		var u := lerpf(0.25, width - 0.25, float(k) / brackets)
		_kbox(u - 0.14, u + 0.14, _face, _face + 1.0, g + 27.4, g + 27.72, GG_PALE.darkened(0.12))
	_kbox(-0.2, width + 0.2, _face - 0.4, _face + 1.3, g + 27.72, g + 28.1, GG_PALE)
	_kbox(-0.3, width + 0.3, _face - 0.4, _face + 1.45, g + 28.1, g + 28.35, GG_PALE.lightened(0.05))
	_soffit(_rect(mid, _face + 0.65, mid + 0.2, 0.65), g + 27.72, GG_PALE.darkened(0.4))
	_kbox(0.0, width, _face - 0.6, _face - 0.1, g + 28.35, g + 29.0, GG_UPPER)
	# The gate at night (F, 2026-12-18): lamps on the pavement wash the plain stone, the giants and the
	# small balcony; the passage behind the arch is lit by its lantern.
	kit_flood(FLOOD_WARM)
	kit_flood_wall(12.0)
	var stone := GG_BASE.darkened(0.12)
	_kbox(mid - gate_half, mid - GG_GATE_R, _face - 0.1, _face + 0.1, g, g + GG_SMALL_SLAB, stone)
	_kbox(mid + GG_GATE_R, mid + gate_half, _face - 0.1, _face + 0.1, g, g + GG_SMALL_SLAB, stone)
	var wall_face := _face
	kit_face(wall_face + 0.1)
	kit_arch_wall([mid], mid - GG_GATE_R, mid + GG_GATE_R, g + GG_GATE_SPRING, g + GG_SMALL_SLAB, GG_GATE_R, 0.09, stone, GG_BASE.darkened(0.3), 8)
	for ring: Array in [[GG_GATE_R + 0.5, 0.03, GG_BASE], [GG_GATE_R + 0.26, 0.06, GG_BASE.darkened(0.16)]]:
		var r: float = ring[0]
		var r_in := GG_GATE_R + (0.26 if ring[1] == 0.03 else 0.0)
		for k in 10:  # the archivolt's two steps
			var a0 := PI * k / 10.0
			var a1 := PI * (k + 1) / 10.0
			var sy := g + GG_GATE_SPRING
			_ktri(mid + cos(a0) * r_in, sy + sin(a0) * r_in, mid + cos(a0) * r, sy + sin(a0) * r, mid + cos(a1) * r, sy + sin(a1) * r, _face + ring[1], ring[2])
			_ktri(mid + cos(a0) * r_in, sy + sin(a0) * r_in, mid + cos(a1) * r, sy + sin(a1) * r, mid + cos(a1) * r_in, sy + sin(a1) * r_in, _face + ring[1], ring[2])
	for d: float in [-1.0, 1.0]:  # the imposts the arch springs from
		_kbox(mid + d * 1.5 - 0.32, mid + d * 1.5 + 0.32, _face, _face + 0.14, g + GG_GATE_SPRING - 0.3, g + GG_GATE_SPRING, GG_BASE)
	kit_face(wall_face)
	# The passage: its side walls and vault narrowing to the lit court end, a wooden transom and fan.
	var deep := _face + 0.025
	# (drawn flat in perspective: the two walls, the floor and the vault meet at the court door)
	var spring := g + GG_GATE_SPRING - 0.4
	_kquad(mid - GG_GATE_R, mid + GG_GATE_R, g, g + GG_GATE_SPRING, deep, Color("#23140b"), M_LAMP)
	for d: float in [-1.0, 1.0]:
		_ktri(mid + d * GG_GATE_R, g, mid + d * 0.52, g + 0.85, mid + d * GG_GATE_R, spring, deep + 0.025, Color("#4a2d15"), M_LAMP)
		_ktri(mid + d * GG_GATE_R, spring, mid + d * 0.52, g + 0.85, mid + d * 0.52, g + 2.75, deep + 0.025, Color("#5a381b"), M_LAMP)
	_ktri(mid - GG_GATE_R, g, mid + GG_GATE_R, g, mid + 0.52, g + 0.85, deep + 0.025, Color("#38220f"), M_LAMP)
	_ktri(mid - GG_GATE_R, g, mid + 0.52, g + 0.85, mid - 0.52, g + 0.85, deep + 0.025, Color("#38220f"), M_LAMP)
	_kquad(mid - 0.52, mid + 0.52, g + 0.85, g + 2.75, deep + 0.05, Color("#1a1c26"), M_LAMP)  # the dark court
	for d: float in [-0.52, -0.26, 0.0, 0.26, 0.52]:  # its iron gate
		_kquad(mid + d - 0.02, mid + d + 0.02, g + 0.85, g + 2.3, deep + 0.075, GG_IRON)
	_kbox(mid - 0.1, mid + 0.1, deep, deep + 0.18, g + 2.72, g + 3.08, Color("#ffdf9c"), M_LAMP)  # the lantern
	_kquad(mid - 0.02, mid + 0.02, g + 3.08, spring, deep + 0.1, GG_IRON)
	for k in 8:
		var a0 := PI * k / 8.0
		var a1 := PI * (k + 1) / 8.0
		_ktri(mid, g + GG_GATE_SPRING, mid + cos(a0) * GG_GATE_R, g + GG_GATE_SPRING + sin(a0) * GG_GATE_R,
				mid + cos(a1) * GG_GATE_R, g + GG_GATE_SPRING + sin(a1) * GG_GATE_R, deep, Color("#3a2412"), M_LAMP)
	_kbox(mid - GG_GATE_R, mid + GG_GATE_R, deep, deep + 0.07, g + GG_GATE_SPRING - 0.62, g + GG_GATE_SPRING - 0.3, GG_WOOD)
	_kbox(mid - GG_GATE_R, mid - GG_GATE_R + 0.12, deep, deep + 0.07, g, g + GG_GATE_SPRING, GG_WOOD)
	_kbox(mid + GG_GATE_R - 0.12, mid + GG_GATE_R, deep, deep + 0.07, g, g + GG_GATE_SPRING, GG_WOOD)
	for k in range(1, 6):
		var a := PI * k / 6.0
		_kdiag(mid, g + GG_GATE_SPRING - 0.3, mid + cos(a) * GG_GATE_R, g + GG_GATE_SPRING + sin(a) * GG_GATE_R, 0.035, deep + 0.05, GG_WOOD)
	for d: float in [-1.0, 1.0]:
		var u := mid + d * GG_GIANT_U
		_kbox(u - 0.8, u + 0.8, _face, _face + 1.5, g - 0.1, g + 1.6, GG_BASE.darkened(0.22))  # his plinth
		_kbox(u - 0.86, u + 0.86, _face, _face + 1.56, g + 1.6, g + 1.76, GG_BASE.lightened(0.1))
		_collide_span(_rect(u, _face + 1.3, 0.8, 1.4), g - 0.5, g + 1.7)  # plinth and planter stop a car
		kit_flood(FLOOD_CREAM)  # white marble against the warmer stone
		_gg_giant(u, -d, d < 0.0)
		kit_flood(FLOOD_WARM)
		_kbox(u - 0.46, u + 0.46, _face, _face + 1.3, g + 6.2, g + 6.32, GG_PALE.darkened(0.08))  # the block on his hands
		_kbox(u - 0.5, u + 0.5, _face, _face + 1.4, g + 6.32, g + 6.72, GG_PALE)
		_kbox(u - 0.58, u + 0.58, _face, _face + 1.5, g + 6.72, g + GG_SMALL_SLAB, GG_PALE.lightened(0.05))
		_kbox(u - d * 1.02 - 0.14, u - d * 1.02 + 0.14, _face + 1.1, _face + 1.3, g + 0.02, g + 0.14, Color("#ffd9a0"), M_LAMP)  # the uplight, on the gate's side
		# the planter before the plinth, outside the floodlight
		_flood = false
		_prism(_rect(u, _face + 2.3, 0.62, 0.4), g, g + 0.8, GG_BASE.darkened(0.25), GG_BASE.darkened(0.35), M_STONE, M_STONE)
		for leaf: Array in [[-0.3, 0.0, 0.27, 0.42], [0.02, 0.1, 0.31, 0.58], [0.32, -0.04, 0.26, 0.38]]:
			var c := _w(u + leaf[0], _face + 2.3 + leaf[1])
			_frustum(_circle(c, leaf[2] * 0.8, 6), g + 0.76, _circle(c, leaf[2], 6), g + 0.8 + leaf[3] * 0.5, Color("#33432a"))
			_frustum(_circle(c, leaf[2], 6), g + 0.8 + leaf[3] * 0.5, _circle(c, leaf[2] * 0.4, 6), g + 0.8 + leaf[3], Color("#435636"), Color("#4c6040"))
		kit_flood(FLOOD_WARM)
	# The small balcony on their hands: a moulded slab, round balusters between square posts.
	var b0 := mid - 2.4
	var b1 := mid + 2.4
	var out_v := _face + 1.85
	_kbox(b0 - 0.24, b1 + 0.24, _face, out_v, g + GG_SMALL_SLAB, g + GG_SMALL_SLAB + 0.22, GG_PALE)
	_kbox(b0 - 0.32, b1 + 0.32, _face, out_v + 0.1, g + GG_SMALL_SLAB + 0.22, g + GG_SMALL_SLAB + 0.36, GG_PALE.lightened(0.06))
	_soffit(_rect(mid, (_face + out_v) * 0.5, 2.64, (out_v - _face) * 0.5), g + GG_SMALL_SLAB, GG_PALE.darkened(0.3))
	var rail_y := g + 8.15
	var foot := g + GG_SMALL_SLAB + 0.36
	_kbox(b0, b1, out_v - 0.3, out_v, rail_y, rail_y + 0.2, GG_PALE.lightened(0.06))
	_kbox(b0, b0 + 0.3, _face, out_v - 0.3, rail_y, rail_y + 0.2, GG_PALE.lightened(0.06))
	_kbox(b1 - 0.3, b1, _face, out_v - 0.3, rail_y, rail_y + 0.2, GG_PALE.lightened(0.06))
	for u: float in [b0 + 0.2, mid - 0.76, mid + 0.76, b1 - 0.2]:
		_kbox(u - 0.19, u + 0.19, out_v - 0.32, out_v + 0.02, foot, rail_y, GG_PALE)
	for span: Array in [[b0 + 0.4, mid - 0.95, 3], [mid - 0.57, mid + 0.57, 3], [mid + 0.95, b1 - 0.4, 3]]:
		for k: int in span[2]:
			_gg_baluster(lerpf(span[0], span[1], (k + 0.5) / span[2]), out_v - 0.15, foot, rail_y)
	for u: float in [b0 + 0.15, b1 - 0.15]:
		for k in 3:
			_gg_baluster(u, _face + 0.35 + k * 0.42, foot, rail_y)
	kit_flood_wall(0.0)
	_flood = false
	_gg_pavement(mid)


const GG_STRIP := [Vector2(-37.1, 781.6), Vector2(-34.9, 795.8), Vector2(-36.8, 796.1), Vector2(-38.7, 783.7)]


## What stands on the pavement before the gate (June 2026): three black bollards each side of its drive,
## the low iron rail round the grass strip by the kerb and two timber planters with young bushes past it.
func _gg_pavement(mid: float) -> void:
	var g := _g
	for d: float in [-1.0, 1.0]:
		for k in 3:
			var c := _w(mid + d * (2.6 + 0.25 * k), _face + 3.6 + 1.7 * k)
			_collide_span(_circle(c, 0.09, 4), g - 0.5, g + 0.95)
			_prism(_circle(c, 0.07, 6), g, g + 0.85, GG_IRON, GG_IRON, M_STONE, M_STONE)
			_prism(_circle(c, 0.09, 6), g + 0.85, g + 0.95, Color("#b9a56a"), GG_IRON, M_STONE, M_STONE)
	for i in GG_STRIP.size():
		var a: Vector2 = GG_STRIP[i]
		var b: Vector2 = GG_STRIP[(i + 1) % GG_STRIP.size()]
		var n := maxi(1, roundi(a.distance_to(b) / 2.0))
		for k in n:
			_prism(_circle(a.lerp(b, float(k) / n), 0.04, 5), g, g + 0.5, GG_IRON, GG_IRON, M_STONE, M_STONE)
		var side := (b - a).normalized().orthogonal() * 0.025
		for y: float in [0.2, 0.42]:
			_prism(PackedVector2Array([a - side, b - side, b + side, a + side]), g + y, g + y + 0.05, GG_IRON, GG_IRON, M_STONE, M_STONE)
	for p: Vector2 in [Vector2(-36.0, 798.4), Vector2(-35.6, 801.0)]:
		var q := _local(p)
		_collide_span(_rect(q.x, q.y, 0.7, 0.7), g - 0.5, g + 0.95)
		_prism(_rect(q.x, q.y, 0.7, 0.7), g, g + 0.95, Color("#5b5049"), Color("#33291f"), M_STONE, M_STONE)
		for y: float in [0.02, 0.9]:  # the dark steel frame round the boards
			_prism(_rect(q.x, q.y, 0.74, 0.74), g + y, g + y + 0.1, Color("#2d3033"), Color("#2d3033"), M_STONE, M_STONE)
		for leaf: Array in [[-0.2, 0.1, 0.55, 1.3], [0.25, -0.15, 0.5, 1.7], [0.05, 0.25, 0.42, 2.1]]:
			var c := _w(q.x + leaf[0], q.y + leaf[1])
			var foot: float = g + 0.9
			_frustum(_circle(c, leaf[2] * 0.45, 6), foot, _circle(c, leaf[2], 6), foot + leaf[3] * 0.5, Color("#28331f"))
			_frustum(_circle(c, leaf[2], 6), foot + leaf[3] * 0.5, _circle(c, leaf[2] * 0.3, 6), foot + leaf[3], Color("#323f26"), Color("#323f26"))


## A stone baluster at u, v: a round foot, the swelling and a slim neck.
func _gg_baluster(u: float, v: float, y0: float, y1: float) -> void:
	var c := _w(u, v)
	var h := y1 - y0
	_frustum(_circle(c, 0.09, 6), y0, _circle(c, 0.13, 6), y0 + h * 0.36, GG_PALE)
	_frustum(_circle(c, 0.13, 6), y0 + h * 0.36, _circle(c, 0.065, 6), y1, GG_PALE.darkened(0.06))
const SZ_CORNER := Vector2(-643.4, 92.8)  # Szpitalna meets Przeskok
const SZ_SOUTH := Vector2(-627.5, 120.5)
const SZ_WEST := Vector2(-679.6, 106.5)
const SZ_WHITE := Color("#f1ece0")
const SZ_BASE := Color("#e6dfd1")
const SZ_GLASS := Color("#2e3a44")
const SZ_IRON := Color("#26282a")
const SZ_FLOORS := [5.3, 9.3, 13.2, 17.1, 20.8]  # sills of the five upper storeys
const SZ_TOP := 24.6


## One street front from `from` to `to`, seen with the street on its left-hand normal: `bays` bays;
## storeys above the first carry balconies at `balconies`; `arch` is the bay with the blind arch.
func _sz_front(from: Vector2, to: Vector2, bays: int, balconies: Array, arch: int) -> void:
	_o = from
	_a = (to - from).normalized()
	_b = Vector2(-_a.y, _a.x)
	kit_face(0.34)
	var width := from.distance_to(to)
	var bay := width / bays
	var mid := width * 0.5
	var g := _g
	_lbox(mid, 0.14, mid, 0.2, g - 0.3, g + 4.9, SZ_BASE)
	_lbox(mid, 0.14, mid, 0.2, g + 4.9, g + SZ_TOP, SZ_WALL)
	for y: float in [1.3, 2.5, 3.7]:
		_lbox(mid, 0.34, mid, 0.03, g + y, g + y + 0.08, SZ_BASE.darkened(0.1))
	_lbox(mid, 0.38, mid, 0.1, g + 4.7, g + 5.05, SZ_WHITE)
	_lbox(mid, 0.38, mid, 0.08, g + 12.9, g + 13.05, SZ_WHITE)
	_lbox(mid, 0.38, mid, 0.08, g + 16.8, g + 16.95, SZ_WHITE)
	for k in bays:
		var u := (k + 0.5) * bay
		_lbox(u, 0.36, 1.0, 0.03, g + 0.9, g + 3.8, SZ_GLASS)
		_lbox(u, 0.4, 1.12, 0.09, g + 3.8, g + 4.0, SZ_WHITE)
		for i in SZ_FLOORS.size():
			if k == arch and i >= 3:
				continue
			kit_window(u, g + SZ_FLOORS[i], 2.35 if i < 3 else 2.0, Win.PEDIMENT if i == 0 else Win.SILL_HEAD, SZ_WHITE, SZ_GLASS, 0.68)
			if i > 0 and k in balconies:
				kit_balcony(u, g + SZ_FLOORS[i], 1.25, Balcony.IRON, SZ_IRON, SZ_WHITE)
	if arch >= 0:  # the blind arch over the top two storeys: white frame, peach panel
		var u := (arch + 0.5) * bay
		_lbox(u - 1.2, 0.36, 0.14, 0.1, g + 17.0, g + 22.6, SZ_WHITE)
		_lbox(u + 1.2, 0.36, 0.14, 0.1, g + 17.0, g + 22.6, SZ_WHITE)
		_lbox(u, 0.36, 1.2, 0.1, g + 23.4, g + 23.6, SZ_WHITE)
		_lbox(u, 0.36, 0.85, 0.1, g + 23.0, g + 23.4, SZ_WHITE)
		_lbox(u, 0.36, 1.05, 0.1, g + 22.6, g + 23.0, SZ_WHITE)
	# Corner pilasters, the cornice and a white band under it.
	_lbox(0.3, 0.4, 0.34, 0.12, g + 5.1, g + SZ_TOP - 0.6, SZ_WHITE)
	_lbox(width - 0.3, 0.4, 0.34, 0.12, g + 5.1, g + SZ_TOP - 0.6, SZ_WHITE)
	_lbox(mid, 0.34, mid, 0.14, g + SZ_TOP - 0.7, g + SZ_TOP - 0.3, SZ_WHITE)
	_lbox(mid, 0.75, mid + 0.5, 0.58, g + SZ_TOP - 0.3, g + SZ_TOP + 0.2, SZ_WHITE)


## Szpitalna 5, from F's two photos: five plastered storeys over a banded white ground floor, iron
## balconies on the Szpitalna front, the blind arch at the corner on the Przeskok front.
func _build_szpitalna5(site: Dictionary) -> void:
	_g = _ground_under(_pts(SZ_OUTLINE))
	_sz_front(SZ_SOUTH, SZ_CORNER, 10, [3, 7], -1)
	_sz_front(SZ_CORNER, SZ_WEST, 12, [], 1)
const WD_CORNER := Vector2(-636.2, 67.0)  # the corner under the zebra
const WD_EAST := Vector2(-597.4, 53.2)  # the Górskiego front's far end
const WD_SOUTH := Vector2(-623.7, 92.7)  # the Szpitalna front's far end
const WD_SHADE := Color("#d9d1c0")
const WD_BAND := Color("#6a5f53")
const WD_AWNING := Color("#6e2a2e")
const WD_GLASS := Color("#2c3640")
const WD_IRON := Color("#23262a")
const WD_EAVE := 19.6


## A dormer standing on the mansard at bay centre u: a window in a white frame under a zinc cap.
func _wd_dormer(u: float, g: float) -> void:
	_lbox(u, -0.6, 0.82, 0.7, g + WD_EAVE - 0.1, g + WD_EAVE + 2.6, WD_WHITE)
	_lbox(u, 0.13, 0.52, 0.03, g + WD_EAVE + 0.7, g + WD_EAVE + 2.2, WD_GLASS)
	_lbox(u, -0.6, 1.0, 0.82, g + WD_EAVE + 2.6, g + WD_EAVE + 2.85, WD_WHITE)
	_lbox(u, -0.6, 0.6, 0.6, g + WD_EAVE + 2.85, g + WD_EAVE + 3.1, WD_ZINC)


## One street front from `from` to `to` in `bays` bays: dark banded piers and burgundy awnings at
## street level, three white storeys (arched on top), a heavy cornice, dormers on the mansard.
func _wd_front(from: Vector2, to: Vector2, bays: int) -> void:
	_o = from
	_a = (to - from).normalized()
	_b = Vector2(-_a.y, _a.x)
	kit_face(0.34)
	var width := from.distance_to(to)
	var bay := width / bays
	var mid := width * 0.5
	var g := _g
	_lbox(mid, 0.14, mid, 0.2, g - 0.3, g + 5.4, WD_SHADE)
	_lbox(mid, 0.14, mid, 0.2, g + 5.4, g + WD_EAVE, WD_WHITE)
	_lbox(mid, 0.42, mid, 0.14, g + 5.1, g + 5.6, WD_WHITE)
	_lbox(mid, 0.42, mid, 0.1, g + 9.5, g + 9.72, WD_SHADE)
	_lbox(mid, 0.42, mid, 0.1, g + 13.5, g + 13.72, WD_SHADE)
	for k in bays:
		var u := (k + 0.5) * bay
		_lbox(u, 0.36, 1.05, 0.03, g + 0.4, g + 4.0, WD_GLASS)
		var awning := PackedVector2Array([_w(u - 1.2, 0.3), _w(u + 1.2, 0.3), _w(u + 1.2, 1.5), _w(u - 1.2, 1.5)])
		_prism(awning, g + 3.5, g + 4.7, WD_AWNING, WD_AWNING, M_STONE, M_STONE)
		for y: float in [0.5, 1.3, 2.1, 2.9]:  # the banded pier beside the shop
			_lbox(k * bay, 0.4, 0.42, 0.1, g + y, g + y + 0.4, WD_BAND)
		kit_window(u, g + 6.3, 2.5, Win.SILL_HEAD, WD_WHITE, WD_GLASS, 0.72)
		kit_window(u, g + 10.3, 2.4, Win.SILL_HEAD, WD_WHITE, WD_GLASS, 0.72)
		kit_window(u, g + 14.5, 2.2, Win.ARCHED, WD_WHITE, WD_GLASS, 0.72)
		if k % 2 == 1:
			_wd_dormer(u, g)
	_lbox(mid, 0.45, mid, 0.18, g + WD_EAVE - 1.4, g + WD_EAVE - 0.7, WD_SHADE)
	_lbox(mid, 0.8, mid + 0.4, 0.6, g + WD_EAVE - 0.7, g + WD_EAVE, WD_WHITE)
	# Two long stone balconies with balusters over the shops, a third of the way along.
	for c: float in [0.3, 0.72]:
		_lbox(width * c, 0.95, 2.4, 0.62, g + 5.5, g + 5.76, WD_WHITE)
		_lbox(width * c, 1.5, 2.4, 0.08, g + 5.76, g + 6.6, WD_WHITE)


## The rooftop zebra: a black-and-white striped body on a mast with a rider in red. Lit at night.
func _wd_zebra(c: Vector2, y: float) -> void:
	_o = c
	_a = Vector2(0.94, -0.34)
	_b = Vector2(-_a.y, _a.x)
	var white := Color("#f6f2e8")
	var black := Color("#191a1c")
	_lbox(0.0, 0.0, 0.08, 0.08, y, y + 1.6, WD_IRON)
	_lbox(-2.2, 0.0, 2.5, 0.05, y + 1.6, y + 1.8, WD_IRON)
	for k in 6:
		var u := -1.5 + k * 0.6
		_lbox(u, 0.0, 0.3, 0.18, y + 3.0, y + 4.0, white if k % 2 == 0 else black, M_LAMP)
	for u: float in [-1.4, -0.9, 1.0, 1.5]:
		_lbox(u, 0.0, 0.1, 0.12, y + 1.8, y + 3.0, white, M_LAMP)
	_lbox(1.9, 0.0, 0.26, 0.15, y + 3.6, y + 5.0, white, M_LAMP)
	_lbox(2.2, 0.0, 0.42, 0.14, y + 4.7, y + 5.2, black, M_LAMP)
	_lbox(-2.0, 0.0, 0.26, 0.08, y + 3.5, y + 3.7, black, M_LAMP)
	_lbox(0.0, 0.0, 0.3, 0.2, y + 4.0, y + 5.1, Color("#c23a40"), M_LAMP)
	_lbox(0.0, 0.0, 0.17, 0.17, y + 5.1, y + 5.5, Color("#e6c7a8"), M_LAMP)


## Kamienica Wedla, from F's three photos: LoD2's mass; the Górskiego and Szpitalna fronts; at the
## corner a pediment, the bays of two storeys, a tall zinc roof between two turrets and the zebra.
func _build_wedel(site: Dictionary) -> void:
	if site.get("replace_skin", false):
		_sf_build_card_profile(site)
		return
	_g = _ground_under(_pts(WD_OUTLINE))
	var g := _g
	_wd_front(WD_EAST, WD_CORNER, 12)
	_wd_front(WD_CORNER, WD_SOUTH, 8)
	# The corner, in a frame on its diagonal.
	_o = WD_CORNER
	_a = Vector2(0.86, 0.51)
	_b = Vector2(-_a.y, _a.x)
	_a = (Vector2(-0.34, -0.94) + Vector2(-0.89, 0.46)).normalized()  # out of the corner
	_b = Vector2(_a.y, -_a.x)
	var white := WD_WHITE
	_lbox(0.3, 0.0, 1.0, 2.2, g + 5.6, g + 13.4, white)  # the bay of two storeys
	_lbox(1.32, 0.0, 0.03, 1.1, g + 6.4, g + 8.8, WD_GLASS)
	_lbox(1.32, 0.0, 0.03, 1.1, g + 10.3, g + 12.6, WD_GLASS)
	_lbox(0.3, 0.0, 1.3, 2.5, g + 13.4, g + 13.7, white)
	_lbox(1.45, 0.0, 0.03, 2.3, g + 13.7, g + 14.6, WD_IRON)
	_lbox(1.3, 0.0, 0.24, 2.6, g + 5.3, g + 5.7, white)
	_prism(PackedVector2Array([_w(-3.2, -3.2), _w(0.5, -3.2), _w(0.5, 3.2), _w(-3.2, 3.2)]), g + WD_EAVE, g + WD_EAVE + 1.1, white, white, M_STONE, M_STONE)
	_lbox(0.0, 0.0, 0.0 + 0.5, 2.0, g + WD_EAVE + 1.1, g + WD_EAVE + 1.6, white)
	# The tall zinc roof and its two turrets.
	var roof := PackedVector2Array([_w(-5.2, -3.1), _w(-0.4, -3.1), _w(-0.4, 3.1), _w(-5.2, 3.1)])
	_prism(roof, g + WD_EAVE, g + WD_EAVE + 3.4, WD_ZINC, WD_ZINC, M_STONE, M_STONE)
	_prism(PackedVector2Array([_w(-4.6, -2.3), _w(-1.0, -2.3), _w(-1.0, 2.3), _w(-4.6, 2.3)]), g + WD_EAVE + 3.4, g + WD_EAVE + 4.6, WD_ZINC, WD_ZINC, M_STONE, M_STONE)
	for v: float in [-3.2, 3.2]:
		_lbox(-0.4, v, 0.55, 0.55, g + WD_EAVE, g + WD_EAVE + 3.2, white)
		_lbox(-0.4, v, 0.32, 0.32, g + WD_EAVE + 3.2, g + WD_EAVE + 3.9, WD_ZINC)
	_wd_zebra(_w(-2.8, 0.0), g + WD_EAVE + 4.6)
const LW_N := Vector2(-27.4, 795.5)  # the street front on Aleje Ujazdowskie
const LW_S := Vector2(-23.5, 820.1)
const LW_RED := Color("#a7523a")
const LW_STONE := Color("#d9c9a4")
const LW_GLASS := Color("#2c3944")
const LW_IRON := Color("#25272a")
const LW_EAVE := 20.6


## An arched window: pane with a stepped head, a red-and-yellow arch over it and a stone sill.
func _lw_window(u: float, v: float, y: float, w: float, h: float) -> void:
	_lbox(u, v + 0.22, w, 0.03, y, y + h, LW_GLASS, _lit(u, y))
	_lbox(u, v + 0.22, w * 0.62, 0.03, y + h, y + h + 0.28, LW_GLASS)
	_lbox(u, v + 0.26, w + 0.2, 0.1, y + h, y + h + 0.14, LW_RED)
	_lbox(u, v + 0.26, w * 0.82, 0.1, y + h + 0.28, y + h + 0.46, LW_RED)
	_lbox(u, v + 0.28, w + 0.18, 0.14, y - 0.2, y - 0.04, LW_STONE)


## A balcony slab with a brick parapet, standing out from v at height y.
func _lw_balcony(u: float, v: float, half: float, y: float) -> void:
	_lbox(u, v + 0.75, half, 0.6, y - 0.28, y - 0.06, LW_STONE)
	_lbox(u, v + 1.3, half, 0.07, y - 0.06, y + 0.8, LW_BRICK)
	_lbox(u, v + 1.3, half, 0.09, y + 0.8, y + 0.92, LW_RED)


## A stepped gable centred at u on top of the wall at height y: `steps` narrowing brick courses.
func _lw_gable(u: float, v: float, half: float, y: float, steps: int) -> void:
	for k in steps:
		var w := half * (1.0 - float(k) / steps)
		_lbox(u, v + 0.18, w, 0.2, y + k * 0.9, y + (k + 1) * 0.9, LW_BRICK if k % 2 == 0 else LW_RED)
	_lbox(u, v + 0.18, 0.3, 0.2, y + steps * 0.9, y + steps * 0.9 + 0.6, LW_RED)


## Kamienica Ławrynowicza, from F's photos: 24.9 m of banded yellow and red brick, a slightly proud
## tower at each end with paired arched windows and a stepped gable, arcades at street level, a
## middle gable with a round window, balconies down the front and iron cresting along the roof.
func _build_lawrynowicz(site: Dictionary) -> void:
	_o = LW_N
	_a = (LW_S - LW_N).normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the front
	_g = _ground_under(_pts(LW_OUTLINE))
	var g := _g
	var width := LW_N.distance_to(LW_S)
	var mid := width * 0.5
	var tower := 2.45  # a tower's half width
	_lbox(mid, 0.14, mid, 0.2, g - 0.3, g + LW_EAVE, LW_BRICK)
	for c: float in [tower, width - tower]:
		_lbox(c, 0.3, tower, 0.3, g - 0.3, g + LW_EAVE + 2.0, LW_BRICK)
	var y := 0.8
	while y < LW_EAVE + 2.0:  # the red courses, closer together low down
		_lbox(mid, 0.36, mid, 0.03, g + y, g + y + 0.26, LW_RED)
		_lbox(tower, 0.62, tower, 0.03, g + y, g + y + 0.26, LW_RED)
		_lbox(width - tower, 0.62, tower, 0.03, g + y, g + y + 0.26, LW_RED)
		y += 1.05
	# Street level: wide arches, and the gate with its dark door in the middle.
	for k in 5:
		var u := 2.5 + k * 5.0
		if k == 2:
			_lbox(u, 0.36, 1.5, 0.03, g, g + 3.6, Color("#20262c"))
			_lbox(u, 0.4, 1.9, 0.16, g + 3.6, g + 4.2, LW_RED)
			_lbox(u, 0.4, 1.3, 0.16, g + 4.2, g + 4.7, LW_BRICK)
		else:
			_lw_window(u, 0.4 if k == 0 or k == 4 else 0.14, g + 0.9, 1.5, 2.7)
	# The towers: paired windows on four storeys, balconies on three, then the gables.
	for c: float in [tower, width - tower]:
		for y2: float in [6.0, 9.5, 13.0, 16.4]:
			_lw_window(c - 0.95, 0.38, g + y2, 0.7, 2.2)
			_lw_window(c + 0.95, 0.38, g + y2, 0.7, 2.2)
		for y3: float in [9.3, 12.8, 16.2]:
			_lw_balcony(c, 0.4, 2.1, g + y3)
		_lw_gable(c, 0.4, tower, g + LW_EAVE + 2.0, 4)
	# The middle: five bays on four storeys, a long balcony and a gable with a round window.
	for k in 5:
		var u := mid + (k - 2) * 2.85
		for y2: float in [6.0, 9.5, 13.0, 16.4]:
			_lw_window(u, 0.12, g + y2, 0.8, 2.2)
	_lw_balcony(mid, 0.14, 4.2, g + 9.3)
	_lbox(mid, 0.3, mid - 4.4, 0.16, g + LW_EAVE - 0.4, g + LW_EAVE + 0.1, LW_STONE)
	_lw_gable(mid, 0.14, 3.2, g + LW_EAVE + 0.1, 4)
	_lbox(mid, 0.5, 0.75, 0.06, g + LW_EAVE + 0.8, g + LW_EAVE + 2.2, LW_GLASS, _lit(mid, 21.0))
	# Iron cresting along the roof between the gables.
	_lbox(mid, -0.5, mid - 5.0, 0.03, g + LW_EAVE + 1.0, g + LW_EAVE + 1.08, LW_IRON)
	for k in 14:
		_lbox(5.2 + k * (width - 10.4) / 13.0, -0.5, 0.03, 0.03, g + LW_EAVE + 0.1, g + LW_EAVE + 1.0, LW_IRON)
const U47_S := Vector2(-60.0, 788.5)
const U47_N := Vector2(-63.4, 769.7)
const U47_BASE := Color("#686c69")  ## the two lower storeys' grey stone
const U47_TRIM := Color("#9c9e98")
const U47_FRAME := Color("#d2d3cd")
const U47_GLASS := Color("#2b343c")
const U47_IRON := Color("#222426")
const U47_GREEN := Color("#12904c")  ## the pharmacy's lit green: cross, roundel, fascia
const U47_DOOR := Color("#5e2a20")  ## the red-brown double door in the first arch
const U47_STONE := Color("#7a7d79")  ## the granite steps


## A tall window at bay centre u, sill y: the pane (lit by chance at night), a head and two jambs in
## the pale frame colour, none of them touching the balcony below it. `sill` adds a sill under the
## pane; a window over a balcony has none (the balcony's slab is its sill), so no two boxes share a
## face and nothing z-fights (F, 2026-12-18: balcony and window textures overlapped).
func _u47_window(u: float, y: float, h: float, sill: bool) -> void:
	_lbox(u, 0.33, 0.68, 0.03, y, y + h, U47_GLASS, _lit(u, y))
	_lbox(u, 0.37, 0.86, 0.04, y + h, y + h + 0.16, U47_FRAME)  # head
	for s: float in [-1.0, 1.0]:
		_lbox(u + s * 0.77, 0.37, 0.09, 0.05, y, y + h, U47_FRAME)  # jambs
	if sill:
		_lbox(u, 0.42, 0.92, 0.1, y - 0.2, y - 0.04, U47_TRIM)


## One round-headed opening of the ground floor at bay centre u: a pale stone surround, the
## infill (`fill`, in material `mode`) and a transom bar where the glass has one.
func _u47_arch(u: float, g: float, fill: Color, mode: float, transom := true) -> void:
	var at := _w(u, 0.0)
	_arch_panel(at, _a, _b, 1.12, g, g + 3.18, U47_TRIM, 0.36, M_STONE)
	_arch_panel(at, _a, _b, 1.0, g, g + 3.3, fill, 0.40, mode)
	if transom:
		_lbox(u, 0.43, 1.0, 0.02, g + 3.3, g + 3.38, U47_IRON)


## The pharmacy's signs, one of each and clear of the rest: a dark green fascia across the three
## pharmacy arches with a lit green "APTEKA" on it, and the green cross hung out at right angles from
## the pier on their left (on a short bracket, clear of the pier and of the fascia).
func _u47_pharmacy_signs(g: float, bay: float) -> void:
	var u0 := bay * 3.0 + 0.35
	var u1 := bay * 6.0 - 0.35
	var mid := (u0 + u1) * 0.5
	_lbox(mid, 0.64, (u1 - u0) * 0.5, 0.04, g + 4.42, g + 4.94, Color("#0b2d1f"))  # proud of the piers
	_usign("APTEKA", mid, 0.3, g + 4.5, _b, 5.6, 0.44, Color(0.35, 1.0, 0.6))  # v 0.3: the sign pass lifts a word 0.4 m out, onto the board
	var px := bay * 3.0
	_lbox(px, 0.74, 0.03, 0.16, g + 3.5, g + 3.6, U47_IRON)  # the bracket from the pier
	_lbox(px, 1.05, 0.06, 0.5, g + 3.45, g + 3.75, U47_GREEN, M_LAMP)  # cross, arm
	_lbox(px, 1.05, 0.06, 0.15, g + 3.0, g + 4.2, U47_GREEN, M_LAMP)  # cross, upright


## Two granite steps and a threshold in front of a door bay at u (`wide` half width).
func _u47_steps(u: float, g: float, wide: float) -> void:
	_lbox(u, 0.78, wide, 0.46, g - 0.4, g + 0.1, U47_STONE)
	_lbox(u, 0.52, wide - 0.15, 0.2, g + 0.1, g + 0.26, U47_STONE)


## Aleje Ujazdowskie 47 (Apteka Ujazdowska), rebuilt clean 2026-12-18 from the street at 2026 and the
## 3D tiles: 19 m and six bays of pale cream plaster over two storeys of grey stone between piers.
## Street level is six round arches: a red-brown door on steps, two glazed arches, and the pharmacy in
## the last three (bright glass under one green fascia lettered APTEKA, the cross hung out on the
## pier before it); first-floor windows, stone balconettes on the four middle bays, a heavy cornice,
## three storeys above with iron balconies (second storey on the end bays, third on the middle
## four), a balustraded attic. The map's mass stays in its skin. Every piece sits in its own slot:
## no sill under a balcony, no sign over a balcony bracket.
func _build_ujazdowskie47() -> void:
	_a = (U47_N - U47_S).normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the front
	# 0.10 m out of the mapped line: LoD2's own wall reaches 0.375 m there (measured), the dress sits on it
	_o = U47_S + _b * 0.1
	_g = _ground_under(_pts(U47_OUTLINE))
	kit_night("flats_warm")
	kit_face(0.32)
	var g := _g
	var width := U47_S.distance_to(U47_N)
	var mid := width * 0.5
	var bay := width / 6.0
	_lbox(mid, 0.14, mid, 0.18, g - 0.3, g + 9.4, U47_BASE)
	_lbox(mid, 0.14, mid, 0.18, g + 9.4, g + 23.4, U47_WALL)
	_lbox(mid, 0.5, mid, 0.34, g + 9.3, g + 9.9, U47_BASE.darkened(0.14))
	_lbox(mid, 0.36, mid, 0.14, g + 22.7, g + 23.4, U47_BASE)
	_lbox(mid, 0.74, mid + 0.3, 0.5, g + 23.4, g + 23.7, U47_TRIM)
	_lbox(mid, 0.26, mid, 0.14, g + 23.7, g + 24.8, U47_WALL)
	for k in 4:  # the attic's balustrade panels, pale between short piers
		_lbox((k + 1.0) * bay, 0.43, 1.4, 0.03, g + 23.85, g + 24.7, U47_TRIM)
	for k in 3:  # the impost line over the three dim bays (the pharmacy has its fascia)
		_lbox((k + 0.5) * bay, 0.4, bay * 0.5 - 0.42, 0.06, g + 4.55, g + 4.7, U47_TRIM)
	for k in 7:  # the piers between the bays of the two lower storeys
		_lbox(k * bay, 0.42, 0.42, 0.16, g, g + 9.3, U47_TRIM.darkened(0.08))
	for k in 6:
		var u := (k + 0.5) * bay
		if k == 0:  # the red-brown door under its transom, on two steps
			_u47_arch(u, g, U47_DOOR, M_STONE, false)
			_lbox(u, 0.43, 0.02, 0.02, g + 0.2, g + 3.3, U47_IRON)
			_lbox(u, 0.43, 0.5, 0.02, g + 2.2, g + 2.28, U47_IRON)
			_u47_steps(u, g, 1.4)
		elif k < 3:  # glazed arches, dim
			_u47_arch(u, g, U47_GLASS, _lit(u, 1.0))
		else:  # the pharmacy: bright white glass all night
			_u47_arch(u, g, Color("#e9f6ee"), M_PAVILION + 0.5)
			if k == 5:
				_u47_steps(u, g, 1.0)
		if k < 3:
			_lbox(u, 0.38, 0.6, 0.06, g + 4.7, g + 4.9, U47_GLASS)
		# first floor: a balconette on the four middle bays (its slab is the window's sill)
		var mid_bay := k > 0 and k < 5
		if mid_bay:
			kit_balcony(u, g + 5.7, 0.78, Balcony.STONE, U47_TRIM, U47_TRIM, 0.38)
		_u47_window(u, g + 5.7, 2.5, not mid_bay)
		_u47_window(u, g + 11.0, 2.4, true)
		if mid_bay:
			_lbox(u, 0.36, 0.75, 0.1, g + 13.7, g + 14.2, U47_TRIM)  # the hood over the third storey
		var low_balc := k == 0 or k == 5
		if low_balc:
			kit_balcony(u, g + 15.1, 1.0, Balcony.IRON, U47_IRON, U47_TRIM, 0.8)
		_u47_window(u, g + 15.1, 2.2, not low_balc)
		if mid_bay:
			kit_balcony(u, g + 19.1, 1.0, Balcony.IRON, U47_IRON, U47_TRIM, 0.8)
		_u47_window(u, g + 19.1, 2.2, not mid_bay)
	_u47_pharmacy_signs(g, bay)


# --- Street fronts read from photos (F, 2026-11-06) --------------------------------------------

const PF_PATH := "res://data/photo_fronts.json"


## Each entry keeps LoD2's mass in its plaster and gets its street fronts: a site "pf_<id>".
func _find_photo_fronts() -> void:
	if not FileAccess.file_exists(PF_PATH):
		return
	var list = JSON.parse_string(FileAccess.get_file_as_string(PF_PATH))
	if not list is Array:
		return
	var replaced := {}
	for site: Dictionary in sites:
		if site.has("replaces_photo_front"):
			replaced[site["replaces_photo_front"]] = true
		for id: String in site.get("replaces_photo_fronts", []):
			replaced[id] = true
	# The street sets are placed after these fronts, so their rows are asked here.
	for doc: Dictionary in _sf_docs():
		for house: Dictionary in doc.get("houses", []):
			for id: String in house.get("replaces_photo_fronts", []):
				replaced[id] = true
	for d: Dictionary in list:
		# Whole-building sites that already supply their own frontages (Teatr Powszechny, Centrum Praha, Dom Poselski).
		if replaced.has(str(d["id"])) or str(d["id"]) in ["b12747", "b12642", "b7893"]:
			continue
		var key := "pf_" + str(d["id"])
		_add_site(key, [_pts(d["outline"])])
		if not sites.is_empty() and sites[-1]["key"] == key:
			# The walls off the street in the plain low house's drawing (no shops), as the fronts of `_pf_painted`.
			var drawn := HouseTypes.encode(HouseTypes.ROWS, fposmod(float(d["outline"][0]) * 0.618, 1.0)) \
					if d["style"] in ["classic", "plain"] else M_MONUMENT
			var skin := {"mode": drawn, "wall": Color(d["wall"]), "roof": Color(d["roof"]), "tiles": d.get("tiles", true)}
			var roof_zones: Array[Dictionary] = []
			for field: Dictionary in d.get("roof_zones", []):
				roof_zones.append({"ring": _pts(field["ring"]), "roof": Color(field["roof"])})
			if not roof_zones.is_empty():
				skin["roof_zones"] = roof_zones
			sites[-1]["skin"] = skin
			sites[-1]["fronts"] = d
			sites[-1]["quiet"] = true


func _build_photo_fronts(site: Dictionary) -> void:
	var d: Dictionary = site["fronts"]
	var outline := _pts(d["outline"])
	_g = _ground_under(outline)
	if str(d["id"]) != "145110262":  # No. 26 has a whole front of its own
		for f: Dictionary in d["fronts"]:
			_pf_front(f, d)
	for field: Dictionary in d.get("roof_details", []):
		_pf_roof_detail(field)
	for face: Dictionary in d.get("shop_glazing", []):
		var a := Vector2(face["a"][0], face["a"][1])
		var b := Vector2(face["b"][0], face["b"][1])
		kit_front_out(a, b, _out(outline, a, b))
		kit_face(0.23)
		for bay: Array in face["bays"]:
			kit_lobby(float(bay[0]), float(bay[1]), float(face["h"]), Color(d["base"]))
	match str(d["id"]):
		"b1399":
			_pz_12()
		"101302509":
			_pf_karnickich(d)
		"145110262":
			_pf_puslowski(d)
		"b2101":
			_pf_ujazdowskie28()


## Photo fronts can place roof detail against an existing LoD2 pitch. Each row
## gives the height in game metres at its inset and the roof pitch in that frame.
func _pf_roof_detail(field: Dictionary) -> void:
	var a := Vector2(field["a"][0], field["a"][1])
	var b := Vector2(field["b"][0], field["b"][1])
	var width := kit_front(a, b)
	var level: float = field["level"]
	var pitch: float = field["pitch"]
	var inset: float = field["inset"]
	var rise_along: float = field.get("rise_along", 0.0)
	var colour := Color(field["colour"])
	var size := Vector2(field["size"][0], field["size"][1])
	for t: float in field["axes"]:
		var u := width * t
		var roof_y := level + rise_along * t
		if field["kind"] == "peak":
			kit_peak_dormer(_w(u, -inset), _b * signf(pitch), roof_y - 0.07, size.x, size.y,
					absf(pitch), colour, PAL_GLASS_DARK)
		else:
			kit_pitch_rooflight(Vector3(u, roof_y, -inset), size, Vector2(rise_along / width, -pitch),
					colour, PAL_GLASS_NAVY)


## The street fronts pipeline (F, 2026-12-05; docs/design/street-fronts.md): houses an agent read
## from street photos, one file a street set in game/data/street_fronts/. Each house is drawn whole
## by `_mf_site` (common.gd) from its own `look`: the mapped parts it covers (outline `p`, height
## `h`, foot `mh`, copied from the map when the set was read, so both city paths find them without
## the map's building list), and the look's colours as "#rrggbb", `rail` and `bars` as the kit's
## enum names, `fronts` as [[dx, dz], style]. A site "sf_<id>", quiet (no card), unless `card` names the
## landmark whose site it builds. `blocks` lists the street blocks (street_blocks) it takes the place of.
const SF_DIR := "res://data/street_fronts"


## The street sets, read once: `_find_blocks` needs the kit houses they replace before the houses are placed.
var _sf_read: Array = []


func _sf_docs() -> Array:
	var dir := DirAccess.open(SF_DIR)
	if dir == null or not _sf_read.is_empty():
		return _sf_read
	var files := dir.get_files()
	files.sort()   # the site order must not depend on the file system
	for file: String in files:
		if not file.ends_with(".json"):
			continue
		var doc = JSON.parse_string(FileAccess.get_file_as_string(SF_DIR + "/" + file))
		if doc is Dictionary:
			_sf_read.append(doc)
		else:
			push_error("street fronts: %s does not parse" % file)
	return _sf_read


func _find_street_fronts() -> void:
	for doc: Dictionary in _sf_docs():
		for house: Dictionary in doc.get("houses", []):
			if not house.get("read", true) and not house.has("budget"):
				continue  # Survey placeholders leave the mapped building in place.
			var key := "sf_" + str(house["id"])
			var zone: Array = []
			var parts: Array = []
			var probes: Array = []
			for part: Dictionary in house["parts"]:
				var outline := _pts(part["p"])
				zone.append(outline)
				parts.append(part)
				# The map asks whether a building is replaced at one point of it: the vertex mean
				# (keeps_building, the shop signs) or the box centre (a LoD2 run). On a concave
				# house (an L or U round a court, Jagiellońska 1757) that point is outside the
				# outline, so the plain house stayed drawn inside ours and z-fought with it. A small
				# circle on each such point joins the zone, as Kamienica Muranów does by hand.
				var box := Rect2(outline[0], Vector2.ZERO)
				for q in outline:
					box = box.expand(q)
				for c: Vector2 in [_centre(outline), box.get_center()]:
					if not Geometry2D.is_point_in_polygon(c, outline):
						probes.append(_circle(c, 0.65, 4))
			# Houses that share one LoD2 building: the point the map asks about lies in neither outline
			# (the ministry block on Jasna with its Moniuszki wing), so the set names it.
			for at: Array in house.get("probes", []):
				probes.append(_circle(Vector2(at[0], at[1]), 0.65, 4))
			zone.append_array(probes)
			var site: Dictionary = {}
			if house.has("card"):   # a landmark with a card (SKINS `model`): its site is there already
				for s: Dictionary in sites:
					if s["key"] == house["card"]:
						site = s
						if house.get("replace_skin", false):
							site["replace_skin"] = true
							site.erase("skin")
							(site["zone"] as Array).assign(zone)
							site["box"] = _box_of(zone)
						else:
							(site["zone"] as Array).append_array(probes)
						break
			else:
				_add_site(key, zone)
				if not sites.is_empty() and sites[-1]["key"] == key:
					site = sites[-1]
					site["quiet"] = true
			if house.get("open_plot", false) and not site.is_empty():
				# An obsolete map outline on an open parcel still needs its replacement zone.
				site["gone"] = true
				continue
			if not site.is_empty():
				site["sf_id"] = key
				site["parts"] = parts
				site["probes"] = house.get("probes", [])
				site["look"] = _sf_look(house["look"])
				site["street_front"] = true   # check_fronts.gd judges it (not check_mesh_quality)
				site["budget"] = int(house.get("budget", 0))
				site["shape"] = str(house.get("shape", ""))


## Route a legacy card's explicit build branch through the street-front builder.
func _sf_build_card_profile(site: Dictionary) -> void:
	# Landmarks holds this script in the resource cache before sector building starts.
	var script := ResourceLoader.get_cached_ref("res://scripts/landmarks/front_profiles.gd") as GDScript
	var profile = script.new()
	var shared: Script = get_script().get_base_script()
	var names: Array[StringName] = []
	for prop: Dictionary in shared.get_script_property_list():
		if int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var key: StringName = prop["name"]
			names.append(key)
			var value: Variant = get(key)
			profile.set(key, value)
			if typeof(value) >= TYPE_PACKED_BYTE_ARRAY:
				set(key, type_convert(null, typeof(value)))
	profile._build_profiled_front(site)
	for key in names:
		set(key, profile.get(key))
	var look: Dictionary = site["look"]
	for turning: Array in look.get("turnings", []):
		var centre := Vector2(turning[0], turning[1])
		var levels: Array = turning[2]
		var lower: Array = levels[0]
		var ring := _circle(centre, float(lower[1]), 10)
		for upper: Array in levels.slice(1):
			var next := _circle(centre, float(upper[1]), 10)
			_frustum(ring, _g + float(lower[0]), next, _g + float(upper[0]), Color(upper[2]))
			ring = next
			lower = upper
		_cap(ring, _g + float(lower[0]), Color(lower[2]))
	for face: Dictionary in look.get("facades", []):
		if not face.has("pier_bands"):
			continue
		var spec: Array = face["pier_bands"]
		var start := Vector2(spec[0][0], spec[0][1])
		var end := Vector2(spec[1][0], spec[1][1])
		var width := kit_front(start, end)
		var bays: Array = face["shops"]["widths"]
		var total: float = bays.reduce(func(sum, bay): return sum + float(bay), 0.0)
		var pier := 0.30
		for bay: float in bays:
			kit_bands(pier - 0.13, pier + 0.16, _g + 0.24, _g + float(spec[2]), float(spec[3]), look["base"][0])
			pier += (width - 0.6) * bay / total
		kit_bands(pier - 0.13, pier + 0.13, _g + 0.24, _g + float(spec[2]), float(spec[3]), look["base"][0])


## A look as the JSON writes it, in the types `_mf_site` reads.
func _sf_look(j: Dictionary) -> Dictionary:
	var look := {
		"wall": Color(j["wall"]), "frame": Color(j["frame"]), "accent": Color(j["accent"]), "roof": Color(j["roof"]),
		"rail": Rail[j.get("rail", "SOLID")], "bars": Bars[j.get("bars", "NONE")],
		"floor": float(j["floor"]), "ground": float(j.get("ground", 0.0)), "unit": j["unit"],
		"unit_w": float(j["unit_w"]), "bands": bool(j.get("bands", false)), "fronts": [],
	}
	for f: Array in j["fronts"]:
		var row: Array = [Vector2(f[0][0], f[0][1]).normalized(), str(f[1])]
		if f.size() > 2:   # look keys for this face alone (plain numbers and lists)
			var own: Dictionary = f[2].duplicate()
			if own.has("balc"):
				own["balc"] = (own["balc"] as Array).map(func(v): return int(v))
			_sf_dress(own, own)
			row.append(own)
		look["fronts"].append(row)
	for k: String in ["skin_over", "skin_under", "balc_d", "roof_rise", "roof_in"]:
		if j.has(k):
			look[k] = float(j[k])
	for k: String in ["balc_from", "balc_to"]:
		if j.has(k):
			look[k] = int(j[k])
	if j.has("win"):
		look["win"] = [float(j["win"][0]), float(j["win"][1]), float(j["win"][2])]
	if j.has("balc"):
		look["balc"] = (j["balc"] as Array).map(func(v): return int(v))
	if j.has("gate"):
		look["gate"] = [float(j["gate"][0]), float(j["gate"][1])]
	if j.has("roof_shape"):
		look["roof_shape"] = str(j["roof_shape"])
	if j.has("roof_under"):
		look["roof_under"] = [float(j["roof_under"][0]), Color(j["roof_under"][1])]
	if j.has("panel"):
		look["panel"] = [Color(j["panel"][0]), int(j["panel"][1]), int(j["panel"][2])]
	if j.has("eaves"):
		look["eaves"] = [float(j["eaves"][0]), float(j["eaves"][1]), Color(j["eaves"][2])]
	if j.has("flues"):
		look["flues"] = int(j["flues"])
	look["plant"] = bool(j.get("plant", true))
	if j.has("course"):
		look["course"] = Color(j["course"])
	if j.has("vents"):
		look["vents"] = [float(j["vents"][0]), Color(j["vents"][1])]
	if j.has("huts"):
		look["huts"] = j["huts"]
	if j.has("skylight"):
		look["skylight"] = [Vector2(j["skylight"][0], j["skylight"][1]), float(j["skylight"][2])]
	_sf_dress(j, look)
	for k: String in ["villa", "turnings", "own", "craft_signs"]:
		if j.has(k):
			look[k] = j[k]
	for k: String in ["facades", "attic", "roof_step", "rooflights", "roof_parts", "volume_looks", "rooftop", "chimneys", "wrap", "outline_step", "corners", "corner_rail", "setbacks", "setback_min", "upper_glass", "yard", "night", "crown", "curtain_wall"]:
		if j.has(k):
			look[k] = j[k]
			look["profiled"] = true
	if j.has("cuts"):
		look["cuts"] = []
		for c: Array in j["cuts"]:
			look["cuts"].append([_pts(c[0]), float(c[1])] + ([Color(c[2])] if c.size() > 2 else []))
	if j.has("rest"):
		look["rest"] = []
		for r: Array in j["rest"]:
			look["rest"].append([Vector2(r[0][0], r[0][1]), float(r[1])])
	return look


## The tenement dress keys of `_mf_site` from the JSON look `j` into `look`: a house's or one face's.
static func _sf_dress(j: Dictionary, look: Dictionary) -> void:
	for k: String in ["trim", "heads", "awning", "party"]:
		if j.has(k):
			look[k] = Color(j[k])
	if j.has("base"):
		look["base"] = [Color(j["base"][0]), float(j["base"][1])]
	if j.has("fins"):
		look["fins"] = [Color(j["fins"][0]), float(j["fins"][1])]
	if j.has("cornice"):
		look["cornice"] = [float(j["cornice"][0]), float(j["cornice"][1]), Color(j["cornice"][2])]
	if j.has("gable"):
		look["gable"] = [float(j["gable"][0]), float(j["gable"][1]), float(j["gable"][2])]
	if j.has("dormers"):
		look["dormers"] = float(j["dormers"])


## One street front in the house's style. `classic`: sills, heads, string courses and a cornice;
## `plain`: sills only; `ribbon`: long panes between floor bands; `glass`: a curtain wall;
## `fins`: plain windows between upright fins.
func _pf_front(f: Dictionary, d: Dictionary) -> void:
	var from := Vector2(f["a"][0], f["a"][1])
	var to := Vector2(f["b"][0], f["b"][1])
	_a = (to - from).normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the front
	_o = from + _b * float(f.get("out", 0.0))  # LoD2's own wall can lean out past the front: `out` clears it
	var width := from.distance_to(to)
	var mid := width * 0.5
	var low := _g
	var lift := _stand_lift(PackedVector2Array([from, to]), _b)
	_g += lift  # this front's own pavement; put back at its end
	var g := _g
	var h: float = float(f["h"]) - lift
	var gf: float = d["gf"]
	var bays: int = f["bays"]
	var floors: int = f["floors"]
	var bay := width / bays
	var fh := (h - gf - 0.7) / floors
	var wall := Color(d["wall"])
	var base := Color(d["base"])
	var trim := Color(d["trim"])
	var style: String = d["style"]
	var glass := Color("#2c3640")
	_lbox(mid, 0.12, mid, 0.16, low - 0.3, g + gf, base)
	_lbox(mid, 0.12, mid, 0.16, g + gf, g + h, wall)
	_lbox(mid, 0.34, mid, 0.08, g + gf - 0.25, g + gf, trim)
	var shops: bool = d.get("shops", false)
	var displays := PackedInt32Array(f.get("display_bays", []))
	# The house shader draws a plain or classic front's windows, doors and shops (real depth, frames, lit
	# rooms) on this front's own bays and floors, for two quads instead of a dozen boxes a bay.
	var painted := style in ["classic", "plain"]
	var own_ground := not displays.is_empty() or d.has("shop_glazing")
	for k in (bays if own_ground or not painted else 0):  # street level
		var u := (k + 0.5) * bay
		# `shops`: the ground floor is shops and cafés, every window lit warm at night (Krakowskie
		# Przedmieście's row, F's night photos 2026-11-26); otherwise lit by chance.
		var mode := M_PAVILION if shops or k in displays else _lit(u, 1.0)
		_lbox(u, 0.32, bay * 0.36, 0.03, g + 0.7, g + gf - 0.8, glass, mode)
	_pf_extras(f, d, width, h, gf, fh, bay, bays, floors, trim)
	if painted:
		_pf_painted(width, h, gf, fh, bays, wall, base, style, own_ground)
		# A surveyed row may take the ground floor, unless this front has displays, a board or an awning of its own there.
		var sheet := _w(0.0, 0.30)
		if map.has_method(&"street_rows_near") and map.street_rows_near(sheet, _w(width, 0.30)):
			var no_covers: Array[Rect2] = []
			var own: bool = own_ground or f.has("sign") or d.has("sign") or f.has("awning")
			map.offer_street_wall(sheet, _a, _b, width, _g, 1.0, _g + h, 0.0, "kept" if own else "photo front", no_covers, gf - 0.27, [[0.0, width, wall]])
	for i in floors:
		var y := g + gf + 0.7 + i * fh
		if painted:
			if style == "classic" and i == 1:
				_lbox(mid, 0.36, mid, 0.07, y - 0.5, y - 0.36, trim)
			continue
		match style:
			"ribbon":
				_lbox(mid, 0.32, mid - 0.4, 0.03, y, y + fh * 0.58, glass, _lit(mid, y))
				_lbox(mid, 0.36, mid, 0.08, y - 0.4, y - 0.15, trim)
			"glass":
				for k in bays:
					_lbox((k + 0.5) * bay, 0.31, bay * 0.47, 0.03, y - 0.5, y + fh - 0.75, wall.darkened(0.25), _lit(k, y))
				_lbox(mid, 0.35, mid, 0.05, y - 0.75, y - 0.55, trim)
			_:
				for k in bays:
					var u := (k + 0.5) * bay
					var w := minf(bay * 0.3, 0.8)
					var wh := minf(fh * 0.62, 2.4)
					_lbox(u, 0.31, w, 0.03, y, y + wh, glass, _lit(u, y))
					_lbox(u, 0.36, w + 0.14, 0.09, y - 0.18, y - 0.04, trim)
					if style == "classic":
						_lbox(u, 0.36, w + 0.1, 0.09, y + wh + 0.04, y + wh + 0.2, trim)
		if style == "classic" and i == 1:
			_lbox(mid, 0.34, mid, 0.07, y - 0.5, y - 0.36, trim)
	if style == "fins":
		for k in bays + 1:
			_lbox(k * bay, 0.42, 0.1, 0.26, g + gf, g + h - 0.2, trim)
	if style == "classic":
		_lbox(mid, 0.62, mid + 0.3, 0.44, g + h - 0.5, g + h, trim)
	else:
		_lbox(mid, 0.3, mid, 0.14, g + h - 0.3, g + h, trim)
	_g = low


## The front's wall in a house type's drawing (building.gdshader house_facade, UV2.x as HouseTypes.encode): the
## UVs are the type's own metres, stretched so that its axes fall on this front's bays and its floors on this
## front's floors. The attic over the top floor stays a bare wall: UV.y stops short of the next window.
func _pf_painted(width: float, h: float, gf: float, fh: float, bays: int, wall: Color, base: Color, style: String, own_ground: bool) -> void:
	var code := HouseTypes.encode(1 if style == "classic" else 3, _hash01(_o.y, width))
	var grid := HouseTypes.facade_grid(code)
	var pa := _w(0.0, 0.30)
	var pb := _w(width, 0.30)
	var n := Vector3(_b.x, 0.0, _b.y)
	var first := floorf(_hash01(width, _o.y) * 12.0)  # another run of doors and shops for each front
	var u0 := first * grid.z
	var u1 := (first + bays) * grid.z
	var keep := _mode
	_mode = code
	var y_top := h - 0.05
	var floors_top := gf - 0.25 + floorf((h - gf) / fh) * fh
	var rows: Array = [] if own_ground else [[0.0, gf - 0.25, 0.0, grid.x, base]]
	if not own_ground and map.has_method("_note_photo_shop_line"):
		map._note_photo_shop_line(st, pa, _a, _b, width, Vector2(u0, (u1 - u0) / width),
				code, base, _g, gf - 0.25, h)
	rows.append([gf - 0.25, minf(floors_top, y_top), grid.x, grid.x + (minf(floors_top, y_top) - gf + 0.25) / fh * grid.y, wall])
	for r: Array in rows:
		_quad(Vector3(pa.x, _g + r[0], pa.y), Vector3(pb.x, _g + r[0], pb.y), Vector3(pb.x, _g + r[1], pb.y), Vector3(pa.x, _g + r[1], pa.y),
				n, r[4], Vector2(u0, r[2]), Vector2(u1, r[2]), Vector2(u1, r[3]), Vector2(u0, r[3]), h + 60.0)
	_mode = keep


## A photo front's optional extras (Krakowskie Przedmieście's tenements, F's night photos and
## Street View, 2026-11-26), each a field of the entry (`d`) or of the front (`f`):
## - `sign` (front or entry): a colour; a lit sign board over the ground floor across the middle of
##   the front (M_LAMP: its colour by day, glowing at night), the shops' and cafés' boards.
## - `dormers` (front): that many dormers in the roof over the front, each a small plastered box with
##   a window and a little gable roof, set back from the cornice into the roof.
## - `balcony` (front): the storey (1 = the first floor) with an iron balcony across the middle bays.
## - `awning` (front): a colour; a café awning over the middle bays of the ground floor.
func _pf_extras(f: Dictionary, d: Dictionary, width: float, h: float, gf: float, fh: float, bay: float, bays: int,
		floors: int, trim: Color) -> void:
	var g := _g
	var mid := width * 0.5
	var wall := Color(d["wall"])
	var sign_col: String = f.get("sign", d.get("sign", ""))
	if sign_col != "":
		var sw := clampf(width * 0.55, 3.0, 14.0)
		_lbox(mid, 0.42, sw * 0.5, 0.08, g + gf - 0.75, g + gf - 0.3, Color(sign_col), M_LAMP)
	var awning: String = f.get("awning", "")
	if awning != "":
		var aw := clampf(width * 0.6, 3.0, 14.0)
		_lbox(mid, 1.1, aw * 0.5, 0.9, g + 2.6, g + 2.75, Color(awning), M_STONE)
		_lbox(mid, 1.95, aw * 0.5, 0.04, g + 2.3, g + 2.7, Color(awning).darkened(0.15), M_STONE)
	var balcony: int = f.get("balcony", 0)
	if balcony > 0 and balcony <= floors:
		var y := g + gf + 0.7 + (balcony - 1) * fh
		var bw := minf(bay * clampf(bays - 2, 1, 3), width - 1.0) * 0.5
		var keep := _face
		_face = 0.28  # the front wall's face (`_pf_front`: 0.12 out, 0.16 thick)
		kit_balcony(mid, y, bw, Balcony.IRON, PAL_IRON, trim)
		_face = keep
	var dormers: int = f.get("dormers", 0)
	if dormers > 0:
		var roof := Color(d["roof"])
		for k in dormers:
			var u := (k + 0.5) * width / dormers
			_lbox(u, -1.3, 0.7, 0.6, g + h - 0.3, g + h + 1.5, wall, M_STONE)
			_lbox(u, -0.68, 0.38, 0.03, g + h + 0.15, g + h + 1.2, Color("#2c3640"), _lit(u, h + 1.0))
			_lbox(u, -1.3, 0.82, 0.72, g + h + 1.5, g + h + 1.7, roof, M_STONE)
			_lbox(u, -1.3, 0.5, 0.5, g + h + 1.7, g + h + 2.0, roof, M_STONE)
## The two long fronts as the street and the river see them, ends included, each with the outside on
## the frame's +v: the street side from the cantilever south, the river side back north.
const TD_FACES := [[1028.1, 7.3, 1037.5, 23.9], [1037.5, 23.9, 1043.7, 38.6], [1043.7, 38.6, 1049.8, 55.4], [1049.8, 55.4, 1065.0, 83.1],
		[1065.0, 83.1, 1073.6, 101.5], [1073.6, 101.5, 1080.7, 113.3], [1080.7, 113.3, 1101.4, 101.8], [1101.4, 101.8, 1092.7, 83.9],
		[1092.7, 83.9, 1075.7, 56.9], [1075.7, 56.9, 1058.4, 25.7], [1058.4, 25.7, 1043.0, -1.1], [1043.0, -1.1, 1028.1, 7.3]]
const TD_COPPER := Color("#e09a55")
const TD_DARK := Color("#26282b")
const TD_PANE := Color("#2f4048")
const TD_FLOOR := 4.3  # the slab over the street level
const TD_EAVE := 19.6
const TD_STOREY := 3.05


## A number in 0..1 that stays put for a spot on the building.
func _td_hash(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


## One wall of folded copper panels: a grid pushed in and out, so the sun picks out its facets.
func _td_wall(width: float, g: float) -> void:
	var cols := maxi(2, ceili(width / 5.5))
	var rows := 4
	var at := func(i: int, j: int) -> Vector3:
		var edge := i == 0 or i == cols or j == 0 or j == rows
		var v := 0.08 if edge else 0.08 + 0.7 * _td_hash(_o.x + i * 3.1, _o.y + j * 7.7)
		var q := _w(width * i / cols, v)
		return Vector3(q.x, g + TD_FLOOR + (TD_EAVE - TD_FLOOR) * j / rows, q.y)
	for i in cols:
		for j in rows:
			var p00: Vector3 = at.call(i, j)
			var p10: Vector3 = at.call(i + 1, j)
			var p01: Vector3 = at.call(i, j + 1)
			var p11: Vector3 = at.call(i + 1, j + 1)
			var flip := _td_hash(_o.x + i, j) > 0.5
			var tris := [[p00, p10, p11], [p00, p11, p01]] if flip else [[p00, p10, p01], [p10, p11, p01]]
			for k in 2:
				var q: Array = tris[k]
				var n: Vector3 = (q[1] - q[0]).cross(q[2] - q[0]).normalized()
				if n.dot(Vector3(_b.x, 0.0, _b.y)) < 0.0:
					n = -n
				var col := TD_COPPER.darkened(0.14 * _td_hash(i + k * 5.0, j + _o.x))
				_mode = M_STONE
				_tri(q[0], q[1], q[2], n, col, Vector2(-1, -1), Vector2(-1, -1), Vector2(-1, -1), 0.0, false)


## The windows of one wall: storey by storey an irregular run of wide panes and pairs of slits.
func _td_windows(width: float, g: float) -> void:
	for s in 5:
		var y := g + TD_FLOOR + 0.75 + s * TD_STOREY
		var u := 1.0 + 1.6 * _td_hash(_o.x, s)
		while u < width - 1.4:
			var h := _td_hash(u + _o.y, s * 3.0)
			if h < 0.34:  # a wide pane
				_lbox(u + 1.1, 0.86, 1.1, 0.05, y, y + 1.85, TD_PANE, _lit(u, y))
				u += 2.2
			else:  # a pair of slits
				_lbox(u + 0.28, 0.86, 0.28, 0.05, y, y + 1.85, TD_DARK, _lit(u, y))
				_lbox(u + 1.2, 0.86, 0.28, 0.05, y, y + 1.85, TD_DARK, _lit(u + 1.0, y))
				u += 1.5
			u += 0.9 + 1.5 * _td_hash(u, s + 9.0)


## The Tides on the Vistula: a long bent slab in folded copper panels on five storeys with an
## irregular run of windows, a black ribbed roof sloping back from the eaves, the north end carried
## out over a glass lobby, three big bays on the south end, a dark glazed street level.
func _build_tides(site: Dictionary) -> void:
	var ring := _pts(TD_OUTLINE)
	_g = _ground_under(ring)
	var g := _g
	# Street level: a dark glazed core, short of the north end, under the slab.
	var core := _largest(Geometry2D.offset_polygon(ring, -1.4, Geometry2D.JOIN_MITER))
	var cut := PackedVector2Array([Vector2(1020, -8), Vector2(1056, -8), Vector2(1056, 12), Vector2(1036, 24), Vector2(1020, 24)])
	var kept := Geometry2D.clip_polygons(core, cut)
	if not kept.is_empty():
		core = kept[0]
	_prism(core, g - 0.3, g + TD_FLOOR, Color("#28333a"), TD_DARK, M_STONE, M_STONE)
	_prism(PackedVector2Array([Vector2(1036, 13), Vector2(1045, 8), Vector2(1051, 18), Vector2(1042, 24)]), g - 0.3, g + TD_FLOOR, Color("#5d7a86"), TD_DARK, M_STONE, M_STONE)
	_prism(ring, g + TD_FLOOR - 0.3, g + TD_FLOOR + 0.1, Color("#d7cdbd"), Color("#d7cdbd"), M_STONE, M_STONE)
	# The top of the walls, then the black roof going back in steps.
	_prism(ring, g + TD_EAVE - 0.05, g + TD_EAVE + 0.05, TD_DARK, TD_DARK, M_STONE, M_STONE)
	for k in 4:
		var r := _largest(Geometry2D.offset_polygon(ring, -0.9 * (k + 1), Geometry2D.JOIN_MITER))
		if r.size() >= 3:
			_prism(r, g + TD_EAVE + k * 0.8, g + TD_EAVE + (k + 1) * 0.8, TD_DARK, TD_DARK.lightened(0.05), M_STONE, M_STONE)
	for f: Array in TD_FACES:
		var from := Vector2(f[0], f[1])
		var to := Vector2(f[2], f[3])
		_o = from
		_a = (to - from).normalized()
		_b = Vector2(-_a.y, _a.x)
		var width := from.distance_to(to)
		_td_wall(width, g)
		_td_windows(width, g)
		var piers := int(width / 5.0) if from.y > 24.0 and to.y > 24.0 else 0  # none under the cantilever
		for k in piers:  # copper piers along the street level
			_lbox((k + 0.5) * width / piers, -0.9, 0.3, 0.4, g, g + TD_FLOOR, TD_COPPER.darkened(0.1))
	# The south end's three big bays.
	_o = Vector2(1080.7, 113.3)
	_a = (Vector2(1101.4, 101.8) - _o).normalized()
	_b = Vector2(-_a.y, _a.x)
	for s: int in [0, 2, 4]:
		var y := g + TD_FLOOR + 0.5 + s * TD_STOREY
		_lbox(6.0, 1.0, 3.0, 1.0, y - 0.3, y + 2.6, TD_COPPER)
		_lbox(6.0, 2.04, 2.6, 0.05, y, y + 2.2, TD_PANE, _lit(6.0, y))
	_collide_raw(site)


## Sets the frame on the house's main front; returns [width, height].
func _pf_frame(d: Dictionary) -> Array:
	var f: Dictionary = d["fronts"][0]
	var from := Vector2(f["a"][0], f["a"][1])
	var to := Vector2(f["b"][0], f["b"][1])
	_o = from
	_a = (to - from).normalized()
	_b = Vector2(-_a.y, _a.x)
	return [from.distance_to(to), float(f["h"])]


## Pałac Karnickich's loggia: three open bays over two storeys between paired columns, a balustrade
## at its foot and a pediment over each side window.
func _pf_karnickich(d: Dictionary) -> void:
	var fr := _pf_frame(d)
	var mid: float = fr[0] * 0.5
	var h: float = fr[1]
	var g := _g
	var trim := Color(d["trim"])
	var half := 5.4
	var y0 := g + 5.6
	var y1 := g + h - 2.2
	_lbox(mid, 0.4, half, 0.04, y0, y1, Color("#6a6044"))
	_lbox(mid, 0.72, half + 0.4, 0.3, y1, y1 + 0.5, trim)
	_lbox(mid, 0.72, half + 0.4, 0.3, y0 - 0.3, y0, trim)
	_lbox(mid, 0.88, half + 0.3, 0.07, y0, y0 + 0.9, trim)
	_lbox(mid, 0.72, half + 0.3, 0.26, (y0 + y1) * 0.5 - 0.15, (y0 + y1) * 0.5 + 0.1, trim)
	for k: float in [-1.5, -0.5, 0.5, 1.5]:
		_column(mid + k * 3.5, 0.8, 0.24, y0, y1, trim)
	for s: float in [-1.0, 1.0]:
		var u := mid + s * (half + 2.0)
		_lbox(u, 0.5, 1.2, 0.2, y1 - 2.9, y1 - 2.7, trim)
		_lbox(u, 0.5, 0.7, 0.2, y1 - 2.7, y1 - 2.45, trim)


const PU_LOW := Color("#a49d90")  # the banded stone of the two lower storeys
const PU_WALL := Color("#bdb9ae")  # the smooth ashlar above
const PU_TRIM := Color("#cbc7bb")
const PU_SASH := Color("#eeeeea")
const PU_BAY := 2.7
const PU_MID := 11.9


## Kamienica Pusłowskiego, Aleje Ujazdowskie 26, from the June 2026 panoramas: nine bays and six storeys,
## 24.3 m to the cornice (one storey lower than No. 24). Two storeys of deep-banded stone, the four-column
## portico with a stone balustrade before the middle three bays and their iron doors, four smooth storeys
## above with an iron balcony at each middle window of the upper three.
func _pf_puslowski(d: Dictionary) -> void:
	var width: float = _pf_frame(d)[0]
	var g := _g
	kit_face(0.46)  # LoD2's own wall leans out to 0.39 m at the south end
	kit_night("flats_warm", 23.0)
	kit_wall(0.0, width, g - 0.3, g + 0.42, Color("#4b4a48"))
	kit_wall(0.0, width, g + 0.42, g + 8.0, PU_LOW)
	kit_wall(0.0, width, g + 8.0, g + 23.7, PU_WALL)
	var in0 := PU_MID - 4.35
	var in1 := PU_MID + 4.35
	for c in 17:  # the bands: each course stands out from a dark joint
		var y := g + 0.5 + c * 0.44
		for span: Array in [[0.0, in0], [in1, width]]:
			_kquad(span[0], span[1], y + 0.32, y + 0.42, _face + 0.02, PU_LOW.darkened(0.3))
	var y := 8.9
	while y < 23.2:
		_kquad(0.0, width, g + y, g + y + 0.04, _face + 0.02, PU_WALL.darkened(0.13))
		y += 0.6
	kit_ledge(0.0, width, g + 7.95, 0.28, PU_TRIM, 0.2)
	kit_ledge(0.0, width, g + 11.85, 0.22, PU_TRIM, 0.18)
	for k in 9:
		var u := PU_MID + (k - 4) * PU_BAY
		var inner := absi(k - 4) <= 1
		if inner:  # a barred iron door under a blank panel
			_kquad(u - 0.98, u + 0.98, g + 0.3, g + 5.2, _face + 0.03, PU_WALL)
			_kquad(u - 0.78, u + 0.78, g + 0.3, g + 3.95, _face + 0.05, Color("#17181a"))
			for q in 5:
				var v := lerpf(-0.7, 0.7, q / 4.0)
				_kquad(u + v - 0.025, u + v + 0.025, g + 0.3, g + 3.95, _face + 0.08, Color("#3b3d40"))
			for q in 6:
				_kquad(u - 0.78, u + 0.78, g + 0.7 + q * 0.6, g + 0.75 + q * 0.6, _face + 0.08, Color("#3b3d40"))
			_kquad(u - 0.45, u + 0.45, g + 2.95, g + 3.2, _face + 0.1, Color("#a3262b"))
			_kbox(u - 0.3, u + 0.3, _face, _face + 0.12, g + 4.25, g + 4.9, PU_TRIM)
		elif k == 0:  # the side entrance under its little hood
			_kbox(u - 0.85, u + 0.85, _face, _face + 0.1, g, g + 3.5, PU_WALL)
			_kquad(u - 0.55, u + 0.55, g, g + 3.0, _face + 0.12, Color("#2b2c2d"))
			_kbox(u - 1.0, u + 1.0, _face, _face + 0.4, g + 3.5, g + 3.72, PU_TRIM)
		else:
			kit_casement(u, g + 2.12, 1.85, 0.7, PU_SASH, GG_GLASS, Bars.MULLION, true, PU_LOW.lightened(0.12))
		kit_casement(u, g + 5.75, 1.55, 0.68, PU_SASH, GG_GLASS, Bars.MULLION, true, PU_LOW.lightened(0.12))
		kit_casement(u, g + 8.95, 2.2, 0.66, PU_SASH, GG_GLASS, Bars.TEE, false, PU_TRIM)
		_kbox(u - 1.0, u + 1.0, _face, _face + 0.24, g + 11.45, g + 11.62, PU_TRIM)
		for row in 3:
			var sill := g + 13.4 + row * 3.78
			if inner:
				kit_casement(u, sill - 0.75, 2.4, 0.66, PU_SASH, GG_GLASS, Bars.TEE, false, PU_TRIM)
				kit_balcony_run(u - 0.95, u + 0.95, sill - 0.8, Rail.PICKETS, Color("#3a3c40"), PU_TRIM, 0.45)
			else:
				kit_casement(u, sill, 1.65, 0.66, PU_SASH, GG_GLASS, Bars.MULLION, true, PU_TRIM)
	# The portico: a step, four round columns with rusticated blocks on their heads, the slab and its rail.
	var front := _face + 2.1
	_kbox(in0 - 0.2, in1 + 0.2, _face, front + 0.3, g - 0.1, g + 0.16, Color("#6d6c69"))
	_kbox(in0, in1, _face, front + 0.05, g + 0.16, g + 0.3, Color("#85837e"))
	for k: float in [-1.5, -0.5, 0.5, 1.5]:
		var u := PU_MID + k * PU_BAY
		var c := _w(u, front - 0.45)
		_mode = M_STONE
		_frustum(_circle(c, 0.56, 10), g + 0.3, _circle(c, 0.5, 10), g + 0.55, PU_TRIM)
		_frustum(_circle(c, 0.44, 10), g + 0.55, _circle(c, 0.37, 10), g + 4.75, PU_TRIM.lightened(0.05))
		_frustum(_circle(c, 0.4, 10), g + 4.75, _circle(c, 0.54, 10), g + 5.05, PU_TRIM)
		for q in 5:  # the banded block over the shaft
			var yb := g + 5.05 + q * 0.46
			_kbox(u - 0.5, u + 0.5, front - 0.95, front + 0.05, yb, yb + 0.36, PU_TRIM.darkened(0.04 * (q % 2)))
			_kbox(u - 0.42, u + 0.42, front - 0.87, front - 0.03, yb + 0.36, yb + 0.46, PU_LOW.darkened(0.15))
	_kbox(in0 - 0.25, in1 + 0.25, _face, front + 0.15, g + 7.35, g + 7.62, PU_TRIM.darkened(0.05))
	_kbox(in0 - 0.4, in1 + 0.4, _face, front + 0.3, g + 7.62, g + 7.88, PU_TRIM)
	_soffit(_rect(PU_MID, (_face + front) * 0.5, 4.5, (front - _face) * 0.5), g + 7.35, PU_LOW.darkened(0.25))
	var foot := g + 7.88
	_kbox(in0 - 0.2, in1 + 0.2, front - 0.25, front + 0.1, foot + 0.75, foot + 0.95, PU_TRIM)
	for u: float in [in0, in1]:
		_kbox(u - 0.18, u + 0.18, _face, front + 0.1, foot + 0.75, foot + 0.95, PU_TRIM)
		for q in 3:
			_gg_baluster(u, _face + 0.45 + q * 0.5, foot, foot + 0.75)
	for k: float in [-1.5, -0.5, 0.5, 1.5]:
		_kbox(PU_MID + k * PU_BAY - 0.24, PU_MID + k * PU_BAY + 0.24, front - 0.3, front + 0.12, foot, foot + 0.75, PU_TRIM)
	for k: float in [-1.0, 0.0, 1.0]:
		for q in 6:
			_gg_baluster(PU_MID + k * PU_BAY + (q - 2.5) * 0.36, front - 0.08, foot, foot + 0.75)
	# The bracketed eaves and the rain pipe on the party line with No. 24.
	_kbox(0.0, width, _face, _face + 0.15, g + 23.2, g + 23.45, PU_TRIM)
	for k in 31:
		var u := lerpf(0.2, width - 0.2, k / 30.0)
		_kbox(u - 0.13, u + 0.13, _face, _face + 0.75, g + 23.45, g + 23.72, PU_TRIM.darkened(0.1))
	_kbox(-0.15, width + 0.1, _face - 0.5, _face + 0.95, g + 23.72, g + 24.05, PU_TRIM)
	_kbox(-0.2, width + 0.1, _face - 0.5, _face + 1.05, g + 24.05, g + 24.25, Color("#5d5c59"))
	_kbox(width - 0.3, width - 0.16, _face, _face + 0.14, g + 0.3, g + 23.6, Color("#6f7680"))


## Aleje Ujazdowskie 28 on the avenue (June 2026 panoramas): a white classical front of three tall bays,
## 21.6 m: a low rusticated base, square windows, round-headed windows between two giant Corinthian
## pilasters, the deep cornice and two plain attic storeys above it.
func _pf_ujazdowskie28() -> void:
	var white := Color("#e6e4dc")
	var trim := Color("#f2f0ea")
	var a := Vector2(-38.5, 723.8)
	var b := Vector2(-36.8, 738.1)
	_o = a
	_a = (b - a).normalized()
	_b = Vector2(-_a.y, _a.x)
	var width := a.distance_to(b)
	var g := _g
	kit_face(0.24)
	kit_night("flats_warm", 20.0)
	kit_wall(0.0, width, g - 0.3, g + 3.1, white.darkened(0.08))
	kit_bands(0.0, width, g + 0.3, g + 3.1, 0.55, white.darkened(0.08))
	kit_wall(0.0, width, g + 3.1, g + 21.3, white)
	kit_ledge(0.0, width, g + 3.05, 0.2, trim, 0.14)
	for k in 3:
		var u := 3.7 + k * 3.8
		if k == 1:
			kit_door(u, g, 2.6, 0.75, trim, Color("#3a2a1f"))
		else:
			kit_casement(u, g + 1.0, 1.35, 0.6, trim, GG_GLASS, Bars.MULLION, true, white)
		kit_casement(u, g + 4.1, 2.35, 0.68, trim, GG_GLASS, Bars.TEE, true, white.darkened(0.06))
		kit_round_window(_w(u, _face), _a, _b, g + 8.2, g + 11.35, 0.85, trim, GG_GLASS)
		_kquad(u - 0.035, u + 0.035, g + 8.2, g + 12.15, _face + 0.12, trim)
		for q: float in [9.5, 10.75]:
			_kquad(u - 0.85, u + 0.85, g + q, g + q + 0.07, _face + 0.12, trim)
		_kbox(u - 1.1, u + 1.1, _face, _face + 0.2, g + 7.85, g + 8.05, trim)
		kit_casement(u, g + 16.95, 1.6, 0.62, trim, GG_GLASS, Bars.MULLION, true, white.darkened(0.06))
		kit_casement(u, g + 19.65, 1.05, 0.8, trim, GG_GLASS, Bars.THIRDS, false, white.darkened(0.06))
	for u: float in [0.95, width - 0.95]:
		_kbox(u - 0.6, u + 0.6, _face, _face + 0.28, g + 3.25, g + 12.5, trim)
		_kbox(u - 0.66, u + 0.66, _face, _face + 0.36, g + 12.5, g + 12.7, trim)
		_kbox(u - 0.68, u + 0.68, _face, _face + 0.44, g + 12.7, g + 13.5, white.darkened(0.16))
		_kbox(u - 0.8, u + 0.8, _face, _face + 0.52, g + 13.5, g + 13.8, trim)
	_kbox(0.0, width, _face, _face + 0.34, g + 13.8, g + 14.35, trim)
	_kbox(0.0, width, _face, _face + 0.26, g + 14.35, g + 15.1, white.darkened(0.07))
	for k in 20:
		var u := lerpf(0.25, width - 0.25, k / 19.0)
		_kbox(u - 0.14, u + 0.14, _face, _face + 0.8, g + 15.1, g + 15.42, trim.darkened(0.1))
	_kbox(-0.1, width, _face, _face + 1.05, g + 15.42, g + 15.95, trim)
	kit_ledge(0.0, width, g + 19.1, 0.22, trim, 0.2)
	_kbox(0.0, width, _face - 0.4, _face + 0.3, g + 21.3, g + 21.6, trim)


# --- Scena Relax (F's photos, 2026-11-06): spec docs/landmarks/specs/scena_relax.md -------------

## The old Kino Relax on Złota: a glazed foyer under a concrete band, a plain hall behind, and on the
## south front the big yellow banner that carries the red word (`_dtc_relax`).
func _build_scena_relax(site: Dictionary) -> void:
	var ring: PackedVector2Array = site["raw"]
	_g = _ground_under(ring)
	var g := _g
	var concrete := Color("#b9b6ad")
	_prism(ring, g - 0.3, g + 4.0, Color("#2e3c44"), concrete, M_STONE, M_STONE)
	_relax_passage_windows(ring, g)
	_prism(ring, g + 4.0, g + 5.2, concrete, concrete, M_STONE, M_STONE)
	_prism(ring, g + 5.2, g + 14.0, Color("#918e87"), Color("#77756f"), M_STONE, M_STONE)
	_o = Vector2(-889.4, 117.9)
	_a = (Vector2(-866.9, 109.8) - _o).normalized()
	_b = Vector2(-_a.y, _a.x)  # out of the south front
	var width := _o.distance_to(Vector2(-866.9, 109.8))
	var mid := width * 0.5
	_lbox(mid, 0.45, mid - 0.4, 0.25, g + 5.4, g + 13.4, Color("#ecb92c"))
	_lbox(mid, 2.2, mid + 0.6, 2.2, g + 3.7, g + 4.1, concrete)
	for l in RELAX_GLYPHS.size():
		for r in 5:
			for c in 3:
				if RELAX_GLYPHS[l][r * 3 + c] == "1":
					var u := mid + (l - 2) * 4.3 + (c - 1) * 1.05
					_kquad(u - 0.52, u + 0.52, g + 11.9 - r * 1.05, g + 12.95 - r * 1.05,
							0.77, RELAX_RED, M_LAMP)
	for k in 7:
		_lbox(1.2 + k * (width - 2.4) / 6.0, 0.15, 0.12, 0.12, g, g + 3.9, concrete.darkened(0.2))
	_collide_raw(site)


## The west wall reads from north to south. Put the shop by the mouth of the passage
## and the poster case farther along the stretch behind the first café tables.
func _relax_passage_windows(ring: PackedVector2Array, g: float) -> void:
	for i in ring.size():
		var a := ring[i]
		var b := ring[(i + 1) % ring.size()]
		var out := _out(ring, a, b)
		if out.dot(Vector2(-0.937, 0.349)) < 0.9 or a.distance_to(b) < 20.0:
			continue
		kit_front_out(a, b, out)
		var start := 3.15
		var end := 10.85
		var trim := Color("#222830")
		var head := g + 2.92
		for pane in 2:
			var u := start + 1.9 + pane * 3.9
			var sill := maxf(_street_pavement(u - 1.75), _street_pavement(u + 1.75)) + 0.48
			kit_face(0.06)
			kit_display_window(u, sill, head, 1.75, trim, Color("#b68a68"), true, true)
			kit_face(0.10)
			kit_display_shelves(u, sill, 1.75, Color("#393538"), Color("#be9471"))
		_kquad(start, end, g + 3.00, g + 3.83, 0.125, Color("#384a59"))
		kit_face(0.125)
		kit_letters("KADR", (start + end) * 0.5, g + 3.14, 0.55, Color("#f5e9d2"), M_LAMP)

		var door := 1.55
		var door_sill := _street_pavement(door)
		_kquad(door - 0.72, door + 0.72, door_sill - 0.12, door_sill + 2.40, 0.06, trim)
		_kquad(door - 0.58, door + 0.58, door_sill - 0.10, door_sill + 2.25, 0.11, Color("#656963"))
		_kquad(door + 0.33, door + 0.47, door_sill + 1.03, door_sill + 1.10, 0.16, Color("#c5bab0"))

		var poster := 20.0
		var base := _street_pavement(poster) + 0.88
		_kquad(poster - 0.81, poster + 0.81, base, base + 1.95, 0.08, trim)
		_kquad(poster - 0.71, poster + 0.71, base + 0.10, base + 1.85, 0.12, Color("#b68656"), M_MEMBRANE)
		_kquad(poster - 0.53, poster + 0.41, base + 0.26, base + 1.26, 0.16, Color("#6b3743"))
		kit_face(0.12)
		kit_letters("KINO", poster, base + 1.40, 0.30, Color("#2b242b"), M_MEMBRANE)


## F's ask (2026-11-07, eleven photos: three drone views and a courtyard of the estate, five of the
## Towarowa Towers, Street View of the estate's last stage going up, the Polfa plot's building site
## and NOHO ONE's hoarding, a satellite crop of Kolejowa and Przyokopowa). Spec
## docs/landmarks/specs/dzielnica19.md. Three sites:
##   `noho`    the cleared drug-works plot between Kasprzaka, Karolkowa and the estate (OpenStreetMap
##             `construction`), as a building site: the new blocks' bare concrete frames (glazed only
##             low down, a cascade of terraces stepping off the top), two cores ahead of their
##             floors, three tower cranes, a yard of insulation pallets, cabins, cars and sand, a
##             foundation slab with starter bars, and a hoarding with the parody name OHO ONE.
##             The strip south of it (the estate's last stage, Street View) has two more frames.
##   `d19`     the estate's blocks (Kolejowa, Przyokopowa), rebuilt from their mapped parts: cream
##             walls with punched windows and rust-brown window frames scattered over them (the
##             drone views and the courtyard photo); the two blocks on the east green in the dark
##             grid of the plaza photo (charcoal floor bands and piers over warm bronze glass);
##             the glazed ground floors and green courtyard roofs over the podiums.
##   `asbud`   the Towarowa Towers (two 97 m blocks of flats) in dark blue glass with staggered
##             frames, orange low down and gold higher up, a white stone spine and an orange
##             base, the frames running past the roof as an open crown with the parody ASBUDKA;
##             the white blocks at their feet with orange balcony stacks.
## Built from F's photos; what they don't show (the frames' storey counts, which estate block wears
## which look) is the spec's default, listed in /mnt/project-files/dzielnica19/PHOTOS-NEEDED.txt.


# --- Centrum Marszałkowska (F's photos, 2026-11-08): spec docs/landmarks/specs/cmarsz.md ----------

## The street block (game/data/street_blocks) that stood in for it: this site builds it now.
const CM_BLOCK := "579369105"


# --- Próżna and Plac Grzybowski (F's photos, 2026-11-08) ---------------------------------------

## Próżna 12 (Neufeld house, 1910-12; F's photo F-IMG_7527): 14 m of greige plaster on the east part of the
## b1399 outline, six storeys with a flat roof, a rusticated ground floor, two rounded bay oriels
## on corbels that rise four storeys to a stone-railed balcony, a flat centre bay of paired windows (small
## pediments on the 2nd floor) and a stacked black balcony at each edge. Próżna 14 (the west part)
## stays the photo front under its netting.
func _pz_12() -> void:
	_o = Vector2(-1341.3, -258.2)
	_a = Vector2(0.922, -0.386).normalized()
	_b = Vector2(-_a.y, _a.x)
	var g := _ground_under(PackedVector2Array([_o, _w(14.0, 0.0), _w(14.0, 4.0), _w(0.0, 4.0)]))
	var wall := Color("#cdc4b1")
	var trim := Color("#e9e2d1")
	var pane := Color("#33404b")
	var iron := Color("#1e1f21")
	var gf := 4.6
	var st := 3.3
	var top := gf + 5.0 * st
	_lbox(7.0, 0.35, 7.0, 0.1, g - 0.3, g + gf, wall.darkened(0.04))
	_lbox(7.0, 0.35, 7.0, 0.1, g + gf, g + top, wall)
	_lbox(7.0, 0.5, 7.0, 0.3, g + top - 0.2, g + top + 0.35, trim)
	for k in 4:  # the ground floor's wide windows between rusticated piers
		var u := 1.75 + 3.5 * k
		_lbox(u, 0.42, 1.0, 0.04, g + 0.5, g + gf - 0.7, pane, _lit(u, 1.0))
		_lbox(u, 0.44, 1.2, 0.06, g + gf - 0.7, g + gf - 0.55, trim)
	for u: float in [2.5, 11.5]:  # the two oriels: a half-cylinder on a corbel, a rail on top
		var c := _w(u, 0.75)
		_prism(_circle(c, 2.0, 12), g + gf, g + gf + 0.45, trim, trim, M_STONE, M_STONE)
		_prism(_circle(c, 1.85, 12), g + gf + 0.45, g + gf + 4.0 * st, wall.lightened(0.04), trim, M_STONE, M_STONE)
		_prism(_circle(c, 2.1, 12), g + gf + 4.0 * st, g + gf + 4.0 * st + 0.2, trim, trim, M_STONE, M_STONE)
		for i in 4:
			var wy := g + gf + 0.9 + i * st
			_lbox(u, 2.5, 0.8, 0.05, wy, wy + 1.9, pane, _lit(u, wy))
	for i in 5:  # the centre bay's paired windows, a pediment on the 2nd floor, cartouches under them
		var wy := g + gf + 0.7 + i * st
		for u: float in [5.9, 8.1]:
			_lbox(u, 0.4, 0.45, 0.04, wy, wy + 2.0, pane, _lit(u, wy))
			_lbox(u, 0.44, 0.55, 0.06, wy - 0.15, wy - 0.05, trim)
			if i == 1:
				_lbox(u, 0.44, 0.6, 0.06, wy + 2.0, wy + 2.35, trim)
		if i > 0:
			_lbox(7.0, 0.42, 0.3, 0.04, wy - 0.7, wy - 0.3, trim)
	for i in 5:  # the stacked black iron balconies at both edges
		var by := g + gf + 0.3 + i * st
		for u: float in [0.3, 13.7]:
			_lbox(u, 0.7, 0.3, 0.6, by, by + 0.85, iron)

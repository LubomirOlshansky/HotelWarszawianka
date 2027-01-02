## The test-only functions of a debug run (TD-4 a2): the bench's frame, the soak and the passes,
## the cam, ram, water, tram, teleport and quest-quit tests, the line-up, the contact log, --clicks,
## the shots and --stops, and the --egg rigs. main.gd loads this script only when one of those test
## flags is on (`flags.wants_harness()`; never in a release build) and calls it from the same places as
## before, always behind `harness != null`. Main's own state is reached as `m.NAME`.
## Made by td4a2-codemod 3 from main.gd; `check_dev_flags.gd` (verify step `devflags`) holds the rules.
extends RefCounted

const Main := preload("res://scripts/main.gd")
const Heli := preload("res://scripts/heli.gd")
const Traffic := preload("res://scripts/traffic.gd")
const Lorries := preload("res://scripts/lorries.gd")
const Trams := preload("res://scripts/trams.gd")
const Rivals := preload("res://scripts/rivals.gd")
const StreetMeet := preload("res://scripts/street_meet.gd")
const FleetLooks := preload("res://scripts/fleet_looks.gd")
const Models := preload("res://scripts/models.gd")
const Police := preload("res://scripts/police.gd")
const BenchFolk := preload("res://scripts/bench_folk.gd")
const Access := preload("res://scripts/access.gd")
const TimeOfDay := preload("res://scripts/time_of_day.gd")
const Sfx := preload("res://scripts/sfx.gd")
const Crowds := preload("res://scripts/crowds.gd")
const Weather := preload("res://scripts/weather.gd")
const Controls := preload("res://scripts/drive_controls.gd")
const FollowCamera := preload("res://scripts/follow_camera.gd")
const StreetRecords := preload("res://scripts/street_records.gd")
const Tiers := preload("res://scripts/tiers.gd")
const Settings := preload("res://scripts/settings.gd")
const SectorStreamer := preload("res://scripts/sector_streamer.gd")
const Activity := preload("res://scripts/activity.gd")
const Jobs := preload("res://scripts/jobs.gd")
const StoryArc := preload("res://scripts/story_arc.gd")
const Tajny := preload("res://scripts/tajny_klient.gd")
const Wallet := preload("res://scripts/wallet.gd")

const LaneGraph := preload("res://scripts/lane_graph.gd")
const CityLife := preload("res://scripts/city_life.gd")
const Exposure := preload("res://scripts/street_exposure.gd")
const TrafficCensus := preload("res://scripts/traffic_census.gd")
const Pedestrians := preload("res://scripts/pedestrians.gd")
const FirstScene := preload("res://scripts/first_scene.gd")
const RouteLine := preload("res://scripts/route_line.gd")
const RouteTrack := preload("res://scripts/route_track.gd")
## Baked road coordinates (start, goal, compass headings, km/h). One continuous traversal.
const STREET_ROUTES := {
	"marszalkowska": [Vector2(-756, 713), Vector2(-1302, -757), 340.0, 331.0, 40.0],
	"hoza": [Vector2(-1303, 1087), Vector2(-105, 668), 70.0, 72.0, 34.0],
	"powisle": [Vector2(37, -1119), Vector2(595, -432), 138.0, 141.0, 24.0],
	"aleje": [Vector2(816, -108), Vector2(-3005, 1279), 250.0, 248.0, 40.0],
}
## `--street-route=district:ID` (data/districts.json) drives from one random street of the district to the next by the
## way the road arrow would show, at this pace (km/h). Legs are at least LEG metres as the crow flies, or as far
## as a small district allows. Every TRAIL s the report notes where the car was, so a moment belongs to the
## district it was seen in.
const DISTRICT := "district:"
const DISTRICT_PACE := 36.0
const DISTRICT_LEG := 450.0
const TRAIL := 1.0
const STREET_LONG_MARSZALKOWSKA := [Vector2(-358, 1707), Vector2(-1720, -1652), 342.0, 352.0, 40.0]
## Continue each rig across another neighbourhood at the end of its original leg.
const CLUB_ROUTE_END := {
	"marszalkowska": [Vector2(-1303, 1087)],
	"hoza": [Vector2(-1302, -757), Vector2(37, -1119)],
	"powisle": [Vector2(-1303, 1087)],
}
## The five-minute Hoża rig leaves its eastbound leg at the next northbound connection.
const CLUB_HOZA_TURN := Vector2(-682, 863)
const STREET_HEADLESS_SIZE := Vector2i(960, 540)

const RECORD_CAMERAS := {"tamka":"tamka_e", "marsz":"marsz_n", "swiet":"swiet_w", "aleje":"aleje_e"}

enum RecordPhase { START, WARMUP, APPROACH, DRIVE, WAIT, DONE }

var _record_at := 0.0
var _record_phase := RecordPhase.START
var _record_scan := 0.0
var _record_speed := 0.0
var _record_attempts := 0
var _record_hits: Array[String] = []
## A0 directed approach seeds and independent frontage references. Elevation is above local terrain.
## The driving reference is retained for audit. The frontage still needs phone verification.
const PLACE_MANIFEST := {
	"01": [3851, 21.0, Vector2(-1203, -93), Vector2(-1201.5, -91.3), 0.0, "centrum.json jobs.gd FIRST_DOOR_ID", "Q"],  # Pawilon Muzeum
	"02": [4919, 24.0, Vector2(-1049, -85), Vector2(-1058.9, -81.4), 0.0, "centrum.json subway entrance ref 5", "F"],  # Metro Świętokrzyska, exit 5
	"03": [1789, 27.0, Vector2(-199, 231), Vector2(-213.9, 238.5), 0.0, "centrum.json palm", "F"],  # Palma
	"04": [2856, 26.0, Vector2(-71, 624), Vector2(-89, 604), 0.0, "A0 square frontage", "Q"],  # Trzech Krzyży
	"05": [2847, 2.0, Vector2(-1384, 632), Vector2(-1391.43, 606.97), 0.0, "centralna_taxis.gd SOUTH_HEAD", "L"],  # Centralna south taxi rank
	"06": [1719, 28.0, Vector2(-1468, 354), Vector2(-1468, 367), 0.0, "centrum.json Zlote Tarasy north frontage", "L"],  # Złote Tarasy, Złota side
	"07": [34, 24.0, Vector2(-1717, 83), Vector2(-1733.6, 64.9), 0.0, "A0 Rondo ONZ island", "F"],  # Rondo ONZ
	"08": [4308, 123.0, Vector2(-1643, 543), Vector2(-1600.5, 541.5), 0.0, "skyline.gd VARSO_ROCK_AT", "F"],  # Varso
	"09": [4802, 36.0, Vector2(-472, 265), Vector2(-481, 271), 0.0, "centrum.json Cedet Bracka frontage", "Q"],  # Cedet
	"10": [2527, 89.0, Vector2(102, -903), Vector2(103.5, -918.1), 0.0, "centrum.json BUW Lipowa frontage", "F"],  # BUW, Lipowa
	"11": [2725, 13.0, Vector2(271, -832), Vector2(292.3, -847), 0.0, "centrum.json CNK road-facing approach", "G"],  # Centrum Nauki Kopernik
	"12": [1607, 87.0, Vector2(1526, -389), Vector2(1543.5, -349.8), 0.0, "real-car-bench.md Stadion approach", "G"],  # Stadion Narodowy approach
	"13": [4460, 25.0, Vector2(-876, 317), Vector2(-875.2, 317.4), 0.0, "kino_tour.json Atlantic stop", "Q"],  # Kino Atlantic tour stop
	"14": [3613, 18.0, Vector2(-1618, -1235), Vector2(-1653.5, -1212.1), 5.1, "muranow.gd KM_O and kino_tour.json forecourt stop", "Q"],  # Kino Muranów tour stop
	"15": [3119, 126.0, Vector2(-2708, 252), Vector2(-2712.5, 237.6), 0.0, "chair_lobby.gd Spire door ring", "F"],  # Plac Europejski, Łucka
	"16": [2250, 2.0, Vector2(-560, 1289), Vector2(-566, 1304), 0.0, "A0 Plac Konstytucji frontage candidate", "Q"],  # Plac Konstytucji
	"17": [4199, 13.0, Vector2(-580, 165), Vector2(-568, 166), 0.0, "A0 Pieciu Rogow plaza frontage", "F"],  # Pięciu Rogów
	"18": [5173, 38.0, Vector2(-841, -58), Vector2(-849, -53), 0.0, "centrum.json Filharmonia Jasna frontage", "F"],  # Filharmonia
	"19": [2703, 28.0, Vector2(-1457, 338), Vector2(-1461, 325), 0.0, "centrum.json Zlota 44 south frontage", "L"],  # Złota 44
	"20": [569, 47.0, Vector2(-1824, -566), Vector2(-1824, -562), 0.0, "centrum.json Hala Mirowska road frontage", "L"],  # Hala Mirowska
	"21": [569, 197.0, Vector2(-1679, -603), Vector2(-1679, -596), 0.0, "centrum.json Hala Gwardii road frontage", "Q"],  # Hala Gwardii
	"22": [3505, 56.0, Vector2(-1435, -228), Vector2(-1446, -225), 0.0, "A0 Plac Grzybowski square frontage", "S"],  # Plac Grzybowski
	"23": [2032, 32.0, Vector2(-926, -1171), Vector2(-925, -1138), 0.0, "A0 Teatr Wielki square-side frontage candidate", "F"],  # Teatr Wielki, square side
	"24": [1043, 46.0, Vector2(-365, -442), Vector2(-375.2, -424.5), 0.0, "centrum.json Staszic frontage", "G"],  # Staszic / Kopernik
	"25": [795, 246.0, Vector2(-559, -879), Vector2(-552, -889), 0.0, "centrum.json Bristol Karowa frontage", "L"],  # Bristol–Europejski
	"26": [1605, 329.0, Vector2(1337, -390), Vector2(1329, -407), 0.0, "A0 Poniatowka access approach", "S"],  # Poniatówka approach
	"27": [1839, 129.0, Vector2(-959, -1829), Vector2(-947.4, -1835.2), 0.0, "centrum.json Barbakan gate", "G"],  # Barbakan
	"28": [3014, 86.0, Vector2(-2594, -2446), Vector2(-2610, -2460), 0.0, "A0 Arkadia access approach", "L"],  # Arkadia approach
	"29": [1585, 43.0, Vector2(729, -2345), Vector2(726.196, -2378.630), 0.0, "praga2.gd T74_ORIGIN", "F"],  # Targowa 74
	"30": [4976, 35.0, Vector2(-897, 259), Vector2(-863.2, 178.7), 0.0, "centre.gd WIECHA_AT kiosk frontage", "Q"],  # Wiecha, midday
	"31": [2733, 51.0, Vector2(-2761, 452), Vector2(-2760.4, 457.8), 0.0, "centrum.json subway entrance ref 3", "F"],  # Daszyńskiego metro
	"32": [543, 0.0, Vector2(-487, -597), Vector2(-462, -642), 0.0, "old_town.gd BRAMA", "F"],  # UW gate approach
	"33": [1370, 116.0, Vector2(-743, -342), Vector2(-736, -345), 0.0, "A0 Mazowiecka frontage candidate", "Q"],  # Mazowiecka
	"34": [3820, 17.0, Vector2(-238, 200), Vector2(-245, 195), 0.0, "A0 south frontage candidate", "U"],  # Nowy Świat, south
	"35": [3089, 139.0, Vector2(536, -26), Vector2(536, -30), 0.0, "A0 viaduct frontage candidate", "U"],  # Powiśle viaduct
	"36": [3144, 92.0, Vector2(-912, -220), Vector2(-919.3, -216.9), 0.0, "storefronts.gd HYPE venue anchor", "Q"],  # Dżemini vicinity
	"37": [2847, 8.0, Vector2(-1390, 634), Vector2(-1390.9, 630.4), 0.0, "centrum.json Centralna north shelter", "B"],  # Centralna north bus row
	"38": [2721, 60.0, Vector2(-1384, 676), Vector2(-1382.2, 679.3), 0.0, "centrum.json Centralna south shelter", "B"],  # Centralna south bus row
	"39": [3268, 18.0, Vector2(-1294, 554), Vector2(-1330.11, 567.35), 0.0, "centralna_taxis.gd EAST_HEAD", "L"],  # Centralna east taxi rank
	"kiosk": [5067, 21.0, Vector2(-991, 80), Vector2(-1004.56, 85.86), 0.0, "first_scene.gd ITEMS", "control"],  # Starting kiosk
	"patelnia": [1658, 8.5, Vector2(-860, 449), Vector2(-906, 411), -4.0, "patelnia.gd BOX_FRONT and square", "control"],  # Patelnia
	"schodki": [2726, 76.0, Vector2(305, -827), Vector2(403, -824), 0.0, "places.json schodki_kopernik approach", "control"],  # Schodki
}

## Audited road approaches for two manifest seeds with no through kerb-lane link.
const PLACE_ALTERNATES := {"09": Vector2(3499, 17.5), "29": Vector2(367, 5.0)}

const PLACE_RADIUS := 18.0
const PLACE_UPSTREAM := 150.0
const PLACE_DOWNSTREAM := 90.0
const PLACE_KMH := 30.0
const PLACE_WAIT := 4.0
const PLACE_WINDOW_START := PLACE_UPSTREAM - 60.0
const PLACE_WINDOW_END := PLACE_UPSTREAM + 40.0

var _place_track: RouteTrack
var _place_row := {}
var _place_focus := Vector3.INF
var _place_forecourt := Vector3.INF
var _place_distance := 0.0
var _place_waited := 0.0
var _place_samples := 0
var _place_window_started := false
var _place_error := ""
var _place_start_config := {}
var _place_sources: Array[Node] = []

var _street: Exposure
var _street_track: RouteTrack
var _street_distance := 0.0
var _street_trail: Array = []
var _street_started := false
var _street_written := false
var _street_people_t := 0.0
var _street_config := {}
var _street_people := {"pedestrians": Vector2i.ZERO, "ordinary_walkers": Vector2i.ZERO, "crowds": Vector2i.ZERO}
var _street_people_samples := 0
var _street_walker_usec := PackedInt32Array()
var _street_road_usec := PackedInt32Array()
var _street_road_previous := 0
var _street_max_consequential := 0
var _street_walker_neighbours := PackedFloat32Array()
var _street_pavements := [Vector3i.ZERO, Vector3i.ZERO]
var _fleet: Array[Dictionary] = []
var _fleet_origin := Transform3D.IDENTITY
var _fleet_halos: Police
var _fleet_elapsed := 0.0
var _street_pack_usec := PackedInt32Array()
var _street_pack_last := 0
var _street_draws := PackedInt32Array()
var _traffic_census: TrafficCensus
## --lorry-here: how near (m) the lorry is put, and its watch.
const LORRY_NEAR := Vector2(12.0, 26.0)
var _lorry_spots: Array = []
var _lorry_time := 0.0
var _lorry_seen := 0.0
var _lorry_next := 1.0
var _lorry_log := 10.0
var _lorry_count := 0
var _lamp_cars: Array[Traffic.Driver] = []
var _lamp_time := 0.0

const LAMP_DIRECTIONS := [Traffic.Indicator.LEFT, Traffic.Indicator.RIGHT, Traffic.Indicator.HAZARDS]

## The game (main.gd).
var m: Main:
	set(game):
		m = game
		if (m.flags.street_report or m.flags.traffic_census or m.flags.view_bench != "") and m.flags.street_seed >= 0:
			seed(m.flags.street_seed)
		if m.flags.view_bench != "" and STREET_ROUTES.has(m.flags.street_route):
			if DisplayServer.get_name() == "headless":
				m.get_window().size = Vector2i(2400, 1080)
			var start := _street_route_spec()
			var point: Vector2 = start[0]
			m.start_at = Vector3(point.x, 0.0, point.y)
			m.start_heading = float(start[2])
		if m.flags.street_report:
			_street = Exposure.new()
			_street.run_seed = m.flags.street_seed
			_street.place_mode = not m.flags.place_pass.is_empty()
			_street.place_seed = m.flags.place_seed
			Exposure.active = _street
			if _street.run_seed >= 0:
				seed(_street.run_seed)
			if _street.place_mode and DisplayServer.get_name() == "headless":
				m.get_window().size = STREET_HEADLESS_SIZE
			if _street_district() != "" and DisplayServer.get_name() == "headless":
				m.get_window().size = STREET_HEADLESS_SIZE
			if not _street.place_mode and STREET_ROUTES.has(m.flags.street_route):
				if DisplayServer.get_name() == "headless":
					# The headless display ignores the engine's --resolution flag.
					m.get_window().size = STREET_HEADLESS_SIZE
				var row := _street_route_spec()
				var at: Vector2 = row[0]
				m.start_at = Vector3(at.x, 0.0, at.y)
				m.start_heading = float(row[2])
			m.tree_exiting.connect(_street_finish)
		if m.flags.traffic_census:
			m.tree_exiting.connect(_traffic_census_finish)

## The result is out (on iOS the app doesn't stop at once after quit()).
var _bench_done := false
var _game_loop_usec := PackedFloat32Array()
## --hud-load: when the next lines are due (ms), and the measured frames that had each of them up.
var _hud_load_at := 0
var _hud_load_toast_at := 0
var _hud_load_text := "Zamówienie jedzie, sos w prawo"
var _hud_load_frames := {"message": 0, "one bubble": 0, "two bubbles": 0}
var _spot_i := 0
var _furniture_halo_material: ShaderMaterial
## --push-parked: the shot's push was made (once); --smash-fence: the smashes made so far.
var _push_parked_done := false
## --pin: the target was put (once).
var _pin_done := false
var _smash_done := 0
var _sweep_i := 0
var _rig_path := PackedVector2Array()
var _rig_s := 0.0
var _contact_names := PackedStringArray()
var _meters := {"Master": 0.0, "Music": 0.0, "SFX": 0.0, "Ambience": 0.0}
var _meter_top := {"Master": -200.0, "Music": -200.0, "SFX": -200.0, "Ambience": -200.0}
var _ram_driver: RefCounted
var _ram_t := 0.0
var _ram_hit := -1.0
var _ram_unsticks := 0
var _ram_dir := Vector3.ZERO
var _tram_watch_at := Vector2.INF
var _cam_t := 0.0
var _cam_phase := 0
var _cam_phase_t := 0.0
var _cam_aim := 0.0
var _cam_last_yaw := INF
var _cam_turn_max := 0.0
var _stop_at := 0
var _stop_busy := false
## --spots: the frame the current spot's shot frames count from.
var _spot_base := 0
var _soak_t := 0.0
## The loading fix: the frames with a proxy in the view since the last look or jump (printed at
## each: the one before's share).
var _pass_missing := 0


## --egg: the vehicle at the egg, for its kind of trigger; a motion trigger gets a path the rig
## drives at its pace (the 2 Hz checks judge it as they would a player).
func _egg_place() -> void:
	var t: Dictionary = m._egg["trigger"]
	var kind := str(t.get("kind", ""))
	var id := str(m._egg["id"])
	var e: Dictionary = m.egg_book.eggs[m.egg_book.by_id[id]] if m.egg_book != null and m.egg_book.by_id.has(id) else m._egg
	m._egg = e
	var at: Vector2 = e.get("at", Vector2.INF)
	if e.has("waits"):
		print("egg: --egg=%s waits for %s: its card is in the notebook, nothing finds it yet" % [id,
				m.egg_book.waits.get(str(e["waits"]), e["waits"])])
		m._rig_t = -1.0
		return
	match kind:
		"stop", "pass", "lap", "legacy":
			# A legacy egg (eggs.gd) fires within 26-30 m of its spot: a lane within 18 m of it, else
			# 12 m off it (the palm's island, the crowd).
			var off := Vector2.ZERO
			if kind == "legacy" and m.eggs != null and m.eggs.spots.has(id):
				var v: Vector3 = m.eggs.spots[id]
				at = Vector2(v.x, v.z)
				off = Vector2(12.0, 0.0)
			var reach := 18.0 if kind == "legacy" else float(t.get("within", 30.0)) * 0.8
			if kind == "lap":
				var r: Array = t["r"]
				var mid := (float(r[0]) + float(r[1])) * 0.5
				_rig_path = PackedVector2Array()
				for k in 73:
					var a := TAU * k / 72.0
					_rig_path.append(at + Vector2(cos(a), sin(a)) * mid)
				m._put_car_near(_rig_path[0], 1.0)
			else:
				m._put_car_near(at, reach)
				if Vector2(m.car.global_position.x, m.car.global_position.z).distance_to(at) > reach:
					m._put_car_near(at + off, 0.0)
				# A place on a bridge (E09): the lane on the deck, whatever the ground under it.
				var deck := _egg_deck(at, reach)
				if not deck.is_empty() and m.map.in_water(m.car.global_position.x, m.car.global_position.z, m.car.global_position.y):
					m.car.global_position = deck[0]
					m.car.rotation.y = deck[1]
					m.car.reset_physics_interpolation()
		"street":
			_rig_path = _street_path(e.get("pieces", PackedVector2Array()))
			if _rig_path.size() > 1:
				m._put_car_near(_rig_path[0], 1.0)
		"hover", "land", "between", "circle":
			if kind == "between" and e.has("a"):
				at = (e["a"] as Vector2).lerp(e["b"], 0.5)
			var h := float(t.get("min_alt", 0.0)) + 12.0
			if kind == "circle":
				var r2: Array = t["r"]
				_rig_path = PackedVector2Array()
				var mid2 := (float(r2[0]) + float(r2[1])) * 0.5
				for k in 73:
					var a2 := TAU * k / 72.0
					_rig_path.append(at + Vector2(cos(a2), sin(a2)) * mid2)
				at = _rig_path[0]
				h = 70.0
			m._put_car_near(at, 40.0)
			m._take_off(h)
			var g: float = m.map.ground_height(at.x, at.y)
			if kind == "land":
				g = m.map.top_height(at.x, at.y, Heli.RADIUS)
				h = 6.0
			m.heli.place(Vector3(at.x, g + h, at.y), m.heli.rotation.y, h if kind != "land" else g + h - m.map.ground_height(at.x, at.y))
			m._cut_camera()
		"tape":
			pass  # _start_moment plays the tape (_egg_moment set --tape)
		"event":
			# The garage loop: E01 at a club's door (crowds.gd fires it): the car at the door.
			if t.has("door") and m.crowds != null and m.crowds.by_id.has(str(t["door"])):
				var site: Dictionary = m.crowds.sites[m.crowds.by_id[str(t["door"])]]
				var door: Vector2 = site["door"]
				m._put_car_near(door, Crowds.CAR_NEAR - 1.0)
				at = door
	# The start point (the place's hint) may have been in the river (E09): no tow once the car
	# stands on dry land or a deck.
	var cp := m.car.global_position
	if not m.flying and m.car.in_water and not m.map.in_water(cp.x, cp.z, cp.y):
		m.car.leave_water()
	_rig_s = 0.0
	m._rig_t = 0.0
	print("egg: --egg=%s %s at %.0f, %.0f (%s)" % [id, kind, at.x, at.y, m.egg_book.describe_state(m._egg_state())])


## --egg: the lane nearest `at` within `reach` m on any level (a bridge's deck over the river),
## not in the water: [position, yaw], or [] if none.
func _egg_deck(at: Vector2, reach: float) -> Array:
	if m.graph == null:
		return []
	var hit := m.graph.snap(at, reach, Vector2.ZERO)
	if hit.is_empty():
		return []
	var e: int = hit[0]
	var lane_s: float = hit[2]
	var h := m.graph.height(e, lane_s)
	var q := m.graph.point_at(e, lane_s, m.graph.lane_offset(e, hit[1]))
	if m.map.in_water(q.x, q.y, h):
		return []
	var d := m.graph.direction(e, lane_s)
	return [Vector3(q.x, h, q.y), atan2(-d.x, -d.y)]


## The named street's pieces in order along it (from one end to the other).
func _street_path(pieces: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	if pieces.size() < 2:
		return out
	# The two pieces furthest apart are the ends; the rest by their distance along that line.
	var a := pieces[0]
	var b := pieces[1]
	var far := -1.0
	for p in pieces:
		for q in pieces:
			var d := p.distance_squared_to(q)
			if d > far:
				far = d
				a = p
				b = q
	var dir := (b - a).normalized()
	var order: Array = []
	for p in pieces:
		order.append([(p - a).dot(dir), p])
	order.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for o: Array in order:
		out.append(o[1])
	return out


## The --egg rig, each frame: a lap or a street driven at 90 % of its speed limit, the
## helicopter round its circle, sinking onto its roof, or holding still.
func _egg_rig(dt: float) -> void:
	m._rig_t += dt
	var t: Dictionary = m._egg["trigger"]
	var kind := str(t.get("kind", ""))
	if m.egg_book != null and m.egg_book.is_found(str(m._egg["id"])):
		if m._rig_t < 1e6:
			print("egg: --egg=%s found %.1f s after the start" % [m._egg["id"], m._rig_t])
			m._rig_t = 1e7
		if kind in ["lap", "street", "circle"]:
			m.car.vel = Vector3.ZERO
		return
	if m.flags.egg_log and int(m._rig_t / 10.0) != int((m._rig_t - dt) / 10.0):
		print("egg: --egg=%s not yet after %.0f s (%s)" % [m._egg["id"], m._rig_t, m.egg_book.describe_state(m._egg_state())])
	match kind:
		"lap", "street", "circle":
			if _rig_path.size() < 2:
				return
			var speed := float(t.get("max_kmh", 72.0)) * 0.9 / 3.6
			_rig_s += speed * dt
			var i := 0
			var left := _rig_s
			while i < _rig_path.size() - 1 and left > _rig_path[i].distance_to(_rig_path[i + 1]):
				left -= _rig_path[i].distance_to(_rig_path[i + 1])
				i += 1
			if i >= _rig_path.size() - 1:
				_rig_s = 0.0
				i = 0
				left = 0.0
			var a := _rig_path[i]
			var b := _rig_path[i + 1]
			var dir := (b - a).normalized()
			var p := a + dir * left
			var v := Vector3(dir.x, 0.0, dir.y) * speed
			if kind == "circle":
				m.heli.global_position = Vector3(p.x, m.heli.global_position.y, p.y)
				m.heli.vel = v
			else:
				_place_rig_car(p, dir, speed, m.map.ground_height(p.x, p.y) + 0.05)
		"land":
			m.heli.climb = -1.0
		"hover", "between":
			m.heli.input_dir = Vector3.ZERO
		_:
			m.car.vel = Vector3.ZERO



## The car route rig used by --egg and --street-route.
func _place_rig_car(at: Vector2, dir: Vector2, speed: float, height: float) -> void:
	m.car.global_position = Vector3(at.x, height, at.y)
	m.car.rotation.y = atan2(-dir.x, -dir.y)
	m.car.vel = Vector3(dir.x, 0.0, dir.y) * speed


func _frame(dt: float) -> void:
	if m.flags.fleet != "":
		_fleet_frame(dt)
	if m.title != null:
		return
	if m.flags.view_bench != "":
		_view_frame(dt)
		return
	if m.flags.traffic_census and m.traffic != null:
		if _traffic_census == null:
			_traffic_census = TrafficCensus.new(m.traffic, m.walkers, m.trams)
			_traffic_census.window_ready.connect(_traffic_census_row)
			m.traffic.census_lane_change = _traffic_census.lane_changed
			m.traffic.census_reservation = _traffic_census.reservation_accepted
			m.traffic.census_move_start = _traffic_census.move_started
			m.traffic.census_move_step = _traffic_census.move_step
			m.traffic.census_move_completed = _traffic_census.move_completed
			m.traffic.census_scene_release = _traffic_census.scene_release
			m.traffic.census_scene_glance = _traffic_census.scene_glance
			m.traffic.census_overtake = _traffic_census.overtake_event
			m.traffic.census_overtake_look = _traffic_census.overtake_look
			m.traffic.census_overtake_admission = _traffic_census.overtake_admission
			m.traffic.census_overtake_road = _traffic_census.overtake_road
			m.traffic.census_overtake_sweep = _traffic_census.overtake_sweep
			m.traffic.census_overtake_brake = _traffic_census.overtake_brake
			m.traffic.census_brake = _traffic_census.brake
			if m.trams != null:
				m.trams.census_road_holds = true
			if m.sfx != null:
				m.sfx.census_horn = _traffic_census.horn
		else:
			_traffic_census.advance(dt)
	if m.flags.street_report and not _street_written:
		if _street.place_mode:
			_place_frame(dt)
		else:
			_street_frame(dt)
	if m.flags.traffic_lamps != "" and _lamp_cars.size() == 5:
		_traffic_lamps_frame(dt)
	if m.flags.lorry_here and m.traffic != null:
		_lorry_here_frame(dt)
	if m.flags.record_drive != "" and _record_phase != RecordPhase.DONE:
		_record_drive(dt)


func _record_drive(dt: float) -> void:
	var roads: Node = m.street_records
	var camera: Dictionary = {} if roads == null else roads.cameras.get(RECORD_CAMERAS[m.flags.record_drive], {})
	if camera.is_empty():
		_record_finish("camera unavailable")
		return
	var e: int = camera.edge
	var start: float = m.graph.e_s0[e]
	var finish: float = m.graph.e_s1[e]
	var pos: Vector3 = m.car.global_position
	var p := Vector2(pos.x, pos.z)
	var s: float = m.graph.project(e, p)
	_record_at += dt
	match _record_phase:
		RecordPhase.START:
			if not m.activities.opening_settled() or m.first10.guide_on() or m.first10.guided():
				_record_finish("admission blocked")
				return
			roads.exposure.connect(_record_event)
			m.hud.messages.caption_displayed.connect(_record_caption)
			_record_spawn(e, start + 3.0)
			_record_phase = RecordPhase.WARMUP
		RecordPhase.WARMUP:
			# Let the normal moving-play and offer clocks run before measuring the pass.
			if roads._can_show():
				_record_phase = RecordPhase.APPROACH
				_record_at = 0.0
			elif _record_at > 95.0:
				_record_finish("admission blocked")
			else:
				_record_follow(e, s, minf(1.6, maxf(0.0, float(camera.s) - 17.0 - s)), dt)
		RecordPhase.APPROACH:
			if not roads._can_show():
				if _record_at > 35.0:
					_record_finish("admission blocked")
				return
			_record_attempts += 1
			_record_hits.clear()
			_record_spawn(e, start - 5.0)
			_record_phase = RecordPhase.DRIVE
			_record_at = 0.0
		RecordPhase.DRIVE:
			var exit: float = StreetRecords.Rules.signed_distance(m.graph, e, finish, p)
			if exit > 3.5 and s >= finish - 2.0:
				_record_phase = RecordPhase.WAIT
				_record_at = 0.0
				return
			if _record_at > 75.0 or not roads._clean():
				_record_retry("person reaction" if not roads._clean() else "drive timed out")
				return
			var cruise := 9.0 if s > float(camera.s) + 3.0 else 13.0
			_record_follow(e, s, cruise, dt)
		RecordPhase.WAIT:
			_record_follow(e, s, 0.0, dt)
			if _record_hits.has("street") and _record_hits.has("radar") and _record_at >= 3.0:
				_record_finish("finished")
			elif _record_at >= 5.0:
				_record_retry("crossing suppressed or incomplete")


## Only setup restarts the car. During a pass it uses the ordinary steering, pedals and collisions.
func _record_spawn(e: int, s: float) -> void:
	var d: Vector2 = m.graph.direction(e, s)
	var at: Vector2 = m.graph.point_at(e, s, _record_offset(e))
	var y: float = m.map.drive_height(at.x, at.y, m.graph.height(e, s))
	m.car.relocate(Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(at.x, y, at.y)))
	m._cut_camera()
	_record_scan = 0.0


func _record_offset(e: int) -> float:
	return m.graph.lane_offset(e, 0)


func _record_follow(e: int, s: float, cruise: float, dt: float) -> void:
	var car: Main.Car = m.car
	var p := Vector2(car.global_position.x, car.global_position.z)
	var speed := maxf(0.0, car.forward_speed)
	_record_scan -= dt
	if _record_scan <= 0.0:
		_record_scan = 0.1
		_record_speed = _record_safe_speed(e, s, p, car.global_position.y, speed, cruise)
	var aim_s := s + 5.0 + speed * 0.45
	var d: Vector2 = m.graph.direction(e, aim_s)
	var aim: Vector2 = m.graph.point_at(e, aim_s, _record_offset(e))
	aim += d * maxf(0.0, aim_s - m.graph.e_len[e])
	var delta := (aim - p).normalized()
	var wanted := minf(cruise, _record_speed)
	car.target_dir = Vector3(delta.x, 0.0, delta.y) if wanted > 0.0 else Vector3.ZERO
	car.braking = speed > maxf(0.7, wanted + 1.0)
	car.throttle = wanted / car.top_speed() if not car.braking else 0.0


func _record_safe_speed(e: int, s: float, p: Vector2, y: float, speed: float, cruise: float) -> float:
	var wanted := cruise
	var d: Vector2 = m.graph.direction(e, s)
	var stops: PackedFloat32Array = m.graph.e_stops[e]
	for i in range(0, stops.size(), 3):
		var gap := stops[i] - s - 2.6
		if gap >= -0.5 and m.graph.light(int(stops[i + 1]), int(stops[i + 2])) != Traffic.LaneGraph.GREEN:
			wanted = minf(wanted, sqrt(6.0 * maxf(0.0, gap)))
	if m.traffic != null:
		for other in m.traffic.drivers():
			if not other.ghost:
				var v := Vector2(-sin(other.yaw), -cos(other.yaw)) * other.v
				wanted = _record_yield(p, y, d, other.pos, v, speed, wanted, 2.2, 7.0)
	if m.life != null:
		for group: Array in [m.life._pedziks, m.life._kerbers, m.life._scoots, m.life._mob, m.life._riders, m.life._dogs, m.life._runners]:
			for person in group:
				var v: Vector2 = person.udir * person.dir * person.v
				wanted = _record_yield(p, y, d, person.p3, v, speed, wanted, 4.3, 6.5)
	if m.walkers != null:
		for i in m.walkers._alive.size():
			if m.walkers._alive[i] != 0:
				wanted = _record_yield(p, y, d, m.walkers._pos[i], Vector2.ZERO, speed, wanted, 1.5, 5.0)
	return wanted


func _record_yield(p: Vector2, y: float, d: Vector2, at: Vector3, v: Vector2,
		speed: float, wanted: float, clearance: float, headway: float) -> float:
	var rel := Vector2(at.x, at.z) - p
	var along := rel.dot(d)
	if along < -1.0 or along > 40.0 or absf(at.y - y) > 1.5:
		return wanted
	var side := Vector2(-d.y, d.x)
	var lat := rel.dot(side)
	var later := lat + v.dot(side) * minf(2.0, maxf(0.0, along) / maxf(speed, 3.0))
	if signf(lat) == signf(later) and minf(absf(lat), absf(later)) > clearance:
		return wanted
	var lead := maxf(0.0, v.dot(d))
	return minf(wanted, lead + sqrt(5.0 * maxf(0.0, along - headway - speed * 0.6)))


func _record_retry(why: String) -> void:
	if _record_attempts >= 4:
		_record_finish(why)
		return
	print("record drive: retry after ", why)
	_record_phase = RecordPhase.APPROACH
	_record_at = 0.0


func _record_event(stage: String, row: Dictionary) -> void:
	if _record_phase not in [RecordPhase.DRIVE, RecordPhase.WAIT]:
		return
	if stage == "completed":
		_record_hits.append(row.kind)
		print("record drive: ", JSON.stringify(row))
	elif stage == "shown":
		print("record drive: feedback shown")


func _record_caption(item: Dictionary) -> void:
	if item.id == StreetRecords.RECEIPT_ID:
		print("record drive: caption ", item.text_en)


func _record_finish(why: String) -> void:
	_record_phase = RecordPhase.DONE
	m.play_stats.pause()
	print("record drive: %s %s (%d completions)" % [m.flags.record_drive, why, _record_hits.size()])
	m.get_tree().quit(0 if why == "finished" else 1)



## --lorry-here: a lorry on the nearest lorry road, LORRY_NEAR m from the player's car, driving on with the
## traffic; the next one when it has left. The log says how long one was in the view, so a speed test shows
## that it had one ("lorry here: in view 57 of 60 s").
func _lorry_here_frame(dt: float) -> void:
	var traffic: Traffic = m.traffic
	var at := Vector2(m.car.global_position.x, m.car.global_position.z)
	var seen := false
	for d in traffic.drivers():
		if d.lorry and d.visible and Vector2(d.pos.x, d.pos.z).distance_to(at) < LORRY_NEAR.y:
			seen = true
	_lorry_time += dt
	if seen:
		_lorry_seen += dt
	elif _lorry_time >= _lorry_next:
		_lorry_next = _lorry_time + 0.5
		_put_lorry(traffic, at)
	if _lorry_time >= _lorry_log:
		_lorry_log += 10.0
		print("lorry here: in view %.0f of %.0f s, %d out" % [_lorry_seen, _lorry_time, traffic.lorries.out])


func _put_lorry(traffic: Traffic, at: Vector2) -> void:
	var g: LaneGraph = m.graph
	if _lorry_spots.is_empty():
		for e in g.e_a.size():
			var s: float = g.e_s0[e] + Lorries.LENGTH * 0.5
			while traffic.lorries.roads[e] != 0 and s < g.e_s1[e] - Lorries.LENGTH * 0.5:
				for lane in g.e_lanes[e]:
					var away := g.point_at(e, s, g.lane_offset(e, lane)).distance_to(at)
					if away > LORRY_NEAR.x and away < LORRY_NEAR.y and g.lane_available_for(e, lane, 0):
						_lorry_spots.append([away, e, lane, s])
				s += 4.0
		_lorry_spots.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		if _lorry_spots.is_empty():
			push_error("lorry here: no lorry road within %.0f m" % LORRY_NEAR.y)
			_lorry_next = INF
			return
	var spot: Array = _lorry_spots[0]
	var p := g.point_at(spot[1], spot[3], g.lane_offset(spot[1], spot[2]))
	for d in traffic.drivers():
		if not d.persistent and Vector2(d.pos.x, d.pos.z).distance_to(p) < Lorries.LENGTH:
			traffic._release(d)
	traffic.add_lorry(spot[1], spot[2], spot[3], _lorry_count % 7, 11 + 29 * _lorry_count)
	_lorry_count += 1


func _traffic_census_row(row: Dictionary) -> void:
	row["route"] = m.flags.street_route
	row["seed"] = m.flags.street_seed
	print("traffic census: " + JSON.stringify(row))


func _traffic_census_finish() -> void:
	if _traffic_census == null:
		return
	_traffic_census.finish()


## Vary the ambient population across explicit route seeds. Keep the original
## seed-17 traffic sequence so old runs on that seed remain comparable.
func seed_street_traffic(traffic: Traffic) -> void:
	if (m.flags.street_report or m.flags.view_bench != "") and m.flags.street_route != "" and m.flags.street_seed >= 0:
		var offset := m.flags.street_seed - 17
		traffic._rng.seed += offset
		traffic._manner_rng.seed += offset


enum OpeningLeg { CONTROLS, PICKUP, DELIVERY, ROAD, DONE }
## After "Just drive" the drive is the player's: he rings once, in this window (s) after the choice (tajny_klient.gd `drive_picked`).
const OPENING_RING_FROM := 30.0
const OPENING_RING_LIMIT := 120.0
## A street end far enough from the door for that whole window at road speed.
const OPENING_ROAD_TO := Vector2(37, -1119)
const OPENING_ROAD_SPEED := 52.0 / 3.6

var _opening_leg := OpeningLeg.CONTROLS
var _opening_track: RouteTrack
var _opening_distance := 0.0
var _opening_stand := Vector3.INF
var _opening_zl := 0
var _opening_receipt_at := INF
var _opening_door_edge := -1
var _opening_door_s := 0.0


## Drive the production opening through its HUD buttons and job triggers. The rig supplies only
## the player's car state, before main samples speed, and leaves traffic and crowds running.
func _opening_drive_frame(dt: float) -> void:
	if _opening_leg == OpeningLeg.DONE:
		return
	if m.first10.t > 100.0 and _opening_receipt_at == INF:
		_opening_fail("timed out in " + OpeningLeg.keys()[_opening_leg].to_lower())
		return
	match _opening_leg:
		OpeningLeg.CONTROLS:
			if not m._guided_start or not m.first10.first_win or m.first10.phase != "controls" \
					or not m.hud.card_is(m.first10):
				_opening_fail("production controls card or guided spawn missing")
				return
			if not m.hud._card_actionable():
				return
			_opening_stand = m.jobs.stand_ring(m.jobs.pinned)
			if not _opening_stand.is_finite() or m.jobs.pinned != m.jobs.first_stand():
				_opening_fail("first pickup was not pinned")
				return
			_opening_zl = m.wallet.zl
			m.jobs.first_receipt_changed.connect(_opening_receipt_changed)
			m.hud.press_card(0)
			if m.first10.phase != "drive":
				_opening_fail("GO did not start the lesson")
				return
			m.car.collision_mask = 0
			m.car.collision_layer = 0
			m.car.set_physics_process(false)
			_opening_leg = OpeningLeg.PICKUP
		OpeningLeg.PICKUP:
			if m.jobs.stage == Jobs.Stage.DELIVER:
				if not m.jobs.first_on() or m.first10.phase != "deliver" or not _opening_delivery_track():
					_opening_fail("pinned pickup did not produce the guided door route")
					return
				_opening_leg = OpeningLeg.DELIVERY
			else:
				var p := m.car.global_position
				var dir := Vector2(_opening_stand.x - p.x, _opening_stand.z - p.z).normalized()
				var next := p.move_toward(_opening_stand, 5.0 * dt)
				_opening_place(Vector2(next.x, next.z), dir, 5.0 if next != _opening_stand else 0.0, next.y)
		OpeningLeg.DELIVERY:
			if m.jobs.stage != Jobs.Stage.RESULT:
				_opening_follow(dt, 9.0)
				return
			if not m.hud.card_is(m.jobs) or not m.jobs._first_receipt_open or m.wallet.zl <= _opening_zl \
					or int(m.wallet.intro.get(Wallet.FIRST_WIN_KEY, 0)) != Wallet.FIRST_WIN_PAID \
					or not m.wallet.keep.has(Tajny.WIN_CALL_KEY):
				_opening_fail("payment, first win, or pending invitation missing from receipt")
				return
			if not m.jobs._opening.is_empty() or not m.first10._delivery_pending():
				_opening_fail("the paid receipt should lead to the saved delivery choice")
				return
			if not _opening_road_track():
				_opening_fail("no road route out of the delivery")
				return
			_opening_leg = OpeningLeg.ROAD
		OpeningLeg.ROAD:
			_opening_road_frame(dt)


## Leave the receipt alone, dismiss the full-screen choice, then check the normal ring on the road.
func _opening_receipt_changed(open: bool) -> void:
	if not open:
		_opening_dismiss_choice.call_deferred()


func _opening_dismiss_choice() -> void:
	var screen: Control = m.first10._delivery_screen
	if screen == null or not screen.is_visible_in_tree() or not m.get_tree().paused:
		_opening_fail("the full-screen delivery choice did not follow the receipt")
		return
	# A player's press counts only after the screen's quiet second (delivery_choice.gd GRACE).
	await m.get_tree().create_timer(float(screen.GRACE) + 0.5, true).timeout
	screen.buttons[2].pressed.emit()
	if m.first10._delivery_pending() or m.get_tree().paused:
		_opening_fail("dismissal did not save the choice and return control")
		return
	_opening_receipt_at = m.first10.t


## Follow the route Jobs already planned, including the last few metres to its stop ring.
func _opening_delivery_track() -> bool:
	var line: RouteLine = m.jobs._route
	var door := m.jobs.stop_spot()
	if line.points.size() < 2 or line.points[-1] != Vector2(door.x, door.z):
		return false
	_opening_track = RouteTrack.new(m.graph)
	_opening_track.set_route(line.points, line.ids)
	_opening_door_edge = int(m.jobs._order["edge"])
	_opening_door_s = float(m.jobs._order["s"])
	return true


## Leave the door along the directed road network, with enough road for the whole ring window.
func _opening_road_track() -> bool:
	var to := m.graph.snap(OPENING_ROAD_TO, 30.0, Vector2.ZERO, true, true, true)
	if to.is_empty():
		return false
	var line := RouteLine.new(m.graph)
	line.to_lane(int(to[0]), float(to[2]))
	var points := PackedVector2Array()
	var edges := PackedInt32Array()
	if not line.walk(_opening_door_edge, _opening_door_s, points, edges):
		return false
	for i in points.size():
		var e := edges[i]
		points[i] = m.graph.point_at(e, m.graph.project(e, points[i]), m.graph.lane_offset(e, m.graph.e_lanes[e] - 1))
	_opening_track.set_route(points, edges)
	_opening_distance = 0.0
	return _opening_track.total() > OPENING_ROAD_SPEED * OPENING_RING_LIMIT + Jobs.RESULT_OFF


func _opening_follow(dt: float, speed: float) -> void:
	var track := _opening_track
	_opening_distance = minf(track.total(), _opening_distance + speed * dt)
	var at := track.point_along(_opening_distance)
	var dir := (track.point_along(_opening_distance + 1.0) - track.point_along(_opening_distance - 1.0)).normalized()
	var i := clampi(track.cum.bsearch(_opening_distance), 0, track.ids.size() - 1)
	var e := track.ids[i]
	var height: float = m.graph.height(e, m.graph.project(e, at)) + 0.05 if e >= 0 else m.map.ground_height(at.x, at.y)
	_opening_place(at, dir, speed if _opening_distance < track.total() else 0.0, height)


func _opening_place(at: Vector2, dir: Vector2, speed: float, height: float) -> void:
	_place_rig_car(at, dir, speed, height)
	m.car.forward_speed = speed
	m.car.reset_physics_interpolation()


## The player who drives off without answering the receipt: it closes behind the car, "Just drive"
## leaves the road quiet for a while, and then he rings once, at road speed. The receipt's own two buttons are check_tajny's.
func _opening_road_frame(dt: float) -> void:
	if _opening_receipt_at == INF:
		_opening_follow(dt, OPENING_ROAD_SPEED)
		return
	var elapsed := m.first10.t - _opening_receipt_at
	if elapsed > OPENING_RING_LIMIT:
		_opening_fail("no visible owned Kebabulo ring with saved presentation within %.0f s of \"Just drive\"" % OPENING_RING_LIMIT)
		return
	if elapsed < OPENING_RING_FROM and m.tajny.phase == Activity.Phase.RING:
		_opening_fail("he rings %.1f s after \"Just drive\": the drive was the player's" % elapsed)
		return
	if m.tajny.phase == Activity.Phase.RING and m.hud.card_is(m.tajny) and m.hud.call_visible() \
			and StoryArc.presented(m.wallet.intro, StoryArc.TAJNY_KEY) and not m.wallet.keep.has(Tajny.WIN_CALL_KEY) \
			and m.hud._call_t > m.hud.INVITE_GRACE:  # a press in the first instant counts for nothing
		if m.hud._kmh < 50:
			_opening_fail("ring presented below a HUD speed of 50 km/h")
			return
		m.hud.press_card(0)
		if m.tajny.phase != Activity.Phase.RUN:
			_opening_fail("the visible Kebabulo ring could not be answered")
			return
		_opening_leg = OpeningLeg.DONE
		print("opening-drive: OK ring %.1f s after receipt" % elapsed)
		m.get_tree().quit()
		return
	_opening_follow(dt, OPENING_ROAD_SPEED)


func _opening_fail(reason: String) -> void:
	_opening_leg = OpeningLeg.DONE
	print("opening-drive: FAIL " + reason)
	m.get_tree().quit(1)


## Keep the census (fixed clock, exposure sampling) out of the moving bench.
## A switch gets its own eight frames before the route, including the first draw.
const GARAGE_SWAP := -1
var _switches: Array[int] = []
var _switch_left := 0
var _switch_travel := 0
var _switch_wait := 0
var _switch_forced := 0
var _switch_ms := 0.0
var _switch_at := 0
var _switch_pipes := PackedInt32Array()
var _before_at := 0
var _before_forced := 0
var _before_pipes := PackedInt32Array()
var _live_cut := {}
var _live_camera := ""
var _live_owner := ""
var _view_start := {}
var _view_previous := Vector3.ZERO
var _view_seconds := 0.0
var _view_other := 0
var _view_pipes := PackedInt32Array()


func _pipe_growth(before: PackedInt32Array, after := LoadYield.pipeline_counts()) -> Dictionary:
	var growth := {}
	for i in before.size():
		growth[LoadYield.PIPE_NAMES[i]] = after[i] - before[i]
	return growth


func _view_config() -> Dictionary:
	return {"request": m.flags.view_bench, "route": m.flags.street_route, "seed": m.flags.street_seed,
			"camera": m._camera_name, "owner": m._camera_source, "mode": m.settings.camera_view, "car": m.car.model,
			"lean": m.eyes.lean_active(), "prepared": m.eyes._prepared.size(), "cap": m._cap,
			"governor": m.governor.state(), "held": m.governor.held, "choice": m.quality_choice,
			"tier": Tiers.BLOCKS_NAME if Tiers.blocks else Tiers.NAMES[m.quality], "style": m.style_index,
			"gfx": Tiers.overrides.duplicate(),
			"output": str(m.get_window().size), "internal": str(m.sv.size), "scale": m.view.stretch_shrink,
			"weather": Weather.NAMES[m.weather.state], "wet": m.weather.shader_wetness,
			"time": TimeOfDay.NAMES[m.tod.mode], "physics": m.car.is_physics_processing(),
			"mask": m.car.collision_mask, "prebuilt": m.streamer != null and m.streamer.prebuilt,
			"traffic": m.traffic_level, "density": m.traffic.density, "bikes": m.traffic.bike_share,
			"events": m.flags._crash_auto, "renderer": RenderingServer.get_current_rendering_method(),
			"sector_meshes": not street_geometry_only(), "headless": DisplayServer.get_name() == "headless"}


## Live switches are discovered at frame end, after camera, streaming and
## shader work. Retain the start of that same frame as their baseline.
func _before_camera() -> void:
	if m.flags.view_bench != "live" or not _street_started:
		return
	_before_at = Time.get_ticks_usec()
	_before_forced = m.streamer.forced if m.streamer != null else 0
	_before_pipes = LoadYield.pipeline_counts()


func _watch_switch(live := false) -> void:
	_switch_left = 8
	_switch_travel = 0
	_switch_wait = 0
	_switch_ms = 0.0
	if live:
		_switch_at = _before_at
		_switch_forced = _before_forced
		_switch_pipes = _before_pipes
	else:
		_switch_at = Time.get_ticks_usec()
		_switch_forced = m.streamer.forced if m.streamer != null else 0
		_switch_pipes = LoadYield.pipeline_counts()


## Finish the previous cut at the start of this frame if the camera
## changes again within eight frames (a short tunnel at low FPS).
func _live_switch() -> void:
	var changed := _live_camera != m._camera_name or _live_owner != m._camera_source
	if _switch_left > 0:
		_switch_ms = maxf(_switch_ms, (_before_at - _switch_at) * 0.001)
		_switch_at = _before_at
		_switch_left -= 1
		if changed or _switch_left == 0:
			print("view switch ", JSON.stringify({"config": _live_cut, "worst_ms": _switch_ms,
					"frames": 8 - _switch_left, "forced": _before_forced - _switch_forced,
					"pipelines": _pipe_growth(_switch_pipes, _before_pipes)}))
	if changed:
		if _live_camera != "":
			_watch_switch(true)
			_live_cut = _view_config()
		_live_camera = m._camera_name
		_live_owner = m._camera_source


## Whether this frame shows the player's camera being measured: the one set at the start, not today's
## setting, so T and back again does not count as the same drive.
func _view_owned() -> bool:
	var expected: int = m.settings.camera_view if _view_start.is_empty() else int(_view_start.mode)
	return m._camera_source == "player" and m._camera_name == Main.PlayStats.camera_name(expected)


func _view_frame(dt: float) -> void:
	var live := m.flags.view_bench == "live"
	if not _street_started:
		if m._camera_source != "player" or m._opening_on:
			return
		if live and m.car.vel.length() < Main.BenchStats.LIVE_SPEED:
			return
		if not live:
			if m.flags.view_bench not in ["classic", "behind", "inside", "switch", "cycle"] or not _street_build_route():
				m.get_tree().quit(1)
				return
			m.car.collision_mask = 0
			m.car.collision_layer = 0
			m.car.set_physics_process(false)
			_street_drive(0.0)
			m._cut_camera()
			if m.flags.view_bench == "switch":
				_switches = [FollowCamera.VIEW_HIGH]
			elif m.flags.view_bench == "cycle":
				_switches = [FollowCamera.VIEW_HIGH, FollowCamera.VIEW_CABIN, FollowCamera.VIEW_NORMAL,
						GARAGE_SWAP, FollowCamera.VIEW_CABIN, FollowCamera.VIEW_NORMAL]
			if m.flags.roof_flag + m.flags.kamikaze_flag + m.flags.daring_flag != "" and m.first10 != null:
				# The free drive's own scenes named, on or off (--roof=now, --kamikaze=0): the first steps' guide, which
				# this fresh save starts, would hush them, and the pair would compare nothing.
				m.first10.guide = false
				m.first10.first_win = false
				if m.road_life != null:
					m.road_life.free_drive = Callable()
				if m.daring != null:
					m.daring.free_drive = func() -> bool: return true
		_street_started = true
		print("view ready ms ", Time.get_ticks_msec(), " ", JSON.stringify(_view_config()))
		return
	if live:
		_live_switch()
	elif _switch_left > 0:
		var now := Time.get_ticks_usec()
		_switch_ms = maxf(_switch_ms, (now - _switch_at) * 0.001)
		_switch_at = now
		# Include all waiting and travel, then eight settled frames. The first
		# draw after changing scale can arrive after the last flight frame.
		if not m.fcam.switching:
			_switch_left -= 1
		elif m.fcam.cut:
			_switch_wait += 1
		else:
			_switch_travel += 1
		if _switch_left == 0:
			print("view switch ", JSON.stringify({"config": _view_config(), "worst_ms": _switch_ms,
					"travel_frames": _switch_travel, "wait_frames": _switch_wait,
					"forced": m.streamer.forced - _switch_forced if m.streamer != null else 0,
					"pipelines": _pipe_growth(_switch_pipes)}))
		return
	if not _switches.is_empty():
		var mode: int = _switches.pop_front()
		if mode == GARAGE_SWAP:
			# The ordinary card holds the tree paused and covers the city.
			m.wallet.pay(preload("res://scripts/upgrades.gd").price("bolonez", m.wallet.tune))
			m.garage.open_card("cars")
			if m.garage.choose_item("bolonez") not in ["buy", "switch"]:
				push_error("view bench: garage switch failed")
				m.get_tree().quit(1)
				return
			await m.get_tree().process_frame
			await m.get_tree().process_frame
			m.garage.close_card()
			return
		_watch_switch()
		m._set_view(mode, false, true, "bench")
		return
	var owned := _view_owned()
	if _view_start.is_empty():
		if not owned:
			return
		_view_start = _view_config()
		_view_previous = m.car.global_position
		m.traffic.profile = true
		m._stats.counts["cars within 60 m"] = _view_near_cars
		for key: String in m.traffic.costs:
			m._stats.counts["traffic " + key] = func() -> int: return m.traffic.costs[key]
		if m.streamer != null:
			m.streamer.capture_stats = true
			m.streamer.reset_stats()
		m._stats.profile = true
		_view_pipes = LoadYield.pipeline_counts()
		print("view start ", JSON.stringify(_view_start))
		m._stats.start()
		return
	if live:
		var moving := m._stats.sample_live(m._cap, m.car.vel.length())
		if moving < 0.0 or _view_start.cap != Main.BenchStats.LIVE_CAP:
			push_error("view bench: live requires a constant 30 FPS cap")
			m.get_tree().quit(1)
			return
		if moving > 0.0:
			_street_distance += _view_previous.distance_to(m.car.global_position)
		_view_previous = m.car.global_position
		if moving == 0.0:
			return
		_view_seconds += moving
	else:
		m._stats.sample()
		var step := minf(dt, m.flags.street_seconds - _view_seconds)
		_street_drive(step)
		_view_seconds += step
	if not owned:
		_view_other += 1
	if _view_seconds < (600.0 if live else float(m.flags.street_seconds)):
		return
	var report := m._stats.report(1000.0 / Main.BenchStats.LIVE_CAP if live else m.governor.interval_ms)
	report["start"] = _view_start
	report["end"] = _view_config()
	report["other_camera_frames"] = _view_other
	report["distance_m"] = _street_distance
	report["moving_s"] = _view_seconds
	if live:
		report["live_s"] = (m._stats._last_usec - m._stats._t0) * 0.000001
		report["completed"] = _view_seconds >= 600.0 and _street_distance > 0.0
	else:
		report["completed"] = absf(_street_distance - m.flags.street_seconds * float(_street_route_spec()[4]) / 3.6) < 0.01
	report["pipelines_by_kind"] = _pipe_growth(_view_pipes)
	if m.streamer != null:
		report["stream"] = m.streamer.stats()
	print("view result ", JSON.stringify(report))
	print("view slow ", JSON.stringify(m._stats.slow_frames()))
	for row: String in m._stats.frame_rows(800):
		print("view frames ", row)
	m.get_tree().quit()


## Count the local population independently of the lens and the render submission band.
func _view_near_cars() -> int:
	var n := 0
	var at := m.car.global_position
	for d: Traffic.Driver in m.traffic.drivers():
		if not d.ghost and d.pos.distance_squared_to(at) <= 3600.0:
			n += 1
	return n


func _street_frame(dt: float) -> void:
	if not _street_started:
		if m.flags.street_route != "" and not _street_build_route():
			m.get_tree().quit(1)
			return
		_street_started = true
		_street.begin()
		if _street_track != null:
			m.car.collision_mask = 0
			m.car.collision_layer = 0
			m.car.set_physics_process(false)
			_street_drive(0.0)
			m._cut_camera()
		if m.packs != null:
			_street_pack_last = m.packs.spent_usec
		_street_config = _street_effective_config()
		_street_road_previous = _street_road_spent()
		return
	var v: Vector3 = m.car.vel
	_street.advance(dt, Vector2(v.x, v.z).length() * 3.6 if not m.flying and not (m.boat_race != null and m.boat_race.boating()) else 0.0)
	var spent := _street_road_spent()
	if _street.moving >= 10.0:
		_street_road_usec.append(spent - _street_road_previous)
	_street_road_previous = spent
	var crash_active: bool = m.crash_scenes != null and not m.crash_scenes.scene.is_empty()
	var road_count := 0 if m.road_life == null else int(not m.road_life.run.is_empty()) + int(not m.road_life.convoy.is_empty())
	_street_max_consequential = maxi(_street_max_consequential, int(crash_active) + road_count)
	if m.packs != null:
		var pack_spent: int = m.packs.spent_usec
		if _street.moving >= 10.0:
			_street_pack_usec.append(pack_spent - _street_pack_last)
		_street_pack_last = pack_spent
	if _street_track != null and _street.moving >= 10.0 and m.walkers != null and m.walkers.last_usec > 0:
		_street_walker_usec.append(m.walkers.last_usec)
	if DisplayServer.get_name() == "headless":
		m.bubbles.exposure_layout()
	var sample := _street.sample_due()
	_street_people_t += dt
	if sample or _street_people_t + 0.000001 >= 0.5:
		var player := m._vehicle_position()
		# Camera projection is in subviewport pixels, the HUD's safe rect in window pixels.
		var rect: Rect2 = m.hud._target_inside()
		var shrink := float(m.view.stretch_shrink)
		rect = Rect2(rect.position / shrink, rect.size / shrink).intersection(m.cam.get_viewport().get_visible_rect())
		if sample:
			var eye := m.cam.global_position
			var houses := _street_district() != ""  # the older routes keep their measure, which sees through houses
			_street.sample(func(at: Vector3) -> bool: return Exposure.projected(at, m.cam, rect, player.y) \
					and not (houses and FollowCamera.screened(m.map, at + Vector3.UP, eye)))
			if houses and _street.elapsed >= _street_trail.size() * TRAIL:
				_street_trail.append([snappedf(_street.elapsed, 0.1), roundi(player.x), roundi(player.z)])
			_street_draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		if _street_people_t + 0.000001 >= 0.5:
			_street_people_t = 0.0
			_street_census(player, rect)
	if _street_track != null:
		if _street.moving + 0.000001 >= m.flags.street_seconds:
			_street_finish()
			m.get_tree().quit()
		else:
			_street_drive(dt)


func _street_route_spec() -> Array:
	if m.flags.street_route == "marszalkowska" and m.flags.street_seconds > 120 and not m.flags.street_clubs:
		return STREET_LONG_MARSZALKOWSKA
	if _street_district() != "":
		return _street_district_spec()
	return STREET_ROUTES.get(m.flags.street_route, [])


func _street_district() -> String:
	return m.flags.street_route.trim_prefix(DISTRICT) if m.flags.street_route.begins_with(DISTRICT) else ""


## A district's row has the place of its name on the map as start; its route is made by _street_district_legs.
func _street_district_spec() -> Array:
	for d: Dictionary in m.districts.districts:
		if d["id"] == _street_district():
			return [d["label"], d["label"], 0.0, 0.0, DISTRICT_PACE]
	return []


## Random lane points of the district joined by the shortest way, until the drive is long enough.
func _street_district_legs(needed: float, points: PackedVector2Array, edges: PackedInt32Array) -> bool:
	var dice := RandomNumberGenerator.new()
	dice.seed = m.flags.street_seed
	var inside: Array[Array] = []
	for e in m.graph.e_a.size():
		if m.graph.node_scc[m.graph.e_a[e]] == 0 or m.graph.node_scc[m.graph.e_b[e]] == 0 or m.graph.e_access[e] == 1 \
				or m.graph.e_tn[e] >= 0 or m.graph.e_class[e] > 2 or m.graph.e_len[e] < 30.0:
			continue
		var s := m.graph.e_len[e] * 0.5
		var at := m.graph.point_at(e, s)
		if m.graph.in_play(at) and not m.graph.closed_at(e, s) and m.districts.district_at(at) == _street_district():
			inside.append([e, 0, s])
	if inside.size() < 2:
		return false
	var from: Array = inside[dice.randi() % inside.size()]
	var length := 0.0
	var legs: Array[Array] = []  # where each leg began: [place, points before it, metres before it]
	var stuck := 0
	for turn in 400:
		if length >= needed + 100.0:
			return true
		var here := m.graph.point_at(from[0], from[2])
		var goal: Array = []
		for pick in 12:  # the first one far enough, or the farthest of them
			var other: Array = inside[dice.randi() % inside.size()]
			var far := here.distance_to(m.graph.point_at(other[0], other[2]))
			if goal.is_empty() or far > here.distance_to(m.graph.point_at(goal[0], goal[2])):
				goal = other
			if far >= DISTRICT_LEG:
				break
		var old := points.size()
		if goal[0] == from[0] or not _street_leg(from, goal, points, edges):
			stuck += 1
			if stuck < 12:
				continue
			stuck = 0  # no road leads out of here: take the last leg back, or start elsewhere
			if legs.is_empty():
				from = inside[dice.randi() % inside.size()]
				continue
			var last: Array = legs.pop_back()
			from = last[0]
			points.resize(last[1])
			edges.resize(last[1])
			length = last[2]
			continue
		stuck = 0
		legs.append([from, old, length])
		for i in range(maxi(old, 1), points.size()):
			length += points[i - 1].distance_to(points[i])
		from = goal
	return false


## Existing owner frame counters, sampled only during a street report.
func _street_road_spent() -> int:
	var crash_usec: int = m.crash_scenes.spent_usec if m.crash_scenes != null else 0
	var life_usec: int = m.road_life.spent_usec if m.road_life != null else 0
	return crash_usec + life_usec


func _street_build_route() -> bool:
	var row := _street_route_spec()
	if row.is_empty() or m.graph == null:
		push_error("street report: unknown or unavailable route '%s'" % m.flags.street_route)
		return false
	var points := PackedVector2Array()
	var edges := PackedInt32Array()
	if _street_district() != "":
		if not _street_district_legs(m.flags.street_seconds * float(row[4]) / 3.6, points, edges):
			push_error("street report: no way round the district '%s'" % _street_district())
			return false
	elif not _street_fixed_legs(row, points, edges):
		return false
	for i in points.size():
		var e := edges[i]
		var s := m.graph.project(e, points[i])
		points[i] = m.graph.point_at(e, s, m.graph.lane_offset(e, m.graph.e_lanes[e] - 1))
	var track := RouteTrack.new(m.graph)
	track.set_route(points, edges)
	var needed := m.flags.street_seconds * float(row[4]) / 3.6
	if track.total() < needed:
		push_error("street report: %s is %.0f m, needs %.0f m" % [m.flags.street_route, track.total(), needed])
		return false
	_street_track = track
	return true


func _street_fixed_legs(row: Array, points: PackedVector2Array, edges: PackedInt32Array) -> bool:
	var headings := Vector2(deg_to_rad(float(row[2])), deg_to_rad(float(row[3])))
	var start := m.graph.snap(row[0], 30.0, Vector2(sin(headings.x), -cos(headings.x)), false, m.flags.street_route != "aleje", true)
	var first_end: Vector2 = CLUB_HOZA_TURN if m.flags.street_clubs and m.flags.street_route == "hoza" else row[1]
	var goal := m.graph.snap(first_end, 30.0, Vector2(sin(headings.y), -cos(headings.y)), true, true, true)
	if start.is_empty() or goal.is_empty():
		push_error("street report: could not snap the route endpoints")
		return false
	if not _street_leg(start, goal, points, edges):
		push_error("street report: could not build the road route")
		return false
	if m.flags.street_clubs:
		for at: Vector2 in CLUB_ROUTE_END.get(m.flags.street_route, []):
			var end := m.graph.snap(at, 70.0, Vector2.ZERO, true, true, true)
			if end.is_empty() or not _street_leg(goal, end, points, edges):
				push_error("street report: could not build the mixed-route continuation")
				return false
			goal = end
	return true


func _street_leg(start: Array, goal: Array, points: PackedVector2Array, edges: PackedInt32Array) -> bool:
	var line := RouteLine.new(m.graph)
	line.to_lane(int(goal[0]), float(goal[2]))
	var leg := PackedVector2Array()
	var ids := PackedInt32Array()
	if not line.walk(int(start[0]), float(start[2]), leg, ids) or leg.size() < 2:
		return false
	for i in range(0 if points.is_empty() else 1, leg.size()):
		points.append(leg[i])
		edges.append(ids[i])
	return true


func _street_drive(dt: float) -> void:
	var speed: float = float(_street_route_spec()[4]) / 3.6
	_street_distance += speed * dt
	var p := _street_track.point_along(_street_distance)
	var dir := (_street_track.point_along(_street_distance + 2.0) - p).normalized()
	var i := clampi(_street_track.cum.bsearch(_street_distance), 0, _street_track.ids.size() - 1)
	var e := _street_track.ids[i]
	var h := m.graph.height(e, m.graph.project(e, p))
	_place_rig_car(p, dir, speed, h + 0.05)
	m.car.forward_speed = speed
	m.car.reset_physics_interpolation()


## Count the submitted people instances, including special pedestrian slots and the crowds'
## walking routes. Their CPU buffers already carry the translations (no renderer readback).
func _street_census(player: Vector3, rect: Rect2) -> void:
	var f := -m.car.global_transform.basis.z
	var ahead := Vector2(f.x, f.z).normalized()
	if m.walkers != null and m.walkers.visible:
		var ordinary := _street_count_walkers(player, ahead, rect)
		_street_people["ordinary_walkers"] += ordinary
		_street_people["pedestrians"] += ordinary + _street_count_people(m.walkers._buf, -1, player, ahead, rect, Pedestrians.MAX)
	if m.crowds != null and m.crowds.visible:
		var counts := Vector2i.ZERO
		for cell: Dictionary in m.crowds._cells.values():
			counts += _street_count_people(cell["buf"], cell["mm"].visible_instance_count, player, ahead, rect)
		counts += _street_count_people(m.crowds._walk_buf, m.crowds._walk_mm.visible_instance_count, player, ahead, rect)
		_street_people["crowds"] += counts
	_street_people_samples += 1


func _street_count_walkers(player: Vector3, ahead: Vector2, rect: Rect2) -> Vector2i:
	var totals := Vector2i.ZERO
	var visible_walkers := PackedVector3Array()
	var buf := m.walkers._buf
	for i in range(0, mini(Pedestrians.MAX * 16, buf.size()), 16):
		if is_zero_approx(absf(buf[i]) + absf(buf[i + 1]) + absf(buf[i + 2])):
			continue
		var p := Vector3(buf[i + 3], buf[i + 7], buf[i + 11])
		if not Exposure.on_level(p, player.y):
			continue
		var seen := Exposure.projected(p, m.cam, rect, player.y)
		var delta := Vector2(p.x - player.x, p.z - player.z)
		var ahead_30m := delta.dot(ahead) > 0.0 and delta.length_squared() <= 900.0
		var counts := Vector2i(int(seen), int(ahead_30m))
		totals += counts
		if seen:
			visible_walkers.append(p)
		var nearby := delta.length_squared() <= 3600.0
		if _street_track != null and (nearby or seen):
			var side := _street_pavement(Vector2(p.x, p.z), delta, ahead)
			if side >= 0:
				_street_pavements[side] += Vector3i(counts.x, counts.y, int(nearby))
	for i in visible_walkers.size():
		var nearest := INF
		for j in visible_walkers.size():
			if i != j:
				nearest = minf(nearest, visible_walkers[i].distance_squared_to(visible_walkers[j]))
		if is_finite(nearest):
			_street_walker_neighbours.append(sqrt(nearest))
	return totals


func _street_pavement(p: Vector2, delta: Vector2, ahead: Vector2) -> int:
	if m.flags.street_route == "marszalkowska":
		var local := p - FirstScene.FRAME_O
		var s := local.dot(FirstScene.FRAME_S)
		var t := local.dot(FirstScene.FRAME_T)
		for i in FirstScene.BUSY_BANDS.size():
			var band: Array = FirstScene.BUSY_BANDS[i]
			if s >= band[0] and s <= band[1] and t >= band[2] and t <= band[3]:
				return i
		return -1
	# Side of the driven lane is a pavement proxy on routes without mapped bands.
	var lateral := delta.dot(Vector2(-ahead.y, ahead.x))
	return int(lateral > 0.0) if absf(lateral) >= 2.0 and absf(lateral) <= 42.0 else -1


func _street_count_people(buf: PackedFloat32Array, count: int, player: Vector3, ahead: Vector2,
		rect: Rect2, first := 0) -> Vector2i:
	var totals := Vector2i.ZERO
	var end := buf.size() if count < 0 else mini(count * 16, buf.size())
	for i in range(first * 16, end, 16):
		if is_zero_approx(absf(buf[i]) + absf(buf[i + 1]) + absf(buf[i + 2])):
			continue # An unused or hidden instance has zero scale.
		var p := Vector3(buf[i + 3], buf[i + 7], buf[i + 11])
		if not Exposure.on_level(p, player.y):
			continue
		totals.x += int(Exposure.projected(p, m.cam, rect, player.y))
		var delta := Vector2(p.x - player.x, p.z - player.z)
		totals.y += int(delta.dot(ahead) > 0.0 and delta.length_squared() <= 900.0)
	return totals


## The scripted census uses terrain, road levels and projection. The optional
## headless mode keeps those inputs without constructing detailed sector meshes.
func street_geometry_only() -> bool:
	return (m.flags.street_report or m.flags.view_bench != "") and m.flags.street_geometry_only and not m.flags.street_route.is_empty() \
			and DisplayServer.get_name() == "headless"


func _street_effective_config() -> Dictionary:
	var crash := m.crash_scenes
	var road := m.road_life
	var owners := {
		"crash_scenes": _street_owner(crash, {"scheduler": crash != null and crash.enabled,
				"scene_present": crash != null and not crash.scene.is_empty()}),
		"road_life": _street_owner(road, {"ambulance": road != null and road.ambulance_on,
				"green_honks": road != null and road.honk_on, "wedding": road != null and road.wedding_on,
				"pursuit": road != null and road.pursuit.on,
				"elka": road != null and road.elka_on and m.traffic != null and m.traffic.elka_share > 0.0}),
		"city_life": _street_owner(m.life, {"movers": m.life != null and m.life.amount > 0.0,
				"pedzik": m.life != null and m.life.pedzik_on,
				"walker_dives": m.life != null and m.walkers != null}),
		"crowds": _street_owner(m.crowds, {"crowds": m.crowds != null and m.crowds.amount > 0.0,
				"car_meets": m.crowds != null and m.crowds.meet_on}),
		"packs": _street_owner(m.packs, {"packs": m.packs != null and (m.packs.amount > 0.0 or m.packs.force)}),
		"police": _street_owner(m.police, {"patrols": m.police != null and m.traffic != null and m.traffic.police_target > 0,
				"traps": m.police != null and not m.police.traps.is_empty()}),
		"pedestrians": _street_owner(m.walkers, {"walkers": m.walkers != null and m.walkers.limit > 0}),
	}
	var local := m.tod.local_clock()
	var screen := m.get_viewport().get_visible_rect().size
	var seeds := {"sample": m.flags.street_seed, "global_override": m.flags.street_seed,
			"pedestrians": m.walkers._rng.seed if m.walkers != null else null,
			"city_life": m.life._rng.seed if m.life != null else null,
			"crowds": m.crowds._rng.seed if m.crowds != null else null,
			"packs": m.packs._rng.seed if m.packs != null else null,
			"crash_scenes": crash._rng.seed if crash != null else null,
			"taxi_hail": crash._hail_rng.seed if crash != null else null,
			"road_life": road._rng.seed if road != null else null, "weather": m.weather.rng.seed}
	if m.packs != null:
		seeds["pack_encounters"] = m.packs._encounter_rng.seed
	if m.traffic != null:
		seeds["traffic"] = m.traffic._rng.seed
		seeds["traffic_looks"] = m.traffic._looks.seed
		seeds["traffic_loud"] = m.traffic._loud_rng.seed
		seeds["traffic_crazy"] = m.traffic._crazy_rng.seed
		seeds["traffic_snow"] = m.traffic._snow_rng.seed
		seeds["traffic_tow"] = m.traffic._tow_rng.seed
		seeds["traffic_elka"] = m.traffic._elka_rng.seed
	return {"game_clock": m.tod.game_clock, "clock_speed": m.tod.speed, "hour": local["hour"],
			"weekday": local["weekday"], "date": m._crowd_calendar()["date"], "requested_date": m.flags.live_date,
			"look": TimeOfDay.look_at(float(local["hour"])), "requested_look": TimeOfDay.NAMES[m.flags.start_time],
			"traffic_level": Settings.TRAFFIC_KEYS[m.traffic_level], "traffic_none": m.flags.traffic_none,
			"quality": Tiers.NAMES[m.quality], "owners": owners, "ordinary_automatic_systems": m.flags._crash_auto,
			"traffic_density": m.traffic.density if m.traffic != null else 0.0,
			"walker_limit": m.walkers.limit if m.walkers != null else 0, "guide": m.first10 != null and m.first10.guide,
			"automatic": {"rave": m.flags._rave_auto, "shisha": m.flags._shisha_auto, "meet": m.flags._meet_auto,
				"ev_tow": m.flags._ev_auto, "crawl": m.flags._crawl_auto, "showers": m.weather.showers},
			"requested_street_switches": {"crash": m.flags.crash_flag, "ambulance": m.flags.ambulance_flag,
				"wedding": m.flags.wedding_flag, "pursuit": m.flags.pursuit_flag, "elka": m.flags.elka_flag},
			"scenario_day": {"requested": m.flags.barrier_day,
				"police_traps": m.police._today if m.police != null else null,
				"roadworks": m.eggs.barriers_day if m.eggs != null else null},
			"elka_share": m.traffic.elka_share if m.traffic != null else 0.0,
			"collision_preset": m.car.collide, "soft": m._soft_on(), "governor_held": m.governor.held,
			"car_physics": m.car.is_physics_processing(), "car_collision_layer": m.car.collision_layer,
			"car_collision_mask": m.car.collision_mask,
			"weather_mode": m.weather.mode, "seeds": seeds, "route": m.flags.street_route,
			"route_m": _street_track.total() if _street_track != null else null,
			"prebuilt": m.streamer != null and m.streamer.prebuilt, "display": DisplayServer.get_name(),
			"sector_meshes": not street_geometry_only(),
			"viewport_px": [screen.x, screen.y]}


static func _street_owner(node: Node, switches: Dictionary) -> Dictionary:
	return {"installed": node != null, "processing": node != null and node.is_processing(),
			"visible": (node as Node3D).visible if node is Node3D else null, "active": switches}


func _street_finish() -> void:
	if _street.place_mode:
		_place_finish()
		return
	if _street_written:
		return
	_street_written = true
	if Exposure.active == _street:
		Exposure.active = null
	var out := _street.summary()
	if _street_started and m.is_inside_tree():
		out["effective_end"] = _street_effective_config()
	out["effective_start"] = _street_config
	out["max_consequential"] = _street_max_consequential
	if _traffic_census != null:
		out["crash_reactions"] = _traffic_census.scene_summary()
	if not _street_road_usec.is_empty():
		out["road_owners_usec"] = _street_timing(_street_road_usec)
	out["completed"] = _street_started and (m.flags.street_route.is_empty() or _street.moving + 0.000001 >= m.flags.street_seconds)
	var families: Dictionary = out["by_owner_family"].get("packs", {})
	out["camera"] = {"drawn": m._camera_name, "owner": m._camera_source}  # the view the sample was taken in
	out["clubs"] = {"running": int(families.get("running_club", {}).get("exposed", 0)),
			"cycling": int(families.get("cycling_pack", {}).get("exposed", 0))}
	out["packs_usec"] = _street_timing(_street_pack_usec)
	out["draw_calls"] = _street_timing(_street_draws)
	out["limits"] = ["Scene visibility uses projection and road level. Dialogue uses the live bubble layout.",
			"Club actions also check map roofs and decks. Other visual events use projection alone.",
			"People ahead are on the same level in a forward half-disc of radius 30 m."]
	if DisplayServer.get_name() == "headless":
		out["limits"].append("Headless camera projection uses a virtual viewport. Pixels are not rendered.")
	if street_geometry_only():
		out["limits"].append("Detailed sector meshes and their colliders were omitted. The runtime road graph and ground levels are loaded.")
	if m.flags.street_route != "":
		out["limits"].append("Route rig sets pose and speed directly and bypasses player-car physics and collisions. C4 covers real-car driving.")
		if m.flags.street_seconds <= 120:
			out["limits"].append("The 120 s window precedes the first automatic ambulance (150 s) and wedding (200 s).")
	elif m.flags.autopilot or m.flags.bench:
		out["limits"].append("Autopilot/bench can move the car directly without physics or collision.")
	var people := {"samples": _street_people_samples}
	for owner: String in _street_people:
		var mean: Vector2 = Vector2(_street_people[owner]) / maxf(_street_people_samples, 1)
		people[owner] = {"mean_in_view": mean.x, "mean_ahead_30m": mean.y}
	out["people"] = people
	if _street_track != null:
		var sides := ["west", "east"] if m.flags.street_route == "marszalkowska" else ["left", "right"]
		var pavements := {}
		for i in sides.size():
			var mean := Vector3(_street_pavements[i]) / maxf(_street_people_samples, 1)
			pavements[sides[i]] = {"mean_in_view": mean.x, "mean_ahead_30m": mean.y, "mean_nearby_60m": mean.z}
		out["walker_pavements"] = pavements
	if not _street_walker_neighbours.is_empty():
		_street_walker_neighbours.sort()
		var samples := _street_walker_neighbours.size()
		var total := 0.0
		for metres in _street_walker_neighbours:
			total += metres
		out["walker_nearest_m"] = {"samples": samples, "mean": total / samples,
				"p10": _street_walker_neighbours[ceili(samples * 0.10) - 1],
				"p50": _street_walker_neighbours[ceili(samples * 0.50) - 1],
				"under_1_2_share": float(_street_walker_neighbours.bsearch(1.2)) / samples}
	if not _street_trail.is_empty():
		out["trail"] = _street_trail
	if not _street_walker_usec.is_empty():
		out["pedestrians_usec"] = _street_timing(_street_walker_usec)
	# A stdout-only report still carries both snapshots.
	var line := out.duplicate()
	line.erase("instances")
	if not m.flags.street_report_file.is_empty():
		line.erase("effective_end")
	print("street report: " + JSON.stringify(line))
	if not m.flags.street_report_file.is_empty():
		var file := FileAccess.open(m.flags.street_report_file, FileAccess.WRITE)
		if file == null:
			push_error("street report: could not write %s (%s)" % [m.flags.street_report_file, FileAccess.get_open_error()])
		else:
			file.store_string(JSON.stringify(out, "	") + "
")
			file.close()


## --quest-quit: the full map open, its quit button tapped twice (if it shows).
func _quest_quit_test() -> void:
	print("quest quit test: running %s, %s" % [m._quest_running(), m._quest_quit_name()])
	m._open_full_map()
	if not m.hud.full_map_open():
		# The map can't open here (the title is up, a settings card...): quit the way its button does.
		print("quest quit test: the map didn't open, quitting directly")
		m._quit_quest()
		print("quest quit test: after, running %s" % m._quest_running())
		return
	m.hud.full_map.open_screen()  # 2026-11-17: QUIT is on the QUESTS screen's NOW line
	var qb := m.hud.full_map.find_child("quit_quest", true, false) as Button
	if qb == null:
		print("quest quit test: no quit button")
		m.hud.full_map.close()
		return
	print("quest quit test: button \"%s\"" % qb.text)
	qb.pressed.emit()
	qb = m.hud.full_map.find_child("quit_quest", true, false) as Button
	print("quest quit test: armed \"%s\"" % (qb.text if qb != null else "?"))
	if qb != null:
		qb.pressed.emit()
	print("quest quit test: after, running %s, map open %s" % [m._quest_running(), m.hud.full_map.is_open()])


## F (2026-11-28): [x, z, what] at the map's far edges, after main.gd's TELEPORT_TESTS: cars were
## there but not drawn (traffic's cull box ended at x -2500 / z -1500).
const FAR_TELEPORTS := [
	[-2850.0, -2295.0, "Rondo Radoslawa, the map's north-west"],
	[-3060.0, -1446.0, "the map's west edge, Wola"],
	[-1972.0, -2700.0, "the map's north edge"],
	[-1202.0, 1690.0, "the map's south edge"],
]


## GAMEPLAY_PLAN 0.1: --teleport-test (see TELEPORT_TESTS and FAR_TELEPORTS).
func _teleport_test() -> void:
	var bad := 0
	# PT-19: the map's hold asks main.gd first (a race, a job, a rescue, a chase say no).
	if m.hud.full_map == null:
		m.hud.open_full_map(Vector2.ZERO, 0.0, PackedVector2Array())  # makes the map (the title may be up)
	m._wire_full_map()
	if m.hud.full_map == null or not m.hud.full_map.can_teleport.is_valid():
		bad += 1
		push_error("teleport test: the full map has no refusal (can_teleport), so a hold teleports mid-race")
	if m.hud.full_map != null and m.hud.full_map.is_open():
		m.hud.full_map.close()
	bad += _mission_gate_test()
	for t: Array in Main.TELEPORT_TESTS + FAR_TELEPORTS:
		var asked := Vector2(t[0], t[1])
		m._teleport_from_map(asked)
		var p := m.car.global_position
		var ground: float = m.map.terrain_height(p.x, p.z)
		var level: float = m.map.drive_height(p.x, p.z, p.y)
		var why := ""
		if m.map.in_tunnel(p.x, p.z, p.y) or p.y < ground - 1.0:
			why = "in a tunnel (%.1f m under the ground)" % (ground - p.y)
		elif absf(p.y - level) > 1.0:
			why = "off the road's level (%.1f m)" % (p.y - level)
		elif Vector2(p.x, p.z).distance_to(asked) > 110.0:
			why = "%.0f m from where it was asked" % Vector2(p.x, p.z).distance_to(asked)
		elif m.traffic != null and not m.traffic.cars_box.has_point(Vector3(p.x, p.y, p.z)):
			why = "outside traffic's cull box (the cars there are not drawn)"
		if why != "":
			bad += 1
			push_error("teleport test: %s: the car at %.0f, %.1f, %.0f is %s" % [t[2], p.x, p.y, p.z, why])
		else:
			print("teleport test: %s: %.0f, %.0f, %.1f m over the ground" % [t[2], p.x, p.z, p.y - ground])
	# F (2026-11-28): cars at Rondo Radosława were there but not drawn: traffic's MultiMeshes
	# were culled by a fixed box that ended at x -2500 / z -1500. Every lane node is inside now.
	if m.traffic != null:
		var box: AABB = m.traffic.cars_box
		var out := 0
		for q: Vector2 in m.graph.node_pos:
			if not box.has_point(Vector3(q.x, 0.0, q.y)):
				out += 1
		if out > 0:
			bad += 1
			push_error("teleport test: %d lane nodes outside traffic's cull box %s" % [out, box])
		else:
			print("teleport test: traffic's cull box %s holds all %d lane nodes" % [box, m.graph.node_pos.size()])
	if bad == 0:
		var n := Main.TELEPORT_TESTS.size() + FAR_TELEPORTS.size()
		print("teleport test: OK %d/%d" % [n, n])
	m.get_tree().quit(1 if bad > 0 else 0)


## Astra critique #8 and #16 (2026-12-04): while a chapter runs (Tajny klient's here, the opening),
## neither the map's hold nor a QUESTS row starts something else: both ask main.gd
## `_mission_block`. Before, the teleport's list knew only races, jobs, rescues and the police, and
## QUESTS rang the friend whatever ran. Returns the problems found (0 when right).
func _mission_gate_test() -> int:
	var bad := 0
	if m.tajny == null or m.stories == null or m.stories.defs.is_empty():
		push_error("teleport test: no Tajny klient or no questlines to test the mission gate with")
		return 1
	if not m._teleport_refusal().is_empty():
		bad += 1
		push_error("teleport test: the map's hold is refused with nothing on: %s" % [m._teleport_refusal()])
	var was: int = m.tajny.phase
	m.tajny.phase = Main.Activity.Phase.RUN
	var why: Array = m._teleport_refusal()
	if why.is_empty():
		bad += 1
		push_error("teleport test: the map's hold teleports while Tajny klient's run is on")
	for d: Dictionary in m.stories.defs:
		if m.stories.start(str(d["id"])):
			bad += 1
			push_error("teleport test: QUESTS started %s while Tajny klient's run is on" % d["id"])
			break
	m.tajny.phase = was
	if bad == 0:
		print("teleport test: mission gate holds the map's hold and QUESTS during a run (%s)" % why[1])
	return bad


## --contacts=FILE (step 3): the log starts once the car and the lane graph are there; it watches
## the car once a physics frame, before the car's step, as check_lane_drive does.
func _start_contact_log(data: Dictionary) -> void:
	var log_script := load(Main.CONTACT_LOG) as GDScript
	m._contacts = log_script.new()
	_contact_names = log_script.street_names(data["graph"]) if data.has("graph") else PackedStringArray()
	m._contacts.street_at = _contact_street
	if not m._contacts.open(m.flags.contacts_to):
		m._contacts = null
		return
	m.get_tree().physics_frame.connect(_observe_contacts)
	print("contacts: the car's contacts go to %s" % m.flags.contacts_to)


static func _street_timing(usecs: PackedInt32Array) -> Dictionary:
	if usecs.is_empty():
		return {}
	var total := 0
	for usec in usecs:
		total += usec
	usecs.sort()
	var samples := usecs.size()
	return {"samples": samples, "mean": float(total) / samples, "p95": usecs[ceili(samples * 0.95) - 1]}


func _observe_contacts() -> void:
	if m._contacts != null and m.car != null and is_instance_valid(m.car) and not m.get_tree().paused:
		m._contacts.observe(m.car, m.get_physics_process_delta_time())


## The contact log's street: the nearest lane's name and limit within 8 m, else none.
func _contact_street(x: float, z: float) -> Array:
	var hit: Array = m.graph.snap(Vector2(x, z), 8.0) if m.graph != null else []
	if hit.is_empty():
		return ["(off the lanes)", 0.0]
	var e: int = hit[0]
	return [_contact_names[e] if e < _contact_names.size() else m.graph.e_name[e], m.graph.e_speed[e]]


## --traffic-lamps: five parked vehicles through the same slots, buffer and material as traffic.
## Take the row's heading from the player's start heading. The flash car faces the other way
## so that both the brake and flash lenses can face the camera in one shot.
func _build_traffic_lamps() -> void:
	if m.flags.traffic_lamps == "":
		return
	if m.traffic == null:
		push_error("--traffic-lamps needs a city with traffic pools")
		return
	var origin := m.car.global_position
	var hit := m.graph.snap(Vector2(origin.x, origin.z), 80.0)
	if hit.is_empty():
		push_error("--traffic-lamps needs a start within 80 m of a lane")
		return
	var right := m.cam.global_transform.basis.x
	var depth := Vector3.UP.cross(right)
	for i in 5:
		var q := origin + right * (float(i - 2) * 5.5) + depth * 6.0
		q.y = m.map.ground_height(q.x, q.z) + 0.025
		var yaw := m.car.rotation.y + (PI if i == 4 else 0.0)
		var d := m.traffic.add_parked_car(hit[0], hit[2], q, yaw, hit[1], 0, Color("#a9b5bf"))
		if d == null:
			push_error("--traffic-lamps could not reserve a car")
			return
		# The cars are posed beside the player, so leave their registration lane clear.
		m.traffic.park(d, hit[0], hit[2], q, yaw)
		_lamp_cars.append(d)
	for i in LAMP_DIRECTIONS.size():
		_lamp_cars[i].indicator = LAMP_DIRECTIONS[i]
	_lamp_cars[3].brake_lamp = true
	_lamp_cars[4].flash = true
	print("traffic lamps: left, right, hazards, brake, flash (screen left to right)")


func _traffic_lamps_frame(dt: float) -> void:
	if m.flags.traffic_lamps == "steady":
		for i in LAMP_DIRECTIONS.size():
			_lamp_cars[i].indicator = Traffic.Indicator.OFF
			_lamp_cars[i].indicator = LAMP_DIRECTIONS[i]
		return
	_lamp_time = fposmod(_lamp_time + dt, 2.0)
	_lamp_cars[3].brake_lamp = _lamp_time < 1.0
	_lamp_cars[4].flash = _lamp_time < 0.22


## --furniture: a single fixture in the solo capture world.
func _build_furniture_specimen(world: Node3D) -> void:
	if not m.flags.solo_site.begins_with("furniture:"):
		return
	# The specimen camera keeps the pitch each turntable camera asks for (main._update_free_camera).
	m.specimen_pitch = m.flags.has_furniture_pitch()
	var adapter := load("res://tools/furniture_specimen.gd") as GDScript
	var kind: String = m.flags.solo_site.trim_prefix("furniture:")
	var specimen: MultiMeshInstance3D = adapter.build(kind, m.flags.solo_look)
	if specimen == null:
		push_error("furniture_specimen: unknown kind '%s'" % kind)
		m.get_tree().quit(1)
		return
	specimen.position.y = m.map.ground_height(0.0, 0.0)
	world.add_child(specimen)
	var halos := specimen.get_node_or_null("LampHalos") as MultiMeshInstance3D
	if halos != null:
		_furniture_halo_material = halos.material_override as ShaderMaterial
		_set_furniture_halo()


## An upward specimen shot shows the emissive lens with the billboard disabled.
func _set_furniture_halo() -> void:
	if _furniture_halo_material != null:
		_furniture_halo_material.set_shader_parameter("strength", 0.0 if m.camera_pitch > 0.0 else 1.0)


## --lineup: the vehicle families and their modes around the player. The saloon and patrol
## face both ways for front and rear comparisons. Prints each model's submitted triangles.
func _build_lineup(parent: Node3D) -> void:
	if m.flags.fleet != "":
		_build_fleet(parent)
		return
	var b := m.car.global_transform.basis
	var right := Vector3(b.x.x, 0.0, b.x.z).normalized()
	var ahead := Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var origin := m.car.global_position
	var yaw := m.car.rotation.y
	var spot := func(x: float, z: float, turn: float) -> Transform3D:
		var q := origin + right * x + ahead * z
		q.y = m.map.ground_height(q.x, q.z)
		return Transform3D(Basis(Vector3.UP, yaw + turn), q)
	var by_mesh := {}
	for r: Array in _lineup_layout():
		var mesh: Mesh = r[0]
		if mesh == null:
			continue  # Reserved for the actual player car.
		var at: Vector2 = (r[6] as Rect2).get_center()
		if r[1] < 0:
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = Models.material()
			mi.transform = spot.call(at.x, at.y, r[4])
			parent.add_child(mi)
		else:
			if not by_mesh.has(mesh):
				by_mesh[mesh] = []
			by_mesh[mesh].append(r)
		print("lineup: %s %d triangles" % [r[5], _triangles(mesh)])
	for mesh: Mesh in by_mesh:
		var instances: Array = by_mesh[mesh]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		Models.InstanceBuffers.prepare(mm)
		mm.mesh = mesh
		mm.instance_count = instances.size()
		Models.InstanceBuffers.whiten(mm)
		for i in instances.size():
			var r: Array = instances[i]
			var at: Vector2 = (r[6] as Rect2).get_center()
			mm.set_instance_transform(i, spot.call(at.x, at.y, r[4]))
			var paint := Color(r[2])
			mm.set_instance_custom_data(i, Color(paint.r, paint.g, paint.b, float(r[1])))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = Models.material()
		parent.add_child(mmi)
	var own := 0
	for c in m.car.get_children():
		for m in c.get_children():
			if m is MeshInstance3D and (m as MeshInstance3D).mesh is ArrayMesh \
					and (m as MeshInstance3D).material_override != Models.glow_material():
				own += _triangles((m as MeshInstance3D).mesh)
	print("lineup: the player's car %d triangles" % own)


static func _fleet_rows(key: String) -> Array[Dictionary]:
	if key != "emergency":
		return []
	return [
		{"kind": Traffic.Kind.POLICE, "shape": 0, "mode": 2, "paint": Models.POLICE_SILVER,
			"pos": Vector3(-3.2, 0.0, 7.5), "yaw": 0.0, "speed": 1.25},
		{"kind": Traffic.Kind.POLICE, "shape": 3, "mode": 2, "paint": Models.POLICE_SILVER,
			"pos": Vector3(3.2, 0.0, -7.5), "yaw": PI, "speed": 1.25},
		{"kind": Traffic.Kind.POLICE, "shape": 2, "mode": 2, "paint": Models.AMBULANCE_YELLOW,
			"pos": Vector3(-7.5, 0.0, -2.0), "yaw": -PI / 8.0, "speed": 0.0},
		{"kind": Traffic.Kind.POLICE, "shape": 1, "mode": 2, "paint": Models.GUARD_MUSTARD,
			"pos": Vector3(0.0, 0.0, -5.0), "yaw": PI / 8.0, "speed": 0.0},
		{"kind": Traffic.Kind.BUS, "shape": Models.BUS_FIRE, "mode": 2, "paint": Color.WHITE,
			"pos": Vector3(8.0, 0.0, 0.0), "yaw": -PI / 8.0, "speed": 0.0},
	]


func _build_fleet(parent: Node3D) -> void:
	_fleet = _fleet_rows(m.flags.fleet)
	_fleet_origin = Transform3D(Basis(Vector3.UP, m.car.rotation.y), m.car.global_position)
	Models.set_emergency_pattern(m.flags.bar_test)
	var preset := m.flags.fleet_access
	if preset != "":
		Access.calm = preset in ["calm", "both"]
		Access.color_safe = preset in ["safe", "both"]
		Access.push_lights()
	var by_kind := {}
	for row: Dictionary in _fleet:
		var kind: int = row.kind
		if not by_kind.has(kind):
			by_kind[kind] = []
		by_kind[kind].append(row)
	for kind: int in by_kind:
		var rows: Array = by_kind[kind]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		Models.InstanceBuffers.prepare(mm)
		mm.mesh = Traffic._pilot_mesh(kind, Models.rich_road)
		mm.instance_count = rows.size()
		Models.InstanceBuffers.whiten(mm)
		for i in rows.size():
			var row: Dictionary = rows[i]
			row.mm = mm
			row.slot = i
			row.drive_y = _fleet_origin.origin.y
			mm.set_instance_custom_data(i, Color(row.paint, Traffic.body_alpha(kind, row.shape, row.mode == 2)))
		var body := MultiMeshInstance3D.new()
		body.multimesh = mm
		body.material_override = Models.material()
		body.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		parent.add_child(body)
		print("fleet: family %d, %d slots, %d triangles per slot" % [kind, rows.size(), _triangles(mm.mesh)])
	# The lineup skips traffic setup, so put the production halo writer in the fixture's world.
	_fleet_halos = Police.new()
	parent.add_child(_fleet_halos)
	_fleet_halos._build_halos(parent)
	# With no traffic bounds, cover the formation and pools around the chosen start.
	_fleet_halos._halo_mm.custom_aabb = AABB(_fleet_origin.origin, Vector3.ZERO).grow(32.0)
	_fleet_frame(0.0)


func _fleet_frame(dt: float) -> void:
	if _fleet_halos == null:
		return
	if m.flags.fleet_motion != "hold":
		_fleet_elapsed = minf(_fleet_elapsed + dt, 12.0)
	var swap := m.flags.fleet_motion == "swap"
	var night := m.tod.lit()
	var n := 0
	for row: Dictionary in _fleet:
		var yaw: float = row.yaw + (PI if swap else 0.0)
		var facing := Basis(Vector3.UP, yaw)
		var local: Vector3 = row.pos
		if swap and row.speed > 0.0:
			local.z = -local.z
		local -= facing.z * float(row.speed) * _fleet_elapsed
		var at := _fleet_origin * local
		at.y = m.map.drive_height(at.x, at.z, row.drive_y)
		row.drive_y = at.y
		var mm: MultiMesh = row.mm
		mm.set_instance_transform(row.slot, Transform3D(_fleet_origin.basis * facing, at))
		# The fire engine is lens-only in production too.
		if night and row.kind == Traffic.Kind.POLICE and row.mode == 2:
			n = _fleet_halos._halo_pair(n, at, _fleet_origin.basis.get_euler().y + yaw, row.shape)
	_fleet_halos._halo_submit(n)


## [mesh, packed alpha (-1 for a plain mesh), paint, column x, turn, name, footprint in lineup space].
static func _lineup_layout() -> Array:
	var cars := Models.traffic_mesh(Traffic.Kind.CAR)
	var taxis := Models.traffic_mesh(Traffic.Kind.TAXI)
	var vans := Models.traffic_mesh(Traffic.Kind.VAN)
	var buses := Models.traffic_mesh(Traffic.Kind.BUS)
	var police := Models.police_mesh()
	var emergency := func(shape: int, lights: bool, x: float, turn: float, label: String) -> Array:
		return [police, Traffic.body_alpha(Traffic.Kind.POLICE, shape, lights), Traffic.police_paint(shape), x, turn, label]
	var player_row := [
		[null, -1, Color.WHITE, 0.0, 0.0, "player space"],
		emergency.call(0, false, -3.6, 0.0, "patrol, lights off"),
		emergency.call(0, true, 3.6, 0.0, "patrol, lights on"),
	]
	for shape in Models.TRAFFIC[Traffic.Kind.TAXI].size():
		var look: Dictionary = Models.TRAFFIC[Traffic.Kind.TAXI][shape]
		var x: float = [-10.8, -7.2, 7.2, 10.8][shape]
		player_row.append([taxis, shape, look["paint"][0], x, 0.0, look["name"]])
	var service_row := [
		emergency.call(1, true, -3.6, 0.0, "guard"),
		emergency.call(2, true, 0.0, 0.0, "ambulance"),
		emergency.call(3, true, 3.6, 0.0, "patrol van"),
	]
	for shape in Models.TRAFFIC[Traffic.Kind.VAN].size():
		var look: Dictionary = Models.TRAFFIC[Traffic.Kind.VAN][shape]
		var x: float = [-10.8, -7.2, 7.2, 10.8][shape]
		var alpha := Traffic.body_alpha(Traffic.Kind.VAN, shape, false, Traffic.DRESS_NONE, shape >= Models.VAN_TOW)
		service_row.append([vans, alpha, look["paint"][0], x, 0.0, look["name"]])
	var rival_row: Array = []
	for i in Rivals.RIVALS.size():
		var rival: Dictionary = Rivals.RIVALS[i]
		rival_row.append([Models.rival_mesh(rival["style"]), -1, Color.WHITE, (i - 2.5) * 3.6, 0.0,
				"rival " + str(rival["name"])])
	var meet_row: Array = []
	for i in StreetMeet.SHOW_MODELS.size():
		var kind: String = StreetMeet.SHOW_MODELS[i]
		meet_row.append([StreetMeet.car_mesh(kind), -1, Color.WHITE, (i - 2.5) * 3.6, 0.0, "meet " + kind])
	meet_row.append([StreetMeet.car_mesh("porsze"), -1, Color.WHITE, 9.0, PI, "quest porsze"])
	var bus_row := [
		[buses, Models.BUS_ARTIC, Color.WHITE, -7.2, 0.0, "bus"],
		[buses, Models.BUS_SOLO, Color.WHITE, -3.6, 0.0, "solo bus"],
		[Traffic.night_bus_mesh(), Models.BUS_SOLO, Color.WHITE, 0.0, 0.0, "solo bus, night sign"],
		[buses, Traffic.body_alpha(Traffic.Kind.BUS, Models.BUS_FIRE, true), Color.WHITE, 3.6, 0.0, "fire engine"],
		[Models.tram_mesh(true), -1, Color.WHITE, 7.2, 0.0, "tram cab car"],
	]
	var plain_row := [
		[cars, 1, "#24324a", 9.0, PI, "saloon rear"],
		emergency.call(0, false, -9.0, PI, "patrol rear, lights off"),
		emergency.call(0, true, -12.6, PI, "patrol rear, lights on"),
	]
	var learner_row: Array = []
	var wedding_row: Array = []
	var cabin_b_row: Array = []
	var cabin_c_row: Array = []
	var cabin_rows := [plain_row, cabin_b_row, cabin_c_row]
	var names := [
		["compact hatch", "city car", "small crossover"],
		["pilot saloon", "liftback", "2000s saloon"],
		["modern estate", "older wagon", "utility pickup"],
		["compact SUV", "coupé crossover", "MPV"],
	]
	var finishes := [[0, 3, 2], [1, 0, 1], [1, 0, 3], [2, 3, 0]]
	var swatches := [[12, 16, 5], [8, 17, 13], [24, 15, 20], [4, 18, 2]]
	for shape in Models.TRAFFIC[Traffic.Kind.CAR].size():
		var look: Dictionary = Models.TRAFFIC[Traffic.Kind.CAR][shape]
		var x := (shape - 1.5) * 3.6
		for cabin in 3:
			var paint := FleetLooks.pack(FleetLooks.SWATCHES[swatches[shape][cabin]], cabin, finishes[shape][cabin])
			cabin_rows[cabin].append([cars, shape, paint, x, 0.0, names[shape][cabin]])
		var paint: String = ["#b8bcc0", "#24324a", "#4c6650", "#2b2c2f"][shape]
		learner_row.append([cars, Traffic.body_alpha(Traffic.Kind.CAR, shape, false, Traffic.DRESS_ELKA),
				paint, x, 0.0, str(look["name"]) + ", learner"])
		wedding_row.append([cars, Traffic.body_alpha(Traffic.Kind.CAR, shape, false, Traffic.DRESS_WEDDING),
				paint, x, 0.0, str(look["name"]) + ", wedding"])

	# Reserve each row's deepest body plus a gap. The tram gets its own column in the bus row.
	var rows := [bus_row, rival_row, meet_row, service_row, player_row, plain_row, cabin_b_row, cabin_c_row, learner_row, wedding_row]
	var next_edge := 0.0
	var player_z := 0.0
	var entries: Array = []
	for row: Array in rows:
		var depth := 0.0
		for entry: Array in row:
			var half := _lineup_half_extents(entry[0], entry[1])
			depth = maxf(depth, half.y)
			entry.append(Rect2(Vector2(entry[3], 0.0) - half, half * 2.0))
		var z := next_edge + depth
		if row == player_row:
			player_z = z
		for entry: Array in row:
			entry[6].position.y += z
			entries.append(entry)
		next_edge = z + depth + 0.65
	for entry: Array in entries:
		entry[6].position.y -= player_z
	return entries


## The selected shape's mesh occupies these half-extents even when turned around.
static func _lineup_half_extents(mesh: Mesh, alpha: int) -> Vector2:
	if mesh == null:
		return Vector2(1.5, 3.0)
	var arrays := mesh.surface_get_arrays(0)
	var shape := alpha % 4 if alpha >= 0 else 0
	var half := Vector2.ZERO
	if shape == 0:
		for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			half = half.max(Vector2(absf(v.x), absf(v.z)))
	else:
		var data: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0 + shape - 1]
		for i in range(0, data.size(), 4):
			half = half.max(Vector2(absf(data[i]), absf(data[i + 2])))
	return half


static func _triangles(mesh: Mesh) -> int:
	var n := 0
	for k in mesh.get_surface_count():
		var arrays := mesh.surface_get_arrays(k)
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		n += (idx.size() if not idx.is_empty() else (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return n


## Loop 10a, --drive-into-water=X,Z: the car at X,Z, facing the nearest water at least 4 m past
## its edge (within 120 m), flat out, its collision off as if it had jumped the edge (a ramp, a
## glitch); the collision comes back on 3 m past the edge, and the splash and the tow follow.
## With `,wade` (the beaches, 2026-12-05) the collision stays on from the start: a natural bank
## has no wall, so the car must roll off the sand into the water by itself, sink and be towed.
func _start_water_test() -> void:
	var p := m.flags._water_test_at
	var best := Vector2.ZERO
	var best_r := 120.0
	for k in 72:
		var d := Vector2.from_angle(TAU * k / 72.0)
		var r := 2.0
		while r < best_r:
			var q := p + d * r
			if m.map.shore_distance(q.x, q.y) >= 4.0:
				best_r = r
				best = d
				break
			r += 1.0
	if best == Vector2.ZERO:
		print("water test: no water within 120 m of %.0f, %.0f" % [p.x, p.y])
		return
	m.car.global_position = Vector3(p.x, m.map.drive_height(p.x, p.y, m.map.terrain_height(p.x, p.y)), p.y)
	m.car.rotation.y = atan2(-best.x, -best.y)
	m.car.vel = Vector3.ZERO
	m.car.reset_physics_interpolation()
	var wade: bool = m.flags._water_test_wade
	m.car.collision_mask = 1 if wade else 0
	m.cam_focus = m.car.global_position
	m.water_test = 2 if wade else 1
	print("water test: from %.0f, %.0f towards the water %.0f m away (heading %03.0f°, %s); %s" % [p.x, p.y, best_r,
			fposmod(rad_to_deg(atan2(best.x, -best.y)), 360.0), "wading in, collision on" if wade else "collision off", m._activity()])


## Loop 10a: the water test drives flat out, straight on; collision back on past the edge.
func _water_test_frame() -> void:
	m.car.target_dir = Vector3.ZERO
	m.car.steer = 0.0
	m.car.throttle = 1.0
	m.car.braking = false
	var p := m.car.global_position
	if m.water_test == 1 and m.map.shore_distance(p.x, p.z) >= 3.0:
		m.car.collision_mask = 1
		m.water_test = 2


## The driving-feel loop, --ram-test: after 2 s of traffic, the moving car (not police, not a bus)
## with the longest straight run left on its lane gets the player's car put 14 m behind it, going
## 6 m/s faster; the stick then points along that lane (Point) at 65 km/h. Logs the hit (`traffic`'s
## daze), the rammed car's speed after the shove and how soon the player's car gets past it (its
## centre a car's length ahead along the lane), or that it never did in 10 s.
func _ram_test_frame(dt: float) -> void:
	_ram_t += dt
	if m.ram_test == 1:
		m.car.target_dir = Vector3.ZERO
		m.car.throttle = 0.0
		if _ram_t < 2.0 or m.traffic == null:
			return
		var best: Traffic.Driver = null
		var best_run := 60.0
		for d in m.traffic.drivers():
			if d.ghost or d.in_conn or d.parked or d.kind >= Traffic.Kind.BUS or d.v < 3.0 or d.s < 20.0:
				continue
			var run: float = m.graph.e_len[d.edge] - d.s
			if run > best_run:
				best_run = run
				best = d
		if best == null:
			if _ram_t > 12.0:
				print("ram test: no traffic car with 60 m of lane ahead in 12 s")
				m.ram_test = 3
			return
		var behind := m.graph.point_at(best.edge, best.s - 14.0, best.off)
		m.car.global_position = Vector3(behind.x, m.map.drive_height(behind.x, behind.y, best.pos.y), behind.y)
		m.car.rotation.y = best.yaw
		m.car.reset_physics_interpolation()
		m.car.vel = Vector3(-sin(best.yaw), 0.0, -cos(best.yaw)) * (best.v + 6.0)
		m.car.forward_speed = best.v + 6.0
		m.cam_focus = m.car.global_position
		_ram_driver = best
		_ram_dir = Vector3(-sin(best.yaw), 0.0, -cos(best.yaw))
		_ram_t = 0.0
		_ram_unsticks = m.car.unsticks
		m.ram_test = 2
		print("ram test: behind a traffic car at %.0f, %.0f going %.0f km/h (%.0f m of lane ahead)" % [best.pos.x,
				best.pos.z, best.v * 3.6, best_run])
		return
	var d: Traffic.Driver = _ram_driver
	# The lane's way at the start (the rammed car's own heading turns as it is shoved aside).
	var fwd := _ram_dir
	m.car.target_dir = fwd
	m.car.throttle = 0.6
	m.car.steer = 0.0
	m.car.braking = false
	if _ram_hit < 0.0 and d.daze > 0.0:
		_ram_hit = _ram_t
		print("ram test: hit at %.0f km/h, the car shoved to %.0f km/h" % [m.car.vel.length() * 3.6, d.v * 3.6])
	var ahead := (m.car.global_position - d.pos).dot(fwd)
	if _ram_hit >= 0.0 and ahead > d.length:
		print("ram test: past it %.1f s after the hit, unstuck %d×, the car at %.0f km/h" % [_ram_t - _ram_hit,
				m.car.unsticks - _ram_unsticks, m.car.vel.length() * 3.6])
		m.ram_test = 3
	elif _ram_t > 10.0 or not d.active:
		print("ram test: %s after 10 s (%.1f m behind, unstuck %d×)" % ["never hit it" if _ram_hit < 0.0 else "NEVER PAST it",
				-ahead, m.car.unsticks - _ram_unsticks])
		m.ram_test = 3


## The traffic loop, --tram-watch=N: keeps the car (and so the view) 30 m ahead of tram N and 20 m
## to its side, moved on as the tram draws level with that spot or gets 60 m from it.
func _tram_watch_frame() -> void:
	if m.trams == null or m.flags.tram_watch >= m.trams.trams.size():
		return
	var t: Trams.Tram = m.trams.trams[m.flags.tram_watch]
	var head := Vector2(t.pos.x, t.pos.z)
	if _tram_watch_at == Vector2.INF or head.distance_to(_tram_watch_at) < 22.0 or head.distance_to(_tram_watch_at) > 60.0:
		_tram_watch_at = head + t.dir * 30.0 + Vector2(-t.dir.y, t.dir.x) * 20.0
		m.car.collision_layer = 0
		m.car.collision_mask = 0
	m.car.global_position = Vector3(_tram_watch_at.x, t.pos.y + 0.5, _tram_watch_at.y)
	m.car.vel = Vector3.ZERO
	m.car.forward_speed = 0.0
	m.car.target_dir = Vector3.ZERO
	m.car.throttle = 0.0
	m.cam_focus = m.car.global_position


## Camera loop, --cam-test=NAME: the scheme, the camera behind the car, the car ghosting through
## walls (the camera is what is tested; a building in the way would end the moment early).
func _start_cam_test() -> void:
	if not m.cam_test in ["classic_turn", "point_release", "brake"]:
		print("cam test: unknown test '%s' (classic_turn, point_release, brake)" % m.cam_test)
		m.cam_test = ""
		return
	m.controls.scheme = Controls.POINT if m.cam_test == "point_release" else Controls.CLASSIC
	m.hud.set_scheme(m.controls.scheme)
	m._set_follow(true)
	m.car.collision_mask = 0
	m.car.vel = Vector3.ZERO
	m.car.forward_speed = 0.0
	m.cam_yaw = rad_to_deg(m.car.rotation.y)
	m.cam_yaw_target = m.cam_yaw
	m.cam_focus = m.car.global_position
	print("cam test: %s, %s, from %.0f, %.0f heading %03.0f°, %.1f s parked first" % [m.cam_test,
			Controls.NAMES[m.controls.scheme], m.car.global_position.x, m.car.global_position.z, Main._compass_yaw(m.car.rotation.y),
			Main.CAM_TEST_SETTLE])


## The camera test's inputs for this frame, through the scheme's own mapping (as a finger on the
## stick or the pedals would give them).
func _cam_test_frame(dt: float) -> void:
	_cam_t += dt
	_cam_phase_t += dt
	var stick := Vector2.ZERO
	var gas := false
	var brake := false
	var kmh := absf(m.car.forward_speed) * 3.6
	var heading := Main._compass_yaw(m.car.rotation.y)
	if _cam_t < Main.CAM_TEST_SETTLE:
		m.controls.drive(m.car, stick, false, {}, false, false, m.cam_yaw, dt)
		return
	var phase := _cam_phase
	match m.cam_test:
		"classic_turn":
			# Up to 50 km/h straight on, then a 90° right turn (a driver's hands: full lock until
			# 25° short, easing back to the middle), the gas keeping it near 50.
			gas = kmh < 50.0
			if _cam_phase == 0 and kmh >= 50.0:
				_cam_phase = 1
				_cam_aim = heading + 90.0
			if _cam_phase >= 1:
				var err := wrapf(_cam_aim - heading, -180.0, 180.0)
				stick = Vector2(clampf(err / 25.0, -1.0, 1.0), 0.0)
				if _cam_phase == 1 and absf(err) < 3.0:
					_cam_phase = 2
		"point_release":
			# Up to 50 km/h pointing straight up the screen, then the stick held to the screen's right
			# (90° right of the car: the camera is behind it) for 2.5 s, then let go.
			if _cam_phase == 0:
				stick = Vector2(0.0, -1.0)
				if kmh >= 50.0:
					_cam_phase = 1
			if _cam_phase == 1:
				stick = Vector2(1.0, 0.0)
				if _cam_phase_t >= 2.5:
					_cam_phase = 2
		"brake":
			# Flat out to 90 km/h, then the brake to a stop.
			if _cam_phase == 0:
				gas = true
				if kmh >= 90.0:
					_cam_phase = 1
			if _cam_phase == 1:
				# (Held on at a standstill the brake would reverse: let go once stopped.)
				brake = true
				if kmh < 0.5:
					_cam_phase = 2
					brake = false
	if _cam_phase != phase:
		_cam_phase_t = 0.0
		print("cam test: phase %d at %.2f s (frame %d), %.0f km/h, heading %03.0f°" % [_cam_phase, _cam_t - Main.CAM_TEST_SETTLE,
				m.frame, kmh, heading])
	m.controls.drive(m.car, stick, stick != Vector2.ZERO, {}, gas, brake, m.cam_yaw, dt)


## Camera loop, --cam-log: one `cam:` line every CAM_LOG_EVERY frames (the turn rate is the
## fastest since the last line).
func _cam_log_frame(dt: float) -> void:
	if _cam_last_yaw != INF and dt > 0.0:
		_cam_turn_max = maxf(_cam_turn_max, absf(wrapf(m._view_yaw - _cam_last_yaw, -180.0, 180.0)) / dt)
	_cam_last_yaw = m._view_yaw
	# This frame's number as the screenshots count it (frame is counted up after the camera).
	var f := m.frame + 1
	if f % Main.CAM_LOG_EVERY != 0 and not m.fcam.switching:
		return
	var vehicle: Node3D = m.heli if m.flying else m.car
	var pos := vehicle.get_global_transform_interpolated().origin
	var screen := m.get_viewport().get_visible_rect().size
	var on := m.cam.unproject_position(pos) * float(m.view.stretch_shrink)
	var kmh: float = (m.heli.speed() if m.flying else absf(m.car.forward_speed)) * 3.6
	var held: bool = m._heli_held if m.flying else m.controls.held or m.hud.stick_active()
	print("cam: frame %d %s %s%s finger %s | %3.0f km/h heading %05.1f° camera %05.1f° (off %+5.1f°) turning %3.0f°/s | car on screen %4.0f,%4.0f px (%+4.0f,%+4.0f from the middle) | view %5.1f m %s/%s %s forced %d" % [
			f, "heli" if m.flying else Controls.KEYS[m.controls.scheme], "follow" if m.follow else "fixed",
			" test %s/%d" % [m.cam_test, _cam_phase] if m.cam_test != "" else "", "down" if held else "up", kmh,
			Main._compass_yaw(vehicle.rotation.y), Main._compass_yaw(deg_to_rad(m._view_yaw)),
			wrapf(Main._compass_yaw(deg_to_rad(m._view_yaw)) - Main._compass_yaw(vehicle.rotation.y), -180.0, 180.0), _cam_turn_max,
			on.x, on.y, on.x - screen.x * 0.5, on.y - screen.y * 0.5, m.cam.size,
			m._camera_name, m._camera_source, ("wait" if m.fcam.cut else "travel") if m.fcam.switching else "steady",
			m.streamer.forced if m.streamer != null else 0])
	_cam_turn_max = 0.0


## --clicks: press on frame F, release on F + 2 (through Input, as a real click would come).
## --pin=X,Z (2026-12-03): the picked place there as the target, once the world is up.
func _inject_clicks() -> void:
	if m.flags.pin_flag != Vector2.INF and not _pin_done and m._started:
		_pin_done = true
		m.quest_pin = {"at": m.flags.pin_flag, "id": "pin", "group": "pin", "line": 0, "colour": Color("#ffb347")}
		print("pin: the target at %d,%d" % [roundi(m.flags.pin_flag.x), roundi(m.flags.pin_flag.y)])
	for c in m.flags.clicks:
		if m.frame != c.z and m.frame != c.z + 2:
			continue
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = Vector2(c.x, c.y)
		e.global_position = e.position
		e.pressed = m.frame == c.z
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if e.pressed else 0
		Input.parse_input_event(e)
		print("click %s at %d,%d (frame %d)" % ["down" if e.pressed else "up", c.x, c.y, m.frame])
	for d in m.flags.drags:
		var at := Vector2(d[0], d[1])
		var step := m.frame - d[2]
		if step < 0 or m.frame > d[5]:
			continue
		if step == 0 or m.frame == d[5]:
			var b := InputEventMouseButton.new()
			b.button_index = MOUSE_BUTTON_LEFT
			b.pressed = step == 0
			b.position = at + (Vector2(d[3], d[4]) if m.frame == d[5] else Vector2.ZERO)
			b.global_position = b.position
			b.button_mask = MOUSE_BUTTON_MASK_LEFT if b.pressed else 0
			Input.parse_input_event(b)
		elif step <= 10:
			var m := InputEventMouseMotion.new()
			m.button_mask = MOUSE_BUTTON_MASK_LEFT
			m.position = at + Vector2(d[3], d[4]) * (step / 10.0)
			m.global_position = m.position
			m.relative = Vector2(d[3], d[4]) / 10.0
			Input.parse_input_event(m)


## --bench: 300 frames to settle (traffic fills in), then the average of 600 (--bench-frames=)
## on the ghost route; --probe: the same where the car stands. Wall-clock time between frames,
## not dt (delta smoothing snaps dt to the display's refresh interval). The first line keeps
## the format of the bench before loop 2b, so old and new code compare like with like.
func _bench_frame() -> void:
	if _bench_done:
		return
	if m.flags.hud_load:
		_hud_load_frame()
	var folk: BenchFolk = m.crowds.bench_folk if m.crowds != null else null
	if folk != null and m.flags.folk_drill:
		folk.drill(Time.get_ticks_msec() / 1000.0)
	if m._measure_t0 == 0:
		if m.frame < m._bench_settle and Time.get_ticks_msec() - m._bench_t0 < Main.SETTLE_SECONDS * 1000.0:
			return
		m._measure_t0 = Time.get_ticks_msec()
		m._stats.start()
		if folk != null:
			folk.measure()
		return
	m._stats.sample()
	if m.flags.probe:
		_game_loop_usec.append(float(m._main_usec))
	if m.sfx != null:
		var peaks := Sfx.bus_peaks()
		for bus in _meters:
			_meters[bus] += peaks[bus]
			_meter_top[bus] = maxf(_meter_top[bus], peaks[bus])
	if m._stats.frames.size() < m.flags._bench_frames and Time.get_ticks_msec() - m._measure_t0 < m.flags._bench_seconds * 1000.0:
		return
	_bench_done = true
	var r := m._stats.report()
	var n := float(m._stats.frames.size())
	var us := func(k: String) -> float: return r.get("us:" + k, 0.0) / 1000.0
	var what := "probe" if m.flags.probe else "bench"
	print("%s: %.2f ms/frame (%.0f fps, worst %.1f ms) over %d frames · scripts: traffic %.2f + trams %.2f + people %.2f = %.2f ms, side jobs + eggs %.3f ms, sound %.3f ms · 3D view: GPU %.2f ms, render CPU %.2f ms · %.0f cars on screen, %.0f driving · %s · %s · %s · quality %s" % [
			what, r["ms"], r["fps"], r["worst"], r["frames"],
			us.call("traffic"), us.call("trams"), us.call("people"), us.call("traffic") + us.call("trams") + us.call("people"),
			us.call("jobs+eggs"), us.call("sound"), r["gpu"], r["render_cpu"],
			r.get("n:cars on screen", 0.0), r.get("n:driving", 0.0), "no traffic" if m.traffic == null else "traffic on", TimeOfDay.NAMES[m.tod.mode],
			Weather.NAMES[m.weather.state], Main.QUALITY[m.quality]["name"] + " · traffic " + Settings.TRAFFIC_NAMES[m.traffic_level]])
	m._stats.header = m._bench_header("probe" if m.flags.probe else "bench route (--bench)")
	m._stats.notes = m._governor_notes()
	var text := m._stats.text(r)
	for line in text.split("\n"):
		print("%s detail: %s" % [what, line])
	m._print_old_late(r)
	if folk != null:
		print("%s bench people: %s" % [what, folk.measured(m._stats.frames.size())])
	if m.flags.probe:
		_game_loop_usec.sort()
		var median := (_game_loop_usec[floori((n - 1.0) * 0.5)] + _game_loop_usec[floori(n * 0.5)]) * 0.5
		var p95 := _game_loop_usec[ceili(n * 0.95) - 1]
		print("probe game loop: %.3f ms median, %.3f ms p95" % [median / 1000.0, p95 / 1000.0])
		if m.barrier_cull != null and not m.barrier_cull.spent_usec.is_empty():
			var c := m.barrier_cull.spent_usec.duplicate()
			c.sort()
			print("probe barrier cull: %.0f µs median, %.0f µs p95 over %d tests (%d frames)" % [
					c[c.size() / 2], c[ceili(c.size() * 0.95) - 1], c.size(), n])
		print("probe view: %s" % _view_census())
	if m.flags.hud_load:
		print("%s hud load: of %d frames, message up in %d, one bubble or more in %d, two in %d" % [what, int(n),
				_hud_load_frames["message"], _hud_load_frames["one bubble"], _hud_load_frames["two bubbles"]])
	m._write_bench_result(text)
	print("bench audio peaks, mean / loudest dBFS (-200 = silent or no audio device): Master %.1f / %.1f · Music (radio) %.1f / %.1f · SFX %.1f / %.1f · Ambience %.1f / %.1f" % [
			_meters["Master"] / n, _meter_top["Master"], _meters["Music"] / n, _meter_top["Music"],
			_meters["SFX"] / n, _meter_top["SFX"], _meters["Ambience"] / n, _meter_top["Ambience"]])
	m.get_tree().quit()


## --hud-load: the driving screen at its fullest, the same on every run, so that two builds can be
## compared. The lines go through the game's own requests (hud.toast, bubbles.say), so each build
## places them its own way; the result line says how many measured frames really had them.
func _hud_load_frame() -> void:
	var now := Time.get_ticks_msec()
	m.hud.show_status("Pawilon Muzeum", "%d%%" % (99 - now / 1000 % 60), "%d m" % (900 - now / 100 % 600),
			"", 0.5, Color.GOLD)
	if not m.hud.toast_is(_hud_load_text) and now >= _hud_load_toast_at:
		_hud_load_toast_at = now + 500
		m.hud.toast(_hud_load_text, "Order on its way, sauce goes right")
	if now >= _hud_load_at:
		_hud_load_at = now + 4000
		var at := m.car.global_position
		m.bubbles.say(at + Vector3(5.0, 2.6, 0.0), "", "Kompot. Był.", "Compote. Was.", 5.0)
		m.bubbles.say(at + Vector3(-5.0, 2.6, -4.0), "", "Gołąb patrzy na kebaba.", "The pigeon is eyeing the kebab.", 5.0)
	if m._measure_t0 == 0:
		return
	_hud_load_frames["message"] += int(m.hud.toast_is(_hud_load_text))
	_hud_load_frames["one bubble"] += int(m.bubbles.count() >= 1)
	_hud_load_frames["two bubbles"] += int(m.bubbles.count() >= 2)


## A node's name for the census, its script's when it was never named.
func _owner_name(n: Node) -> String:
	var script := n.get_script() as Script
	return script.resource_path.get_file().get_basename() if String(n.name).begins_with("@") and script != null else String(n.name)


## Loop 2b, --probe: what stands in the camera's view: nodes and instances, shadow casters,
## distinct materials and shaders (each shader brings its own pipelines).
func _view_census() -> String:
	var planes := m.cam.get_frustum()
	var mats := {}
	var shaders := {}
	var nodes := 0
	var instances := 0
	var casters := 0
	var caster_instances := 0
	var kinds := {}
	var kind_tris := {}
	var proxy_n := 0
	var proxy_tris := 0
	var tower_only := 0
	var tower_keys := {}
	var stack: Array[Node] = [m.sv]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var g := n as GeometryInstance3D
		if g == null or not g.is_visible_in_tree():
			continue
		var box: AABB = g.global_transform * g.get_aabb()
		var inside := true
		for pl: Plane in planes:
			# Outside when every corner lies in front of one of the frustum's planes.
			var out := true
			for k in 8:
				if not pl.is_point_over(box.get_endpoint(k)):
					out = false
					break
			if out:
				inside = false
				break
		if not inside:
			continue
		# Loop 3d-2b: a node past its visibility range isn't drawn.
		if g.visibility_range_end > 0.0 and m.cam.global_position.distance_to(box.get_center()) > g.visibility_range_end:
			continue
		nodes += 1
		var count := 1
		var mesh: Mesh = (g as MeshInstance3D).mesh if g is MeshInstance3D else null
		# Loop 3d-2b: what a far level could take: draws of sectors in view only by their towers.
		var sector_root := g.get_parent()
		while sector_root != null and sector_root.get_parent() != null and sector_root.get_parent().name != "Sectors":
			sector_root = sector_root.get_parent()
		if m.streamer != null and sector_root != null and sector_root.get_parent() != null and sector_root.get_parent().name == "Sectors":
			var parts := String(sector_root.name).trim_prefix("s_").split("_")
			var key := Vector2i(int(parts[0]), int(parts[1]))
			if not m.streamer.ground_in_view(key, 0.0, 25.0, planes):
				tower_only += 1
				tower_keys[key] = true
		# Loop 3d-2b: the far level (the sectors' proxies) on its own line.
		if g.get_parent().name == "Proxies" and mesh != null and mesh.get_surface_count() > 0:
			proxy_n += 1
			for k in mesh.get_surface_count():
				proxy_tris += mesh.surface_get_array_index_len(k) / 3
		if g is MultiMeshInstance3D:
			var mm := (g as MultiMeshInstance3D).multimesh
			count = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			mesh = mm.mesh
		var mat_name := "-"
		if g.material_override is ShaderMaterial:
			mat_name = (g.material_override as ShaderMaterial).shader.resource_path.get_file().get_basename()
		elif g.material_override != null:
			mat_name = g.material_override.get_class()
		var kind := "%s %s %s %d" % ["MMI" if g is MultiMeshInstance3D else g.get_class(), mat_name,
				_owner_name(g.get_parent()).left(16), mesh.get_surface_count() if mesh != null else 0]
		if mesh is ArrayMesh and mesh.get_surface_count() > 0 and g is MultiMeshInstance3D:
			kind += " v%d" % mesh.surface_get_array_len(0)
		kinds[kind] = kinds.get(kind, 0) + 1
		if mesh is ArrayMesh:
			for k in mesh.get_surface_count():
				kind_tris[kind] = int(kind_tris.get(kind, 0)) + count * maxi(mesh.surface_get_array_index_len(k), 0 if mesh.surface_get_array_index_len(k) > 0 else mesh.surface_get_array_len(k)) / 3
		instances += count
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			casters += 1
			caster_instances += count
		var list: Array[Material] = []
		if g.material_override != null:
			list.append(g.material_override)
		elif g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
			var mi := g as MeshInstance3D
			for k in mi.mesh.get_surface_count():
				var m := mi.get_active_material(k)
				if m != null:
					list.append(m)
		for m in list:
			mats[m.get_instance_id()] = true
			shaders[(m as ShaderMaterial).shader.resource_path.get_file() if m is ShaderMaterial else m.get_class()] = true
	var parts := PackedStringArray()
	for k in kinds:
		parts.append("%s ×%d %.1fk tris" % [k, kinds[k], int(kind_tris.get(k, 0)) / 1000.0])
	var far := ""
	if m.streamer != null:
		far = "\nprobe far level: %d proxies in view, %d triangles; %d sectors in full detail; %d nodes in view from %d sectors whose ground and low buildings are out of it" % [proxy_n, proxy_tris,
				m.streamer.loaded().size(), tower_only, tower_keys.size()]
	return "%d nodes (%d instances) in view, %d shadow-casting nodes (%d instances), %d materials, %d shaders: %s\nprobe kinds: %s%s" % [
			nodes, instances, casters, caster_instances, mats.size(), shaders.size(), ", ".join(PackedStringArray(shaders.keys())),
			" | ".join(parts), far]


func _stop_step() -> void:
	if m.flags.stops.is_empty() or m.frame < 120 or _stop_busy or _stop_at >= m.flags.stops.size():
		return
	_stop_busy = true
	var s: Array = m.flags.stops[_stop_at]
	var at := Vector3(s[0], m.map.ground_height(s[0], s[1]), s[1])
	m.car.relocate(Transform3D(m.car.global_basis, at))
	m.cam_yaw = s[2]
	m.cam_yaw_target = s[2]
	m.camera_pitch = s[3]
	m.base_size = s[4]
	m._view_size = s[4]
	m.cam.size = s[4]
	m.cam_focus = m.car.global_position
	# Count drawn frames, not game frames: a hidden window can draw far less often than it runs.
	for i in Main.STOP_DRAWS:
		await RenderingServer.frame_post_draw
	m.get_viewport().get_texture().get_image().save_png(m.flags.out_dir.path_join("%s.png" % s[5]))
	_stop_at += 1
	_stop_busy = false
	print("stops: %d / %d %s at %.0f,%.0f" % [_stop_at, m.flags.stops.size(), s[5], m.car.global_position.x, m.car.global_position.z])
	if _stop_at >= m.flags.stops.size():
		_quit_quietly()


func _capture(n: int) -> void:
	await RenderingServer.frame_post_draw
	if m.flags.ghost_debug > 0:
		var px: Vector4 = m.fcam.ghost_px * float(m.view.stretch_shrink)
		print("ghost: frame %d centre %.1f %.1f radii %.1f %.1f (screen px)" % [n, px.x, px.y, px.z, px.w])
	var img := m.get_viewport().get_texture().get_image()
	# A missing --out folder used to end the run with code 0 and no PNG: make it, and fail loudly.
	var dir := ProjectSettings.globalize_path(m.flags.out_dir)
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var name := "shot_%04d.png" % n
	if not m.flags.shot_spots.is_empty():
		name = "%s_%04d.png" % [m.flags.shot_spots[_spot_i][0], n - _spot_base]
		if not m.flags.grade_sweep.is_empty():
			var tg: Array = m.flags.grade_sweep[_sweep_i]
			name = "%s_%s_%s.png" % [m.flags.shot_spots[_spot_i][0], tg[0], tg[1]]
	var err := img.save_png(m.flags.out_dir.path_join(name))
	if err != OK:
		printerr("shots: could not write %s (error %d)" % [m.flags.out_dir.path_join(name), err])
		m.get_tree().quit(1)
		return
	m._shots_saved.append(n)
	if n == m.shots.max():
		if not m.flags.grade_sweep.is_empty():
			# The next [time, look] pair at this spot; after the last, the first again and on.
			_sweep_i = (_sweep_i + 1) % m.flags.grade_sweep.size()
			var tg: Array = m.flags.grade_sweep[_sweep_i]
			m.tod.set_mode(TimeOfDay.parse(tg[0]), true)
			m.tod.set_grade(tg[1])
			if _sweep_i > 0:
				var shift: int = m.frame - _spot_base
				_spot_base = m.frame
				for i in m.shots.size():
					m.shots[i] += shift
				return
		if _spot_i + 1 < m.flags.shot_spots.size():
			_next_spot()
			return
		_quit_quietly()  # sweep 2: was get_tree().quit()


## --spots: moves the car (and the camera, with no blend) to the next spot and shifts the shot
## frames by the frames spent so far, so each spot gets the same settle time as the first.
func _next_spot() -> void:
	_spot_i += 1
	var sp: Array = m.flags.shot_spots[_spot_i]
	if not m.flags._cams.is_empty():
		m._apply_cam(_spot_i)
		_set_furniture_halo()
	var p: Vector2 = sp[1]
	var at := Vector3(p.x, m.map.ground_height(p.x, p.y), p.y)
	var basis := m.car.global_basis if sp[2] == INF else Basis(Vector3.UP, -deg_to_rad(sp[2]))
	m.car.relocate(Transform3D(basis, at))
	m.cam_focus = m.car.global_position
	# The same view as the first spot (and as a single --at run): keep the camera's yaw, since
	# _cut_camera turns a following camera behind the car.
	var yaw := m.cam_yaw
	var yaw_target := m.cam_yaw_target
	m._cut_camera()
	m.cam_yaw = yaw
	m.cam_yaw_target = yaw_target
	var shift: int = m.frame - _spot_base
	_spot_base = m.frame
	for i in m.shots.size():
		m.shots[i] += shift
	print("shots: spot %s at %.0f, %.0f (frame %d, shots %s)" % [sp[0], p.x, p.y, m.frame, str(m.shots)])


## Sweep 2: windowed `--shots` runs sometimes ended with "8 ObjectDB instances were leaked at
## exit" / "4 resources still in use": the sounds playing at the quit, still held by the audio
## server. That was every quit's problem, headless ones too (build 19's gate, 2026-12-06), so
## quiet_quit.gd now stops the sounds and lets them go at the exit of every run; this is a plain quit.
func _quit_quietly() -> void:
	m.get_tree().quit()


## --spots: the car to a spot (x, z, heading in degrees), standing, the view on it.
func _jump_to_spot(s: Vector3) -> void:
	var at := Vector3(s.x, m.map.ground_height(s.x, s.y), s.y)
	m.car.relocate(Transform3D(Basis(Vector3.UP, -deg_to_rad(s.z)), at))
	m._cut_camera()
	# The sectors round the spot in at once, colliders and all, as the whole city has them.
	if m.streamer != null:
		m.streamer.finish_view(m.cam_focus, m.cam)
	print("spot: %.1f, %.1f heading %.0f at frame %d" % [s.x, s.y, s.z, m.frame])


## --stream-soak: a serpentine over every sector's middle (row by row), inside the map.
func _soak_tour(data: Dictionary) -> Array[Vector2]:
	var b: Array = data["bounds"]
	var inner := Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1]).grow(-60.0)
	var rows := {}
	for key in m.streamer.keys:
		var c := (Vector2(key) + Vector2(0.5, 0.5)) * SectorStreamer.SECTOR
		c = c.clamp(inner.position, inner.end)
		if not m.map.in_map(c, -60.0):
			continue  # map north: a sector's middle in the corner left outside
		if not rows.has(key.y):
			rows[key.y] = []
		rows[key.y].append(c)
	var route: Array[Vector2] = []
	var ys := rows.keys()
	ys.sort()
	for r in ys.size():
		var row: Array = rows[ys[r]]
		row.sort_custom(func(a: Vector2, c: Vector2) -> bool: return a.x < c.x if r % 2 == 0 else a.x > c.x)
		for p: Vector2 in row:
			route.append(p)
	return route


## Loop 3d-2b, --stream-pass: the helicopter west to east across the map's middle north of the
## centre (the Palace, the river, Praga); the car east to west south of it.
func _pass_route(data: Dictionary) -> Array[Vector2]:
	var b: Array = data["bounds"]
	var inner := Rect2(b[0], b[1], b[2] - b[0], b[3] - b[1]).grow(-120.0)
	if m.flags._pass_kind == "heli":
		return [Vector2(inner.position.x, -300.0), Vector2(inner.end.x, -300.0)]
	if m.flags._pass_kind == "car":
		return [Vector2(inner.end.x, 250.0), Vector2(inner.position.x, 250.0)]
	# The loading fix's passes start at the spawn (route[0]); look's points are its targets, jump's
	# where the car is put.
	var spawn: Dictionary = data.get("spawn", {})
	var route: Array[Vector2] = [Vector2(float(spawn.get("x", 0.0)), float(spawn.get("z", 0.0)))]
	var points: Array = []
	match m.flags._pass_kind:
		"heli-low", "start", "switch":
			points = [[300, 279], [300, -800], [-1400, -800], [-1400, 900]]
			# start: the first two legs (the first minute matters); switch: the car's leg and two flown.
			points = points.slice(0, {"heli-low": 4, "start": 2, "switch": 3}[m.flags._pass_kind])
		"look":
			points = [[-300, 280], [-900, -750], [-2400, 600], [1000, -500], [1900, -900], [-2900, 1500]]
		"jump":
			points = [[500, -300], [-2500, -1200], [1500, 900], [-300, 1300], [-1500, -1700], [1200, -1500]]
		_:
			push_warning("--stream-pass=%s: no such pass (heli, car, heli-low, start, switch, look, jump)" % m.flags._pass_kind)
	for q: Array in points:
		route.append(Vector2(float(q[0]), float(q[1])).clamp(inner.position, inner.end))
	return route


## --stream-soak, each frame: the car (then the helicopter) along the tour at 22 m/s, through
## buildings like the mission autopilot; the view 1x, then wide (220 m), every 20 s.
func _soak_frame(dt: float) -> void:
	_soak_t += dt
	if m.flags._pass_kind in ["look", "jump"]:
		if m._pass_frames < 0 and _soak_t >= Main.PASS_EVENT_S * m._soak_route.size():
			m._soak_minutes = _soak_t / 60.0  # the last look or jump had its PASS_EVENT_S: report
	elif m.flags._pass_kind != "" and m._soak_leg >= m._soak_route.size():
		m._soak_minutes = _soak_t / 60.0  # the pass is over: report as the soak does
	if _soak_t >= m._soak_minutes * 60.0:
		print("stream soak: %.0f s over %d sectors: %s" % [_soak_t, m.streamer.keys.size(), m.streamer.summary()])
		if m.soft_things != null:
			print("stream soak: soft things hardened %d sectors, %.2f ms on average, %.2f ms the most, %d with faces made (TD-26: 0)" % [m.soft_things.harden_count,
					m.soft_things.harden_usec / 1000.0 / maxf(m.soft_things.harden_count, 1), m.soft_things.harden_most / 1000.0,
					m.soft_things.harden_made])
		var numbers := m.streamer.stats()
		numbers["governor"] = "%s, %d changes%s" % [m.governor.state(), m.governor.changes, ", held" if m.governor.held else ""]
		print("stream soak stats: " + JSON.stringify(numbers))
		# Loop G0+: the numbers also go to a file (as the bench's card does), written and closed
		# here: on the iPhone get_tree().quit() does nothing and the app is stopped from outside,
		# so the log's tail is never certain; tools/device_run.sh copies this file back.
		var f := FileAccess.open("user://stream_soak_result.txt", FileAccess.WRITE)
		if f != null:
			f.store_string("stream soak: %.0f s over %d sectors: %s\nstream soak stats: %s\n" % [
					_soak_t, m.streamer.keys.size(), m.streamer.summary(), JSON.stringify(numbers)])
			f.close()
		m._soak_minutes = 0.0
		m.get_tree().quit()
		return
	if m._soak_route.is_empty():
		return
	if m.flags._pass_kind != "" and m._pass_frames >= 0:
		# The pass starts at its route's start: the vehicle put there, the view finished once the
		# camera has caught up (its zoom too) and the streamer has nothing left to load, and the
		# numbers counted from then on.
		m._pass_frames += 1
		var s0: Vector2 = m._soak_route[0]
		if m._pass_frames == 1:
			# Facing along the route, so the camera has turned there before the numbers count.
			var d: Vector2 = m._soak_route[1] - s0
			var yaw := atan2(-d.x, -d.y)
			m.car.rotation.y = yaw
			if m.flying:
				var alt := m.flags._start_alt if m.flags._start_alt > 0.0 else Heli.CRUISE
				m.heli.place(Vector3(s0.x, m.map.ground_height(s0.x, s0.y) + alt, s0.y), yaw, alt)
			else:
				m.car.collision_mask = 0
				m.car.global_position = Vector3(s0.x, m.map.drive_height(s0.x, s0.y, 0.0), s0.y)
				m.car.reset_physics_interpolation()
			m._cut_camera()
			if m.flying:
				m.cam_focus = m.heli.global_position
			m._soak_leg = 1
		elif m._pass_frames >= 180 and (m.streamer.idle() or m._pass_frames >= 1200):
			m.streamer.finish_view(m.cam_focus, m.cam)
			m.streamer.reset_stats()
			_soak_t = 0.0
			m._pass_frames = -1
		return
	if m.flags._pass_kind == "car":
		m.base_size = FollowCamera.DEFAULT_SIZE * (1.0 + FollowCamera.SPEED_ZOOM)  # the view at top speed
	elif m.flags._pass_kind == "heli":
		m.base_size = FollowCamera.DEFAULT_SIZE
		m.heli.alt_target = Heli.MAX_HEIGHT
	elif m.flags._pass_kind != "":
		m.base_size = FollowCamera.DEFAULT_SIZE  # the helicopter keeps its height (it climbs over a tower)
	else:
		m.base_size = FollowCamera.DEFAULT_SIZE if int(_soak_t / 20.0) % 2 == 0 else 220.0
		if not m.flying and _soak_t > m._soak_minutes * 40.0:
			m._take_off(Heli.CRUISE)
	if m.flags._pass_kind in ["look", "jump"]:
		_pass_event()
		return
	if m.flags._pass_kind != "" and m._soak_leg >= m._soak_route.size():
		return
	if m.flags._pass_kind == "switch" and not m.flying and m._soak_leg >= 2:
		m._take_off(Heli.CRUISE)  # the loading fix: the car's first leg done, the helicopter flies on
	var target: Vector2 = m._soak_route[m._soak_leg % m._soak_route.size()]
	var pos := m._vehicle_position()
	var to := Vector2(target.x - pos.x, target.y - pos.z)
	if to.length() < 25.0:
		m._soak_leg += 1
		if m.flags._pass_kind != "":
			print("stream pass: leg %d done at frame %d (%.0f s)" % [m._soak_leg - 1, m.frame, _soak_t])
		return
	if m.flying:
		m.heli.input_dir = Vector3(to.x, 0.0, to.y).normalized()
		m.heli.climb = 1.0 if m.heli.blocked else 0.0
		return
	var step := to.normalized() * (Main.PASS_CAR_SPEED if m.flags._pass_kind in ["car", "switch"] else 22.0) * dt
	m.car.collision_mask = 0
	m.car.vel = Vector3.ZERO
	m.car.global_position = Vector3(pos.x + step.x, m.map.drive_height(pos.x + step.x, pos.z + step.y, pos.y), pos.z + step.y)
	m.car.rotation.y = atan2(-to.x, -to.y)


func _pass_tally() -> String:
	var n := m.streamer.missing_frames - _pass_missing
	_pass_missing = m.streamer.missing_frames
	return "%d frames with a proxy in the view since the last" % n


## The loading fix, --stream-pass=look|jump: every PASS_EVENT_S (from the pass's start) the next
## route point: a look at it (camera_shots.gd, as a new target gets; the helicopter hovers), or the
## car put there (as a tow does: no view finished first). The car stays where it was put.
func _pass_event() -> void:
	var due := int(_soak_t / Main.PASS_EVENT_S) + 1
	if m.flying:
		m.heli.input_dir = Vector3.ZERO
		m.heli.climb = 0.0
	if m.flags._pass_kind == "jump":
		var at: Vector2 = m._soak_route[mini(m._soak_leg - 1, m._soak_route.size() - 1)]
		if m._soak_leg < due and m._soak_leg < m._soak_route.size():
			at = m._soak_route[m._soak_leg]
			m._soak_leg += 1
			m.car.global_position = Vector3(at.x, m.map.drive_height(at.x, at.y, 0.0), at.y)
			m.car.reset_physics_interpolation()
			m._cut_camera()
			print("stream pass: jump to %.0f, %.0f at frame %d (%s)" % [at.x, at.y, m.frame, _pass_tally()])
		m.car.collision_mask = 0
		m.car.vel = Vector3.ZERO
		m.car.forward_speed = 0.0
		m.car.global_position = Vector3(at.x, m.map.drive_height(at.x, at.y, 0.0), at.y)
		return
	if m._soak_leg < due and m._soak_leg < m._soak_route.size() and not m.moments.playing() and m._look_queued.is_empty():
		var t: Vector2 = m._soak_route[m._soak_leg]
		m._soak_leg += 1
		var p := m._vehicle_position()
		m._queue_look(Vector3(p.x, m.map.ground_height(p.x, p.z), p.z), Vector3(t.x, m.map.ground_height(t.x, t.y), t.y))
		print("stream pass: look at %.0f, %.0f at frame %d (%s)" % [t.x, t.y, m.frame, _pass_tally()])


## --push-parked and --smash-fence (step 8a's and W6's shots; main.gd's frame): the push once the
## sector's cars are in; the next smash once its camera spot is on and its frame (from that spot's
## start) has come.
func _soft_shots_frame() -> void:
	if m.soft_things == null:
		return
	if not _push_parked_done and m.flags._flag_push_parked != Vector2.INF and m.soft_things.car_count() > 0:
		_push_parked_done = true
		var pushed_id := m.soft_things.push_near(m.flags._flag_push_parked, 7.0)
		print("push-parked: %s" % (pushed_id if pushed_id != "" else "no parked car near %s can move" % m.flags._flag_push_parked))
	var smashes: Array[Vector4] = m.flags._flag_smash_fence
	if _smash_done >= smashes.size() or _spot_i != _smash_done or m.frame - _spot_base < int(smashes[_spot_i].z):
		return
	var sf := smashes[_spot_i]
	_smash_done += 1
	var n := m.soft_things.smash_near(Vector2(sf.x, sf.y), Vector2.from_angle(deg_to_rad(sf.w)), 15.0)
	print("smash-fence: %d panels near %.0f, %.0f at frame %d (%d panel pieces written so far)" % [n, sf.x, sf.y, m.frame,
			m.panel_states.writes])


## The normal streamer gets an empty callback. A place pass selects its origin with the same graph
## the traffic will use, before the streamer loads initial sectors.
func _place_start_callback() -> Callable:
	return _place_start if not m.flags.place_pass.is_empty() else Callable()


func _place_start(city: Node3D, data: Dictionary) -> Vector3:
	if _street == null or not _street.place_mode:
		return m.start_at
	var pass_id := m.flags.place_pass
	var id := pass_id.left(-1)
	var reverse := pass_id.ends_with("b")
	if not PLACE_MANIFEST.has(id) or (not reverse and not pass_id.ends_with("a")):
		_place_error = "unknown pass"
	elif not m.flags.street_route.is_empty():
		_place_error = "place pass and street route are mutually exclusive"
	elif not data.has("graph"):
		_place_error = "city has no lane graph"
	else:
		m.graph = LaneGraph.new(data["graph"], city)
		_place_track = _place_route(id, reverse)
		if _place_track != null:
			var p := _place_track.pts[0]
			var dir := (_place_track.point_along(2.0) - p).normalized()
			m.start_at = Vector3(p.x, _place_height(0.0), p.y)
			m.start_heading = rad_to_deg(atan2(dir.x, -dir.y))
			return m.start_at
		_place_error = "no legal second approach" if reverse else "no legal approach"
	_place_finish()
	m.get_tree().quit(2)
	return m.start_at


## Clock holds apply immediately after start_clock and weather seeding follows weather.setup.
func _place_environment() -> void:
	if m.flags.place_pass.is_empty() or _street == null or not _street.place_mode:
		return
	if m.flags.place_clock_hold:
		if not m.tod.game_clock:
			_place_error = "clock hold requires --game-clock"
			_place_finish()
			m.get_tree().quit(2)
			return
		m.tod.speed = 0.0
		m.tod.hold_speed = 0.0
	if m.flags.place_seed >= 0:
		m.weather.rng.seed = m.flags.place_seed


func _place_route(id: String, reverse: bool) -> RouteTrack:
	var row: Array = PLACE_MANIFEST[id]
	var graph := m.graph
	var edge: int = row[0]
	var s: float = row[1]
	var focus: Vector2 = row[3]
	var city := graph._map
	var level: float = row[4]
	_place_focus = Vector3(focus.x, city.terrain_height(focus.x, focus.y) + level, focus.y)
	_place_forecourt = Vector3.INF
	if id == "14":
		var terrace_base := focus + Vector2(0.876, -0.481) * 3.0
		_place_focus.y = city.terrain_height(terrace_base.x, terrace_base.y) + level
		var forecourt := Vector2(-1614, -1237)
		_place_forecourt = Vector3(forecourt.x, city.terrain_height(forecourt.x, forecourt.y), forecourt.y)
	_place_row = {"id": id, "edge": edge, "s": s, "reference": [row[2].x, row[2].y],
			"focus": [_place_focus.x, _place_focus.y, _place_focus.z], "radius": PLACE_RADIUS,
			"upstream": PLACE_UPSTREAM, "downstream": PLACE_DOWNSTREAM, "kmh": PLACE_KMH,
			"level": level, "source": row[5], "hypothesis": row[6]}
	if not _place_edge_ok(graph, edge):
		return null
	s = clampf(s, graph.e_s0[edge], graph.e_s1[edge])
	var original_edge := edge
	var primary := _place_track_from(graph, edge, s, focus)
	if primary == null:
		# A seed can end at a closure, a dead end or a link the kerb lane cannot take.
		# Look for a lawful approach by the same driving reference before marking it unavailable.
		for candidate: Vector3 in _place_nearby(graph, edge, s, false):
			primary = _place_track_from(graph, int(candidate.x), candidate.y, focus)
			if primary != null:
				edge = int(candidate.x)
				s = candidate.y
				break
	if primary == null and PLACE_ALTERNATES.has(id):
		var alternate: Vector2 = PLACE_ALTERNATES[id]
		if _place_edge_ok(graph, int(alternate.x)):
			primary = _place_track_from(graph, int(alternate.x), alternate.y, focus)
			if primary != null:
				edge = int(alternate.x)
				s = alternate.y
	if not reverse:
		return _place_selected(primary, edge, s, "manifest" if edge == original_edge else "nearby legal approach")
	var anchor := graph.point_at(edge, s)
	var other := graph.e_reverse[edge]
	if _place_edge_ok(graph, other):
		var at := graph.project(other, anchor)
		var track := _place_track_from(graph, other, at, focus)
		if _place_distinct(primary, track):
			return _place_selected(track, other, at, "opposite directed edge")
	for candidate: Vector3 in _place_nearby(graph, edge, s, true):
		var track := _place_track_from(graph, int(candidate.x), candidate.y, focus)
		if _place_distinct(primary, track):
			return _place_selected(track, int(candidate.x), candidate.y, "nearby opposite or incoming street")
	return null


func _place_selected(track: RouteTrack, edge: int, s: float, source: String) -> RouteTrack:
	if track != null:
		_place_row["route_seed"] = {"edge": edge, "s": s, "source": source}
		if _place_forecourt.is_finite():
			_place_row["forecourt"] = [_place_forecourt.x, _place_forecourt.y, _place_forecourt.z]
	return track


## Divided roads have separate nodes. Stable distance ordering prefers a nearby parallel
## carriageway, then a different incoming street ending by the driving reference.
static func _place_nearby(graph: LaneGraph, edge: int, s: float, reverse: bool) -> Array[Vector3]:
	var anchor := graph.point_at(edge, s)
	var forward := graph.direction(edge, s)
	var elevation := graph.height(edge, s)
	var candidates: Array[Vector3] = []
	for e in graph.e_len.size():
		if e == edge or e == graph.e_reverse[edge] or not _place_edge_ok(graph, e):
			continue
		var at := clampf(graph.project(e, anchor), graph.e_s0[e], graph.e_s1[e])
		var distance := graph.point_at(e, at).distance_to(anchor)
		if distance > 32.0 or absf(elevation - graph.height(e, at)) > LaneGraph.ROAD_LEVEL_GAP:
			continue
		var dot := forward.dot(graph.direction(e, at)) * (-1.0 if reverse else 1.0)
		if dot < -0.5 or (dot < 0.75 and (graph.e_name[e] == graph.e_name[edge]
				or graph.node_pos[graph.e_b[e]].distance_to(anchor) > 32.0)):
			continue
		candidates.append(Vector3(e, at, distance + (40.0 if dot < 0.75 else 0.0)))
	candidates.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x if a.z == b.z else a.z < b.z)
	return candidates


static func _place_edge_ok(graph: LaneGraph, edge: int) -> bool:
	return edge >= 0 and edge < graph.e_len.size() and graph.e_lanes[edge] > 0 \
			and graph.e_tn[edge] < 0 and graph.e_cf[edge] == 0 and graph.e_bridge[edge] == 0 \
			and graph.node_scc[graph.e_a[edge]] != 0 and graph.node_scc[graph.e_b[edge]] != 0


## Widen the candidate track so trimming around the frontage leaves the exact recorded distance.
static func _place_track_from(graph: LaneGraph, edge: int, s: float, focus: Vector2) -> RouteTrack:
	if graph.closed_at(edge, s):
		return null
	var edges := PackedInt32Array([edge])
	var first := _place_extend(graph, edges, s, PLACE_UPSTREAM + 55.0, true)
	var last := _place_extend(graph, edges, s, PLACE_DOWNSTREAM + 55.0, false)
	var points := PackedVector2Array()
	var ids := PackedInt32Array()
	var line := RouteLine.new(graph)
	for i in edges.size():
		var e := edges[i]
		var lane := graph.e_lanes[e] - 1
		var start := first if i == 0 else graph.e_s0[e]
		var end := last if i == edges.size() - 1 else graph.e_s1[e]
		if end <= start or graph.closed_at(e, start) or graph.closed_at(e, end):
			return null
		if i > 0:
			var prev := edges[i - 1]
			var curve := graph.connector(prev, graph.e_lanes[prev] - 1, e, lane)
			for j in range(1, 8):
				points.append(LaneGraph.bezier(curve, float(j) / 8.0))
				ids.append(prev if j < 4 else e)
		var centre := PackedVector2Array([graph.point_at(e, start)])
		line._edge_points(e, start, end, centre)
		for p: Vector2 in centre:
			points.append(graph.point_at(e, graph.project(e, p), graph.lane_offset(e, lane)))
			ids.append(e)
	var track := RouteTrack.new(graph)
	track.set_route(points, ids)
	var closest := _place_closest(track, focus)
	if closest < PLACE_UPSTREAM or closest + PLACE_DOWNSTREAM > track.total():
		return null
	var a := closest - PLACE_UPSTREAM
	var b := closest + PLACE_DOWNSTREAM
	var trimmed := PackedVector2Array([track.point_along(a)])
	var used := PackedInt32Array([ids[track.cum.bsearch(a)]])
	for i in range(track.cum.bsearch(a), track.cum.bsearch(b)):
		if track.cum[i] > a:
			trimmed.append(points[i])
			used.append(ids[i])
	trimmed.append(track.point_along(b))
	used.append(ids[track.cum.bsearch(b)])
	track.set_route(trimmed, used)
	return track


static func _place_closest(track: RouteTrack, focus: Vector2) -> float:
	var distance := INF
	var along := 0.0
	for i in range(1, track.pts.size()):
		var a := track.pts[i - 1]
		var b := track.pts[i]
		var ab := b - a
		if ab.is_zero_approx():
			continue
		var fraction := clampf((focus - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := focus.distance_squared_to(a.lerp(b, fraction))
		if d < distance:
			distance = d
			along = lerpf(track.cum[i - 1], track.cum[i], fraction)
	return along


## A second approach must reach the scored window by a different street or carriageway.
static func _place_distinct(primary: RouteTrack, other: RouteTrack) -> bool:
	if other == null:
		return false
	if primary == null:
		return true
	var a := primary.cum.bsearch(PLACE_WINDOW_START)
	var b := other.cum.bsearch(PLACE_WINDOW_START)
	return primary.ids[a] != other.ids[b]


## Grow first along the gentlest legal turns. Backtrack when a branch cannot supply the
## requested lead-in or run-out. Keep the longest partial branch for the final distance check.
static func _place_extend(graph: LaneGraph, edges: PackedInt32Array, s: float, remaining: float, upstream: bool) -> float:
	var path := {"edges": PackedInt32Array(), "remaining": INF, "s": s, "budget": 192}
	_place_branch(graph, edges.duplicate(), s, remaining, upstream, path)
	edges.clear()
	edges.append_array(path["edges"])
	return path["s"]


static func _place_branch(graph: LaneGraph, edges: PackedInt32Array, s: float, remaining: float,
		upstream: bool, best: Dictionary) -> bool:
	best["budget"] -= 1
	var e: int = edges[0] if upstream else edges[-1]
	var step := -1.0 if upstream else 1.0
	var end := maxf(graph.e_s0[e], graph.e_open[e]) if upstream else minf(graph.e_s1[e], graph.e_shut[e])
	var left := remaining - maxf(0.0, (end - s) * step)
	if left < float(best["remaining"]):
		best["edges"] = edges.duplicate()
		best["remaining"] = left
		best["s"] = s + remaining * step if left <= 0.0 else end
	if left <= 0.0:
		return true
	if int(best["budget"]) <= 0 or absf(end - (graph.e_s0[e] if upstream else graph.e_s1[e])) > 0.001:
		return false
	for next: Vector2 in _place_connections(graph, e, edges, upstream):
		var edge := int(next.x)
		if upstream:
			edges.insert(0, edge)
		else:
			edges.append(edge)
		var start := graph.e_s1[edge] if upstream else graph.e_s0[edge]
		if _place_branch(graph, edges, start, left, upstream, best):
			return true
		edges.remove_at(0 if upstream else edges.size() - 1)
		if int(best["budget"]) <= 0:
			break
	return false


static func _place_connections(graph: LaneGraph, edge: int, used: PackedInt32Array, upstream: bool) -> Array[Vector2]:
	var options: Array[Vector2] = []
	var candidates := graph.node_in[graph.e_a[edge]] if upstream else graph.node_out[graph.e_b[edge]]
	for e: int in candidates:
		if e in used or e == graph.e_reverse[edge] or not _place_edge_ok(graph, e):
			continue
		var a := e if upstream else edge
		var b := edge if upstream else e
		if not graph.lane_allows(a, graph.e_lanes[a] - 1, b):
			continue
		var sa := graph.e_s1[a]
		var sb := graph.e_s0[b]
		if graph.closed_at(a, sa) or graph.closed_at(b, sb) \
				or absf(graph.height(a, sa) - graph.height(b, sb)) > LaneGraph.ROAD_LEVEL_GAP:
			continue
		var bend := absf(graph.direction(a, sa).angle_to(graph.direction(b, sb)))
		if bend < deg_to_rad(135.0):
			options.append(Vector2(e, bend))
	options.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x if a.y == b.y else a.y < b.y)
	return options


func _place_height(distance: float) -> float:
	var i := mini(_place_track.cum.bsearch(distance), _place_track.ids.size() - 1)
	var edge := _place_track.ids[i]
	var graph := _place_track.graph
	return graph.height(edge, graph.project(edge, _place_track.point_along(distance))) + 0.05


func _place_drive(speed: float) -> void:
	var p := _place_track.point_along(_place_distance)
	var dir := (_place_track.point_along(_place_distance + 1.0) - p).normalized()
	if dir.is_zero_approx():
		dir = (p - _place_track.point_along(_place_distance - 1.0)).normalized()
	_place_rig_car(p, dir, speed, _place_height(_place_distance))
	m.car.forward_speed = speed
	m.car.reset_physics_interpolation()


func _place_frame(dt: float) -> void:
	if _place_track == null:
		return
	if not _street_started:
		_street_started = true
		_street.begin()
		m.car.collision_mask = 0
		m.car.collision_layer = 0
		m.car.set_physics_process(false)
		_place_drive(0.0)
		m._cut_camera()
		for place_name: String in ["CentralnaTaxis", "Patelnia"]:
			var node: Node = m._ctx.world.get_node_or_null("Places/" + place_name)
			if node != null:
				_place_sources.append(node)
		_place_start_config = _place_config()
		return
	var speed := PLACE_KMH / 3.6
	_street.advance(dt, 0.0 if _place_waited < PLACE_WAIT else PLACE_KMH)
	if DisplayServer.get_name() == "headless":
		m.bubbles.exposure_layout()
	if _place_waited < PLACE_WAIT:
		_place_waited += dt
	else:
		_place_distance = minf(_place_distance + speed * dt, _place_track.total())
	var player := m._vehicle_position()
	var safe: Rect2 = m.hud._target_inside()
	var shrink := float(m.view.stretch_shrink)
	var rect := Rect2(safe.position / shrink, safe.size / shrink).intersection(m.cam.get_viewport().get_visible_rect())
	if _place_distance + 0.0001 >= PLACE_WINDOW_START and not _place_window_started:
		_street.window_begin(m.flags.place_pass)
		_place_window_started = true
	var sample_end := PLACE_WINDOW_START + float(_place_samples + 1) * Exposure.SAMPLE_PERIOD * speed
	if sample_end <= PLACE_WINDOW_END + 0.0001 and _place_distance + 0.0001 >= sample_end \
			and _place_distance < sample_end + Exposure.SAMPLE_PERIOD * speed:
		_place_window(player, rect)
	elif _street.sample_due() and (not _place_window_started or _place_distance > PLACE_WINDOW_END):
		_street.sample(func(_at: Vector3) -> bool: return false)
	if _place_distance + 0.0001 >= _place_track.total():
		_place_drive(0.0)
		var report := _place_finish()
		m.get_tree().quit(0 if report["completed"] else 2)
	elif _place_distance > 0.0:
		_place_drive(speed)


func _place_window(player: Vector3, rect: Rect2) -> void:
	var is_seen := func(at: Vector3) -> bool: return Exposure.projected(at, m.cam, rect, player.y)
	var counts := _place_census(player, rect)
	_street.window_sample(Exposure.SAMPLE_PERIOD, counts["groups"], _street.sample(is_seen, true))
	_street.window_frontage(_place_projected(_place_focus, rect), Exposure.SAMPLE_PERIOD,
			_place_projected(_place_forecourt, rect), counts["forecourt"], m.streamer.pending() if m.streamer != null else 0)
	_place_samples += 1


## A frontage can project above or below the road. Human counts still require a common level.
func _place_projected(at: Vector3, rect: Rect2) -> bool:
	var p := at + Vector3.UP
	return at.is_finite() and m.cam.is_position_in_frustum(p) and rect.has_point(m.cam.unproject_position(p))


func _place_census(player: Vector3, rect: Rect2) -> Dictionary:
	var eye := m.cam.global_position
	var points := {}
	var walkers := m.walkers
	if walkers != null:
		var first := 0
		for group: Array in [["ordinary_walkers", Pedestrians.MAX], ["fixed", Pedestrians.FIXED],
				["guests", Pedestrians.GUESTS], ["stops", Pedestrians.STOPS], ["crash", Pedestrians.SCENE]]:
			var last := first + int(group[1])
			points[group[0]] = Exposure.exposure_points(walkers._mmi, walkers._buf, eye, first, last)
			first = last
	if m.crowds != null:
		var sites := PackedVector3Array()
		for cell: Dictionary in m.crowds._cells.values():
			sites.append_array(Exposure.exposure_points(cell["mmi"], cell["buf"], eye))
		points["crowd_sites"] = sites
		points["crowd_walkers"] = Exposure.exposure_points(m.crowds._walk_mmi, m.crowds._walk_buf, eye)
	var life := m.life
	if life != null:
		points["city_bikes"] = Exposure.exposure_points(life._bike_mmi, life._bike_buf, eye, 0, -1, CityLife.PARKED)
		points["city_couriers"] = Exposure.exposure_points(life._ped_mmi, life._ped_buf, eye)
		points["city_kerb_riders"] = Exposure.exposure_points(life._sc_mmi, life._sc_buf, eye)
		points["city_skates"] = Exposure.exposure_points(life._scoot_mmi, life._scoot_buf, eye)
	for source: Node in _place_sources:
		points[String(source.name).to_snake_case()] = source.exposure_points()
	var f := -m.car.global_transform.basis.z
	var ahead := Vector2(f.x, f.z).normalized()
	var groups := []
	var forecourt := 0
	for group: String in points:
		var counts := Vector4i.ZERO
		for at: Vector3 in points[group]:
			var seen := Exposure.projected(at, m.cam, rect, player.y)
			counts += Exposure.place_person(at, player, ahead, seen, _place_focus, PLACE_RADIUS)
			if _place_forecourt.is_finite():
				forecourt += Exposure.place_person(at, player, ahead, seen, _place_forecourt, PLACE_RADIUS).w
		groups.append({"group": group, "counts": counts})
	return {"groups": groups, "forecourt": forecourt}


func _place_config() -> Dictionary:
	var config := _street_effective_config()
	config["place_seed"] = m.flags.place_seed
	config["clock_held"] = m.flags.place_clock_hold and m.tod.speed == 0.0 and m.tod.hold_speed == 0.0
	config["season"] = "winter" if m.weather.season == Weather.SEASON_WINTER else "summer"
	config["weather"] = Weather.NAMES[m.weather.state].to_lower()
	config["wetness"] = m.weather.wet
	config["snow"] = m.weather.snow
	config["camera_size"] = m.cam.size
	config["camera_pitch"] = m.camera_pitch
	config["route"] = m.flags.place_pass
	config["route_m"] = _place_track.total()
	return config


func _place_finish() -> Dictionary:
	if _street_written:
		return {}
	_street_written = true
	if Exposure.active == _street:
		Exposure.active = null
	var completed := _place_track != null and _place_distance + 0.0001 >= _place_track.total() \
			and _place_samples == roundi((PLACE_WINDOW_END - PLACE_WINDOW_START) / (PLACE_KMH / 3.6) / Exposure.SAMPLE_PERIOD)
	var edges := PackedInt32Array()
	if _place_track != null:
		for e: int in _place_track.ids:
			if edges.is_empty() or edges[-1] != e:
				edges.append(e)
	var out := {"schema": 1, "place_pass": m.flags.place_pass, "completed": completed,
			"status": "complete" if completed else ("unavailable" if _place_error.begins_with("no legal") else "incomplete"),
			"reason": _place_error if not _place_error.is_empty() else ("" if completed else "pass stopped before completion"),
			"destination": _place_row, "edges": Array(edges), "route_metres": _place_distance,
			"stationary_seconds": minf(PLACE_WAIT, _place_waited),
			"effective_start": _place_start_config, "effective_end": _place_config() if completed else {},
			"window": _street.window_report() if _place_samples > 0 else {},
			"limits": ["Projection uses the HUD-safe rectangle and road level. Building occlusion is not tested.",
					"The rig bypasses player-car physics and collision. Confirm with footage and a real drive."]}
	var line := out.duplicate()
	if not m.flags.street_report_file.is_empty():
		var file := FileAccess.open(m.flags.street_report_file, FileAccess.WRITE)
		if file == null:
			push_error("street report: could not write %s (%s)" % [m.flags.street_report_file, FileAccess.get_open_error()])
		else:
			file.store_string(JSON.stringify(out) + "\n")
			file.close()
		if completed:
			line["window"] = (out["window"] as Dictionary).duplicate()
			line["window"].erase("samples")
	print("street report: " + JSON.stringify(line))
	return out

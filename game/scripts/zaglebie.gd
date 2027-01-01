extends RefCounted
## Zagłębie Kebabowe (docs/design/zaglebie-kebabowe.md; F, 2026-11-02): the cluster of kebab shops
## in the row of green-roofed pavilions on Al. Jana Pawła II between Nowolipie and Al. Solidarności,
## a short walk from Kino Femina (F moved it to the real row on 2026-12-03), with a craft-kebab spot,
## and the delivery quests that start from there. Data and rules only (no nodes): jobs.gd adds the five stands (`extra_pois`) and
## applies the orders' twists (`pay`, `fair`, `heat_slow`), storefronts.gd hangs the neon fascias
## (`VENUE_LL`, `FEMINA`), dialogue.json has the words (`kebab_vendor` tags `zag_*`, group `zaglebie`).
## Every name is our parody (brand_denylist.json carries the real ones); Kino Femina is a real place.
##
## The Szlak Szpili (the Skewer Trail): one delivery from each of the five shops pays a bonus once.
## Dialogue Manager: not used. The only choice is the craft shop's two-button job card (wait for
## the hand-carved kebab or take the plain one), the same card shape as every job's GO / NOT NOW;
## the rest is single vendor lines (`line()` bags), which docs/ADDONS.md keeps in JSON.

const Notebook := preload("res://scripts/notebook.gd")

## Kino Femina, Al. Solidarności 115 (OSM / the cinema's address): its fascia sign. [lat, lon].
const FEMINA_ID := "zag_femina"
const FEMINA := [52.24205, 20.99459]
## The real pavilion row (the landmark site `zaglebie_row`, landmarks/muranow.gd): the middle of its
## street front on Al. Jana Pawła II, [lat, lon]. The welcome and the checks measure from here.
const ROW := [52.243002, 20.993171]
## The five shops, north to south along the row's front (their doors 1.5 m out from the pavilions'
## glass, on the pavement between the parking bays and the row): they are pavilions of the row, so
## `pav` tells jobs.gd to draw no kiosk for them (the building is the shop). id, tag (the vendor's line tag and the stand's key), board (the name under
## KEBAB on the stand), lines (the neon fascia), tube colour, ll (the door, [lat, lon]), pay (the
## fare's multiplier), fair (the "fair time" multiplier: more is a more forgiving heat), min_road
## (shortest trip it will send, m), night (extra multiplier after dark).
const SHOPS := [
	{"id": "zag_krol", "tag": "zag_krol", "board": "KRÓL MAZOWSZA", "lines": ["KEBAB KRÓL", "MAZOWSZA"],
		"tube": Color(1.0, 0.72, 0.12), "ll": [52.243235, 20.992945], "pay": 1.25, "fair": 1.0, "min_road": 700.0, "night": 1.0,
		"set": "Zestaw Królewski"},
	{"id": "zag_stambul", "tag": "zag_stambul", "board": "STAMBUŁ 24", "lines": ["STAMBUŁ 24"],
		"tube": Color(0.1, 0.9, 1.0), "ll": [52.243107, 20.993055], "pay": 1.0, "fair": 1.0, "min_road": 0.0, "night": 1.25,
		"set": "Nocna Porcja"},
	{"id": "zag_pasza", "tag": "zag_pasza", "board": "DONER PASZA", "lines": ["DONER", "PASZA"],
		"tube": Color(1.0, 0.1, 0.4), "ll": [52.242979, 20.993165], "pay": 1.0, "fair": 0.8, "min_road": 0.0, "night": 1.0,
		"set": "Szybki Pasza"},
	{"id": "zag_erdal", "tag": "zag_erdal", "board": "U WUJKA ERDALA", "lines": ["U WUJKA", "ERDALA"],
		"tube": Color(0.2, 1.0, 0.45), "ll": [52.242852, 20.993275], "pay": 1.0, "fair": 1.0, "min_road": 0.0, "night": 1.0,
		"set": "Rodzinny", "tip": 2.0},
	{"id": "zag_rozen", "tag": "zag_rozen", "board": "ZAKWAS I ROŻEN", "lines": ["ZAKWAS", "I ROŻEN", "CRAFT KEBAB"],
		"tube": Color(1.0, 0.85, 0.35), "ll": [52.242724, 20.993385], "pay": 1.0, "fair": 1.0, "min_road": 0.0, "night": 1.0,
		"set": "Rzemieślniczy", "craft": true},
]
## The row's other pavilions: parody kebab signs only (no quest, no vendor lines), between the five.
## id, lines (the neon fascia), tube colour, ll (the fascia's spot on the glass, [lat, lon]).
const SIGNS := [
	{"id": "zag_lapko", "lines": ["ŁAPKO", "KEBAB"], "tube": Color(1.0, 0.45, 0.1), "ll": [52.243176, 20.993016]},
	{"id": "zag_tandem", "lines": ["TANDEM", "KEBAB"], "tube": Color(0.55, 0.4, 1.0), "ll": [52.242921, 20.993236]},
	{"id": "zag_pitapan", "lines": ["PITA PAN"], "tube": Color(0.3, 0.85, 1.0), "ll": [52.242793, 20.993345]},
]
## The craft kebab: wait this long (s) for the hand-carved one; it pays CRAFT_PAY times and keeps its
## heat CRAFT_FAIR times longer. Taking the plain one pays as any shop.
const CRAFT_WAIT := 6.0
const CRAFT_PAY := 1.6
const CRAFT_FAIR := 1.5
## Szlak Szpili: the bonus once all five shops have delivered, and the save key (a comma list).
const TRAIL_ZL := 120
const TRAIL_RESPECT := 25
const KEEP_TRAIL := "zaglebie_trail"
const KEEP_SEEN := "zaglebie_seen"
## The welcome line plays once when the car comes this near the row (m).
const WELCOME_R := 80.0
## Survey frames shared by the model and the venue wall lookup.
const SHOP_LIMITS := {
	"zag_krol": Vector2(4.25, 10.4), "zag_lapko": Vector2(12.0, 18.4),
	"zag_stambul": Vector2(20.5, 26.4), "zag_pasza": Vector2(36.6, 42.55),
	"zag_tandem": Vector2(44.25, 50.25), "zag_erdal": Vector2(52.0, 57.0),
	"zag_pitapan": Vector2(60.75, 66.4), "zag_rozen": Vector2(68.2, 74.65),
}

## The pavilions' street front, by the 3D view: ROW_FORWARD metres towards the avenue from the map's
## outlines, which end at the back of the glazed halls.
const ROW_FORWARD := 3.4
const ROW_AXIS := Vector2(0.472, 0.882)
const ROW_FRONT := Vector2(-2119.5, -1028.4) + Vector2(-0.882, 0.472) * ROW_FORWARD
const FEMINA_ENTRANCE := Vector2(-1995.35, -890.35)
const FEMINA_OUT := Vector2(-0.4495, -0.8933)
const WACZEK_FRONT := Vector2(-2027.845, -868.0)
const FEMINA_WEST_OUT := Vector2(-0.882, 0.472)
const FEMINA_TUBE := Color(1.0, 0.3, 0.35)
const WACZEK_TUBE := Color(1.0, 0.78, 0.1)

## The row's street front faces this way (map x, z; unit): from the glass out to the avenue. The
## neon fascias aim along it (`sign_ray`), not at the nearest address: six of the eight would take
## Nowolipie 17B's (the block behind) and share one wall.
const FRONT_OUT := Vector2(-0.882, 0.472)
## The map's own kebab pois this near the row are the row's real pavilions, which the five shops
## stand for now: jobs.gd drops them (`replaces`), so no generic kiosk stands in the row (m).
const ROW_R := 50.0
## Stand body: the generic kiosk's width, so jobs.gd `_kerb` leaves the same room.
const STAND_W := 6.0


## The shop with `tag` ({} when it is not one of ours).
static func shop(tag: String) -> Dictionary:
	for s: Dictionary in SHOPS:
		if s["tag"] == tag:
			return s
	return {}


static func ids() -> PackedStringArray:
	var out := PackedStringArray()
	for s: Dictionary in SHOPS:
		out.append(s["id"])
	return out


## The `kebab` pois jobs.gd adds to the map's own (same shape as the bake's: x, z, door, w), with the
## shop's tag; `origin` is centrum.json's [lat, lon].
static func extra_pois(origin: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in SHOPS:
		var ll: Array = s["ll"]
		var p := Notebook.project(origin, float(ll[0]), float(ll[1]))
		out.append({"k": "kebab", "x": p.x, "z": p.y, "door": [p.x, p.y], "w": STAND_W, "zag": s["tag"], "pav": true})
	return out


## True when a map kebab poi at `at` is one of the row's real pavilions (the five shops replace it).
static func replaces(origin: Array, at: Vector2) -> bool:
	return at.distance_to(row_at(origin)) <= ROW_R


## A row pavilion's sign ray for storefronts.gd: [road, bld], from 8 m out on the pavement through
## `id`'s fascia spot to 4 m inside the pavilion; [] for an id that is not one of the row's.
static func sign_ray(origin: Array, id: String) -> Array:
	for s: Dictionary in SHOPS + SIGNS:
		if s["id"] == id:
			var at := Notebook.project(origin, float(s["ll"][0]), float(s["ll"][1]))
			return [at + FRONT_OUT * 8.0, at - FRONT_OUT * 4.0]
	return []


## The authored sign plane. The model and storefronts use the same projection and face.
static func facade_sign(origin: Array, id: String) -> Dictionary:
	match id:
		FEMINA_ID:
			return {"base": FEMINA_ENTRANCE, "out": FEMINA_OUT, "proud": 1.83, "up": 3.24,
				"lip_feet": [FEMINA_ENTRANCE + FEMINA_OUT * 1.8]}
		"waczek_femina":
			return {"base": WACZEK_FRONT, "out": FEMINA_WEST_OUT, "proud": 0.14, "up": 3.83}
	var ray := sign_ray(origin, id)
	if ray.is_empty():
		return {}
	var axis := ROW_AXIS.normalized()
	var base: Vector2 = ROW_FRONT + axis * ((ray[1] - ROW_FRONT).dot(axis))
	var span: Vector2 = SHOP_LIMITS[id]
	var offset := FRONT_OUT * 1.60
	return {"base": base, "out": FRONT_OUT, "proud": 1.60, "up": 2.68, "lip_feet": [
		ROW_FRONT + axis * (span.x + 0.12) + offset,
		base + offset,
		ROW_FRONT + axis * (span.y - 0.12) + offset,
	]}


## Keep the valance and the cinema sign above the pavement under their outer lip.
static func facade_sign_height(sign_at: Dictionary, terrain: Callable) -> float:
	var base: Vector2 = sign_at.base
	var height: float = terrain.call(base.x, base.y)
	for point: Vector2 in sign_at.get("lip_feet", []):
		height = maxf(height, terrain.call(point.x, point.y))
	return height + float(sign_at.up)


## The row's point on the map (m): the welcome's centre.
static func row_at(origin: Array) -> Vector2:
	return Notebook.project(origin, float(ROW[0]), float(ROW[1]))


## Femina's point on the map (m).
static func femina_at(origin: Array) -> Vector2:
	return Notebook.project(origin, float(FEMINA[0]), float(FEMINA[1]))


## The fare's multiplier for an order from `tag`'s shop: its own, the night's, and the craft kebab's
## `premium` (the player waited for it). 1.0 for any other stand.
static func pay(tag: String, night: bool, premium: bool) -> float:
	var s := shop(tag)
	if s.is_empty():
		return 1.0
	var m := float(s["pay"])
	if night:
		m *= float(s["night"])
	if premium:
		m *= CRAFT_PAY
	return m


## The order's fair time multiplier (a bigger one lets the kebab stay hot for longer).
static func fair(tag: String, premium: bool) -> float:
	var s := shop(tag)
	if s.is_empty():
		return 1.0
	return float(s["fair"]) * (CRAFT_FAIR if premium else 1.0)


## The tip's multiplier for a hot kebab (Wujek Erdal's family orders tip double).
static func tip(tag: String) -> float:
	var s := shop(tag)
	return float(s.get("tip", 1.0)) if not s.is_empty() else 1.0


## The trail as a list of shop ids from the save's string.
static func trail_done(saved: String) -> PackedStringArray:
	var out := PackedStringArray()
	for id in saved.split(",", false):
		if not out.has(id):
			out.append(id)
	return out


## Adds `tag`'s shop to the trail; returns [the new saved string, true when this completes the trail].
static func trail_add(saved: String, tag: String) -> Array:
	var done := trail_done(saved)
	var was_all := done.size() >= SHOPS.size()
	if not shop(tag).is_empty() and not done.has(tag):
		done.append(tag)
	var all := true
	for s: Dictionary in SHOPS:
		if not done.has(s["tag"]):
			all = false
	return [",".join(done), all and not was_all]


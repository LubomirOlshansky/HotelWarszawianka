extends RefCounted

const Models := preload("res://scripts/models.gd")
## G13 (F, 2026-11-01: "add some mechanic where with money you can buy upgrades, like a new
## fastest car, one should be like an Audi TT, or an improvement to the current car, nitro or
## what"): the rules and the numbers of the garage's second tab, "Części i auta" (Warsztat u Mirka,
## garage.gd; its card garage_card.gd). Static and map-free, so check_garage.gd tests them:
##  - **Cars** (CARS): the striped hatch (free, the default) and the "Ołdi TT" (a parody of a
##    certain Bavarian coupe; 1,500 zł): a lower, wider coupe with more top speed, pull and grip.
##    Both drive on the player's profile, Cruise or Sport (car.gd PROFILES).
##  - **Nitro** (NITRO, 350 zł): "Kebab Boost", N1 (2026-11-22): two bottles; a tap fires one, which
##    opens the gas and lifts the top speed and the pull for 2.5 s; a bottle refills in 12 s (car.gd
##    NITRO_*; hud.gd draws the disc above GAS with a segment a bottle once it is owned; Shift on a
##    keyboard, LB or RB on a pad).
##  - **Parts** (PARTS): tyres (grip) and engine (top speed and pull), levels 1 to 3, each level
##    dearer than the last (100-320 zł), kept for any car.
##  - **Looks** (LOOKS, F 2026-11-24: "you can buy, for example, add a spoiler"): the GT wing and the
##    underglow, bought once and kept for any car; they change nothing in the numbers (Mirek says so).
##    Owned looks are in `tune` as level 1 (save and rules as the parts'), so no new save section.
##  - **Job gear** (GEAR, Mirek's shop part 1, 2026-12-22): the warm bag and the soft seat, bought once and
##    kept for any car (in `tune` as level 1, like the looks): they make work pay better, not the car faster.
##  - **Roof loads** (ROOFS, Mirek's shop part 1 step 4, 2026-12-23): four things for the roof, bought once (in
##    `tune` as level 1) and worn one at a time (wallet `keep` ROOF_ON), drawn by roof_loads.gd. No numbers.
## Prices follow the jobs' pay (a kebab run about 35 zł, a First step 50 zł). Beta prices (F
## 2026-11-17: "a lot less, it's a beta"): the first part (100 zł) is two runs away, the nitro
## (350) about ten minutes of jobs, the coupe (1,500) the long-term goal.

const PullCurve := preload("res://scripts/pull_curve.gd")

## id, kind, name [pl, en], the card tile's short name ("short", when the name is long), what it is
## [pl, en], price (zł), and the model's multipliers (cars).
const CARS: Array[Dictionary] = [
	{"id": "hatch", "name": ["Hatchback z paskami", "Striped hatch"], "short": ["Hatch", "Hatch"],
			"blurb": ["Mały, czerwony, uczciwy. Skręca tam, gdzie patrzysz.", "Small, red, honest. Turns where you look."],
			"price": 0, "top": 1.0, "pull": 1.0, "grip": 1.0},
	{"id": "tt", "name": ["Ołdi TT", "Owdy TT"],
			"blurb": ["Niski, szybki, trochę za drogi. Cztery kółka, żadne się nie zazębia.", "Low, fast, a bit overpriced. Four wheels, none interlocking."],
			"price": 1500, "top": 1.2, "pull": 1.2, "grip": 1.1, "feel": {"high": 0.64}, "retired": true},
	# C1a (F 2026-11-27: "a few different cars at Mirek's, meme cars, each drives its own way";
	# parodies, no badges; F's pick of 2026-11-27). Classes (ladder.gd car_class): Bolonez D, Paszat,
	# Mjata and Kadilak C, GieR 86 B, the TT, the Porsza, the Bawarka and the Mruczelago A (the top of
	# A: nothing in the shop is S, so the Trzy mosty final stays the hardest race). `feel` is car.gd `feel` (turn, steer lag, tail slide on the sporty
	# end, the gas's bite, the pull's fade, the engine's note, `high` the pull over the knee: car.gd
	# KNEE_SHARE; the hatch's 0.75 is car.gd FEEL_PLAIN). Car balance (PR 4, F 2026-12-05): the cars
	# differ most from 60 to 110 km/h. Each car on sale is the best at one thing (2027-01-01,
	# docs/plans/2027-01-01-money-respect-cars.md; check_car_balance.gd `_worth`): the Bolonez beats the free
	# hatch on a straight and loses in a bend, the Paszat launches (its top "is a rumour", 0.6), the Mjata
	# corners, the Kadilak is the C car for straights, the Bawarka launches hardest of all, the Mruczelago is the quickest over 1 km.
	{"id": "bolonez", "name": ["FSŁ Bolonez Karo", "FSW Bolonez Karo"], "short": ["Bolonez", "Bolonez"],
			"blurb": ["Ciężki jak PRL: na prostej nie do zatrzymania, skręca po namyśle.", "Heavy as the old regime: unstoppable on a straight, turns after a think."],
			"price": 300, "top": 1.01, "pull": 0.92, "grip": 1.0,
			"feel": {"turn": 0.84, "steer": 1.5, "slide": 1.35, "onset": 0.85, "note": 0.8, "high": 1.2}},
	{"id": "paszat", "name": ["Paszat B5 TDI", "Pashat B5 TDI"], "short": ["Paszat", "Pashat"],
			"blurb": ["Diesel, kombi, 600 tys. km. Ciągnie z dołu, góra to plotka.", "Diesel estate, 600k km. Pulls from the bottom; the top is a rumour."],
			"price": 600, "top": 1.03, "pull": 1.35, "grip": 1.0,
			"feel": {"turn": 0.95, "steer": 1.1, "slide": 0.85, "onset": 1.6, "fade": 0.85, "note": 0.7, "high": 0.6}},
	# F 2026-11-27 ("where is the MX-5 cabrio"): the small roadster, roof down: light, quick
	# hands, a willing tail, a high-revving note; class C.
	{"id": "mjata", "name": ["Madża Mjata", "Mazdah Myata"], "short": ["Mjata", "Myata"],
			"blurb": ["Dach złożony, lampy w górze. Odpowiedź zawsze brzmi: Mjata.", "Roof down, lamps up. The answer is always Myata."],
			"price": 800, "top": 1.1, "pull": 1.0, "grip": 1.12,
			"feel": {"turn": 1.15, "steer": 0.8, "slide": 1.3, "onset": 1.0, "note": 1.22, "high": 0.72}},
	# F 2026-11-27 (from F's own photos, F's pick): the big land yacht, the light rear-drive coupe,
	# the backdated 911 and the pink V12. The two top cars open with respect, not cash alone
	# (`respect`: wallet.respect at least this; ladder.gd's rungs: Seba 340, Mike 640).
	{"id": "kadilak", "name": ["Kadilak Bruhem", "Cadillack Bruhgham"], "short": ["Kadilak", "Cadilla"],
			"blurb": ["Sofa z silnikiem V8. Hamuj wczoraj.", "A sofa with a V8. Brake yesterday."],
			"price": 900, "top": 1.08, "pull": 1.15, "grip": 0.92,
			"feel": {"turn": 0.8, "steer": 1.6, "slide": 1.3, "onset": 0.7, "fade": 0.9, "note": 0.6, "high": 0.95}},
	{"id": "gr86", "name": ["Tojota GieR 86", "Toyoda GeeR 86"], "short": ["GieR 86", "GeeR 86"],
			"blurb": ["Lekki, tylny napęd, zero wymówek. Bokiem do celu.", "Light, rear-drive, no excuses. Sideways to the goal."],
			"price": 1200, "top": 1.15, "pull": 1.08, "grip": 1.08, "retired": true,
			"feel": {"turn": 1.1, "steer": 0.85, "slide": 1.4, "onset": 1.05, "note": 1.1, "high": 0.68}},
	{"id": "porsza", "name": ["Porsza 911 Kaczy Ogon", "Porshuh 911 Duck Tail"], "short": ["Porsza", "Porshuh"],
			"blurb": ["Silnik z tyłu, rozum z przodu. Tył ma własne plany.", "Engine in the back, brain in the front. The rear has plans."],
			"price": 2000, "top": 1.24, "pull": 1.2, "grip": 1.12, "respect": 340, "retired": true,
			"feel": {"turn": 1.1, "steer": 0.8, "slide": 1.45, "onset": 1.15, "note": 1.05, "high": 0.6}},
	# The night meet's prize (story fix-plan-v2, F 2026-11-27): gold in the drag gives it free,
	# a lost drag opens it here (`open`: street_meet.gd sets wallet.keep "car_open_bawarka").
	{"id": "bawarka", "name": ["Bawarka Darka", "Darek's Bawarka"], "short": ["Bawarka", "Bawarka"],
			"blurb": ["Srebrno-niebieska legenda Nocnego spotu. Pije olej jak wodę.", "The silver-blue legend of the night meet. Drinks oil like water."],
			"price": 2500, "top": 1.28, "pull": 1.3, "grip": 1.15, "open": "drag",
			"feel": {"turn": 1.08, "steer": 0.85, "slide": 1.2, "onset": 1.2, "note": 0.94, "high": 0.7}},
	{"id": "mruczelago", "name": ["Lambordżini Mruczelago", "Lamborjeenee Purrcielago"], "short": ["Mruczek", "Purrcy"],
			"blurb": ["Różowy, płaski, głośny. Drzwi do góry, rachunki też.", "Pink, flat, loud. Doors go up, so do the bills."],
			"price": 4000, "top": 1.31, "pull": 1.19, "grip": 1.2, "respect": 640,
			"feel": {"turn": 1.0, "steer": 0.9, "slide": 1.1, "onset": 1.3, "note": 1.3, "high": 0.8}},
]
## The keep flag that opens a car with `open` for sale (wallet.gd `keep`): OPEN_KEY + id.
const OPEN_KEY := "car_open_"
## The night meet's prize car.
const MEET_CAR := "bawarka"
## The driving feel rethink (F 2026-12-10: "maybe 5 to 6 cars now ... Porsza goes, Bolonez stays",
## "GieR 86 goes as well"): seven cars for sale (the hatch, Bolonez, Paszat, Mjata, Kadilak, Bawarka,
## Mruczelago). A row with `retired` is off sale: its tile shows only to a save that owns it (rule
## RETIRED otherwise), and the owner keeps driving and switching to it with its parts. Kebabulo's
## Porsza (models.gd body, tajny_klient.gd) is his story car and never reads this list.
const RETIRED := "retired"
const DEFAULT_CAR := "hatch"
const NITRO := {"id": "nitro", "name": ["Nitro „Kebab Boost”", "Nitro: Kebab Boost"], "short": ["Nitro", "Nitro"],
		"blurb": ["Dwie butle. Stuknij: 2,5 s mocy. Pusta butla ładuje się 12 s.", "Two bottles. Tap: 2.5 s of power. An empty bottle refills in 12 s."],
		"price": 350}
## The part's id, name, what a level adds, and the price of each level.
const PARTS: Array[Dictionary] = [
	{"id": "tyres", "name": ["Opony „Przyczep”", "Grip tyres"], "short": ["Opony", "Tyres"],
			"blurb": ["Skręca ciaśniej. Najwięcej daje 1. komplet.", "Turns tighter. The first set does the most."],
			"prices": [100, 180, 280], "grip": 0.08, "turn": [0.1, 0.15, 0.2]},
	{"id": "engine", "name": ["Silnik „Mirek Stage”", "Mirek Stage engine"], "short": ["Silnik", "Engine"],
			"blurb": ["Prędkość +4 %, start +8 %, ciąg w górze +10 % za poziom.", "Top speed +4 %, launch +8 %, top-end pull +10 % a level."],
			"prices": [120, 220, 320], "top": 0.04, "pull": 0.08, "high": 0.1},
]
## These cars keep their factory wing when the player owns the GT wing.
const OWN_WING := Models.OWN_WING
## The looks: id, name, price (Mirek's words on them are dialogue.json "garage" tags `wing`, `neon`
## and `wing_buy`, `neon_buy`).
const LOOKS: Array[Dictionary] = [
	{"id": "wing", "name": ["Spojler GT", "GT wing"], "price": 250},
	{"id": "neon", "name": ["Neon pod autem", "Underglow"], "short": ["Neon", "Underglow"], "price": 300},
]
## The job gear: what it changes is its owner's (jobs.gd `cool_rate`, ride_rules.gd `cushion`).
## Mirek's words on them are dialogue.json "garage" tags `bag`, `seat` and `bag_buy`, `seat_buy`.
const GEAR: Array[Dictionary] = [
	{"id": "bag", "name": ["Torba termiczna", "Warm bag"], "short": ["Torba", "Warm bag"], "price": 80},
	{"id": "seat", "name": ["Fotel z autokaru", "Soft seat"], "short": ["Fotel", "Soft seat"], "price": 150},
]
## The roof loads: the tile's short name, the price. Mirek's words on them are dialogue.json "garage" tags
## `<id>` and `<id>_buy`; the models are roof_loads.gd's.
const ROOFS: Array[Dictionary] = [
	{"id": "roof_taxi", "name": ["Kogut taxi", "Taxi sign"], "short": ["Kogut", "Taxi sign"], "price": 40},
	{"id": "roof_tree", "name": ["Choinka", "Christmas tree"], "short": ["Choinka", "Xmas tree"], "price": 80},
	{"id": "roof_kebab", "name": ["Kebab gigant", "Giant kebab"], "short": ["Kebab", "Big kebab"], "price": 120},
	{"id": "roof_sofa", "name": ["Kanapa", "Sofa"], "price": 150},
]
## The two loads Mirek's gift is one of (garage.gd `take_gift`).
const STARTERS := ["roof_tree", "roof_taxi"]
## The load on the roof now: its id in wallet.gd `keep` (none: a bare roof).
const ROOF_ON := "roof_on"
const BOAR := "dashboard_boar"
const DASHBOARD := {"id": BOAR, "name": ["Dzik na desce", "Dashboard boar"], "short": ["Dzik", "Boar"], "price": 0}
const MAX_LEVEL := 3
## Order of the rows on the card (every shop id; the card's tabs, `TABS`, group them).
const ORDER := ["hatch", "bolonez", "paszat", "mjata", "kadilak", "gr86", "tt", "porsza", "bawarka", "mruczelago", "engine", "tyres", "nitro", "bag", "seat", "wing", "neon", "roof_taxi", "roof_tree", "roof_kebab", "roof_sofa", BOAR]
## The card's tabs (F 2026-11-24: AUTA, TUNING, STYL; the paints are on STYL too).
const TABS := {"cars": ["hatch", "bolonez", "paszat", "mjata", "kadilak", "gr86", "tt", "porsza", "bawarka", "mruczelago"], "tune": ["engine", "tyres", "nitro", "bag", "seat"], "style": ["wing", "neon", "roof_taxi", "roof_tree", "roof_kebab", "roof_sofa", BOAR]}


## The car row `id`, or {}.
static func car(id: String) -> Dictionary:
	for c in CARS:
		if str(c["id"]) == id:
			return c
	return {}


static func look(id: String) -> Dictionary:
	for l in LOOKS:
		if str(l["id"]) == id:
			return l
	return {}


static func gear(id: String) -> Dictionary:
	for g in GEAR:
		if str(g["id"]) == id:
			return g
	return {}


static func boar_worn(keep: Dictionary) -> bool:
	var on: Variant = keep.get(BOAR)
	return on is bool and on


static func roof(id: String) -> Dictionary:
	for r in ROOFS:
		if str(r["id"]) == id:
			return r
	return {}


## The load on the roof, or "": the one `keep` names, if it is still a load of this build and owned.
static func roof_worn(keep: Dictionary, tune: Dictionary) -> String:
	var id := str(keep.get(ROOF_ON, ""))
	return id if not roof(id).is_empty() and has_look(tune, id) else ""


static func part(id: String) -> Dictionary:
	for p in PARTS:
		if str(p["id"]) == id:
			return p
	return {}


## The row for any shop id (a car, nitro or a part), or {}.
static func find(id: String) -> Dictionary:
	if id == BOAR:
		return DASHBOARD
	if id == "nitro":
		return NITRO
	var c := car(id)
	if not c.is_empty():
		return c
	var l := look(id)
	if l.is_empty():
		l = gear(id)
	if l.is_empty():
		l = roof(id)
	return l if not l.is_empty() else part(id)


## "car", "nitro", "part", "look", "gear", "roof", "dashboard" or "".
static func kind(id: String) -> String:
	if id == BOAR:
		return "dashboard"
	if id == "nitro":
		return "nitro"
	if not car(id).is_empty():
		return "car"
	if not look(id).is_empty():
		return "look"
	if not gear(id).is_empty():
		return "gear"
	if not roof(id).is_empty():
		return "roof"
	return "part" if not part(id).is_empty() else ""


## A look or a piece of gear owned (bought once).
static func has_look(tune: Dictionary, id: String) -> bool:
	return int(tune.get(id, 0)) >= 1


## Is the job gear `id` bought? `wallet` may be null, or a check's stand-in without a `tune`.
static func has_gear(wallet: Object, id: String) -> bool:
	return wallet != null and "tune" in wallet and has_look(wallet.tune, id)


## The level of part `id` in `tune` (id -> level), 0 to MAX_LEVEL.
static func level(tune: Dictionary, id: String) -> int:
	return clampi(int(tune.get(id, 0)), 0, MAX_LEVEL)


## What respect is for at Mirek's (F 2027-01-01, "think through money, prices and respect"): from this much
## respect his own work (parts, nitro, looks, job gear, roof loads, paint) costs this many per cent less. Cars keep their
## price. The steps are ladder.gd's thresholds, so a loss never takes an earned one away (road_rules.gd `respect_floor`).
const DISCOUNTS := [[100, 10], [340, 15], [640, 20]]


## The per cent off at `respect`.
static func discount(respect: int) -> int:
	var off := 0
	for d: Array in DISCOUNTS:
		if respect >= int(d[0]):
			off = int(d[1])
	return off


## The respect still missing to the next step and its per cent: [missing, per cent], [] at the top.
static func next_discount(respect: int) -> Array:
	for d: Array in DISCOUNTS:
		if respect < int(d[0]):
			return [int(d[0]) - respect, int(d[1])]
	return []


## A list price `zl` with the discount at `respect`, in whole złoty.
static func with_respect(zl: int, respect: int) -> int:
	return roundi(zl * (100 - discount(respect)) / 100.0)


## What the shop asks for `id` now: a car's or nitro's price, a part's next level (0 when maxed), less the
## discount at `respect` (none for a car). The one price the tiles, the rule, the goal and the purchase share.
static func price(id: String, tune: Dictionary, respect := 0) -> int:
	return list_price(id, tune) if kind(id) == "car" else with_respect(list_price(id, tune), respect)


static func list_price(id: String, tune: Dictionary) -> int:
	var p := part(id)
	if not p.is_empty():
		var lv := level(tune, id)
		return 0 if lv >= MAX_LEVEL else int((p["prices"] as Array)[lv])
	return int(find(id).get("price", 0))


## The night meet's prize (story fix-plan-v2, F 2026-11-27): a real drag run (not a false start
## or off the strip) ended `won` gives the Bawarka (in `cars`, the day `day`: "given"), a lost one
## opens it for sale at Mirek's (`keep` OPEN_KEY: "opened"); "" when nothing changed (already
## owned, or already open on a loss). street_meet.gd `_drag_end` calls it and says what happened.
static func meet_prize(cars: Dictionary, keep: Dictionary, won: bool, day: int) -> String:
	if cars.has(MEET_CAR):
		return ""
	if won:
		cars[MEET_CAR] = day
		keep[OPEN_KEY + MEET_CAR] = true
		return "given"
	if bool(keep.get(OPEN_KEY + MEET_CAR, false)):
		return ""
	keep[OPEN_KEY + MEET_CAR] = true
	return "opened"


## A car's own feel for car.gd `set_feel` ({} for the hatch and the TT: the plain feel).
static func feel(car_id: String) -> Dictionary:
	return car(car_id).get("feel", {})


## What a tap on `id` would do. `st` is {car, cars (id -> day), nitro (bool), tune (id -> level),
## open (ids of cars with `open` that are for sale now), respect (wallet.respect), roof (`roof_worn`)}:
## cars: "on" (on the road now), "switch" (owned: free), RETIRED (off sale and not owned: no tile),
## "locked" (an `open` car not opened yet, or
## a `respect` car with too little respect),
## "buy", "short"; nitro, looks and gear: "owned",
## "buy", "short"; roof loads: "worn" (on the roof: a tap takes it off), "switch" (owned: put it on),
## "gift" (a starter while Mirek's gift waits, `gift` in the state), "buy", "short"; parts: "max", "buy"
## (the next level), "short"; "" for an unknown id.
static func rule(id: String, zl: int, st: Dictionary) -> String:
	match kind(id):
		"dashboard":
			return "worn" if boar_worn(st) else "switch"
		"car":
			if id == str(st.get("car", DEFAULT_CAR)):
				return "on"
			if id == DEFAULT_CAR or (st.get("cars", {}) as Dictionary).has(id):
				return "switch"
			if bool(car(id).get("retired", false)):
				return RETIRED
			if car(id).has("open") and not (st.get("open", []) as Array).has(id):
				return "locked"
			if int(st.get("respect", 0)) < int(car(id).get("respect", 0)):
				return "locked"
		"nitro":
			if bool(st.get("nitro", false)):
				return "owned"
		"look", "gear":
			if has_look(st.get("tune", {}), id):
				return "owned"
		"roof":
			if has_look(st.get("tune", {}), id):
				return "worn" if id == str(st.get("roof", "")) else "switch"
			if bool(st.get("gift", false)) and id in STARTERS:
				return "gift"
		"part":
			if level(st.get("tune", {}), id) >= MAX_LEVEL:
				return "max"
		_:
			return ""
	return "buy" if zl >= price(id, st.get("tune", {}), int(st.get("respect", 0))) else "short"


## The numbers the car drives with: {top_mult, top_kmh (what the speedometer reaches, pull_curve.gd TOP), pull
## (multiplier), grip and turn (multipliers), turns (the car's own turning × the tyres', the card's bar), nitro (bool)}. `car_id` and `tune` as in `rule`'s state.
static func stats(car_id: String, tune: Dictionary, nitro := false) -> Dictionary:
	var c := car(car_id)
	if c.is_empty():
		c = car(DEFAULT_CAR)
	var eng := float(level(tune, "engine"))
	var tyr := float(level(tune, "tyres"))
	var top_m: float = float(c["top"]) * (1.0 + float(part("engine")["top"]) * eng)
	var pull_m: float = float(c["pull"]) * (1.0 + float(part("engine")["pull"]) * eng)
	var grip_m: float = float(c["grip"]) * (1.0 + float(part("tyres")["grip"]) * tyr)
	var high_m: float = 1.0 + float(part("engine").get("high", 0.0)) * eng
	var turn_m: float = 1.0 if tyr < 1.0 else 1.0 + float((part("tyres")["turn"] as Array)[int(tyr) - 1])
	return {"top_mult": top_m, "top_kmh": roundi(30.0 * PullCurve.TOP * top_m * 3.6), "pull": pull_m, "grip": grip_m, "turn": turn_m, "turns": turn_m * float((c.get("feel", {}) as Dictionary).get("turn", 1.0)), "nitro": nitro, "high": high_m}


## The stats the car would have after buying `id` (for the card's before / after), as `stats`.
static func stats_after(id: String, st: Dictionary) -> Dictionary:
	var car_id := str(st.get("car", DEFAULT_CAR))
	var tune: Dictionary = (st.get("tune", {}) as Dictionary).duplicate()
	var nitro := bool(st.get("nitro", false))
	match kind(id):
		"car":
			car_id = id
		"nitro":
			nitro = true
		"part":
			tune[id] = mini(level(tune, id) + 1, MAX_LEVEL)
	return stats(car_id, tune, nitro)

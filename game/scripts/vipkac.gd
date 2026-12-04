extends RefCounted
## Vipkac: two questlines round the Vitkac block on Bracka (BACKLOG "Vitkac quests", F 2026-11-03;
## design docs/design/vipkac.md). Vipkac is the parody name on the building (landmarks site `vitkac`);
## every label inside is a parody too (PRADAWNA bags, the BALANSIAGA drop, the KOLEJKUJ app).
##
## This script is the data and the arithmetic only (as coffee_run.gd): the places, the numbers, the
## pay and the result rules, and the words' tags. Two activities of the kit play them:
##   - vipkac_shop.gd, "Personal shopper": Klaudia's five bags to the Bristol, Pani Bożena's call half
##     way, back to Vipkac for the beige bag, then the Szeraton;
##   - vipkac_drop.gd, "The drop queue": Fabian's queue committee, three sitters in any order, then
##     the queue at Vipkac's front (crowds.gd's queue site QUEUE_ID) before the doors open.
## Every word they show (cards, toasts, the status line) is a line of dialogue.json group WORDS, tagged
## (`words`); what the passengers say on the way is in SHOP_LINES, DROP_LINES and SITTER_LINES.
## Ported 2026-12-03 from the unmerged build of 2026-11-11 onto the kit (lost-work sweep).

const Pacer := preload("res://scripts/pacer.gd")

const SHOP_ID := "vipkac_shop"
const DROP_ID := "vipkac_drop"
const SHOP_COLOUR := Color("#c84f9e")   # boutique orchid
const DROP_COLOUR := Color("#7a5cff")   # sneaker violet
const DARK := Color("#2a2030")
const SHOPPER := "Klaudia"
const CLIENT := "Pani Bożena"
const KID := "Fabian"
## dialogue.json: the cards', toasts' and status lines' words (every line tagged), and the bubbles.
const WORDS := "vipkac"
const SHOP_LINES := "vipkac_klaudia"
const DROP_LINES := "vipkac_fabian"
const SITTER_LINES := "vipkac_sitters"

## The call windows (shop hours), the first call and the spacing (pacing.json).
static var SHOP_HOURS: Vector2 = Pacer.span("vipkac_shop", "hours")
static var SHOP_FIRST: Vector2 = Pacer.span("vipkac_shop", "first_call")
static var SHOP_COOL: float = Pacer.num("vipkac_shop", "call_cool")
static var DROP_HOURS: Vector2 = Pacer.span("vipkac_drop", "hours")
static var DROP_FIRST: Vector2 = Pacer.span("vipkac_drop", "first_call")
static var DROP_COOL: float = Pacer.num("vipkac_drop", "call_cool")
## A run gives up after this long (s).
const PLAY_LIMIT := 1800.0

## Places (map x, z on the carriageway; check_story_goals.gd keeps each within its lane reach, in play
## and with a route from the spawn). Vipkac's door kerb on Bracka is the ride story's drop-off too
## (data/taxi_stories.json `vipkac`).
const DOOR := Vector2(-338.7, 363.8)
const BRISTOL := Vector2(-530.5, -895.4)   # Hotel Bristol's side on Karowa
const SZERATON := Vector2(30.4, 700.2)     # the hotel's front on Bolesława Prusa
const FABIAN_AT := Vector2(-128.4, 446.6)  # Nowy Świat by Plac Trzech Krzyży
## The building's front along Bracka (landmarks/srodmiescie.gd's Vitkac): the queue stands along it.
const FRONT := [Vector2(-358.7, 327.4), Vector2(-337.9, 391.8)]

# --- the shopper's numbers (*guess*, tune in a playtest) ---
const BAGS := 5
## The whole run's clock (s): Bristol is ~1.3 km away, then back and on to the Szeraton.
const SHOP_TIME := 420.0
## Pani Bożena rings when the car has covered this share of the way to Bristol (and at least
## CALL_AFTER s in); her call sends it back.
const CALL_SHARE := 0.45
const CALL_AFTER := 25.0
## Her call unanswered after this long (s): Klaudia's phone rings instead, on speaker, same news.
const CALL_LIFE := 10.0
const SHOP_PAY := 240
const SHOP_PAY_BAG := 25
const SHOP_TIME_CAP := 120   # 1 zł a second left, up to this
const SHOP_RESPECT := 50
const SHOP_RESPECT_BAG := 8
## GOLD: on time with at least this many bags still smooth.
const SHOP_GOLD_BAGS := 3

# --- the drop's numbers (*guess*) ---
const DROP_TIME := 330.0
const DROP_PAY := 120
const DROP_PAY_SITTER := 50
const DROP_RESPECT := 15      # a sitter
## crowds.gd's queue site at Vipkac's front, held while the drop runs (`hold_queue`).
const QUEUE_ID := "vipkac_queue"
const QUEUE_N := 12
## The legs of the shopper's run: Bristol, back to Vipkac for the swap, the Szeraton.
const SHOP_LEGS := [
	{"id": "bristol", "at": BRISTOL, "name": "Hotel Bristol"},
	{"id": "swap", "at": DOOR, "name": "Vipkac"},
	{"id": "szeraton", "at": SZERATON, "name": "Hotel Szeraton"},
]
## The three queue sitters (any order): id (their lines' tag), where, name, street.
const SITTERS := [
	{"id": "wiesia", "at": Vector2(-249.9, 714.3), "name": "Pani Wiesia", "street": "Hoża"},
	{"id": "gienek", "at": Vector2(-79.6, -18.9), "name": "Pan Gienek", "street": "Foksal"},
	{"id": "julka", "at": Vector2(-168.2, 975.8), "name": "Julka", "street": "Mokotowska"},
]


## DROP: the nearest sitter not yet picked up, or Vipkac's door once all three are in.
static func drop_target(got: Array, from: Vector2) -> Vector2:
	var best := Vector2.INF
	var bd := INF
	for s: Dictionary in SITTERS:
		if got.has(s["id"]):
			continue
		var d: float = from.distance_to(s["at"])
		if d < bd:
			bd = d
			best = s["at"]
	return DOOR if best == Vector2.INF else best


## SHOP pay: [zł, respect] for the bags still smooth and the seconds left (late: half).
static func shop_pay(bags_left: int, seconds_left: float) -> Array:
	var lost := BAGS - clampi(bags_left, 0, BAGS)
	var zl := maxi(0, SHOP_PAY - SHOP_PAY_BAG * lost) + clampi(int(seconds_left), 0, SHOP_TIME_CAP)
	var resp := maxi(0, SHOP_RESPECT - SHOP_RESPECT_BAG * lost)
	if seconds_left <= 0.0:
		zl /= 2
		resp /= 2
	return [zl, resp]


## SHOP's result for the questline (activity.gd Result: 1 SILVER, 2 GOLD): any delivery finishes it
## (late too: "done means done"), GOLD on time with SHOP_GOLD_BAGS bags or more smooth.
static func shop_result(bags_left: int, seconds_left: float) -> int:
	return 2 if seconds_left > 0.0 and bags_left >= SHOP_GOLD_BAGS else 1


## DROP pay: [zł, respect] for the sitters who made the queue in time (0..3).
static func drop_pay(n: int) -> Array:
	return [DROP_PAY + DROP_PAY_SITTER * n, DROP_RESPECT * n]


## DROP's result: the doors opened, so it is finished whatever came of it (SILVER); GOLD with the whole
## committee in the queue.
static func drop_result(n: int) -> int:
	return 2 if n >= SITTERS.size() else 1


## DROP: the result card's words' tag for how many made it (0 the empty box .. 3 the shoes).
static func drop_tier(n: int) -> String:
	return "drop_end_%d" % clampi(n, 0, SITTERS.size())


static func sitter(id: String) -> Dictionary:
	for s: Dictionary in SITTERS:
		if s["id"] == id:
			return s
	return {}


## Where crowds.gd's queue site stands: Vipkac's front, across the footway from the door kerb (the line
## runs along the footway nearest it).
static func queue_at() -> Vector2:
	var a: Vector2 = FRONT[0]
	var b: Vector2 = FRONT[1]
	var dir := (b - a).normalized()
	return a + dir * (DOOR - a).dot(dir)


## The words of tag `tag` from dialogue.json group WORDS, [Polish, English] ("" each when missing), with
## `args` put into the line's %s / %d.
static func words(dialogue: Node, tag: String, args: Array = []) -> Array:
	var l: Array = dialogue.line(WORDS, tag, true) if dialogue != null else []
	if l.size() < 2:
		return ["", ""]
	var out := [str(l[0]), str(l[1])]
	if not args.is_empty():
		for i in 2:
			if (out[i] as String).contains("%"):
				out[i] = (out[i] as String) % args
	return out


static func mmss(s: float) -> String:
	var n := maxi(0, ceili(s))
	return "%d:%02d" % [n / 60, n % 60]

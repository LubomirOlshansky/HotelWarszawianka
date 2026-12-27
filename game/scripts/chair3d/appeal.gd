extends RefCounted
## Circle Back's Appeal (appeal.js and nickname.js, ref 41370c6), pure and static: one lap from the standing
## start against a colleague's benchmark carried in a CB1 code. The code is the web game's own (base64url of
## the JSON [nickname, ms, split1, split2, split3]), so a code made in the browser opens here and the other
## way round: the sim is the same to the tick (check_chair3d_sim), so the times mean the same. Nothing is
## sent anywhere: the player copies the code and chooses who gets it.

const Words := preload("res://scripts/chair3d/words.gd")

## The nickname rules (nickname.js): 3 to 18 letters, digits and ` ._'-`, starting with a letter or digit,
## not a reserved or rude word. Returns the cleaned name, or "" when it is not allowed.
static func nickname(raw: String) -> String:
	var name := raw.strip_edges()
	while name.contains("  "):
		name = name.replace("  ", " ")
	if name.length() < 3 or name.length() > 18:
		return ""
	if not RegEx.create_from_string("^[\\p{L}\\p{N}][\\p{L}\\p{M}\\p{N} ._'-]*$").search(name):
		return ""
	var plain := RegEx.create_from_string("[\\p{M} ._'-]").sub(name.to_lower(), "", true)
	if RegEx.create_from_string("^(admin|administrator|moderator|bot|ai|system|staff|goldmensnacks|server|anonymous)\\d*$").search(plain):
		return ""
	if RegEx.create_from_string("fuck|nigg[ae]r?|hitler|nazi|cunt|kurwa|сука|хуй").search(plain):
		return ""
	return name


## The office alias for an empty name field (nickname.js `officeAlias`), from `roll` in [0, 1).
static func office_alias(roll: float) -> String:
	var specials := Words.list("alias_specials")
	var offices := Words.list("alias_offices")
	var titles := Words.list("alias_titles")
	var n := specials.size() + offices.size() * titles.size()
	var i := clampi(int(roll * n), 0, n - 1)
	if i < specials.size():
		return specials[i]
	i -= specials.size()
	return "%s %s" % [offices[i / titles.size()], titles[i % titles.size()]]


## The challenge code for a finished Appeal (appeal.js `codeFor`): "CB1-" and base64url without padding.
static func code_for(name: String, time: float, splits: Array) -> String:
	var who := nickname(name)
	var data: Array = [who if who != "" else "Applicant", roundi(time * 1000.0)]
	for t: float in splits:
		data.append(roundi(t * 1000.0))
	var b64 := Marshalls.utf8_to_base64(JSON.stringify(data))
	return "CB1-" + b64.replace("+", "-").replace("/", "_").replace("=", "")


## A colleague's benchmark from a pasted code or link (appeal.js `readCode`): {name, ms, splits}, or {}
## when it is not a CB1 code, does not parse, or its times could not be driven.
static func read_code(raw: String) -> Dictionary:
	var parts := raw.strip_edges().split("#")
	var value := parts[parts.size() - 1]
	if not RegEx.create_from_string("^CB1-[A-Za-z0-9_-]{10,232}$").search(value):
		return {}
	var b64 := value.substr(4).replace("-", "+").replace("_", "/")
	while b64.length() % 4 != 0:
		b64 += "="
	var v: Variant = JSON.parse_string(Marshalls.base64_to_utf8(b64))
	if not v is Array or (v as Array).size() != 5 or not v[0] is String or nickname(str(v[0])) == "":
		return {}
	for i in range(1, 5):
		if not (v[i] is float or v[i] is int) or float(v[i]) != floorf(float(v[i])):
			return {}
	var ms := int(v[1])
	var a := int(v[2])
	var b := int(v[3])
	var c := int(v[4])
	if a < 4100 or b - a < 4200 or c - b < 1400 or ms - c < 2450 or ms > 3600000:
		return {}
	return {"name": nickname(str(v[0])), "ms": ms, "splits": [a, b, c]}


## The verdict line (appeal.js `verdict`): the first benchmark, a dead heat, approved or denied by the gap.
static func verdict(ms: int, goal: Dictionary) -> String:
	if goal.is_empty():
		return Words.w("appeal_filed")
	var d := int(goal.get("ms", 0)) - ms
	if d == 0:
		return Words.w("appeal_dead_heat")
	return Words.w("appeal_approved_by" if d > 0 else "appeal_denied_by") % ("%d.%03d" % [absi(d) / 1000, absi(d) % 1000])


## The stamp and verdict use the same rounded-millisecond comparison.
static func stamp_key(ms: int, goal: Dictionary) -> String:
	if goal.is_empty() or ms == int(goal["ms"]):
		return "stamp_filed"
	return "stamp_approved" if ms > 0 and ms < int(goal["ms"]) else "stamp_retry"

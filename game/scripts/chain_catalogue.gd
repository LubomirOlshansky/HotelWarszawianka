extends RefCounted
## The parody chain catalogue (living-city phase 2, 2026-12-10): the one owner of the invented
## chains the city's shops, cafés, banks, filling stations and parcel lockers wear
## (game/data/chains.json). Baked pois carry a chain id as `c` (tools/bake_street_pois.py maps the
## real brands to ids bake-side; no real name reaches the game); chain_fronts.json places
## hand-picked fronts by id. Everything that draws or names a chain asks here: its sign, gloss,
## fascia colour and interior, and neon tube colour.

const PATH := "res://data/chains.json"

static var _rows: Dictionary = {}


## Every chain row by id ({name, en, kinds, fascia, interior, tube, about}), read once.
static func rows() -> Dictionary:
	if _rows.is_empty():
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if data is Dictionary and data.get("chains") is Dictionary:
			_rows = data["chains"]
		else:
			push_warning("chain_catalogue: could not read %s" % PATH)
	return _rows


static func has(id: String) -> bool:
	return rows().has(id)


## The sign word (Polish, uppercase), "" for an unknown id.
static func sign(id: String) -> String:
	return str(rows().get(id, {}).get("name", ""))


static func gloss(id: String) -> String:
	return str(rows().get(id, {}).get("en", ""))


## The fascia's colour with the interior look in alpha (0 cool, 1 warm, 2 warm with mannequins),
## as the chain-front MultiMesh's custom data reads it (actor.gdshader parts 11-14).
static func fascia(id: String) -> Color:
	var row: Dictionary = rows().get(id, {})
	var c := Color(str(row.get("fascia", "#808080")))
	c.a = float(row.get("interior", 0))
	return c


## The neon letters' colour.
static func tube(id: String) -> Color:
	return Color(str(rows().get(id, {}).get("tube", "#ffffff")))


## The chain's own mark on its store fronts (front_kit.gd `_chain_mark`): "butterfly" (BIEDRONIX),
## "lily_pad_24" (FROGS), "" for none.
static func mark(id: String) -> String:
	return str(rows().get(id, {}).get("mark", ""))

extends RefCounted
## Do świtu's pictures (docs/design/smola-dawn.md): the two sheets tools/dawn_art_sheets.py makes and how a
## sprite of them is put on the canvas, for dawn_match.gd. people.png holds every figure with its foot's
## pivot (the crowd's six dancers, the hunter, the vampires and their ashes, the bat, the DJ), room.png the
## hall, the sun's shutter, the three skies behind it and the small things; data/dawn_art.json has their
## rects.
##
## Every figure is drawn facing right: whoever looks left is flipped. Loaded by `open()` when a night
## starts and dropped by `close()` with the view (about 3 MB of RGBA8), never resident in the city. Two
## textures, so a frame is a handful of batches.

const Kit := preload("res://scripts/pixel_kit.gd")

const DIR := "res://art/club_dawn/"
const META := "res://data/dawn_art.json"
## A dancer's own step is frames 0-7, two beats long; 8-11 is the jump with both arms up, one beat.
const FRAMES := 8
const LOOKS := 6
const JUMP := 8
const JUMP_FRAMES := 4
## The dancer in the blue tracksuit, the brightest of them; the DJ's gestures.
const BLUE := 5
const DJ_FRAMES := 7

static var _people: Texture2D
static var _room: Texture2D
static var _rects := {}
static var _pivots := {}
## The sun's middle and radius on the wall sprite, and the row where the wall meets the floor.
static var sun := Vector3(280, 75, 50)
static var horizon := 143.0
## Keys a draw asked for that the sheets do not have (check_dawn.gd: none).
static var misses := {}


static func open() -> void:
	if _people != null:
		return
	_people = load(DIR + "people.png")
	_room = load(DIR + "room.png")
	if not _rects.is_empty():
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(META))
	if not d is Dictionary:
		return
	for sheet: String in ["people", "room"]:
		var rs: Dictionary = d[sheet]["rects"]
		for k: String in rs:
			var a: Array = rs[k]
			var key := k if sheet == "people" else "room/" + k
			_rects[key] = Rect2(a[0], a[1], a[2], a[3])
			if a.size() >= 6:
				_pivots[key] = Vector2(a[4], a[5])
	var s: Array = d["sun"]
	sun = Vector3(s[0], s[1], s[2])
	horizon = float(d["horizon"])


## Drops the sheets: the textures are freed with the last reference.
static func close() -> void:
	_people = null
	_room = null


static func loaded() -> bool:
	return _people != null


## The loaded sheets' pixels (check_dawn.gd: the memory a night costs).
static func pixels() -> int:
	var n := 0
	for t: Texture2D in [_people, _room]:
		if t != null:
			n += t.get_width() * t.get_height()
	return n


static func has(key: String) -> bool:
	return _rects.has(key)


static func size_of(key: String) -> Vector2:
	return (_rects.get(key, Rect2()) as Rect2).size


## A figure with its foot at (x, foot), facing right (left when `flip`).
static func figure(p: Kit, key: String, x: float, foot: float, flip := false, mod := Color.WHITE) -> void:
	if not _rects.has(key):
		misses[key] = true
		return
	var r: Rect2 = _rects[key]
	var pv: Vector2 = _pivots.get(key, Vector2.ZERO)
	p.sprite(_people, r, x - (r.size.x - pv.x if flip else pv.x), foot - pv.y, 1.0, mod, flip)


## A piece of the room with its top left corner at (x, y).
static func piece(p: Kit, key: String, x: float, y: float, mod := Color.WHITE, flip := false) -> void:
	if not _rects.has("room/" + key):
		misses[key] = true
		return
	p.sprite(_room, _rects["room/" + key], x, y, 1.0, mod, flip)


## The middle `w` columns of a place (hall, patio, red) over the whole canvas.
static func wall(p: Kit, w: float, place: String, mod := Color.WHITE) -> void:
	if not _rects.has("room/" + place):
		misses[place] = true
		return
	var r: Rect2 = _rects["room/" + place]
	var cut := clampf(sun.x - w * 0.5, 0.0, maxf(0.0, r.size.x - w))
	p.sprite(_room, Rect2(r.position + Vector2(roundf(cut), 0), Vector2(minf(w, r.size.x), r.size.y)), 0, 0, 1.0, mod)

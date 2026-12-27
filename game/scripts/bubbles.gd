extends Control
## Speech bubbles and name tags over things in the world, drawn in the HUD layer
## (full resolution, above the pixel-art view, so they need no 3D transparency).
##
## Anyone can talk: pass a Node3D (the bubble follows it), a Callable that returns
## a world position, or a fixed Vector3. A line appears whole while the player drives. At a stop
## it types itself out before the reading time starts. One bubble per speaker: a new line
## replaces the old one. Off-screen speakers are pinned to the screen edge with the
## tail pointing their way.
##
##   bubbles.say(rival_node, "Seba z Pragi", "Ej, kierowniku!", "Hey, boss!")
##   bubbles.tag(rival_node, "Seba z Pragi", Color("#b45cff"))
##
## Loop 2e: sized in points (the line 15 pt, the English 13, names 11), in the HUD's card
## recipe (a near-black violet card, ink text, the speaker's name in their colour), and placed
## clear of every rect the HUD has on screen (hud.gd `panel_rects`: the top row, the minimap and
## the wallet, the pedals, the radio ticker, cards, toasts, the status) inside the safe area
## under the top row; a bubble that finds no free spot above or below where it wanted to be
## keeps that spot (`overlaps` counts them, for tools/check_hud.gd).
## F 2026-11-11: a quest or police line (chatter.gd QUEST, POLICE) from a person carries their small
## face on the left (Portraits: the portrait, or their initial on a disc in their colour), so the
## player sees who is talking, not only a name; ambient chatter and shouts stay name-only.

const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Messages := preload("res://scripts/messages.gd")

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0

## World position -> screen pixels; set by the game (camera and pixel scale).
var project: Callable
## Loop 2e: pixels per point (the HUD's).
var pt := 1.0
## Shared with the HUD. Standalone previews use the same director in parked mode.
var messages: Messages
var _standalone := false
var sync_messages: Callable

const TYPE_RATE := 42.0      # characters per second
const FADE := Messages.SPEECH_OUT
## Loop 2e: sizes in points.
const LINE_SIZE := 15.0
const SUB_SIZE := 13.0
const NAME_SIZE := 11.0
## F 2026-11-20: a small-talk bubble (a taxi passenger's chat while the player drives) is set this much
## smaller and narrower, so it can be read at a glance.
const SMALL := 0.8
## F 2026-11-11: the speaker's face beside a quest line, in points, and the gap to the text.
const FACE := 30.0
const FACE_GAP := 6.0
const WIDTH := 220.0
## A bubble that finds no room at WIDTH tries again this narrow (more lines, less wide), then
## this wide (fewer lines, to fit a low gap); with no room at all it waits (its clock stopped)
## up to the bubble expiry, then the line is dropped.
const NARROW := 150.0
const WIDE := 320.0

const PAD := 8.0
const TAIL := 10.0
## PT-9: the longest tail, in points: a bubble that had to move away from its speaker still points at it.
const REACH := 150.0
## The HUD's card recipe (hud.gd CARD_BG) and its text colours.
const CARD_BG := UiKit.CARD
const INK := UiKit.INK
const SUB := UiKit.SUB

var _bubbles: Array[Dictionary] = []
var _exposure_lines: Array[Array] = []
var _tags: Array[Dictionary] = []
var _panel: StyleBoxFlat
var _tag_box: StyleBoxFlat
## Loop 2e: where each bubble went in the last layout, and how many found no room (waiting).
var rects: Array[Rect2] = []
var overlaps := 0


func _ready() -> void:
	if messages == null:
		messages = Messages.new()
		_standalone = true
		messages.tick(Messages.STOP_TIME, Messages.FREE)
	messages.started.connect(_render_speech)
	messages.ended.connect(_end_speech)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = StyleBoxFlat.new()
	_panel.bg_color = CARD_BG
	_panel.border_color = UiKit.EDGE_STRONG
	_panel.set_border_width_all(maxi(1, roundi(1.0 * pt)))
	_panel.set_corner_radius_all(roundi(UiKit.R_CARD * pt))
	_tag_box = StyleBoxFlat.new()
	_tag_box.bg_color = CARD_BG
	_tag_box.set_corner_radius_all(roundi(UiKit.R_SMALL * pt))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS  # the 256 px portraits drawn at ~30 pt


func _px(points: float) -> int:
	return maxi(1, roundi(points * pt))


## Submit both languages together. Parked speech keeps the authored duration. `height` lifts the tail above a Node3D anchor's origin. `kind` is the line's class in
## the chatter budget (chatter.gd: QUEST by default, POLICE, REACTION, AMBIENT) and `key` narrows a
## reaction ("bump", "near_miss"). An accepted character line may wait for the panel.
func say(anchor: Variant, speaker: String, line: String, subtitle := "", seconds := 4.0,
		accent := UiKit.GOLD, height := 2.6, kind := Chatter.QUEST, key := "", small := false, objective_id := "", short := []) -> bool:
	if quiet_all:
		return false
	if typeof(anchor) == TYPE_OBJECT and not is_instance_valid(anchor):
		return false
	if anchor is Callable and not (anchor as Callable).is_valid():
		return false
	if sync_messages.is_valid():
		sync_messages.call()
	var replacing := is_talking(anchor)
	_sense()
	var other := count() - (1 if replacing else 0)
	if not chatter.allows(kind, other, key):
		chatter.dropped[kind] += 1
		return false
	# At speed a speaker without a face (the navigation) talks on the message line too, with an initial: a bubble
	# over the road would be a second place to look (F 2026-12-22).
	var person := kind in [Chatter.QUEST, Chatter.POLICE] \
			and (Portraits.has_face(speaker) or (speaker != "" and chatter.kmh > Chatter.STREET_KMH))
	var rank := Messages.QUEST_LINE if kind == Chatter.QUEST else Messages.AMBIENT
	if kind == Chatter.POLICE:
		rank = Messages.ALERT
	var verdict := messages.request({"channel": "panel" if person else "bubble", "priority": rank,
			"text_pl": line, "text_en": subtitle, "speaker": speaker, "anchor": anchor, "seconds": seconds,
			"accent": accent, "height": height, "kind": kind, "key": key, "small": small,
			"objective_id": objective_id, "full_pl": line, "full_en": subtitle, "short": short})
	if verdict == Messages.DROP:
		chatter.dropped[kind] += 1
	return verdict != Messages.DROP


## Only admitted lines reach the display. A released line can have lost its speaker meanwhile.
func _render_speech(item: Dictionary) -> void:
	if item.channel not in Messages.SPEECH:
		return
	var anchor: Variant = item.get("anchor", Vector3.ZERO)
	if quiet_all or (typeof(anchor) == TYPE_OBJECT and not is_instance_valid(anchor)) \
			or (anchor is Callable and not (anchor as Callable).is_valid()):
		messages.complete(item)
		return
	var line := Lang.pick(item.text_pl, item.text_en)
	var speaker: String = item.get("speaker", "")
	var kind: int = item.get("kind", Chatter.QUEST)
	var typing := 0.0 if item.moving else line.length() / TYPE_RATE
	var parked := maxf(item.get("seconds", 0.0), Chatter.read_time(line))
	var b := {"item": item, "anchor": anchor, "speaker": speaker, "line": line, "sub": "", "age": 0.0,
			"life": typing + Messages.hold(item, parked, FADE + Messages.SPEECH_IN), "typing": typing,
			"accent": Access.tint(item.get("accent", UiKit.GOLD)), "height": item.get("height", 0.0), "kind": kind,
			"chase_reaction": chatter.context == Messages.CHASE and kind == Chatter.REACTION, "small": item.get("small", false),
			"loud": item.get("key", "") in Chatter.LOUD_KEYS}
	if item.channel == "panel":
		b["face"] = true
		b["tex"] = Portraits.face(speaker)
		b["letter"] = Portraits.initial(speaker)
		_cur = b
		_panel_changed()
	else:
		hush(anchor)
		_make_room()
		b["wide"] = _measure(b, WIDTH)
		_bubbles.append(b)
	chatter.admitted(kind, item.get("key", ""))
	queue_redraw()


## A stage withdrawal also closes the exposure of exactly the bubble that was on screen.
func _end_speech(item: Dictionary) -> void:
	if item.channel == "panel":
		_cur = Messages.NOTHING_READY
		_panel_changed()
	elif item.channel == "bubble":
		for i in _bubbles.size():
			if is_same(_bubbles[i].item, item):
				_erase_bubble(i)
				break
	else:
		return
	queue_redraw()


## Phase 0.2: a quest or police line jumps the rate cap but not the two on screen: with two up, the
## oldest ambient or reaction bubble goes (else the oldest of all). In a chase (chatter.gd
## `max_on_screen`) one voice at a time: the new line takes the old one's place.
func _make_room() -> void:
	while not _bubbles.is_empty() and _bubbles.size() >= chatter.max_on_screen():
		var drop := 0
		for i in _bubbles.size():
			if int(_bubbles[i].get("kind", Chatter.QUEST)) >= Chatter.REACTION:
				drop = i
				break
		_drop_bubble(drop)


## Ambient chatter (crowds, dog walkers, bus stops...) keeps quiet while the player drives
## faster than AMBIENT_MUTE_KMH (walking pace since 2026-12-22); quest, police and rival lines use `say` and always show.
## Phase 0.2: the whole budget is chatter.gd's (its STREET_KMH is this).
const AMBIENT_MUTE_KMH := Chatter.STREET_KMH

## Gives the player's speed in km/h (main.gd); unset means never muted.
var kmh: Callable
## Phase 0.2: true while the car struggles (main.gd: car.gd struggling() or the stuck offer up);
## ambient and reaction lines are dropped then and for Chatter.QUIET_AFTER s after.
var struggle: Callable
## Phase 0.2: true while a card (a job's, a ride's, the full map) is up; ambient lines wait.
var cards_up: Callable
## The one chatter budget (chatter.gd); its level is the setting (settings.gd `chatter`).
var chatter := Chatter.new()
## A focused moment (street_meet.gd's drag, PT-49): every speaker waits; nothing new shows.
var quiet_all := false


func muted() -> bool:
	return kmh.is_valid() and float(kmh.call()) > AMBIENT_MUTE_KMH


## Whether a line of `kind` (chatter.gd) would show now; the dialogue asks before it uses a line up.
## A refusal counts as dropped (chatter.gd `dropped`, the summary).
func allows(kind: int, key := "") -> bool:
	_sense()
	if chatter.allows(kind, count(), key):
		return true
	chatter.dropped[kind] += 1
	return false


## The budget's view of the game now: struggling, speed, a card up (the callables main.gd sets).
func _sense() -> void:
	chatter.sense(struggle.is_valid() and bool(struggle.call()),
			float(kmh.call()) if kmh.is_valid() else 0.0, cards_up.is_valid() and bool(cards_up.call()))


## `say` for ambient chatter: dropped while the player drives fast (G16), while the car struggles,
## while a card is up, or inside the budget's gap (chatter.gd).
func say_ambient(anchor: Variant, speaker: String, line: String, subtitle := "", seconds := 4.0,
		accent := UiKit.GOLD, height := 2.6) -> bool:
	return say(anchor, speaker, line, subtitle, seconds, accent, height, Chatter.AMBIENT)


## `say` for someone reacting to the player (a shout, a near miss, a horn): one in
## Chatter.REACTION_WINDOW s, and none while the car struggles.
func say_reaction(anchor: Variant, speaker: String, line: String, subtitle := "", seconds := 4.0,
		accent := UiKit.GOLD, height := 2.6, key := "") -> bool:
	return say(anchor, speaker, line, subtitle, seconds, accent, height, Chatter.REACTION, key)


## A bubble's size with its text wrapped `width` points wide (a face adds its column on the left and
## keeps the bubble at least its height): {size, name_h, line_h}.
func _measure(b: Dictionary, width: float) -> Dictionary:
	var font := ThemeDB.fallback_font
	var w := width * pt
	var k := SMALL if bool(b.get("small", false)) else 1.0
	var line_size := font.get_multiline_string_size(b["line"], HORIZONTAL_ALIGNMENT_LEFT, w, _px(LINE_SIZE * k))
	var sub_size := Vector2.ZERO
	if b["sub"] != "":
		sub_size = font.get_multiline_string_size(b["sub"], HORIZONTAL_ALIGNMENT_LEFT, w, _px(SUB_SIZE * k))
	var name_h := font.get_height(_px(NAME_SIZE * k)) if b["speaker"] != "" else 0.0
	var name_w := font.get_string_size(String(b["speaker"]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, _px(NAME_SIZE * k)).x
	var size := Vector2(maxf(line_size.x, maxf(sub_size.x, name_w)),
			name_h + line_size.y + (sub_size.y + 2.0 * pt if b["sub"] != "" else 0.0)) + Vector2.ONE * PAD * pt * 2.0
	if b.get("face", false):
		size.x += (FACE + FACE_GAP) * pt
		size.y = maxf(size.y, (FACE + PAD * 2.0) * pt)
	return {"size": size, "name_h": name_h, "line_h": line_size.y}


## Removes the bubble over `anchor`, if any.
func hush(anchor: Variant) -> void:
	for i in range(_bubbles.size() - 1, -1, -1):
		if _same(_bubbles[i]["anchor"], anchor):
			_drop_bubble(i)
	queue_redraw()


## Compare anchors of the same type so a fixed point can share the HUD with moving speakers.
static func _same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b


## Drops every line of `speaker` from the portrait panel (the one up and the queued ones) and their
## floating bubbles: a run that ends takes its friend's unsaid lines with it (rave.gd `drop`, B20-31).
func forget(speaker: String) -> void:
	messages.discard_channel("panel", true, speaker)
	messages.discard_channel("bubble", true, speaker)


func clear() -> void:
	if messages != null:
		messages.discard_channel("bubble", true)
		messages.discard_channel("panel", true)
	queue_redraw()


## Bind to the particular accepted bubble before another line can replace it at this anchor.
func exposure_line(anchor: Variant, clock: Callable) -> Dictionary:
	for b in _bubbles:
		if _same(b["anchor"], anchor):
			var state := {"since": -1.0, "spans": [], "ended": false, "end": INF}
			if not visibility_changed.is_connected(_exposure_visibility_changed):
				visibility_changed.connect(_exposure_visibility_changed)
			_exposure_lines.append([b, clock, state])
			return state
	return {}


func _exposure_visibility_changed() -> void:
	if not _exposure_lines.is_empty() and not is_visible_in_tree():
		_observe_exposure_layout([], Rect2())


## Headless has no draw pass. Run the same layout for the tracked bubbles.
func exposure_layout() -> void:
	if not _exposure_lines.is_empty():
		layout()


func _drop_bubble(i: int) -> void:
	messages.complete(_bubbles[i].item)


func _erase_bubble(i: int) -> void:
	if not _exposure_lines.is_empty():
		for k in range(_exposure_lines.size() - 1, -1, -1):
			if is_same(_exposure_lines[k][0], _bubbles[i]):
				_end_exposure_line(k)
	_bubbles.remove_at(i)


func _end_exposure_line(i: int) -> void:
	var tracked := _exposure_lines[i]
	var clock: Callable = tracked[1]
	var state: Dictionary = tracked[2]
	var now: float = clock.call()
	_readable_line(state, now, false)
	state["ended"] = true
	state["end"] = now
	_exposure_lines.remove_at(i)


func _observe_exposure_layout(rows: Array, area: Rect2) -> void:
	for tracked in _exposure_lines:
		var b: Dictionary = tracked[0]
		var clock: Callable = tracked[1]
		var now: float = clock.call()
		var readable := false
		if is_visible_in_tree() and float(b["age"]) >= maxf(float(b["typing"]), Messages.SPEECH_IN) \
				and float(b["age"]) <= float(b["life"]) - FADE:
			for row: Array in rows:
				if is_same(row[0], b) and area.encloses(row[2]):
					readable = true
					break
		_readable_line(tracked[2], now, readable)


static func _readable_line(state: Dictionary, now: float, readable: bool) -> void:
	var since: float = state["since"]
	if readable and since < 0.0:
		state["since"] = now
	elif not readable and since >= 0.0:
		state["spans"].append(Vector2(since, now))
		state["since"] = -1.0


## Active speakers plus accepted portrait lines, as expected by chatter.
func count() -> int:
	return _bubbles.size() + (0 if _cur.is_empty() else 1) + messages.queued("panel")


func is_talking(anchor: Variant) -> bool:
	for b in _bubbles:
		if _same(b["anchor"], anchor):
			return true
	return false


## A small name label that stays over `anchor` until untag(); hidden while it talks.
func tag(anchor: Variant, text: String, colour: Color, height := 2.6) -> void:
	colour = Access.tint(colour)  # colour-safe (access.gd)
	for t in _tags:
		if _same(t["anchor"], anchor):
			t["text"] = text
			t["colour"] = colour
			return
	_tags.append({"anchor": anchor, "text": text, "colour": colour, "height": height})


func untag(anchor: Variant) -> void:
	for i in range(_tags.size() - 1, -1, -1):
		if _same(_tags[i]["anchor"], anchor):
			_tags.remove_at(i)


func _process(dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_frame(dt)
	spent_usec += Time.get_ticks_usec() - t0


func _frame(dt: float) -> void:
	if not is_visible_in_tree() or get_tree().paused:
		return
	if _standalone:
		messages.tick(dt, Messages.FREE)
		if messages.queued() > 0:
			messages.next_ready()
	chatter.clock += dt
	_sense()
	_panel_step(dt)
	if _bubbles.is_empty() and _tags.is_empty():
		return
	if chatter.context >= Messages.CHASE:
		# A chase began (messages.gd): the city's chatter already up goes, one voice stays.
		for i in range(_bubbles.size() - 1, -1, -1):
			var keep_hit := chatter.context == Messages.CHASE and bool(_bubbles[i]["chase_reaction"])
			if (not keep_hit and int(_bubbles[i]["kind"]) >= Chatter.REACTION) or _bubbles.size() > chatter.max_on_screen():
				_drop_bubble(i)
	for i in range(_bubbles.size() - 1, -1, -1):
		var b := _bubbles[i]
		if messages.attention != Messages.STOPPED:
			b.typing = 0.0
		if chatter.kmh > Chatter.STREET_KMH and int(b["kind"]) >= Chatter.REACTION and not b["loud"]:
			b["life"] = minf(b["life"], float(b["age"]) + FADE)  # the street's words stay behind
		if b.get("waiting", false):
			b["waited"] = float(b.get("waited", 0.0)) + dt
		else:
			b["age"] = float(b["age"]) + dt
		if b["age"] >= b["life"] or float(b.get("waited", 0.0)) > Messages.EXPIRY.bubble \
				or (b["anchor"] is Object and not is_instance_valid(b["anchor"])):
			_drop_bubble(i)
	queue_redraw()


## Resolve the tail's world position. Fixed points already include the speaker's height.
func _where(anchor: Variant, height: float) -> Vector3:
	if anchor is Vector3:
		var point: Vector3 = anchor
		return point if point.is_finite() else Vector3.INF
	if anchor is Callable:
		return (anchor as Callable).call()
	if anchor is Node3D and is_instance_valid(anchor):
		return (anchor as Node3D).global_position + Vector3(0, height, 0)
	return Vector3.INF


func _draw() -> void:
	var t0 := Time.get_ticks_usec()
	_paint()
	_draw_panel()
	spent_usec += Time.get_ticks_usec() - t0


## The HUD's rects on screen now (empty without a HUD).
func _hud_rects() -> Array[Rect2]:
	var hud := get_parent()
	var out: Array[Rect2] = []
	if hud != null and hud.has_method("panel_rects"):
		out.assign(hud.panel_rects())
	return out


## The road ahead of the player's car on screen (hud.gd `keep_clear_rects`, F 2026-11-11: "the
## partners' messages should not make it hard to see what's in front"): a bubble keeps off it when
## it can, and stands there only when nowhere else is free.
func _hud_keep_clear() -> Array[Rect2]:
	var hud := get_parent()
	var out: Array[Rect2] = []
	if hud != null and hud.has_method("keep_clear_rects"):
		out.assign(hud.keep_clear_rects())
	return out


## What no bubble covers, a quest line included: the navigation and a moving car (hud.gd
## `hard_clear_rects`, HUD messages PR 2).
func _hud_hard_clear() -> Array[Rect2]:
	var hud := get_parent()
	var out: Array[Rect2] = []
	if hud != null and hud.has_method("hard_clear_rects"):
		out.assign(hud.hard_clear_rects())
	return out


## Where bubbles may go: inside the safe area under the HUD's top row.
func _area() -> Rect2:
	var hud := get_parent()
	if hud != null and hud.has_method("bubble_area"):
		return hud.bubble_area()
	return get_viewport_rect().grow(-8.0 * pt)


## Loop 2e: where every bubble goes this frame: [bubble, speaker on screen, rect] each. Two
## speakers close together: the later bubble steps up (or down) out of the earlier one's way;
## every bubble keeps clear of the HUD's rects.
func layout() -> Array:
	var out := []
	rects.clear()
	overlaps = 0
	if not project.is_valid():
		if not _exposure_lines.is_empty():
			_observe_exposure_layout(out, Rect2())
		return out
	var area := _area()
	var placed := _hud_rects()
	var ahead := _hud_keep_clear()
	var hard := _hud_hard_clear()
	for b in _bubbles:
		var with_road: Array[Rect2] = placed.duplicate()
		with_road.append_array(ahead)
		# HUD messages PR 2 (critique S2 "navigation loses to speech"): the city's chatter never
		# stands on the road ahead, the car or the turn cue; it waits (the bubble expiry) and goes. Only a
		# quest or police line, with nowhere else, may cover the road, and never the car or the cue.
		var tries: Array = [with_road]
		if not ahead.is_empty() and int(b.get("kind", Chatter.QUEST)) < Chatter.REACTION:
			var with_hard: Array[Rect2] = placed.duplicate()
			with_hard.append_array(hard)
			tries.append(with_hard)
		var p := _where(b["anchor"], b["height"])
		if p == Vector3.INF:
			continue
		var at: Vector2 = project.call(p)
		var m: Dictionary = b["wide"]
		# The road ahead first (`ahead`), then (a quest line only) without it: such a bubble may
		# cover the road only when the HUD leaves it nowhere else.
		var found := [Rect2(), false]
		for k in tries.size():
			var avoid: Array[Rect2] = tries[k]
			found = _clear(_place(m["size"], at, area), avoid, area)
			# No room as it is: wrapped narrower it may fit beside what's in the way, wider it may
			# fit a low gap.
			for alt in [["narrow", NARROW], ["widest", WIDE]]:
				if found[1]:
					break
				if not b.has(alt[0]):
					b[alt[0]] = _measure(b, alt[1])
				var other := _clear(_place(b[alt[0]]["size"], at, area), avoid, area)
				if other[1]:
					found = other
					m = b[alt[0]]
			if found[1]:
				break
			m = b["wide"]
		b["waiting"] = not found[1]
		if not found[1]:
			overlaps += 1
			continue
		var rect: Rect2 = found[0]
		placed.append(rect)
		rects.append(rect)
		out.append([b, at, rect, m])
	if not _exposure_lines.is_empty():
		_observe_exposure_layout(out, area)
	return out


func _paint() -> void:
	if not project.is_valid():
		return
	var font := ThemeDB.fallback_font
	var hud_rects := _hud_rects()
	var area := _area()
	for t in _tags:
		if is_talking(t["anchor"]):
			continue
		var p := _where(t["anchor"], t["height"])
		if p == Vector3.INF:
			continue
		var at: Vector2 = project.call(p)
		var fs := _px(NAME_SIZE)
		var text: String = t["text"]
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var box := Rect2(at - Vector2(w * 0.5 + 4.0 * pt, font.get_height(fs) + 9.0 * pt), Vector2(w + 8.0 * pt, font.get_height(fs) + 4.0 * pt))
		if not area.encloses(box) or _first_hit(box, hud_rects, 0.0).has_area():
			continue  # off screen, or under the HUD
		draw_style_box(_tag_box, box)
		draw_string(font, box.position + Vector2(4.0 * pt, 2.0 * pt + font.get_ascent(fs)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, t["colour"])
	for item in layout():
		if item[0].age > 0.0:
			messages.displayed(item[0].item)
		_draw_bubble(item[0], font, item[1], item[2], item[3])


## The first rect in `list` that `r` (grown by `gap`) touches, or an empty one.
static func _first_hit(r: Rect2, list: Array[Rect2], gap: float) -> Rect2:
	for o in list:
		if r.grow(gap).intersects(o):
			return o
	return Rect2()


## Where a bubble of `size` wants to be: centred over its speaker, kept inside the area.
func _place(size: Vector2, at: Vector2, area: Rect2) -> Rect2:
	var tail := TAIL * pt
	var rect := Rect2(at - Vector2(size.x * 0.5, size.y + tail), size)
	rect.position.x = clampf(rect.position.x, area.position.x, area.end.x - size.x)
	rect.position.y = clampf(rect.position.y, area.position.y, area.end.y - size.y - tail)
	if rect.grow(4.0 * pt).has_point(at):
		# Pushed down over its speaker (near the top of the screen): beside it instead.
		var right := at.x + tail * 1.6
		var left := at.x - tail * 1.6 - size.x
		rect.position.x = right if right + size.x < area.end.x or left < area.position.x else left
		rect.position.y = clampf(at.y - size.y * 0.5, area.position.y, area.end.y - size.y)
	return rect


## Loop 2e: the nearest free spot for `rect`: where it is, or moved up or down past whatever it
## covers, or first beside the thing in its way (left or right) and then up or down; always
## inside the area. Returns [rect, found]; when nothing is free, [the rect as it was, false].
func _clear(rect: Rect2, placed: Array[Rect2], area: Rect2) -> Array:
	var gap := 4.0 * pt
	var first := _first_hit(rect, placed, gap)
	if not first.has_area():
		return [rect, true]
	var best := rect
	var best_d := INF
	for x: float in [rect.position.x, first.end.x + gap, first.position.x - gap - rect.size.x]:
		if x < area.position.x or x + rect.size.x > area.end.x:
			continue
		for dir: float in [-1.0, 1.0]:
			var r := Rect2(Vector2(x, rect.position.y), rect.size)
			for i in 10:
				var hit := _first_hit(r, placed, gap)
				if not hit.has_area():
					var d := absf(r.position.y - rect.position.y) + absf(x - rect.position.x)
					if d < best_d:
						best_d = d
						best = r
					break
				r.position.y = hit.position.y - gap - r.size.y if dir < 0.0 else hit.end.y + gap
				if r.position.y < area.position.y or r.end.y > area.end.y:
					break
	return [best, best_d < INF]


## PT-9: the tail of a bubble at `rect` for a speaker at `at`: [foot, outward direction, tip].
## It leaves the edge facing the speaker (the lower edge, unless the bubble had to move beside
## it) and runs all the way to the speaker, up to REACH points (a bubble kept clear of the HUD
## used to get a stub of 22 pt that ended in the air away from its car); further, it points the
## way and stops there.
func tail_geometry(at: Vector2, rect: Rect2) -> Array:
	var inner := rect.grow(-10.0 * pt)
	var out := Vector2(0, 1)
	var foot := Vector2(clampf(at.x, inner.position.x, inner.end.x), rect.end.y - 1.0 * pt)
	if at.y < rect.end.y and at.x > rect.end.x:
		out = Vector2(1, 0)
		foot = Vector2(rect.end.x - 1.0 * pt, clampf(at.y, inner.position.y, inner.end.y))
	elif at.y < rect.end.y and at.x < rect.position.x:
		out = Vector2(-1, 0)
		foot = Vector2(rect.position.x + 1.0 * pt, clampf(at.y, inner.position.y, inner.end.y))
	elif at.y < rect.position.y:
		# The bubble sits below its speaker (kept clear of the HUD): the tail goes up.
		out = Vector2(0, -1)
		foot = Vector2(clampf(at.x, inner.position.x, inner.end.x), rect.position.y + 1.0 * pt)
	var tip := foot + (at - foot).limit_length(REACH * pt)
	if (tip - foot).dot(out) < 3.0 * pt:
		tip = foot + out * TAIL * pt
	return [foot, out, tip]


## How far the tail's tip is from the speaker (0 when it reaches); for tools/check_hud.gd.
func tail_gap(at: Vector2, rect: Rect2) -> float:
	return (tail_geometry(at, rect)[2] as Vector2).distance_to(at)


func _draw_bubble(b: Dictionary, font: Font, at: Vector2, rect: Rect2, m: Dictionary) -> void:
	var age: float = b["age"]
	var alpha := clampf((float(b["life"]) - age) / FADE, 0.0, 1.0) * clampf(age / Messages.SPEECH_IN, 0.0, 1.0)
	var size: Vector2 = m["size"]
	var geo := tail_geometry(at, rect)
	var foot: Vector2 = geo[0]
	var tip: Vector2 = geo[2]
	var out: Vector2 = geo[1]
	var side := Vector2(-out.y, out.x) * 5.0 * pt
	draw_colored_polygon(PackedVector2Array([foot - side * 1.3, foot + side * 1.3, tip + (tip - foot).normalized() * 1.2 * pt]),
			Color(UiKit.EDGE_STRONG, 0.3 * alpha))
	# The style box draws at once, so one shared box can change alpha per bubble.
	_panel.bg_color.a = CARD_BG.a * alpha
	_panel.border_color.a = 0.3 * alpha
	draw_style_box(_panel, rect)
	draw_colored_polygon(PackedVector2Array([foot - side, foot + side, tip]), Color(CARD_BG, CARD_BG.a * alpha))
	var pad := PAD * pt
	var y := rect.position.y + pad
	var x := rect.position.x + pad
	var w := size.x - pad * 2.0
	var accent: Color = b["accent"]
	if b.get("face", false):
		var r := FACE * 0.5 * pt
		Portraits.paint(self, Vector2(x + r, y + r), r, b["tex"], b["letter"], accent, maxf(1.5, 1.5 * pt), alpha)
		x += (FACE + FACE_GAP) * pt
		w -= (FACE + FACE_GAP) * pt
	if b["speaker"] != "":
		var k := SMALL if bool(b.get("small", false)) else 1.0
		var fs := _px(NAME_SIZE * k)
		draw_string(font, Vector2(x, y + font.get_ascent(fs)), b["speaker"].to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
				Color(accent.lerp(Color.WHITE, 0.15), alpha))
		y += float(m["name_h"])
	var line: String = b["line"]
	var ls := _px(LINE_SIZE * (SMALL if bool(b.get("small", false)) else 1.0))
	if age < float(b["typing"]):
		_draw_typing(font, Vector2(x, y), line, int(age * TYPE_RATE), w + 1.0, ls, Color(INK, alpha))
	else:
		draw_multiline_string(font, Vector2(x, y + font.get_ascent(ls)), line, HORIZONTAL_ALIGNMENT_LEFT, w + 1.0, ls, -1, Color(INK, alpha))
	y += float(m["line_h"]) + 2.0 * pt
	if b["sub"] != "" and age >= float(b["typing"]) * 0.5:
		var ss := _px(SUB_SIZE * (SMALL if bool(b.get("small", false)) else 1.0))
		draw_multiline_string(font, Vector2(x, y + font.get_ascent(ss)), b["sub"], HORIZONTAL_ALIGNMENT_LEFT, w + 1.0, ss, -1, Color(SUB, alpha))


## PT-9: the first `n` characters of `line`, on the lines of the WHOLE line. Wrapping only the typed
## prefix moved a half-typed word down to the next line and back, so a bubble showed words cut off
## and jumping about; here every word stays where it will end up.
func _draw_typing(font: Font, top: Vector2, line: String, n: int, width: float, size: int, colour: Color) -> void:
	var para := TextParagraph.new()
	para.add_string(line, font, size)
	para.width = width
	var y := top.y
	for i in para.get_line_count():
		var r := para.get_line_range(i)
		var shown := clampi(n - r.x, 0, r.y - r.x)
		if shown > 0:
			draw_string(font, Vector2(top.x, y + para.get_line_ascent(i)), line.substr(r.x, shown), HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)
		y += para.get_line_size(i).y


## F 2026-11-16: a person's quest or police line (a speaker with a face) shows in ONE fixed panel at the
## bottom centre, between the steering slider and the pedals, never floating from the car. Lines queue and
## show one at a time. Things that talk (the palm, pigeons, a barrier) and ambient chatter stay small
## floating captions with a name only, and are dropped while the panel is up.
const PANEL_W := 400.0
const PANEL_SHARE := 0.46     # of the screen width at most (the slider and the pedals stay free)
var _cur := {}


## True while the panel owns its rectangle.
func panel_busy() -> bool:
	return not _cur.is_empty()


## The line now in the panel ("" when none), for tools/check_hud.gd.
func panel_line() -> String:
	return String(_cur.get("line", ""))


func _panel_changed() -> void:
	var hud := get_parent()
	if hud != null and hud.has_method("_mark"):
		hud._mark()  # the toasts and cards give way to the panel, or take its room back


func _panel_step(dt: float) -> void:
	if _cur.is_empty():
		return
	if messages.attention != Messages.STOPPED:
		_cur.typing = 0.0
	_cur["age"] = float(_cur["age"]) + dt
	if float(_cur["age"]) >= float(_cur["life"]):
		messages.complete(_cur.item)
	queue_redraw()


## The panel's size in points-wide text, and where it stands: the bottom centre of the bubble area.
func _panel_geometry() -> Array:
	var area := _area()
	var w := minf(PANEL_W, area.size.x / pt * PANEL_SHARE)
	var hud := get_parent()
	var slot := Rect2()
	if hud != null and hud.has_method("line_slot"):
		slot = hud.line_slot()
		w = slot.size.x / pt
	var m := _measure(_cur, w - PAD * 2.0 - FACE - FACE_GAP)
	m["size"].x = w * pt
	var size: Vector2 = m["size"]
	var rect := Rect2(Vector2(area.position.x + (area.size.x - size.x) * 0.48, area.end.y - size.y - 4.0 * pt), size)
	if slot.size.x > 0.0:
		rect.position = Vector2(slot.position.x, slot.position.y - size.y)
	return [rect, m]


## Where the panel stands now (empty: no line up). The HUD's toasts and cards keep off it (hud.gd `_place`),
## so a "NEW ENTRY" toast no longer draws over a person's words (Mac run, PR 899).
func dialogue_rect() -> Rect2:
	if _cur.is_empty() or not project.is_valid():
		return Rect2()
	return (_panel_geometry()[0] as Rect2).grow(4.0 * pt)


func _draw_panel() -> void:
	if _cur.is_empty():
		return
	var geo := _panel_geometry()
	var rect: Rect2 = geo[0]
	var m: Dictionary = geo[1]
	var age: float = _cur["age"]
	if age > 0.0:
		messages.displayed(_cur.item)
	var alpha := clampf((float(_cur["life"]) - age) / FADE, 0.0, 1.0) * clampf(age / Messages.SPEECH_IN, 0.0, 1.0)
	_panel.bg_color.a = CARD_BG.a * alpha
	_panel.border_color.a = 0.3 * alpha
	draw_style_box(_panel, rect)
	var font := ThemeDB.fallback_font
	var pad := PAD * pt
	var x := rect.position.x + pad
	var y := rect.position.y + pad
	var accent: Color = _cur["accent"]
	var r := FACE * 0.5 * pt
	Portraits.paint(self, Vector2(x + r, y + r), r, _cur["tex"], _cur["letter"], accent, maxf(1.5, 1.5 * pt), alpha)
	x += (FACE + FACE_GAP) * pt
	var tw := rect.size.x - pad * 2.0 - (FACE + FACE_GAP) * pt
	var fs := _px(NAME_SIZE)
	draw_string(font, Vector2(x, y + font.get_ascent(fs)), String(_cur["speaker"]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
			Color(accent.lerp(Color.WHITE, 0.15), alpha))
	y += float(m["name_h"])
	var ls := _px(LINE_SIZE)
	var line: String = _cur["line"]
	if age < float(_cur["typing"]):
		_draw_typing(font, Vector2(x, y), line, int(age * TYPE_RATE), tw + 1.0, ls, Color(INK, alpha))
	else:
		draw_multiline_string(font, Vector2(x, y + font.get_ascent(ls)), line, HORIZONTAL_ALIGNMENT_LEFT, tw + 1.0, ls, -1, Color(INK, alpha))

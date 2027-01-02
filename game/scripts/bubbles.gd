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
## Behind and Inside give street speakers paper captions measured and placed at admission.
## They stay with the visible speaker, clear of the projected road and the windscreen instruments.

const UiKit := preload("res://scripts/ui_kit.gd")  # the one look (docs/design/ui-kit.md)
const Lang := preload("res://scripts/lang.gd")
const Access := preload("res://scripts/access.gd")
const Chatter := preload("res://scripts/chatter.gd")
const Messages := preload("res://scripts/messages.gd")

## Loop 2b: time spent in this script's per-frame work since the bench last read it (µs).
var spent_usec := 0
## Which of those places the street bubble stands in; -1 for none yet.
var _street_spot := -1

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
const PAPER_PAD := Vector2(7.0, 5.0)
const STREET_TAIL := 28.0
## The tail of a driver who is on the road ahead: from his roof to the roadside.
const STREET_TAIL_ROAD := 110.0
## The places tried round a speaker: up or down (pt) and how much of the paper stands on his road side.
## How long the paper follows its speaker at least; past that it may finish where it is, without its tail, when
## the speaker has slid off the glass or under the HUD: a line that began can be read to its end.
const STREET_FOLLOW := 1.2
const STREET_DY := [-9.0, -16.0, -24.0, 0.0, 9.0, 16.0]
const STREET_BIAS := [0.22, 0.5, 0.78, -0.08]
const STREET_GAP := 6.0

var _bubbles: Array[Dictionary] = []
var _exposure_lines: Array[Array] = []
var _tags: Array[Dictionary] = []
var _panel: StyleBoxFlat
var _tag_box: StyleBoxFlat
var _paper_box: StyleBoxFlat
## Set by the HUD that owns speech. Standalone tools still have Classic speech.
var street_hud: CanvasLayer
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
	_paper_box = StyleBoxFlat.new()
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
	_street_sense()
	var other := count() - (1 if replacing else 0)
	var street := chatter.street_view and kind >= Chatter.REACTION
	if not _allows_now(kind, other, key):
		chatter.dropped[kind] += 1
		return false
	var paper: Dictionary = Messages.NOTHING_READY
	if street:
		paper = _prepare_street(anchor, height, speaker, line, subtitle, short, key)
		if paper.is_empty():
			return false
		line = paper.pl
		subtitle = paper.en
		short = []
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
			"objective_id": objective_id, "full_pl": line, "full_en": subtitle, "short": short,
			"street": street, "paper": paper})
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
	if item.get("street", false):
		var paper: Dictionary = item.paper
		b["paper"] = paper
		b["typing"] = 0.0
		b["life"] = Chatter.street_read(line, paper.passing) + FADE + Messages.SPEECH_IN
	if item.channel == "panel":
		b["face"] = true
		b["tex"] = Portraits.face(speaker)
		b["letter"] = Portraits.initial(speaker)
		_cur = b
		_panel_changed()
	else:
		hush(anchor)
		_make_room()
		if not b.has("paper"):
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

## Gives the player's signed speed in km/h (main.gd); unset means never muted.
var kmh: Callable
var _reverse := false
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
	var limit := Chatter.MUTE_KMH if street_view() else AMBIENT_MUTE_KMH
	return kmh.is_valid() and absf(float(kmh.call())) > limit


func street_view() -> bool:
	return street_hud != null and street_hud.street_speech_view() != 0


## The source ticks can skip their passing work when this mode is closed.
func passing_street() -> bool:
	if not street_view():
		return false
	_sense()
	_street_sense()
	return chatter.passing() and _allows_now(Chatter.AMBIENT, count(), "")


func _allows_now(kind: int, other: int, key: String) -> bool:
	return chatter.allows(kind, other, key) \
			and (not chatter.street_view or kind < Chatter.REACTION or messages.street_slot_open())


func _street_sense() -> void:
	chatter.street_view = street_view()
	if chatter.street_view:
		chatter.context = messages.context
		chatter.new_player = messages.new_player_quiet()
		chatter.street_blocked = quiet_all or not is_visible_in_tree() or _reverse or street_hud.reversing \
				or street_hud.flying or not street_hud.street_control() or messages.street_interrupted()


## Whether a line of `kind` (chatter.gd) would show now; the dialogue asks before it uses a line up.
## A refusal counts as dropped (chatter.gd `dropped`, the summary).
func allows(kind: int, key := "") -> bool:
	if street_view() and sync_messages.is_valid():
		sync_messages.call()
	_sense()
	_street_sense()
	if _allows_now(kind, count(), key):
		return true
	chatter.dropped[kind] += 1
	return false


## The budget's view of the game now: struggling, speed, a card up (the callables main.gd sets).
func _sense() -> void:
	var signed_speed := float(kmh.call()) if kmh.is_valid() else 0.0
	_reverse = signed_speed < 0.0
	chatter.sense(struggle.is_valid() and bool(struggle.call()),
			absf(signed_speed), cards_up.is_valid() and bool(cards_up.call()))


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
	if _bubbles.is_empty():
		rects.clear()
		overlaps = 0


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
	if not _bubbles.is_empty():
		_street_sense()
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
		if b.has("paper"):
			var paper: Dictionary = b.paper
			var now_view: int = street_hud.street_speech_view()
			if now_view != paper.view and now_view != 0:
				# Behind and Inside share the paper: the line goes on in the other view.
				paper.view = now_view
				b["crossed"] = true
				_street_spot = -1
			if now_view == 0 or paper.language != Lang.code \
					or (chatter.passing() and not paper.slim) or not chatter.street_open(b.kind, b.item.key, true) \
					or not (_street_holds(b) \
							or _street_point(_where(b.anchor, b.height), b.anchor, b.item.key, false).is_finite()):
				_drop_bubble(i)
				continue
		elif chatter.street_view and int(b["kind"]) >= Chatter.REACTION:
			_drop_bubble(i)
			continue
		elif chatter.passing() and int(b["kind"]) >= Chatter.REACTION and not b["loud"]:
			b["life"] = minf(b["life"], float(b["age"]) + FADE)  # the street's words stay behind
		if b.get("waiting", false):
			b["waited"] = float(b.get("waited", 0.0)) + dt
		else:
			b["age"] = float(b["age"]) + dt
		if b["age"] >= b["life"] or float(b.get("waited", 0.0)) > Messages.EXPIRY.bubble \
				or (typeof(b["anchor"]) == TYPE_OBJECT and not is_instance_valid(b["anchor"])):
			_drop_bubble(i)
	queue_redraw()


## Resolve the tail's world position. Fixed points already include the speaker's height.
func _where(anchor: Variant, height: float) -> Vector3:
	if typeof(anchor) == TYPE_OBJECT:
		if is_instance_valid(anchor) and anchor is Node3D:
			return (anchor as Node3D).global_position + Vector3(0, height, 0)
		return Vector3.INF
	if anchor is Vector3:
		var point: Vector3 = anchor
		return point if point.is_finite() else Vector3.INF
	if anchor is Callable:
		return (anchor as Callable).call() if (anchor as Callable).is_valid() else Vector3.INF
	return Vector3.INF


## Admission prices the full reading window. Once visible, a line only needs
## to stay ahead of the car and inside the lens until its own clock runs out.
func _street_point(world: Vector3, anchor: Variant, key: String, admission: bool) -> Vector2:
	if not street_view() or not world.is_finite():
		return Vector2.INF
	var offset := world - (street_hud.street_vehicle() as Vector3)
	if not offset.is_finite():
		return Vector2.INF
	var delta := Vector2(offset.x, offset.z)
	var heading: Vector2 = street_hud.minimap_heading()
	var forward := delta.dot(heading)
	if forward <= 0.0 or offset.y < -1.5 or offset.y > 4.5:
		return Vector2.INF
	if key != "bump":
		var reach := Chatter.PASS_RANGE if chatter.passing() else Chatter.STREET_RANGE
		if offset.length_squared() > reach * reach:
			return Vector2.INF
		if chatter.passing():
			var side := absf(delta.cross(heading))
			# A car's driver talks from the next lane; `_street_stays` still asks whether the paper fits.
			if (side < Chatter.PASS_SIDE[0] and not _in_a_car(anchor)) or side > Chatter.PASS_SIDE[1]:
				return Vector2.INF
			if admission:
				var velocity := _street_velocity(anchor)
				var closing := chatter.kmh / 3.6 - Vector2(velocity.x, velocity.z).dot(heading)
				if forward < Chatter.pass_lead(closing, Messages.SPEECH_IN + FADE):
					return Vector2.INF
	return street_hud.street_speaker_screen(world)


static func _in_a_car(anchor: Variant) -> bool:
	if not anchor is Callable:
		return false
	var actor := (anchor as Callable).get_object()
	return is_instance_valid(actor) and actor.has_method("street_velocity")


## A bound traffic mouth still has its actual velocity. Most other
## callables are fixed pavement points and have no movement of their own.
static func _street_velocity(anchor: Variant) -> Vector3:
	if anchor is Callable:
		var actor := (anchor as Callable).get_object()
		if is_instance_valid(actor) and actor.has_method("street_velocity"):
			return actor.street_velocity()
	if anchor is CharacterBody3D:
		return (anchor as CharacterBody3D).velocity
	return Vector3.ZERO


## Measure the selected language once, at its entrance size. A paragraph
## owns the wrapping used for both the admission test and the paint pass.
func _prepare_street(anchor: Variant, height: float, speaker: String, pl: String, en: String, short: Array, key: String) -> Dictionary:
	var world := _where(anchor, height)
	var at := _street_point(world, anchor, key, true)
	if not at.is_finite():
		return Messages.NOTHING_READY
	var passing := chatter.passing()
	var shout := key in Chatter.LOUD_KEYS
	var meters := world.distance_to(street_hud.street_vehicle())
	var font := ThemeDB.fallback_font
	var fs := _px(lerpf(15.0, 14.0, clampf((meters - 12.0) / 18.0, 0.0, 1.0)) * Access.text_scale)
	var ns := _px(NAME_SIZE * Access.text_scale)
	var name_h := font.get_height(ns) if speaker != "" else 0.0
	var name_w := font.get_string_size(speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
	_street_spot = -1
	var width := (210.0 if passing else 200.0) * pt - 2.0 * PAPER_PAD.x * pt
	for cut in (1 if short.size() != 2 else 2):
		var a := pl if cut == 0 else String(short[0])
		var b := en if cut == 0 else String(short[1])
		if shout:
			a = _emphatic(a)
			b = _emphatic(b)
		var text := Lang.pick(a, b)
		var within_ceiling := text.length() <= (Chatter.PASS_CHARS if passing else Chatter.STREET_CHARS)
		if text.is_empty() or (passing and not within_ceiling):
			continue
		var para := TextParagraph.new()
		para.width = width
		para.add_string(text, font, fs)
		var rows := para.get_line_count()
		# A parked line can exceed 44 characters when it measures at two rows.
		# Only a legacy line without an authored cut gets the third row.
		var legacy_third := not passing and short.size() != 2 and rows == 3
		if rows > (1 if passing else 2) and not legacy_third:
			continue
		var text_w := 0.0
		for row in rows:
			text_w = maxf(text_w, para.get_line_size(row).x)
		var size_ := Vector2(maxf(name_w, text_w),
				para.get_size().y + name_h) + 2.0 * PAPER_PAD * pt
		if size_.x > width + 2.0 * PAPER_PAD.x * pt:
			continue
		if not _street_place(size_, at, _area()).has_area():
			continue
		if passing and key != "bump" and not _street_stays(world, anchor, size_):
			continue
		if not street_hud.street_sightline(world):
			return Messages.NOTHING_READY
		# One short row may go on when the car pulls away; a parked paragraph may not.
		return {"pl": a, "en": b, "passing": passing, "slim": rows == 1 and within_ceiling and text.length() <= Chatter.PASS_CHARS, "view": street_hud.street_speech_view(),
				"language": Lang.code, "size": size_, "para": para, "fs": fs, "ns": ns, "name_h": name_h, "shout": shout}
	return Messages.NOTHING_READY


## A line that has followed its living speaker long enough may finish in its last place; so may the answer to
## a hit from the start, since he runs about while he grumbles.
func _street_holds(b: Dictionary) -> bool:
	return b.has("last") and (float(b.age) >= STREET_FOLLOW or b.has("crossed") or b.item.key in Chatter.LOUD_STANDING) and _where(b.anchor, b.height).is_finite()


## Whether the paper can follow its speaker for STREET_FOLLOW: he comes towards the car all that time, and one
## close to the road leaves the glass (Inside) or slides under the HUD.
func _street_stays(world: Vector3, anchor: Variant, size_: Vector2) -> bool:
	var heading: Vector2 = street_hud.minimap_heading()
	var ahead := Vector3(heading.x, 0.0, heading.y)
	var closing := chatter.kmh / 3.6 - _street_velocity(anchor).dot(ahead)
	var later: Vector2 = street_hud.street_speaker_screen(world - ahead * closing * (Messages.SPEECH_IN + STREET_FOLLOW))
	return later.is_finite() and _street_place(size_, later, _area()).has_area()


static func _emphatic(text: String) -> String:
	return text if text.is_empty() or text.right(1) in ["!", "?"] else text.rstrip(".") + "!"


## Both the body and a conservative bound round the drawn triangle must
## clear the road, the car and the controls. A tail must reach its speaker.
func _street_place(size_: Vector2, at: Vector2, area: Rect2) -> Rect2:
	var road: PackedVector3Array = street_hud.street_road()
	if road.is_empty():
		return Rect2()
	var car: Rect2 = street_hud.street_car_clear()
	var obstacles: Array[Rect2] = street_hud.street_clear_rects()
	# The place it had a frame ago first: cheaper, and the bubble doesn't hop between two free places.
	var on_road := street_road_hit(Rect2(at, Vector2.ZERO), road)
	var places := 6 if on_road else 24
	for n in range(-1, places):
		var i := n if n >= 0 else _street_spot
		if i < 0 or i >= places:
			continue
		var box := _street_beside(i, size_, at, road) if on_road else _street_near(i, size_, at, area, road)
		if box.has_area() and _street_free(box, at, area, road, car, obstacles, on_road):
			_street_spot = i
			return box
	_street_spot = -1
	return Rect2()


## A driver ahead in the player's own lane answers from the roadside, with a longer tail across the lane.
## The kerb side first, always: which half of the road the car is on would flip it from frame to frame.
func _street_beside(i: int, size_: Vector2, at: Vector2, road: PackedVector3Array) -> Rect2:
	var right := i < 3
	var top: float = at.y + [-20.0, -34.0, -6.0][i % 3] * pt - size_.y * 0.5
	var edge := street_road_edge(top + size_.y, road, right)
	return Rect2(Vector2(edge + 2.0 * pt if right else edge - 2.0 * pt - size_.x, top), size_)


## Place `i` close to a speaker beside the road, on his side of it; no area when it would reach over the middle.
func _street_near(i: int, size_: Vector2, at: Vector2, area: Rect2, road: PackedVector3Array) -> Rect2:
	var left := at.x < road[0].x
	var dy: float = STREET_DY[i / 4]
	var bias: float = STREET_BIAS[i % 4]
	var x := at.x - size_.x * (1.0 - bias if left else bias)
	var y := at.y + dy * pt - (size_.y if dy < 0.0 else size_.y * 0.5 if dy == 0.0 else 0.0)
	var box := Rect2(Vector2(clampf(x, area.position.x, area.end.x - size_.x), y), size_)
	return Rect2() if (left and box.end.x > road[0].x) or (not left and box.position.x < road[0].x) else box


## The paper stays off the road, the car and the HUD, and so does its tail; only the tail of a speaker who
## is on the road himself (`over_road`) may cross it.
func _street_free(box: Rect2, at: Vector2, area: Rect2, road: PackedVector3Array, car: Rect2, obstacles: Array[Rect2], over_road: bool) -> bool:
	var gap := STREET_GAP * pt
	if not area.encloses(box) or box.grow(3.0 * pt).has_point(at):
		return false
	if box.intersects(car) or street_road_hit(box, road) or _first_hit(box, obstacles, gap).has_area():
		return false
	var tri := street_tail(at, box, STREET_TAIL_ROAD if over_road else STREET_TAIL)
	if tri.is_empty():
		return false
	var tail := Rect2(tri[0], Vector2.ZERO).expand(tri[1]).expand(tri[2])
	return not (tail.intersects(car) or (not over_road and street_road_hit(tail, road)) or _first_hit(tail, obstacles, gap).has_area())


## Where the road's right or left edge is at the height `y` of the screen.
static func street_road_edge(y: float, road: PackedVector3Array, right: bool) -> float:
	for i in range(1, road.size()):
		if y <= road[i].y or i == road.size() - 1:
			var at := road[i - 1].lerp(road[i], clampf(inverse_lerp(road[i - 1].y, road[i].y, y), 0.0, 1.0))
			return at.x + (at.z if right else -at.z)
	return 0.0


## A road segment widens linearly. Its extreme left and right edges over the
## rectangle's vertical span are sufficient to test intersection.
static func street_road_hit(box: Rect2, road: PackedVector3Array) -> bool:
	for i in range(1, road.size()):
		var a := road[i - 1]
		var b := road[i]
		var y0 := maxf(a.y, box.position.y)
		var y1 := minf(b.y, box.end.y)
		if y0 > y1:
			continue
		var low := a.lerp(b, inverse_lerp(a.y, b.y, y0))
		var high := a.lerp(b, inverse_lerp(a.y, b.y, y1))
		if box.end.x >= minf(low.x - low.z, high.x - high.z) and box.position.x <= maxf(low.x + low.z, high.x + high.z):
			return true
	return false


func street_tail(at: Vector2, box: Rect2, reach := STREET_TAIL) -> PackedVector2Array:
	var foot := at.clamp(box.position, box.end)
	var delta := at - foot
	if delta.length() > (reach - 1.0) * pt:
		return PackedVector2Array()
	var side := Vector2(0, 4.0) * pt if absf(delta.x) > absf(delta.y) else Vector2(4.0, 0) * pt
	foot = foot.clamp(box.position + side * 2.0, box.end - side * 2.0)
	if maxf((foot - side).distance_to(at), (foot + side).distance_to(at)) > reach * pt:
		return PackedVector2Array()
	return PackedVector2Array([foot - side, foot + side, at])


func _draw_street(b: Dictionary, font: Font, at: Vector2, rect: Rect2, m: Dictionary) -> void:
	var alpha := clampf((float(b.life) - float(b.age)) / FADE, 0.0, 1.0) * clampf(float(b.age) / Messages.SPEECH_IN, 0.0, 1.0)
	var edge := Color(UiKit.STREET_PAPER_EDGE if m.shout else UiKit.STREET_PAPER_INK, alpha)
	var ink := Color(UiKit.STREET_PAPER_INK, alpha)
	var paper := Color(UiKit.STREET_PAPER, UiKit.STREET_PAPER.a * alpha)
	var stroke := (2.0 if m.shout else 1.5) * pt
	_paper_box.bg_color = paper
	_paper_box.border_color = edge
	_paper_box.set_corner_radius_all(roundi(9.0 * pt))
	_paper_box.set_border_width_all(maxi(1, roundi(stroke)))
	draw_style_box(_paper_box, rect)
	if at.is_finite():
		# Cover the border at the join so body and tail read as one piece of paper.
		var tri := street_tail(at, rect, STREET_TAIL_ROAD)
		var into := ((tri[0] + tri[1]) * 0.5 - at).normalized() * stroke
		draw_colored_polygon(PackedVector2Array([tri[0] + into, tri[1] + into, tri[2]]), paper)
		draw_line(tri[0] + into, tri[2], edge, stroke, true)
		draw_line(tri[1] + into, tri[2], edge, stroke, true)
	var top := rect.position + PAPER_PAD * pt
	if b.speaker != "":
		draw_string(font, top + Vector2(0.0, font.get_ascent(m.ns)), b.speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, m.ns, ink)
		top.y += m.name_h
	var para: TextParagraph = m.para
	para.draw(get_canvas_item(), top, ink)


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
	if street_view():
		var next: Rect2 = street_hud.street_next_rect()
		if next.has_area():
			out.append(next.grow(4.0 * pt))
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
	if _bubbles.size() == 1 and _bubbles[0].has("paper"):
		var b := _bubbles[0]
		var at := _street_point(_where(b.anchor, b.height), b.anchor, b.item.key, false)
		var rect := _street_place(b.paper.size, at, area) if at.is_finite() and not b.get("held", false) else Rect2()
		if rect.has_area():
			b["last"] = rect
		elif _street_holds(b) and not (b.last as Rect2).intersects(street_hud.street_car_clear()) \
				and not street_road_hit(b.last, street_hud.street_road()) and not _first_hit(b.last, street_hud.street_clear_rects(), 0.0).has_area():
			b["held"] = true
			rect = b.last
			at = Vector2.INF
		if rect.has_area():
			rects.append(rect)
			out.append([b, at, rect, b.paper])
			if not _exposure_lines.is_empty():
				_observe_exposure_layout(out, area)
		else:
			messages.complete(b.item)
		return out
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
	if not project.is_valid() or (_bubbles.is_empty() and _tags.is_empty()):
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
		if item[0].has("paper"):
			_draw_street(item[0], font, item[1], item[2], item[3])
		else:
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
		rect = hud.line_slot_rect(size) if hud.has_method("line_slot_rect") else Rect2(Vector2(slot.position.x, slot.position.y - size.y), size)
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

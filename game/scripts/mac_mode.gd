extends RefCounted
## Mac step 1 (F 2026-11-20, "optimize to the mac"): the iPhone app already runs on Apple silicon
## Macs from the App Store ("Designed for iPhone"); this tells the game it is on one, so it can
## play like a computer game there instead of a phone stretched over a laptop screen:
## - tiers.gd: Auto picks Ultra (High on a base M1 / M2), the 3D image at 2 screen pixels a pixel
##   (a 14" MacBook's 3024x1964 window draws 1512x982, not the phone's 4x-upscaled 491 lines)
##   with MSAA 4x (`mac_scale`, the `mac` rules in own_scale / image_scale / extra);
## - screen_points.gd: the HUD in points of a screen about MAC_POINTS_TALL tall, so a laptop seen
##   from 60 cm reads like the phone from 30 cm (the window's own 982 pt left it half the size);
## - hud.gd `set_keys_mode` (any mobile build, so an iPad or phone keyboard too): a driving or
##   command key hides the touch pads and the hints speak of the keys; a touch or click brings them back.
## Native macOS (the editor, the shots, the benches) is not this: there the Mac rules stay off
## unless --mac asks for them (--mac=off forces them off on a Mac). A native macOS build, a
## desktop HUD and the store work are step 2 (docs/BACKLOG.md).
##
## Detection (Mac review 2026-12-20): the app reports OS "iOS"; macOS presents it as an iPad,
## and the model id (`OS.get_model_name()`, sysctl hw.machine) is that iPad's: F's M4 Pro MacBook
## sent `iPad8,6` (PostHog, 3 and 10 Dec), an A12X iPad Pro from 2018. The old rule turned every
## `iPad*` away before it looked at the GPU, so the Mac rules never ran on a real Mac. Now the GPU
## decides first: a Metal device named for a Mac chip ("Apple M4 Pro (Apple9)", Godot adds the
## family in brackets) on a model id older than the first M-chip iPads (iPad13,x) or on an iPhone id
## can only be a Mac. An M-chip iPad (iPad13,4 and later) keeps its own id and stays an iPad.
## Unknown ids ("arm64", "MacBookPro18,3") and the iPhone99 / iPad99 ids still read as a Mac.

## The HUD's points on a Mac: the window's height is taken as this many points at least.
const MAC_POINTS_TALL := 600.0

## --mac (1) / --mac=off (0) / -1: detect (dev_flags.gd).
static var forced := -1
static var _detected := -1


## Whether an app with this OS name, model id and GPU name is the iPhone app on a Mac.
static func detect(os_name: String, model: String, adapter: String) -> bool:
	if os_name != "iOS":
		return false
	if model.begins_with("iPhone99,") or model.begins_with("iPad99,"):
		return true
	if is_mac_chip(adapter):
		if model.begins_with("iPhone"):
			return true
		if model.begins_with("iPad"):
			return ipad_major(model) < FIRST_M_IPAD
	for phone: String in ["iPhone", "iPad", "iPod"]:
		if model.begins_with(phone):
			return false
	return is_mac_chip(adapter) or model.begins_with("Mac") or model in ["arm64", "arm64e", "x86_64"]


## The first iPad family with an M chip (iPad13,4: the M1 iPad Pro). An M GPU on an older iPad id
## is a Mac wearing that iPad's id.
const FIRST_M_IPAD := 13


## The family number of an iPad model id ("iPad8,6" is 8), or 0 when it doesn't read.
static func ipad_major(model: String) -> int:
	var rest := model.trim_prefix("iPad")
	var major := rest.get_slice(",", 0)
	return int(major) if major.is_valid_int() else 0


## The GPU's chip without Godot's family suffix: "Apple M4 Pro (Apple9)" is "Apple M4 Pro".
static func chip(adapter: String) -> String:
	return adapter.get_slice(" (", 0).strip_edges()


## A Mac chip's GPU: "Apple M1" .. "Apple M4 Max" (an iPhone's reads "Apple A18 Pro GPU").
static func is_mac_chip(adapter: String) -> bool:
	return chip(adapter).begins_with("Apple M")


## This run is on a Mac (the iPhone app there, or --mac). Read once and kept: the model and the GPU
## don't change while the game runs.
static func active() -> bool:
	if forced >= 0:
		return forced == 1
	if _detected < 0:
		_detected = int(detect(OS.get_name(), OS.get_model_name(), RenderingServer.get_video_adapter_name()))
	return _detected == 1


## The log line every launch prints (main.gd), so a Mac run shows what the detection saw.
static func describe() -> String:
	return "mac: %s · OS %s · model %s · GPU %s%s" % ["on" if active() else "off", OS.get_name(),
			OS.get_model_name(), RenderingServer.get_video_adapter_name(),
			" (forced by --mac)" if forced >= 0 else ""]


## Whether a key on the keyboard hides the touch pads: on a phone, tablet or Mac build (a keyboard
## there is a choice the player made), and on the computer only with --mac (the dev runs keep
## their pads, or --no-touch).
static func keys_hide_pads() -> bool:
	return OS.has_feature("mobile") or active()


## A key that plays the game: a letter (WASD and the commands, M K H Q E ...), an arrow or the
## space bar, pressed, not a repeat. Not the system keys a phone sends (Android's back, volume)
## nor Escape, Tab or a modifier on its own.
static func is_play_key(event: InputEvent) -> bool:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return false
	var code := k.physical_keycode
	return (code >= KEY_A and code <= KEY_Z) or code in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_SPACE]


## A press that brings the touch pads back: a finger, or a click (not the wheel).
static func is_touch(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		return event.is_pressed()
	var b := event as InputEventMouseButton
	return b != null and b.pressed and b.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]

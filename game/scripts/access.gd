extends RefCounted
## Accessibility and comfort options (loop v1.0 "Accessibility", 2026-11-01), the one place the
## game reads them: settings.gd keeps them in the file, main.gd calls `apply` after loading and
## after each change, and the rest of the game only reads the statics here. Settings → ŁATWOŚĆ
## (settings_panel.gd) is where the player changes them.
##   text_scale     1.0, or LARGE_TEXT: the HUD's text (hud.gd `_label`) one step bigger;
##                  hud.gd `apply_text_scale` re-sizes every label at once when it changes.
##   calm           true: no flashing or shaking: the patrol cars' lights burn steady instead of
##                  alternating, the VHS pulse and the headlight flash stay off, and anything
##                  that shakes the screen asks `shake()`, which is 0 then.
##   color_safe     true: markers that told green from amber or red from blue by hue alone get
##                  a second cue (the drop-off beacon turns blue, the patrol lights white/blue),
##                  and the HUD's win green and fail red (cards, the status panel and its 1ST
##                  badge, banners, notes, the target arrow, bubbles) pass through `tint`: the
##                  green turns blue and the red a lighter vermilion, a pair red-green colour
##                  blindness tells apart by hue and brightness.
##   vibration      false: `buzz` does nothing. THE hook for the phone's haptics: every
##                  Input.vibrate_handheld call goes through it, on to haptics.gd (the floor a
##                  hand feels, the iOS engine kept warm; car.gd's knock calls haptics.gd directly).
##   stop_assist    false: the quest stop assist (stop_assist.gd) leaves the car alone.
##   left_handed    true: the pedals, the nitro and the helicopter's pads bottom left, the stick's
##                  half of the screen and Classic's steering strip on the right (hud.gd
##                  `set_left_handed`, applied by main.gd at once, no restart).
##   auto_pour      true: the kebab stand pours the sauce itself, to the middle of the green
##                  (kebab_stand.gd, the plan's accessibility option; the hold-to-pour beat off).
##   arrow          the mission arrow (F 2026-12-03): ARROW_ROUTE (the default) follows the road
##                  route (target_route.gd's guide point, hud.gd `set_guide`), ARROW_DIRECTION points
##                  straight at the target (the arrow before), ARROW_OFF shows no edge arrow.
##   nav_hints      the turn cue's look in Route mode, Hints.BALANCED for new and old saves.

const LARGE_TEXT := 1.25
enum Hints {QUIET, BALANCED, CLEAR}

static var text_scale := 1.0
static var calm := false
static var color_safe := false
static var vibration := true
static var stop_assist := true
static var left_handed := false
static var auto_pour := false
const ARROW_ROUTE := 0
const ARROW_DIRECTION := 1
const ARROW_OFF := 2
static var arrow := ARROW_ROUTE
static var nav_hints := Hints.BALANCED


## Take the values from the saved settings (settings.gd).
static func apply(s: RefCounted) -> void:
	text_scale = LARGE_TEXT if s.text_large else 1.0
	calm = s.calm
	color_safe = s.color_safe
	vibration = s.vibration
	stop_assist = s.stop_assist
	left_handed = s.left_handed
	auto_pour = s.auto_pour
	arrow = clampi(int(s.arrow), ARROW_ROUTE, ARROW_OFF)
	nav_hints = clampi(int(s.nav_hints), Hints.QUIET, Hints.CLEAR) as Hints
	push_lights()


## The emergency roof lenses are drawn by actor.gdshader (the SIREN branch), which cannot read the
## statics here: hand it `calm` and `color_safe` as the shader global `access_lights` (x calm: the
## lenses burn steady and softer, like police.gd's ground halos; y color_safe: the red lens burns
## warm white). Call again after anything else changes the two (main.gd's --color-safe flag).
static func push_lights() -> void:
	lights_pushed = Vector2(1.0 if calm else 0.0, 1.0 if color_safe else 0.0)
	RenderingServer.global_shader_parameter_set("access_lights", lights_pushed)


## What push_lights last handed the shaders (the headless test server can't read a global back).
static var lights_pushed := Vector2.ZERO


## The game's success green (missions DROPOFF_COLOUR, rivals WIN_COLOUR, the 1ST badge) and fail
## red (FAIL_COLOUR, LOSE_COLOUR), and what `tint` makes of them with `color_safe` on.
const GREEN := Color("#56d68a")
const RED := Color("#e2574c")
const GREEN_SAFE := Color("#4aa3ff")
const RED_SAFE := Color("#ff8a5c")


## A HUD colour as the player sees it: with `color_safe`, the success green turns blue and the fail
## red a lighter vermilion (alpha kept); every other colour, and everything with it off, as it is.
static func tint(c: Color) -> Color:
	if not color_safe:
		return c
	for pair in [[GREEN, GREEN_SAFE], [RED, RED_SAFE]]:
		var from: Color = pair[0]
		if absf(c.r - from.r) + absf(c.g - from.g) + absf(c.b - from.b) < 0.03:
			var to: Color = pair[1]
			return Color(to.r, to.g, to.b, c.a)
	return c


## A buzz on the phone (milliseconds, strength 0..1) unless vibration is off; haptics.gd raises
## it to a strength the hand feels and keeps iOS's haptic engine warm (v1.0 juice).
static func buzz(ms: int, strength: float) -> void:
	if vibration:
		load("res://scripts/haptics.gd").buzz(ms, strength)


## 1 for a normal run, 0 with `calm`: multiply any screen shake by it.
static func shake() -> float:
	return 0.0 if calm else 1.0

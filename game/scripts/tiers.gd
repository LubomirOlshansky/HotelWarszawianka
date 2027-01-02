extends RefCounted
## Loop G1: the quality levels, the level Auto picks for a device, and the pixel image's size
## (docs/design/graphics.md section 4). Static, so tools/check_tiers.gd tests the same tables
## and rules the game uses (main.gd applies them).
##
## - Auto (the default since G1) picks a level from the device's model id
##   (`OS.get_model_name()`, e.g. `iPhone12,1`; the number before the comma is the family, not
##   the marketing name: `iPhone11,x` is the XS/XR, the iPhone 11 is `iPhone12,1`).
## - The pixel image: each style has its lines (Sharp 480); the image scales up by the most
##   whole screen pixels that keep at least that many lines (at least 1), `step` coarser for
##   Low and Medium, then coarser again until the image fits the level's **budget** in
##   megapixels. The iPhone 11's 828 lines at Sharp were 1 → 1792×828, 1.48 MP, the most pixels
##   of any phone with half the Pro Max's GPU, and its High stuttered (1 % low 25 fps) from fill;
##   High's budget (the Pro Max's own 1434×660, 0.95 MP, the most a phone has held 60 fps with
##   at High) gives it 2 → 896×414 with High's shadows and effects, and leaves every phone
##   that already scaled by 2 or more as it was.
## - Auto draws the level's budget, the same image as the level picked by hand (iPhone 11 slowdown,
##   2026-12-06). Loop G1b had Auto start "sharp" where the budget binds (the iPhone 11's and the SE
##   2 / 3's High at the style's own ×1, 1792×828 on the iPhone 11) and fall back to ×2 only on the
##   launch after a session that struggled. The city outgrew it: on main bd236443 the iPhone 11's
##   bench at ×1 was 35 fps (1 % low 21) against 60.0 at ×2 (1 % low 43), 25 fps at Rondo ONZ by
##   night against 59.9, and the fallback came back for a trial after every 2 calm sessions.
##   check_tiers.gd fails if Auto's image on any phone is over its level's budget again.

enum { LOW, MEDIUM, HIGH, ULTRA, EXPERIMENTAL }
## The player's choice that follows the device (settings.gd quality).
const AUTO := -1
## Perf thread (F 2026-11-20): the fifth level is Max (it was Experimental), for everyone.
const NAMES := ["Low", "Medium", "High", "Ultra", "Max"]

## Floor 38 owns a separate 3D viewport. The city budget and overrides do not govern it (ADR-0046).
## High and Ultra keep the shipped look (full scale, 22 m two-split shadow) until phone benches
## justify a pixel cap; "mp" 99 means no cap.
const FLOOR38 := [
	{"scale": .75, "mp": .85, "msaa": Viewport.MSAA_DISABLED, "shadow_m": 0.0,
		"shadow_mode": DirectionalLight3D.SHADOW_ORTHOGONAL, "omnis": 0, "detail_m": 6.0,
		"proxy_m": 12.0, "staff": 1, "office_close_m": 24.0, "office_mid_m": 48.0, "simple_city": true},
	{"scale": .85, "mp": 1.20, "msaa": Viewport.MSAA_DISABLED, "shadow_m": 12.0,
		"shadow_mode": DirectionalLight3D.SHADOW_ORTHOGONAL, "omnis": 1, "detail_m": 8.0,
		"proxy_m": 15.0, "staff": 2, "office_close_m": 36.0, "office_mid_m": 72.0, "simple_city": false},
	{"scale": 1.0, "mp": 99.0, "msaa": Viewport.MSAA_2X, "shadow_m": 22.0,
		"shadow_mode": DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, "omnis": 3, "detail_m": 9.0,
		"proxy_m": 17.0, "staff": 4, "office_close_m": 0.0, "office_mid_m": 0.0, "simple_city": false},
	{"scale": 1.0, "mp": 99.0, "msaa": Viewport.MSAA_2X, "shadow_m": 22.0,
		"shadow_mode": DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, "omnis": 3, "detail_m": 9.0,
		"proxy_m": 17.0, "staff": 5, "office_close_m": 0.0, "office_mid_m": 0.0, "simple_city": false},
]


static func floor38(quality: int) -> Dictionary:
	return FLOOR38[clampi(quality, LOW, ULTRA)]


static func floor38_scale(profile: Dictionary, viewport_size: Vector2i) -> float:
	var pixels := maxf(1.0, float(viewport_size.x) * viewport_size.y)
	return minf(profile.scale, sqrt(profile.mp * 1000000.0 / pixels))


static func floor38_flag(tier: String) -> int:
	return ["low", "medium", "high", "ultra"].find(tier)


## Low, Medium, High, Ultra. step: whole screen pixels coarser than the style's own scale
## (loop 2b); budget: the most megapixels the pixel image may have (G1); the sun's shadow map
## (loop 2b: 2048 on High and 1024 on Medium cover only the view, finer than 4096 did over
## 2 km; Ultra's 4096 halves the texels again, 0.37 → 0.18 m); glow at night; rain streaks;
## mirror-reflection steps a pixel and refinements per hit; the most wet-street lamp streaks (ADR-0036, wet_streaks.gd; 256 when not set, Max 512 so wide Mac and video shots keep every lamp's streak, F 2026-12-10); the traffic's share and the most pedestrians; whether
## things over a metre that aren't buildings or trees (map_builder.gd SMALL_CASTERS: lamps,
## signals, parked cars, columns, shelters) cast sun shadows. Ultra (A17 Pro and newer by
## Auto) is High plus the 4096 map and 16 reflection steps, with a budget that keeps a
## 1.48 MP ×1 image (the iPhone 11's look before G1, for anyone who picks it).
## `lens_cars`: the most traffic cars near the street lens with a detailed body (near_cars.gd, up to 12); 0 turns
## them off at that level. Missing means 12.
## `lens_parked_near` gives parked cars their own quota in those same cabin batches. Missing means 14.
## `lens_fleet`: how many of the nearest taxis, and as many vans, buses and services, have street bodies
## (lens_fleet.gd, up to 4); 0 turns them off. Missing means 4.
## `lens_trees`: how near (m) a tree batch gets the rich crowns through a street lens. 0: no batch, the street's own shading
## on the plain shape. Below 0: the crown of the view from above. A batch is 256 m wide, so the rich crowns reach some 400 trees
## at once: +1.5 ms on the Galaxy A56 at High and +2.6 ms on the Nothing Phone at Low (1 January 2027). The phones' own levels
## keep the crown from above, which cost nothing there; the street's shading (0) waits for its own number on the A56.
## `car_lamp` false (Low): the player's car has no real light at night, only its light fan and glowing lenses. Every surface paid
## for the second light: 2.2 ms at the median and 4.3 at p95 on the Nothing Phone, for 0.2 % of the picture (1 January 2027).
## `lens_windscreen_full` lets Inside use the opaque screen copy and a second layer of drops. Missing means true.
const QUALITY := [
	{"name": "Low", "riders": true, "lens_cars": 4, "lens_parked_near": 6, "lens_fleet": 2, "car_lamp": false, "lens_trees": -1.0, "lens_upscale": 1, "lens_outline": 0.6, "lens_birth": 120.0, "lens_budget": 0.26, "lens_weather": true, "lens_windscreen_full": false, "lens_benches": 40.0, "lens_sight": 140.0, "lens_shadow": 110.0, "lens_fine": 40.0, "lens_street": 140.0, "lens_people": 90.0, "lens_parked": 110.0, "glass_mode": 0, "step": 1, "budget": 0.5, "shadows": false, "shadow_size": 1024, "glow": false, "rain": 0.4,
		"reflect": 0, "reflect_refine": 0, "streaks": 64, "wheel_spray": 24, "traffic": 0.55, "people": 24, "small_shadows": false, "tree_limbs": false, "panel_holes": true,
		"street_props": 2, "simple_snow": true, "cap": 30, "screen_fx": false, "house_clutter": false, "drift_smoke": 24, "drift_crowd": 400, "drift_flames": 4, "boars": 3},
	{"name": "Medium", "riders": true, "lens_cars": 4, "lens_parked_near": 6, "lens_fleet": 2, "lens_trees": -1.0, "lens_upscale": 1, "lens_outline": 0.64, "lens_birth": 140.0, "lens_benches": 55.0, "lens_sight": 170.0, "lens_shadow": 70.0, "lens_fine": 50.0, "lens_street": 170.0, "lens_people": 110.0, "lens_parked": 130.0, "glass_mode": 1, "step": 1, "budget": 0.5, "shadows": true, "shadow_size": 1024, "glow": true, "rain": 0.7,
		"reflect": 6, "reflect_refine": 0, "streaks": 160, "wheel_spray": 48, "traffic": 0.8, "people": 40, "small_shadows": false, "panel_holes": true,
		"simple_snow": true, "drift_smoke": 40, "drift_crowd": 900, "drift_flames": 8, "boars": 4},
	{"name": "High", "riders": true, "lens_cars": 4, "lens_parked_near": 6, "lens_fleet": 2, "lens_trees": -1.0, "lens_upscale": 2, "lens_outline": 0.7, "lens_birth": 180.0, "lens_benches": 80.0, "lens_sight": 300.0, "lens_shadow": 110.0, "lens_shadow_size": 1024, "lens_fine": 70.0, "lens_street": 190.0, "lens_people": 110.0, "lens_parked": 130.0, "glass_mode": 2, "step": 0, "budget": 0.96, "shadows": true, "shadow_size": 2048, "glow": true, "rain": 1.0, "wheel_spray": 96,
		"reflect": 10, "reflect_refine": 3, "traffic": 1.0, "people": 60, "small_shadows": true},
	{"name": "Ultra", "riders": true, "lens_trees": 60.0, "lens_upscale": 2, "lens_outline": 0.7, "lens_birth": 220.0, "lens_benches": 110.0, "lens_sight": 380.0, "lens_shadow": 110.0, "lens_fine": 110.0, "lens_street": 230.0, "lens_people": 140.0, "lens_parked": 170.0, "glass_mode": 2, "step": 0, "budget": 0.96, "shadows": true, "shadow_size": 4096, "glow": true, "rain": 1.0, "wheel_spray": 96, "fine_people": true,
		"reflect": 16, "reflect_refine": 3, "traffic": 1.0, "people": 60, "small_shadows": true,
		"msaa": Viewport.MSAA_4X, "soft": RenderingServer.SHADOW_QUALITY_SOFT_LOW, "boars": 7},
	{"name": "Max", "riders": true, "lens_trees": 80.0, "lens_upscale": 2, "lens_outline": 0.7, "lens_birth": 260.0, "lens_benches": 140.0, "lens_sight": 440.0, "lens_shadow": 110.0, "lens_fine": 150.0, "lens_street": 340.0, "lens_people": 200.0, "lens_parked": 260.0, "glass_mode": 2, "step": 0, "budget": 0.96, "shadows": true, "shadow_size": 8192, "glow": true, "rain": 1.0, "wheel_spray": 96, "fine_people": true,
		"reflect": 16, "reflect_refine": 3, "streaks": 512, "traffic": 1.0, "people": 60, "small_shadows": true,
		"fine_trees": true, "msaa": Viewport.MSAA_4X, "aniso": Viewport.ANISOTROPY_16X, "lod": 0.0,
		"soft": RenderingServer.SHADOW_QUALITY_SOFT_HIGH, "boars": 7},
]
## Perf thread (F 2026-11-20, "go"), the levels rebuilt from the per-option costs (docs/changes
## 2026-11-19-graphics-kept.md: on Apple GPUs the image's pixels are the cost; shadow map size,
## softness, reflections and the rest are nearly free):
## - Low caps the frame rate at 30 (`cap`, main.gd _apply_fps; the player's 60/30 can only lower
##   it): the Adreno 642L runs Low at 28.5-35 uncapped, so a steady 30 paces better than 60.
## - Ultra keeps the High budget (0.96 MP: x2 on every phone; it was 1.6, x1 on the iPhone 11 at
##   41.8 fps, x2 is 60) and adds MSAA 4x and soft shadows (the 16 Pro Max: Ultra + MSAA 4x 60.0).
## - Max (was Experimental) is every extra at the x2 image, the same 0.96 MP budget (60.0 / 59.9 on
##   the 16 Pro Max; 37 at x1). The screen's own pixels are the Image switch's Full (`full_image`, Settings → Obraz),
##   on any level, for shots and trailers.
## The extras (msaa, soft, aniso, lod, fine_trees) apply only on the rows that name them; missing
## keys take EXTRA_DEFAULTS.
## Perf thread (2026-11-19): `fine_trees` true (Max only; missing means false) draws the cut
## 80-face crowns (map_builder.gd set_tree_detail), the others the 20-face crown.
## `fine_people` true (Ultra up; High has it on the newer iPhones only, see draws_fine_people: it cost
## the Galaxy A56 1.5 ms of GPU there, 2026-12-23): figure_detail.gd draws the low-poly people, bikes and
## mopeds at full detail. Riders use lite meshes below that unless the riders override is off.
## THE TAPCZAN (2026-11-24, perf audit): `screen_fx` false (Low, so also Auto's Low on an old Adreno)
## skips the full-screen passes that read the screen back (tipsy.gdshader's hint_screen_texture: on
## a tile-based GPU it ends the pass and copies the frame); the effect keeps what costs nothing
## (tipsy.gd: the camera's sway, the thoughts, the car's pull). Missing means true.
## Low omits the limbs from the shared crown (36 fewer triangles). `street_props` keeps
## ordinary benches at 1, adds racks at 2 and bins at 3 (default). The governor can trim more.
## `simple_snow` keeps two flake layers and one scale of surface noise on Low and Medium.
## House types 2b (docs/design/house-types.md): `house_clutter` false (Low) drops the painted
## air conditioners, flower boxes, laundry and dishes on ordinary houses (building.gdshader
## `clutter`); the stairwells and televisions stay. Missing means true.
## W4 of the walls look (docs/design/walls-true-to-life.md 9): `panel_holes` false makes the
## fence panels (panel.gdshader `holes`) solid, their gaps the row's colour blended toward the
## ground by its openness, so the tile-based GPU keeps its hidden-surface shortcut for them (a
## `discard` turns it off). The fallback ladder's step for a frame that drops on the iPhone 11
## with panels: true everywhere until the phone shows it is needed (then Low and Medium go
## false); the governor never touches it. Missing means true.
## Experimental (F 2026-11-10, "after the ultra the experimental setting of graphic to test all
## this enhancements on the phone"): Ultra plus the beta trailer's capture extras
## (trailer.gd begin; the graphics research's "High" list), to judge each on a real phone:
## - `full`: the 3D image at the screen's own pixels (scale 1, no budget), the sharpest picture;
## - an 8192 sun shadow map (16-bit, 128 MB) with soft edges (`soft`, SHADOW_QUALITY_SOFT_HIGH);
## - `msaa`: 4x MSAA on the 3D image (smooth edges; not on Android, see `android`); `aniso`: 16x anisotropic filtering (roads
##   and facades seen at a slant stay sharp); `lod`: 0, every mesh at full detail.
## No shader source changes (the building shader is at the Adreno budget): all are engine
## settings on the 3D SubViewport and the RenderingServer. Opt-in only: Auto never picks it
## (for_model), the saved settings never keep it (main.gd _set_quality: a launch that can't hold
## it can't lock the player out), and the governor's first GPU drop there steps the session back
## to Ultra with a toast (main.gd _govern). Every other level leaves the extras at the engine's
## defaults (EXTRA_DEFAULTS).
## Bokiem na Narodowym, PR 2 (2026-11-27, drift-narodowy.md 0b.4): the drift stadium's tiers, read by
## drift_stadium.gd on each run: `drift_smoke` the most smoke puffs alive (64 a car / 40 / 24 in all), `drift_crowd`
## the figures in the stands (1,500 / 900 / 400), `drift_flames` the flame jets' instances (16 / 8 / 4:
## two a jet). Missing means High's (DRIFT).
## Wild boars (dziki.gd, 2026-12-20): `boars` the most animals in the family out (a sow and her
## young; 3 / 4 / 5 / 7 / 7). Missing means High's 5 (dziki.gd BOARS). One MultiMesh draws
## them (2,280 triangles each), so the cap is CPU (8 Hz decisions, ~10 us a frame), not draw calls.
const DRIFT := {"drift_smoke": 64, "drift_crowd": 1500, "drift_flames": 16}
## The level main.gd applies now (`_set_quality`), for what reads its tier on its own time (the drift
## stadium builds on its first visit, long after the level was set).
static var level := HIGH
## Blocks (F 2026-12-25, docs/design/blocks-level.md): the level under Low, for phones that run Low at a
## few frames a second. It is Low with this row over it, a city of blocks (block_city.gd) and unlit
## shaders (shaders/blocks/), so everything that asks for a level still gets LOW.
static var blocks := false
## The player's choice of it (settings.gd `quality`), one past Max, so the settings' row and the saved number stay
## in step. No level of its own: `drawn` says LOW for it.
const BLOCKS := 5
const BLOCKS_NAME := "Blocks"
const BLOCKS_ROW := {"lens_cars": 0, "lens_fleet": 0, "lens_parked_near": 0, "lens_trees": -1.0, "lens_upscale": 0, "lens_outline": 0.7, "lens_birth": 120.0, "lens_benches": 25.0, "budget": 0.12, "rain": 0.25, "streaks": 0, "wheel_spray": 0, "traffic": 0.4, "people": 12, "street_props": 1,
		"drift_smoke": 12, "drift_crowd": 200, "drift_flames": 2, "boars": 2}

## A check can stand in for another platform. The iOS export ships without the baked Blocks pieces.
static var blocks_platform_override := ""


static func blocks_available() -> bool:
	var platform := OS.get_name() if blocks_platform_override.is_empty() else blocks_platform_override
	return platform != "iOS"


## Keep unsupported Blocks choices in the range of the settings row, with Low as their fallback.
static func clamp_choice(choice: int) -> int:
	choice = clampi(choice, AUTO, BLOCKS)
	return LOW if choice == BLOCKS and not blocks_available() else choice


## The level drawn for a choice, `auto` being what Auto picked.
static func drawn(choice: int, auto: int) -> int:
	if choice == BLOCKS or (blocks_available() and blocks):
		return LOW
	return auto if choice == AUTO else choice


## Whether a choice draws blocks: picked by hand, or Auto at Low on a GPU that can't hold Low
## (`blocks_gpu`), or on a phone whose last session at Low was unplayable (`earned`, quality_keep.gd).
static func wants_blocks(choice: int, auto: int, adapter: String, earned: bool) -> bool:
	return blocks_available() and (choice == BLOCKS or (choice == AUTO and auto == LOW and (earned or blocks_gpu(adapter))))


## The GPUs that ran Low under about 12 fps on players' phones (PostHog, builds 20 to 23: Adreno 505, 610, 618
## and 619), and those no faster on paper: older Adreno, Mali-T and G31 to G52, PowerVR GE8.
static func blocks_gpu(adapter: String) -> bool:
	var g := gpu_id(adapter)
	var model: String = g["model"]
	match str(g["family"]):
		"adreno":
			return int(model) > 0 and int(model) < 620
		"mali":
			return model.begins_with("t") or model in ["g31", "g51", "g52"]
		"powervr":
			return model.begins_with("ge8")
	return false


## A level's name for the stats and the log.
static func name_of(quality: int) -> String:
	return BLOCKS_NAME if blocks and quality == LOW else NAMES[clampi(quality, LOW, EXPERIMENTAL)]


const EXTRA_DEFAULTS := {"full": false, "msaa": Viewport.MSAA_DISABLED, "lod": 1.0,
		"soft": RenderingServer.SHADOW_QUALITY_HARD}


## A level's value for one of Experimental's extras (EXTRA_DEFAULTS on the others; "aniso" has
## no default here: main.gd keeps the SubViewport's own).
static func extra(quality: int, key: String) -> Variant:
	# An old Adreno (the Nothing Phone 1's 642L) draws no ground and no houses once the sun's filter is soft: the filter
	# is compiled into each shader, and those two are at its driver's limit (gpu_quirks.gd). It logs no error (2026-12-31).
	if key == "soft" and GpuQuirks.lite() and not overrides.has(key):
		return RenderingServer.SHADOW_QUALITY_HARD
	# Phone trial only. A direct soft override still wins for isolated filter tests.
	if key == "soft" and (quality == MEDIUM or quality == HIGH) and not overrides.has(key) and overrides.get("pcf", false):
		return RenderingServer.SHADOW_QUALITY_SOFT_LOW
	if android and key == "msaa" and not overrides.has(key):
		return Viewport.MSAA_DISABLED
	if mac and key == "msaa" and quality >= HIGH and not overrides.has(key):
		return maxi(int(value(quality, key, EXTRA_DEFAULTS[key])), MAC_MSAA)
	return value(quality, key, EXTRA_DEFAULTS.get(key))


## Launch time PR 1 (2026-12-20, docs/changes/2026-12-20-keep-warmed-pipelines.md): the project's
## sun soft-filter setting, the value the engine starts with (renderer_scene_render_rd.cpp reads it
## at start-up).
const SOFT_SETTING := &"rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality"
## The sun's soft-shadow filter the engine has now (-1: not read yet; then the project's value).
static var _soft_now := -1


## Launch time PR 1 (2026-12-20): the extras' one owner on the 3D view and the sun (main.gd calls
## it before the build's warm-up and on every level change, `_apply_experimental`). Godot 4.7.2's
## `directional_soft_shadow_filter_set_quality` throws away every scene shader's pipelines even
## when the value is the same (renderer_scene_render_rd.cpp `_update_shader_quality_settings` ->
## scene_shader_forward_mobile.cpp `set_default_specialization` -> `clear_pipelines`): the build's
## end set it under the title and the first city frame recompiled what the warm-up had compiled.
## The filter is now set only when it changes. MSAA is part of each pipeline's key, so the warm-up
## draws with the level's final MSAA (the view's own setters skip equal values in the engine).
## `own_aniso` is the view's own anisotropic level, kept below Max. Returns whether a call that
## clears the pipelines was made (check_tiers.gd: never on the same level twice).
static func apply_render_extras(view: Viewport, quality: int, own_aniso: int) -> bool:
	view.msaa_3d = int(extra(quality, "msaa")) as Viewport.MSAA
	var aniso: int = int(extra(quality, "aniso")) if quality == EXPERIMENTAL or overrides.has("aniso") else own_aniso
	view.anisotropic_filtering_level = aniso as Viewport.AnisotropicFiltering
	view.mesh_lod_threshold = float(extra(quality, "lod"))
	return set_soft_filter(int(extra(quality, "soft")))


## The sun's soft-shadow filter, set only when it differs from the engine's (see apply_render_extras).
## Every call of the engine's setter in the game goes through here (check_tiers.gd scans the scripts).
static func set_soft_filter(want: int) -> bool:
	if _soft_now < 0:
		_soft_now = int(ProjectSettings.get_setting_with_override(SOFT_SETTING))
	if want == _soft_now:
		return false
	_soft_now = want
	RenderingServer.directional_soft_shadow_filter_set_quality(want as RenderingServer.ShadowQuality)
	return true


## Perf thread (2026-11-19): one option's value at a level, with the per-option overrides on top
## (`overrides`, key → value: today the --gfx= test flag, dev_flags.gd; the graphics options page
## later, docs/design/graphics-and-perf-plan.md 2.4). An override wins at every level, so one
## option can be measured or set on its own; missing keys fall back to the level's row, then to
## `fallback`. Keys are QUALITY's (shadows, shadow_size, glow, rain, reflect, reflect_refine, traffic, people,
## small_shadows, tree_limbs, panel_holes, fine_trees, step, budget, full, msaa, aniso, lod, soft)
## `lens_sight` and `lens_shadow` (how far the view from behind the car sees and its shadows reach, m, eye_view.gd),
## `lens_shadow_size` (that view's own shadow map, time_of_day.gd; not there: `shadow_size`),
## `lens_fine`, `lens_street`, `lens_people` and `lens_parked` (how far that view draws a race set's thin parts (fine_parts.gd), its
## houses and stands, its spectators and its parked cars, m, closed_course_scene.gd and rally_scene.gd),
## plus `scale`: the image's whole screen pixels per image pixel, exact (no style, step or budget).
static var overrides: Dictionary = {}


static func value(quality: int, key: String, fallback: Variant = null, blocks_on := blocks) -> Variant:
	if overrides.has(key):
		return overrides[key]
	if blocks_on and quality == LOW and BLOCKS_ROW.has(key):
		return BLOCKS_ROW[key]
	var q: Dictionary = QUALITY[clampi(quality, 0, QUALITY.size() - 1)]
	return q.get(key, fallback)


## Whether this phone draws the low-poly people and bikes at a level: where the row says so, and on
## High on an iPhone 11 or newer (`iPhone12,x` up), which held 60 fps with them at High and Ultra
## (2026-12-25). Older iPhones, iPads and Android weren't measured or were too slow. An override wins.
static func draws_fine_people(quality: int, model: String) -> bool:
	if quality == HIGH and not overrides.has("fine_people"):
		return model.begins_with("iPhone") and int(model.trim_prefix("iPhone").get_slice(",", 0)) >= 12
	return bool(value(quality, "fine_people", false))


## The box riders are a diagnostic option at any level, including Blocks.
static func draws_riders(quality: int) -> bool:
	return bool(value(quality, "riders", true))


## Profile modes follow the effective tier. Low and lite always use the original skin.
static func glass_mode(quality: int) -> int:
	if quality <= LOW or GpuQuirks.lite():
		return 0
	return clampi(int(value(quality, "glass_mode")), 0, 2)


## The --gfx= flag's text, "key=value,key=value", as overrides: true/false/on/off as bools,
## numbers as int or float, msaa as 0/2/4/8 (Viewport.MSAA_*), soft as 0 (hard) to 5
## (RenderingServer.SHADOW_QUALITY_*), aniso as 0/2/4/8/16. --gfx=pcf=on trials
## Soft Low only on Medium and High. A pair without "=" is dropped.
const MSAA_BY_SAMPLES := {0: Viewport.MSAA_DISABLED, 2: Viewport.MSAA_2X, 4: Viewport.MSAA_4X, 8: Viewport.MSAA_8X}
const ANISO_BY_TAPS := {0: Viewport.ANISOTROPY_DISABLED, 2: Viewport.ANISOTROPY_2X, 4: Viewport.ANISOTROPY_4X,
		8: Viewport.ANISOTROPY_8X, 16: Viewport.ANISOTROPY_16X}


static func parse_overrides(text: String) -> Dictionary:
	var out := {}
	for pair: String in text.split(",", false):
		var kv := pair.split("=", false)
		if kv.size() != 2:
			continue
		var key := kv[0].strip_edges()
		var raw := kv[1].strip_edges().to_lower()
		var v: Variant = raw
		if raw in ["true", "on", "yes"]:
			v = true
		elif raw in ["false", "off", "no"]:
			v = false
		elif raw.is_valid_int():
			v = int(raw)
		elif raw.is_valid_float():
			v = float(raw)
		if key == "pcf":
			v = raw in ["true", "on", "yes", "1"]
		elif key == "msaa" and v is int:
			v = MSAA_BY_SAMPLES.get(v, Viewport.MSAA_DISABLED)
		elif key == "aniso" and v is int:
			v = ANISO_BY_TAPS.get(v, Viewport.ANISOTROPY_DISABLED)
		out[key] = v
	return out


## The level Auto picks for a model id (graphics.md 4.1): iPhone 8 / X (`iPhone10,x`, A11) Low,
## XS / XR (`iPhone11,x`, A12) Medium, 11 to 15 and the SE 2 / 3 (`iPhone12,x`–`iPhone15,x`,
## A13–A16) and the 16e (`iPhone17,5`, A18 with a 4-core GPU) High, 15 Pro and newer
## (`iPhone16,x`, `iPhone17,1`–`4`, `iPhone18,x` and up: A17 Pro, A18, A19…) Ultra; anything
## else (an iPad, a Mac, the simulator, an id this doesn't know) High, with the governor.
static func for_model(model: String) -> int:
	if not model.begins_with("iPhone"):
		return HIGH
	var parts := model.trim_prefix("iPhone").split(",")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return HIGH
	var family := int(parts[0])
	var unit := int(parts[1])
	if family <= 10:
		return LOW
	if family == 11:
		return MEDIUM
	if family <= 15:
		return HIGH
	if family == 17 and unit == 5:
		return HIGH
	return ULTRA


## Perf thread (2026-11-19): the level Auto picks for this device: for_model, except an Adreno
## 5xx/6xx GPU (`adapter`, e.g. "Adreno (TM) 642L": the Nothing Phone 1 did 17.6 fps at High, 22.8
## at Medium, 28.5 at Low on the bench route) starts at Low. "" (a --model= run) skips the GPU rule.
## Quality audit (F 2026-12-04, PostHog: Redmi 13C and realme C55 at 7-10 fps, Galaxy A16 at 16 on
## Auto's Medium): on Android (`os_name`, main.gd passes OS.get_name()) the GPU is read whole
## (`gpu_id`, `android_gpu_level`); a GPU it doesn't know is Medium, or Low with `ram_gib` (the
## phone's memory, 0 = unknown) of 4 or less, never High; and the beta's weak phones that report
## no GPU name are Low by their model id (WEAK_MODELS).
static func for_device(model: String, adapter: String, os_name := "", ram_gib := 0.0) -> int:
	if mac:
		return for_mac(adapter)
	if os_name == "Android":
		return android_auto(model, adapter, ram_gib)
	if GpuQuirks.is_old_adreno(adapter):
		return LOW
	var android := android_level(adapter)
	if android >= 0:
		return android
	return for_model(model)


## Quality audit (2026-12-04): Android model ids measured at 7-29 fps on Medium (Mali-G52 MC2 and
## G57 MC2: Redmi 13C, realme C55, Galaxy A16 4G, Redmi Note 13 Pro 4G), Low when the GPU's name is
## missing or unknown.
const WEAK_MODELS := ["23108RN04Y", "RMX3710", "SM-A165F", "23117RA68G"]
## The memory (GiB) at or under which an Android phone with a GPU this table doesn't know starts at
## Low (a G52 phone ships with 3-4 GB; 8 cores don't rescue it, so the core count isn't used).
const LOW_RAM_GIB := 4.0
## A Mali with this many cores or fewer, whatever its generation, starts at Low (android_gpu_level).
const SMALL_MALI := 3
## The newest Malis (G925, G1) with this many cores or more are flagships: High (a G1 MC12 held 52 fps at a hand-picked Ultra on build 21).
const BIG_MALI := 10
## An Adreno 6xx from this number up (650 S20, 660 S21 FE, 680, 690) starts at Medium: it holds Low's 30
## fps cap with time to spare (S21 FE on build 21), and Medium draws whole with the lite shaders (Nothing
## Phone 1, a 642L: 12 bench runs on 2026-12-25 with no link error, though only 30 fps, so that one stays Low).
const FAST_OLD_ADRENO := 650


## The phone's physical memory in GiB (OS.get_memory_info), 0 when the OS doesn't say. Android
## safety (2026-12-22): Godot 4.7.2 has no Android branch in get_memory_info (it answers -1: every
## Android phone of builds 20 and 21 reported 0 GB), so there it is asked of the C library through
## the Java bridge, pages times page size. Read once a launch.
static func ram_gib() -> float:
	if _ram_bytes < 0:
		_ram_bytes = maxi(0, int(OS.get_memory_info().get("physical", 0)))
		if _ram_bytes == 0 and OS.get_name() == "Android" and Engine.has_singleton("JavaClassWrapper"):
			_ram_bytes = sysconf_bytes(Engine.get_singleton("JavaClassWrapper").call("wrap", "android.system.Os"))
			print("tiers: %.1f GiB of memory by sysconf" % (_ram_bytes / 1073741824.0))
	return _ram_bytes / 1073741824.0


static var _ram_bytes := -1
## bionic's unistd.h: _SC_PAGESIZE and _SC_PHYS_PAGES (part of the NDK's ABI, so they don't change).
const SC_PAGESIZE := 39
const SC_PHYS_PAGES := 98


## The physical memory in bytes by `os` (android.system.Os, or a check's stand-in with a `sysconf`):
## 0 when the class is missing or an answer is no positive number.
static func sysconf_bytes(os: Object) -> int:
	if os == null:
		return 0
	var pages: Variant = os.call("sysconf", SC_PHYS_PAGES)
	var page: Variant = os.call("sysconf", SC_PAGESIZE)
	if not (pages is int and page is int) or int(pages) <= 0 or int(page) <= 0:
		return 0
	return int(pages) * int(page)


## Auto's level on an Android phone: by its GPU (`android_gpu_level`), else the weak model ids,
## else Medium (Low on a phone with LOW_RAM_GIB or less).
static func android_auto(model: String, adapter: String, ram_gib := 0.0) -> int:
	var level := android_gpu_level(adapter)
	if level >= 0:
		return level
	if model.strip_edges().to_upper() in WEAK_MODELS:
		return LOW
	if ram_gib > 0.0 and ram_gib <= LOW_RAM_GIB:
		return LOW
	return MEDIUM


## A GPU's name read whole: {"family": adreno | mali | immortalis | xclipse | powervr | maleoon |
## "" (unknown), "model": the number or the PowerVR series ("ge8320", "bxm", "dxt"), "cores": the
## MC/MP count, 0 when the name has none}. Case, "(TM)", "®", spaces and hyphens don't matter, and a
## Mali's model is read whole ("G615" is never "G61").
static func gpu_id(adapter: String) -> Dictionary:
	var a := adapter.to_lower().replace("(tm)", " ").replace("®", " ").replace("™", " ")
	var out := {"family": "", "model": "", "cores": 0}
	var cores := RegEx.create_from_string("\\bm[cp][ -]?([0-9]+)\\b").search(a)
	if cores != null:
		out["cores"] = int(cores.get_string(1))
	var m := RegEx.create_from_string("adreno[^0-9]*([0-9]{3})").search(a)
	if m != null:
		out["family"] = "adreno"
		out["model"] = m.get_string(1)
		return out
	m = RegEx.create_from_string("immortalis[ -]?g?([0-9]+)").search(a)
	if m != null:
		out["family"] = "immortalis"
		out["model"] = m.get_string(1)
		return out
	m = RegEx.create_from_string("mali[ -]?([gt])([0-9]+)").search(a)
	if m != null:
		out["family"] = "mali"
		out["model"] = m.get_string(1) + m.get_string(2)
		return out
	m = RegEx.create_from_string("xclipse[^0-9]*([0-9]{3})").search(a)
	if m != null:
		out["family"] = "xclipse"
		out["model"] = m.get_string(1)
		return out
	m = RegEx.create_from_string("\\b(ge8[0-9]{3})\\b").search(a)
	if m != null:
		out["family"] = "powervr"
		out["model"] = m.get_string(1)
		return out
	if a.contains("powervr") or a.contains("imagination") or RegEx.create_from_string("\\b(img|bxm|bxe|dxt|cxt)\\b").search(a) != null:
		out["family"] = "powervr"
		for series: String in ["bxm", "bxe", "dxt", "cxt"]:
			if a.contains(series):
				out["model"] = series
		return out
	if a.contains("maleoon"):
		out["family"] = "maleoon"
	return out


## Quality audit (2026-12-04): an Android GPU's level, -1 for one this doesn't know. Low: Adreno
## 3xx-644 (FAST_OLD_ADRENO), Mali-G31/G51/G52/G57 (the entry GPUs: 7-16 fps on Medium in the beta), Mali-T, every
## G68 (it never has more than 5 cores and its driver says only "Mali-G68": the Galaxy A16 5G ran 14
## fps on Medium, the A54 25 there and 28.5 on Low's 30 cap), any Mali with SMALL_MALI cores or fewer
## (G610 MC3 17 fps, G615 MC2 22-29 on Medium), PowerVR GE8xxx. Medium: Adreno 650-690, 7xx under 740 and 8xx under 825 (Adreno 810
## 28.8 fps and the OnePlus 10T's 730 42-44 fps at High), the other Malis (G77 MC9 27 fps at High;
## Pixel 9's G715 59.9 at Medium), the other PowerVR (Pixel 10 Pro's DXT, BXM), Maleoon, Xclipse
## under 540 and the Xclipse 920 and 930 (fix 3c, 2026-12-10: the S22 Ultra's 920 32 fps at High). High: Adreno
## 740 and up (S23, S25+), 825 and up, Xclipse 540-899 (Galaxy A56's 540 58.6 fps) and 940 up (S24, S26), Mali G925 and G1 with BIG_MALI cores, Immortalis. Every level can still step down after a session that
## struggled (quality_keep.gd).
static func android_gpu_level(adapter: String) -> int:
	var g := gpu_id(adapter)
	var family: String = g["family"]
	var model: String = g["model"]
	match family:
		"adreno":
			var n := int(model)
			if n < 700:
				return MEDIUM if n >= FAST_OLD_ADRENO else LOW
			if n < 800:
				return HIGH if n >= 740 else MEDIUM
			if n < 900:
				return HIGH if n >= 825 else MEDIUM
			return HIGH
		"mali":
			if model.begins_with("t") or model in ["g31", "g51", "g52", "g57", "g68"]:
				return LOW
			if int(g["cores"]) > 0 and int(g["cores"]) <= SMALL_MALI:
				return LOW
			if model in ["g1", "g925"] and int(g["cores"]) >= BIG_MALI:
				return HIGH
			return MEDIUM
		"immortalis":
			return HIGH
		"xclipse":
			# Fix 3c (2026-12-10): the flagship 9xx (920 Exynos 2200, S22 family: the S22 Ultra 32 fps at
			# High in PostHog) Medium; the 540 (Galaxy A56, 58.6 fps) High. Graphics settings review
			# (2026-12-24): the 940 and newer are High again, build 20 ran them there at 48-56 fps.
			var x := int(model)
			if x >= 900 and x < 940:
				return MEDIUM
			return HIGH if x >= 540 else MEDIUM
		"powervr":
			return LOW if model.begins_with("ge8") else MEDIUM
		"maleoon":
			return MEDIUM
	return -1


## Perf thread (2026-11-23, the beta's PostHog fps samples): an Android phone's level by its GPU's
## name, -1 for a GPU that is no phone's. Kept for a run that doesn't say it is Android (a desktop
## with --model=, the checks): Adreno 7xx and up, Xclipse and Immortalis High, Mali, PowerVR and
## Maleoon Medium. On Android itself `android_gpu_level` decides (for_device).
static func android_level(adapter: String) -> int:
	var a := adapter.to_lower()
	if a.contains("adreno") or a.contains("xclipse") or a.contains("immortalis"):
		return HIGH
	if a.contains("mali") or a.contains("powervr") or a.contains("maleoon"):
		return MEDIUM
	return -1


## Android draws the city without MSAA (2026-12-31). post.gdshader needs the city's depth: through a street
## lens it mixes the sky in by distance. With MSAA the engine leaves the resolve of that depth to the phone's
## driver, in one fixed mode it never asks the phone about (rendering_device_driver_vulkan.cpp, 4.7.2), and the
## Galaxy A56 answers with an empty picture: everything is "infinitely far" and the whole city turns to sky.
## No error is logged, so a phone can't be told apart; `--gfx=msaa=4` still tries it.
static var android := OS.get_name() == "Android"


## Mac step 1 (F 2026-11-20; mac_mode.gd): the iPhone app on a Mac. main.gd sets it from
## MacMode.active() before the level is picked. There the image is no phone's: every level below
## Experimental draws `mac_scale` (2 screen pixels a pixel, Low and Medium their step coarser)
## instead of the style's lines and the level's budget, and High and up add MSAA 4x (the edges a
## 2x image shows that the pixel look hid). The perf thread's numbers (M4 Pro, 2026-11-20):
## Ultra x2 145 fps, Experimental at 3024x1890 90 fps; an M2 MacBook Air is still owed a run.
static var mac := false
const MAC_MSAA := Viewport.MSAA_4X
## The most megapixels a Mac's image may have: a 16" MacBook's 3456x2234 window at x2 is 1.93 MP;
## a 4K screen (3840x2160, 2.07 MP at x2) goes to x3.
const MAC_BUDGET := 2.0


## The level Auto picks on a Mac from its GPU's name: a base M1 or M2 ("Apple M1", "Apple M2",
## the MacBook Air's 7 to 10 GPU cores) High, every other (Pro, Max, Ultra, M3 and newer) Ultra.
## The name is read without Godot's " (Apple7)" suffix (as MacMode.chip; not preloaded here, the
## title's boot scripts load tiers.gd and must not pull mac_mode.gd in): the whole name never matched.
static func for_mac(adapter: String) -> int:
	return HIGH if adapter.get_slice(" (", 0).strip_edges() in ["Apple M1", "Apple M2"] else ULTRA


## A Mac's image scale for a window `size`: 2, coarser until the image fits MAC_BUDGET; 1 in a
## window under 800 pixels tall (a phone-sized window on a non-Retina screen).
static func mac_scale(size: Vector2) -> int:
	if size.y < 800.0:
		return 1
	var k := 2
	while k < 64 and floorf(size.x / k) * floorf(size.y / k) > MAC_BUDGET * 1e6:
		k += 1
	return k


## Judge the device before Auto applies any saved or live demotion.
static func strong_device(base: int, platform: String, mac_mode: bool) -> bool:
	return base >= HIGH or mac_mode or platform in ["macOS", "Windows", "Linux", "FreeBSD", "NetBSD", "OpenBSD", "BSD"]


## Only a hand-picked Blocks, Low or Medium can spend spare capacity on the street image.
static func enhanced_street(level: int, choice: int, strong: bool, blocks_on: bool) -> bool:
	if blocks_on:
		return strong and choice == BLOCKS and level == LOW
	return strong and choice == level and (level == LOW or level == MEDIUM)


## A hand-picked Low on strong hardware uses the player's cap. Explicit tests still win.
static func frame_cap(level: int, requested: int, enhanced: bool, forced: int, uncapped: bool) -> int:
	if uncapped:
		return 0
	if forced >= 0:
		return forced
	var limit := int(value(level, "cap", 0))
	if enhanced and level == LOW and not overrides.has("cap"):
		limit = 0
	return mini(requested, limit) if limit > 0 else requested


## Whole screen pixels per image pixel for a screen `size` (pixels), a style's `lines` and a
## quality level: the style's own scale, the level's step coarser, then coarser until the
## image (the screen's size divided by it, as SubViewportContainer.stretch_shrink rounds it)
## fits the level's budget.
## Perf thread (F 2026-11-20): Settings → Obraz "Pełny · Full": the 3D image at the screen's own
## pixels on any level (the old Experimental's x1, for shots and trailers; 37 fps on the 16 Pro Max at
## Max, where x2 holds 60). main.gd sets it from settings.gd `image_full`.
static var full_image := false


static func image_scale(size: Vector2, lines: float, quality: int, street := false, enhanced := false,
		blocks_on := blocks) -> int:
	if (full_image or bool(value(quality, "full", false))) and not overrides.has("scale"):
		return 1  # the screen's own pixels: no budget (Settings' Full, or --gfx=full=true)
	if overrides.has("scale"):
		return maxi(1, int(overrides["scale"]))
	enhanced = enhanced and street
	var step := int(value(quality, "step"))
	if enhanced and quality == MEDIUM and not overrides.has("step"):
		step = 0
	var k := own_scale(size, lines, quality, step)
	if mac and not enhanced:
		return k  # the Mac's own budget (mac_scale)
	var budget := float(value(quality, "budget", null, blocks_on))
	if street and not overrides.has("budget"):
		if enhanced and quality == MEDIUM:
			budget = 0.96
		if enhanced and blocks_on:
			budget = 0.26  # Low's ordinary street image: the cubes stay chunky, their edges stop crawling
		var lens_budget := float(value(quality, "lens_budget", INF))
		if enhanced and quality == LOW and not overrides.has("lens_budget"):
			lens_budget = 0.50
		budget = minf(budget, lens_budget)
	budget *= 1e6
	while k < 64 and floorf(size.x / k) * floorf(size.y / k) > budget:
		k += 1
	return k


## Loop G1b: the style's own scale at a level, before the budget: the most whole screen pixels
## that keep the style's lines (at least 1), the level's step coarser.
static func own_scale(size: Vector2, lines: float, quality: int, step := int(value(quality, "step"))) -> int:
	if overrides.has("scale"):
		return maxi(1, int(overrides["scale"]))
	if full_image or bool(value(quality, "full", false)):
		return 1
	if mac:
		# Max on a Mac is the screen's own pixels (the Mac thread's rule: an M4 Pro holds it at 90
		# fps); on a phone Max is x2 (the perf thread's levels, 2026-11-20).
		if quality == EXPERIMENTAL:
			return 1
		return mac_scale(size) + step
	return maxi(1, floori(size.y / lines)) + step


## A choice (AUTO or a level) by name or number for --quality= (-2: not one).
static func parse(text: String) -> int:
	var t := text.to_lower()
	# Max (was Experimental) by name only: a number still stops at Ultra.
	var named := {"auto": AUTO, "low": LOW, "medium": MEDIUM, "med": MEDIUM, "high": HIGH, "ultra": ULTRA,
			"experimental": EXPERIMENTAL, "exp": EXPERIMENTAL, "max": EXPERIMENTAL,
			"blocks": BLOCKS, "potato": BLOCKS}
	if named.has(t):
		return clamp_choice(named[t])
	if t.is_valid_int():
		return clampi(int(t), LOW, ULTRA)
	return -2


## "Auto→High (iPhone12,1)" or "Medium": the choice for the bench card, with the image's `scale`
## (0: left out): "Auto→High ×2 (iPhone12,1)", "Auto→Ultra ×2 (iPhone17,2)", "High ×2".
static func describe(choice: int, level: int, model: String, scale := 0) -> String:
	var tail := " ×%d" % scale if scale > 0 else ""
	if choice == AUTO:
		return "Auto→%s%s (%s)" % [name_of(level), tail, model]
	return (BLOCKS_NAME if choice == BLOCKS else NAMES[clampi(choice, LOW, EXPERIMENTAL)]) + tail


## The share of the crowds and of everyday life (crowds.gd, city_life.gd) that a level draws.
static func people(level: int) -> float:
	return 0.25 if blocks else (0.5 if level == LOW else 1.0)

shader_type spatial;
// Double-sided: a few LoD2 walls are wound inside out, and Godot flips the normal for back faces.
render_mode cull_disabled;
// The tower glass (#1804: the profile tables and everything that reads them) is compiled out on every
// quality level: +0.88 ms of GPU on the Galaxy A56 (High, Rondo Daszyńskiego, day), compiled in even
// with glass_mode 0 (2026-12-23). Removing this define brings it back; check_shader_budget then says so.
#define NO_GLASS_TABLES
// Buildings. Walls carry UV = (metres along the wall, metres above the ground)
// and UV2 = (per-building style seed 0..1, wall top above the ground); roofs
// have UV.x < 0. From those the shader draws each building's own window rhythm,
// shop fronts on the ground floor, a cornice, and curtain walls on glass towers.
// It also opens a dithered hole wherever a building stands between camera and car,
// and (v0.8, reworked in loop 1) turns everything on the camera's side of the car that
// covers the car's surroundings on screen away: a clean hole with a dithered rim (ghost.gdshaderinc).
//
// v0.8 landmarks (landmarks.gd) carry a material code in UV2.x (2 and up; ordinary
// buildings keep their 0..1 style seed there): the Palace of Culture's stone with tall
// windows, plain stone, crenellated attics, gold, clock dials, Stadion Narodowy's
// woven red-and-white skin and roof membrane, Złote Tarasy's glass wave, the Rotunda's
// glass drum, lamps. Its fraction is a parameter (an attic's height in tens of metres).
//
// When the lights come on (night.gdshaderinc): a seeded share of the windows
// glows (warm flats, cool offices, the odd blue TV), whole floors of the glass
// towers, lit shop fronts with neon tubes over some of them, street-lamp light on
// the lower facades, and the Palace of Culture floodlit.
//
// Conditions here are all(bvecN(...)) / any(bvecN(...)), not && / ||: a short-circuit is a branch,
// and Adreno 6xx drivers only link a shader with so many (scripts/gpu_quirks.gd); keep new ones that
// way. tools/check_shader_budget.gd counts the budget.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"
#ifdef HOUSE_WINDOW_PREVIEW
#include "res://shaders/house_windows.gdshaderinc"
#endif

// Plac Zamkowy's Christmas tree switching on: progress 0..1, the foot's height, the tree's height (plac_zamkowy_life.gd); height 0 = no ramp, all lit.
global uniform vec4 tree_light;
// Winter (Settings → Pora roku, weather.gd set_season): 0..1 snow on what faces up.
global uniform float snow_cover;
global uniform float simple_snow;
global uniform float rain;
#ifndef NO_GLASS_TABLES
global uniform int glass_mode;
#endif
uniform float clouds = 0.18;
uniform float fade_radius = 7.5;
// The share of the ghost's pixels that stay in its core: none (F, 2026-12-27). It was 0.19 to keep
// the tower's shape, but 3 pixels of each 4 x 4 read as stripes and dots over the street; the rim is
// a soft dither out to the whole wall. check_camera.gd holds every copy at 0.
uniform float ghost_keep = 0.0;
// --ghost-debug (main.gd): 1 paints the ghost magenta and the other buildings green,
// 2 cuts the ghost fully.
uniform int ghost_debug = 0;
// The Palace of Culture's clock (loop 1, main.gd, once a minute): the hour and minute
// hands' angles in radians, clockwise from twelve, for the time in Warsaw.
uniform vec2 clock_hands = vec2(5.32, 1.05);
uniform float windows = 1.0;
// House types 2b: balcony and window clutter on the ordinary houses (tiers.gd house_clutter; Low 0).
uniform float clutter = 1.0;
// Night build plan B3 / C3: a faint lift of the night sky on walls above the street lamps' wash, so
// a tower with its windows out keeps its outline at 03:00. F picked 1.2 on C3's A/B sheet
// (2026-11-30). It lifts by the night sky's own colour (time_of_day.gd's night), not by sky_colour,
// and fades with daylight, so dusk's much brighter sky does not wash the walls (Fable review).
uniform float sky_lift = 1.2;
// The floodlit landmark: x, z of its centre and a radius (map_builder.gd, from the
// Palace of Culture's outline); only its sandstone walls light up.
uniform vec4 floodlit = vec4(0.0, 0.0, -1.0, 0.0);
// Its event lighting by date (palace_lights.gd, main.gd): 0 the nightly warm gold, 1 one colour,
// 2 colour a on the base and pavilions and b up the tower, 3 a rainbow across the facades
// (drifting `flood_cycle` turns a minute).
uniform int flood_mode = 0;
uniform vec3 flood_a : source_color = vec3(1.0, 0.7, 0.3);
uniform vec3 flood_b : source_color = vec3(1.0, 0.7, 0.3);
uniform float flood_cycle = 0.0;
// How strong a coloured gel is beside the gold lamps (their luminance), and the colour's share on
// stone the lamps barely reach. Both together stay under full strength at the brightest pool.
const float EVENT_GAIN = 1.6;
const float EVENT_FLOOR = 0.1;
varying vec3 world_pos;
varying vec2 style;
// UV2.x unblended (2026-12-08, the castle's street-level shot): it is the same on a triangle's three
// corners (a mode with its parameter, or a building's style seed), but a perspective camera's
// interpolation rounded 5.0 to 4.9999995 on some pixels, so int() read the next mode down: the
// Clock Tower's dials (M_DIAL) speckled as polished steel, the Bazyliszek's lamp gold (M_LAMP) as
// attic stone. The orthographic game camera never showed it. `flat` keeps the value exact.
varying flat float style_x;
// The roofs lane: the plane's world normal (a roof's slope and which way it falls).
varying vec3 world_n;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

// Linear colours of the lit windows.
const vec3 WARM = vec3(1.0, 0.52, 0.2);
const vec3 WARM_PALE = vec3(1.0, 0.72, 0.42);
const vec3 COOL = vec3(0.62, 0.78, 1.0);
// The office ceilings of the towers (night look T1): a paler, greener white than COOL, as in the
// night photos, and the faint city glow left in their unlit glass.
const vec3 TOWER_COOL = vec3(0.78, 0.9, 1.0);
const vec3 TOWER_DARK_GLOW = vec3(0.007, 0.01, 0.02);
const vec3 TV = vec3(0.22, 0.36, 1.0);
// The night clock over its Evening values, the `night_hours` global (night.gdshaderinc;
// time_of_day.gd writes it from night_look.gd NightLook.hours): 1 in the Evening, so a window rule
// `rank < k * lights_on` written for the old always-Evening city becomes
// `rank < k * HOUR_SHARE.? * lights_on` and keeps its look at 19:00-22:00, then empties by the
// hour (x homes, y work, z shops; the work column falls to about a fifth at the weekend and at 03:00).
#define HOUR_SHARE night_hours
// Lit shop fronts: the warm lamp-light level at 1.2 m out from a wall where a ground floor counts
// as a lit shop front (a street lamp alone stays under it: its pool is about 0.3-0.8 at a facade, two overlapping rarely 1.3;
// bake_lights.py SHOP_PEAK puts the spill over it), and how much brighter its windows glow.
const vec2 SHOP_FRONT_ON = vec2(1.3, 1.6);
const vec3 WHITE_FRAME = vec3(0.72, 0.71, 0.67);  // linear: a low house's painted window frames
const vec3 NEON[3] = vec3[3](vec3(1.0, 0.08, 0.5), vec3(0.05, 0.85, 1.0), vec3(0.55, 0.16, 1.0));
// The inner faces of a building the ghost cuts (sRGB, unlit): a step darker than the
// street seen beside them, by day and at night (the look loop).
const vec3 INNER_DAY = vec3(0.3, 0.31, 0.34);
const vec3 INNER_NIGHT = vec3(0.15, 0.15, 0.24);

// A contact wire (map_builder.gd `_wire`) is a strip wide enough to show from above; its UV carries each corner's
// way to the middle. A street lens gets it tilted, so that it has a thickness from the side too, and never thinner than
// THIN_PIXELS (a thinner line is drawn as a row of dashes). It narrows from THIN_NEAR.y metres and is gone at THIN_NEAR.x
// (never a beam over the car, nor a cable cut off in the air where the lens begins to see), and at THIN_FAR.y.
// `pixel`: metres a pixel covers there. `gone`: no shadow, which was a chain of stains on the road.
const vec2 THIN_NEAR = vec2(12.0, 18.0);
const vec2 THIN_FAR = vec2(150.0, 220.0);
const float THIN_PIXELS = 1.3;
vec3 thin_wire(vec3 at, vec2 uv, float away, float pixel, float lens, float gone) {
	vec2 off = (uv + vec2(20.0, 9000.0)) * 0.01;
	float wide = clamp((away - THIN_NEAR.x) / (THIN_NEAR.y - THIN_NEAR.x), 0.0, 1.0) * clamp((THIN_FAR.y - away) / (THIN_FAR.y - THIN_FAR.x), 0.0, 1.0);
	wide *= max(1.0, THIN_PIXELS * pixel / max(length(off), 0.001));
	at.xz -= off * max((1.0 - wide) * lens, gone);
	at.y += 0.5 * sign(off.x + 0.37 * off.y) * length(off) * wide * lens * (1.0 - gone);
	return at;
}

void vertex() {
	if (UV.y < -8000.0) {
		float away = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD);
		VERTEX = thin_wire(VERTEX, UV, away, 2.0 * away / (VIEWPORT_SIZE.y * abs(PROJECTION_MATRIX[1].y)), 1.0 - PROJECTION_MATRIX[3].w, float(IN_SHADOW_PASS));
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	style = UV2;
	style_x = UV2.x;
	// Projected marks and spill sit close to the ground. Give their shared mesh
	// the same camera-space bias as the footway it draws over (ground.gdshader).
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float bias = float(all(bvec2(style_x > 10.135, style_x < 10.20))) * 0.155;
	float lens = 1.0 - PROJECTION_MATRIX[3].w;
	view.z += bias * (1.0 - lens);
	POSITION = PROJECTION_MATRIX * view;
	POSITION.z *= 1.0 + min(0.18 * bias, 0.14 * (1.0 - exp(-5.0 * bias)) / max(CAMERA_POSITION_WORLD.y - world_pos.y, 0.5)) * lens;  // over the footway's own lift (ground.gdshader LENS_LIFT)
}

// Stable floor and run ranks. Taking the lower threshold gives the union
// of 40% whole-floor and 60% run rolls at the shared office probability.
const vec2 OFFICE_FLOOR_RUN = vec2(0.4, 0.6);
const float ROOM_GAIN = 0.52;

vec3 occupied_room(vec2 grid, float seed, float p, float office, float hotel) {
#ifdef BUILDING_LITE
	// The old Adrenos: each window rolls on its own, no runs or pairs.
	vec2 window = floor(grid) + seed * 53.0;
	return vec3(float(hash12(window + 7.7) < p), hash12(window + 3.3), hash12(window + 17.9));
#endif
#ifndef BUILDING_LITE
	float level = floor(grid.y);
	float bay = floor(grid.x);
	vec2 floor_key = vec2(level, seed * 71.0);
	float span = 3.0 + floor(5.0 * hash12(floor_key + 2.0));
	float run = floor((bay + floor(span * hash12(floor_key + 5.1))) / span);
	vec2 run_key = vec2(run, level) + seed * 53.0;
	float office_rank = min(hash12(floor_key + 9.1) / OFFICE_FLOOR_RUN.x,
			hash12(run_key + 11.7) / OFFICE_FLOOR_RUN.y);
	float pair = floor((bay + floor(seed * 2.0)) * 0.5);
	float paired = step(hash12(vec2(pair, level) + seed * 29.0), 0.23);
	float room = mix(pair, mix(bay, pair + 991.0, paired), hotel);
	vec2 room_key = mix(vec2(room, level) + seed * 53.0, run_key, office);
	float rank = mix(hash12(room_key + 7.7), office_rank, office);
	return vec3(float(rank < p), hash12(room_key + 3.3), hash12(room_key + 17.9));
#endif
}

vec3 occupied_colour(float pick, float intensity, float y, float office, float hotel) {
	vec3 home = mix(WARM, WARM_PALE, step(mix(0.48, 0.18, hotel), pick));
	vec3 work = mix(TOWER_COOL, WARM_PALE, step(0.8, pick));
	float ceiling = mix(0.60, 1.0, smoothstep(0.15, 0.95, y));
	return mix(home, work, office) * (ROOM_GAIN * mix(0.78, 1.12, intensity) * ceiling);
}

// Legacy home palette for the ordinary punched facade.
vec3 home_room(float pick, vec2 cell) {
	vec3 tone = mix(mix(WARM, WARM_PALE, step(0.62, pick)), COOL, step(0.76, pick));
	float flick = 0.65 + 0.35 * value_noise(vec2(TIME * 3.1 + cell.x * 7.0, cell.y * 3.0));
	return pick < 0.86 ? tone : TV * flick;
}

// The wall colour and night glow at u along the face and h above its datum.
vec3 facade(vec3 col, float u, float h, float tagged_seed, float top, out vec3 glow) {
	// Negative seed bands carry office, flat, hotel or service. The fractional
	// seed is the same one used for reflections, pane ranks and shade.
	float tag = floor(abs(tagged_seed)) * float(tagged_seed < 0.0);
	float seed = abs(tagged_seed) - tag;
	glow = vec3(0.0);
	bool night = lights_on > 0.001;
	// Curtain wall: mullions, floor bands, and a sky reflection that brightens upwards.
	vec3 sky = srgb_to_linear(sky_colour);
	vec3 deep = srgb_to_linear(vec3(0.18, 0.27, 0.37)) * mix(0.3, 1.0, daylight);
	float refl = clamp(h / max(top, 1.0), 0.0, 1.0) * 0.32 + 0.12 * value_noise(vec2(u * 0.04, h * 0.02) + seed * 17.0);
	col = mix(col * mix(0.35, 0.7, daylight), mix(deep, sky, refl), 0.32);
	float mullion = abs(fract(u / 1.6) - 0.5) * 1.6;
	bool frame = any(bvec2(fract(h / 3.7) < 0.07, mullion > 0.72));
	col *= mix(1.0, 0.7, float(frame));
	if (all(bvec3(night, h > 3.0, tag != 3.0))) {
		float office = float(tag == 0.0);
		float hotel = float(tag == 2.0);
		float share = dot(night_share.xy, vec2(float(any(bvec2(tag == 1.0, tag == 2.0))), office));
		vec2 grid = vec2(u / 1.6, h / 3.7);
		vec3 room = occupied_room(grid, seed, share * lights_on, office, hotel);
		float glass_mask = float(!frame);
		float spill = 0.1 * float(all(bvec2(frame, fract(grid.y) >= 0.07)));
		glow = mix(TOWER_DARK_GLOW * lights_on, occupied_colour(room.y, room.z, fract(grid.y), office, hotel), room.x)
				* (glass_mask + spill);
		col *= mix(1.0, 0.45, room.x * glass_mask);
	}
	return col;
}

// House types (docs/design/house-types.md, PR 2a): an ordinary building's walls carry its
// type in UV2.x in [1, 2) as 1 + (T + 0.96 seed) / 16 (scripts/house_types.gd encode()): T 1..15
// (0: a low house, no shops) is a row of the HOUSE_* tables below (the types of game/data/house_types.json), the seed its
// own variation. Untyped walls keep [0, 1) and are drawn as T_UNTYPED (glass towers, alpha < 0.75: facade()). One flat facade draws every type from
// its row; the Old Town and New Town (T 4, F's photos E01-E04) keep their own drawing.
const int T_OLDTOWN = 4;
const int T_MODERN_OFFICE = 14;
const float T_UNTYPED = 3.0;
// HOUSE_TYPES_BEGIN (written by tools/house_zones.py from FACADE; do not edit by hand)
const vec4 HOUSE_A[16] = vec4[16](vec4(3.6, 3, 2.9, 0), vec4(4.4, 3.7, 2.8, 0.9), vec4(3.8, 3.4, 2.5, 0.6), vec4(3.4, 3.2, 3, 0), vec4(3.6, 3.2, 2.5, 0.8), vec4(6.2, 3.6, 2.6, 1.3), vec4(3, 2.9, 2.6, 0.35), vec4(3, 2.8, 3, 0), vec4(2.8, 2.8, 3.2, 0), vec4(2.8, 2.8, 3.2, 0), vec4(2.8, 2.8, 2.9, 0), vec4(3.8, 3.3, 1.5, 0), vec4(4.2, 3.5, 2.7, 0.3), vec4(3.6, 3, 3.4, 0), vec4(4.5, 3.7, 1.5, 0), vec4(4.5, 4.5, 3.6, 0.5));
const vec4 HOUSE_B[16] = vec4[16](vec4(0.55, 1.15, 0.95, 0.12), vec4(0.55, 2.1, 0.85, 0.18), vec4(0.45, 1.9, 0.8, 0.12), vec4(0.75, 1.5, 0.95, 0), vec4(0.45, 1.6, 0.8, 0.15), vec4(0.55, 1.8, 0.9, 0.2), vec4(0.5, 1.5, 0.9, 0.1), vec4(0.75, 1.45, 0.9, 0), vec4(0.8, 1.4, 0.95, 0), vec4(0.8, 1.4, 0.95, 0), vec4(0.7, 1.4, 0.95, 0), vec4(0.7, 1.7, 0.9, 0), vec4(0.8, 1.6, 0.9, 0.08), vec4(1, 1.9, 0.3, 0), vec4(0.7, 2.65, 0.65, 0), vec4(0.9, 2.6, 1, 0.15));
const vec4 HOUSE_C[16] = vec4[16](vec4(0, 0, 0, 0), vec4(0.75, 0, 0, 0), vec4(0.45, 0, 0, 0), vec4(0.4, 0, 0, 0.15), vec4(0.7, 0, 0, 0), vec4(0.9, 0, 0, 0), vec4(0.1, 0, 0, 0), vec4(0.3, 0, 0, 0.15), vec4(0.05, 0, 1, 0.35), vec4(0.05, 0, 0.1, 0.3), vec4(0.05, 0, 0.5, 0.45), vec4(0.9, 1, 0, 0), vec4(0.9, 0, 0, 0), vec4(0.4, 0, 0, 0.5), vec4(0.65, 1, 0, 0), vec4(0, 0, 0, 0));
const vec4 HOUSE_D[16] = vec4[16](vec4(0.6, 0, 0.34, 0), vec4(1, 0, 0.28, 0), vec4(0, 0, 0.25, 0), vec4(0, 0, -0.34, 0), vec4(0, 0, 0.34, 0), vec4(1, 0, 0.24, 0), vec4(0, 0, -0.2, 1), vec4(0, 0.1, -0.31, 1), vec4(0, 0.35, -0.35, 1), vec4(0, 0, -0.42, 1), vec4(0, 0.2, -0.31, 1), vec4(0, 0, 0.42, 2), vec4(0, 0, 0.42, 2), vec4(0, 0, 0.34, 2), vec4(0, 0, 0.42, 2), vec4(0, 0, 0.2, 1));
const vec4 HOUSE_N[16] = vec4[16](vec4(0, 1, 1, 0), vec4(0, 1, 0, 0.34), vec4(0, 1, 0, 0.31), vec4(0, 1, 0, 0.22), vec4(0, 0.8, 0, 0), vec4(0, 1, 0, 0.33), vec4(0, 1, 0, 0.19), vec4(0, 1, 0, 0.13), vec4(0, 0.9, 0, 0.1), vec4(0, 1, 0, 0.09), vec4(0, 1, 0, 0.11), vec4(1, 1, 0, 0), vec4(1, 1, 0, 0), vec4(0, 1, 0, 0), vec4(1, 1, 0, 0), vec4(1, 0.5, 0, 0));
// HOUSE_TYPES_END

// The shade a lintel throws on the top of a modelled pane (`top` is the pane's own top edge; a home's window, below -99,
// keeps its place up the pane in the fraction of `y`).
float lintel_shade(float top, float y) {
	float under = mix(top - y, 1.5 * (1.5 - fract(y) * 2.0), step(top, -99.0));
	return mix(0.45, 1.0, smoothstep(0.03, 0.42, under));
}

// A ground floor's glass as the street sees it, for the modelled houses: the dark of the room at the bottom with goods in
// the window, the sky at the top, steel posts and a transom. `dye` tells one shop from the
// next: a painted board over the transom, a door, its own depth of glass (one row of flat blue cards by day and white ones by night, 2026-12-31).
// `m` is metres along the wall and up it, `px` metres a pixel. Panes above the shops keep their look.
void shop_glass(inout vec3 pane, inout vec3 glow, vec2 m, float dye, float px, float top) {
	float item = floor(m.x / 0.45);
	float leaf = step(abs(fract(m.x / 5.1) - 0.5 / 3.0), 0.5 / 3.0) * step(0.3, dye);
	float goods = step(m.y, 0.55 + 0.95 * hash12(vec2(item, 3.7 + dye * 91.0))) * step(0.42, hash12(vec2(item, 9.1 + dye * 53.0))) * (1.0 - leaf);
	float bay = abs(fract(m.x / 1.7) - 0.5) - 0.5;
	float bar = max(max(step(abs(m.y - 2.55), 0.04), step(-0.02 - 0.05 * leaf, bay)), leaf * max(step(m.y, 0.75), step(abs(m.y - 1.15), 0.03)));
	bar *= clamp(0.08 / max(px, 0.004) - 0.4, 0.0, 1.0);
	float up = smoothstep(0.5, 2.9, m.y);
	float board = step(2.59, m.y) * step(0.35, fract(dye * 7.7)) * step(top, 3.7);
	float hue = fract(dye * 23.1);
	vec3 paint = mix(mix(vec3(0.03, 0.07, 0.06), vec3(0.15, 0.045, 0.035), step(0.3, hue)), mix(vec3(0.05, 0.07, 0.12), vec3(0.36, 0.33, 0.27), step(0.78, hue)), step(0.5, hue));
	paint *= 1.6;
	// A shop's own pane is dressed whole; a taller one fades into plain glass, so no edge cuts a window in two.
	float street = step(m.y, 8.0) * mix(1.0 - smoothstep(2.6, 3.6, m.y), 1.0, step(top, 4.2));
	pane *= mix(1.0, mix(0.42, 1.12, up) * (0.75 + 0.5 * fract(dye * 3.3)) * (1.0 - 0.45 * goods) * (1.0 - 0.6 * bar), street);
	pane = mix(pane, paint, board * street);
	glow *= mix(1.0, mix(0.22, 0.72, up) * (1.0 - 0.75 * goods) * (1.0 - 0.8 * bar) * (1.0 - 0.85 * board), street);
}

// Where on a shop's glass a point of a tall display window lies: the goods and the bright ceiling stretch with
// the pane up to 7 m, so a two-storey shop isn't a white sheet at night. A hall's taller glass is dressed at its foot only.
vec2 show_window(vec2 m, float top) {
	return vec2(m.x, m.y * mix(1.0, 3.5 / max(top, 3.5), step(top, 7.0)));
}

// A pane's colour by day, and a lit room at night (night build plan B1). The M_PANE fraction `p`
// packs the pane's night (facade_kit.gd pack_pane): a home/work bit, 5 rank bits and 6
// colour bits. Offsets select hotel, retail, lobby or a work pane with 6 rank and 5 colour bits.
vec3 typed_pane(vec3 col, float p, float room_y, out vec3 glow) {
	glow = vec3(0.0);
	float subcode = fract(p * 4096.0);
	p = (floor(p * 4096.0) + 0.5) / 4096.0;
	vec2 cell = vec2(floor(p * 97.0), floor(p * 311.0));
	float pane = hash12(cell + p * 31.0);
	vec3 glass_col = mix(srgb_to_linear(vec3(0.22, 0.27, 0.34)), srgb_to_linear(vec3(0.55, 0.66, 0.77)), pane * pane);
	float work = step(0.5, p);
	float office_run = float(subcode == 0.375);
	float ranks = mix(32.0, 64.0, office_run);
	float r = fract(p * 2.0) * ranks;
	float rank = (floor(r) + 0.5) / ranks;
	float pick = fract(r);
	float share = mix(night_share.x, night_share.y, work);
	share = mix(share, night_share.x, float(subcode == 0.25));
	share = mix(share, night_share.z, float(subcode == 0.75));
	share = mix(share, night_share.z * night_hours.x, float(subcode == 0.125));
	float on = step(0.001, lights_on) * step(rank, share * lights_on);
	// Legacy palette: an office cool white or pale warm, a home warm, pale, cool or a TV
	vec3 home = mix(mix(WARM, WARM_PALE, step(0.62, pick)), COOL, step(0.76, pick));
	home = mix(home, TV * (0.65 + 0.35 * value_noise(vec2(TIME * 3.1 + cell.x * 7.0, cell.y * 3.0))), step(0.86, pick));
	vec3 room_col = mix(home, mix(COOL, WARM_PALE, step(0.7, pick)), work);
	vec3 refined = occupied_colour(pick, hash12(cell + 2.2), room_y, work, float(subcode == 0.25));
	glow = mix(room_col * (1.05 + 0.5 * hash12(cell + 2.2)), refined,
			max(office_run, float(subcode == 0.25))) * on;
	glass_col *= mix(1.0, mix(0.45, 1.0, daylight), step(0.001, lights_on));
	return mix(mix(col * 0.45, glass_col, 0.7), mix(col * 0.5, glass_col, 0.66) * 0.35, on);
}

#ifndef BUILDING_LITE
const vec3 HOME_MEAN = vec3(0.62, 0.57, 0.51);  // lived_in_room's average over its kinds, of the lamp's colour
// The room behind a home's window (facade_kit.gd kit_home_window; the look F chose from the Młotek
// reel, 2026-12-22): on top of typed_pane's day colour and lit or dark state, the lamp's pool, a
// ceiling that catches the most light, furniture dark on the sill, and the flat's curtains, which show
// as pale cloth by day. `q` is the place in the whole window (0..1, y up). `code` is -100 - (kind +
// seed): kind 0 nothing, 1 side curtains, 2 drawn, 3 a half-lowered blind, 4 a TV, 5 a cool lamp;
// the seed is the flat's. `pixels` is the window's width on screen: under about 6 its shapes melt into
// the room's own average, so the light keeps its colour and level from the street to the helicopter.
// Masks only, one return and no calls (the Adreno budget).
vec3 lived_in_room(vec3 pane, vec2 q, float code, float pixels, inout vec3 glow) {
	float kind = floor(-100.0 - code);
	float seed = fract(-100.0 - code);
	vec4 r = fract(seed * vec4(7.13, 13.71, 29.37, 53.93));
	vec3 lit = vec3(step(0.001, glow.r));
	vec2 d = vec2((q.x - mix(0.2, 0.8, r.x)) * 1.7, (q.y - 0.86) * 1.1);
	float near = exp(-dot(d, d) * 3.2);
	float item = floor(q.x * 5.0) + 1.0;
	float shelf = mix(0.06, 0.34, fract(item * 0.618 + r.y)) * step(0.4, fract(item * 0.377 + r.z));
	float room = (0.48 + 0.9 * near) * mix(0.62, 1.12, smoothstep(0.0, 0.95, q.y)) * mix(0.34, 1.0, step(shelf, q.y));
	float sides = step(min(q.x, 1.0 - q.x), mix(0.14, 0.36, r.w));
	float drawn = step(0.05, abs(q.x - mix(0.3, 0.7, r.z)));
	float blind = step(mix(0.65, 0.35, r.w), q.y);
	vec3 is_kind = step(abs(vec3(kind) - vec3(1.0, 2.0, 3.0)), vec3(0.5));
	float cloth = dot(is_kind, vec3(sides, drawn, blind));
	float folds = 0.86 + 0.14 * sin(q.x * 25.0 + seed * 40.0) * (1.0 - is_kind.z);
	float home = 1.0 - step(3.5, kind);
	vec3 lamp = mix(glow, mix(vec3(1.0, 0.54, 0.24), vec3(1.0, 0.76, 0.5), r.y) * 1.35, home);
	vec3 dye = mix(vec3(1.0, 0.86, 0.66), vec3(1.0, 0.72, 0.52), r.z) * (0.55 + 0.4 * near) * folds;
	float shown = smoothstep(3.0, 6.0, pixels);
	glow = lamp * lit * mix(HOME_MEAN, mix(vec3(room), dye, cloth), shown);
	// By day the cloth hangs just behind the glass: pale, a little of the sky still on it.
	vec3 veil = mix(vec3(0.50, 0.44, 0.35), vec3(0.62, 0.60, 0.55), r.y) * folds * mix(0.35, 1.0, daylight);
	return mix(pane, veil, mix(dot(is_kind, vec3(0.5, 0.9, 0.5)), cloth, shown) * 0.72 * (1.0 - lit.r));
}
#endif

// The Old Town and New Town (map_builder.gd _tenement_facades; the seed's upper half marks a
// front on the market square).
vec3 old_town_facade(vec3 col, float u, float h, float seed, float top, out vec3 glow) {
	bool night = lights_on > 0.001;
	// A rebuilt Old Town house: a stone portal with a round head on some axes of the ground
	// floor and shop windows on the rest, a string course, then floors of tall casements in
	// cream surrounds with white glazing bars, a sill under each and a head over it, a
	// cornice under the eaves; on the market square a painted band along every floor line.
	// Written as masks (step / mix, layered bottom to top) with one return: every if, && and
	// ternary counts against the Adreno budget (tools/check_shader_budget.gd).
	float s0 = clamp(seed / 0.96, 0.0, 0.999);
	float sq = step(0.5, s0);                       // 1 on the market square
	float s = fract(s0 * 2.0);
	float g = 3.4 + 0.5 * fract(s * 7.13);      // the ground floor
	float fh = 3.0 + 0.5 * fract(s * 3.31);     // upper floors
	float sp = 2.2 + 0.6 * fract(s * 5.71);     // window axes
	vec3 frame = srgb_to_linear(vec3(0.94, 0.91, 0.84));
	float dx = (fract(u / sp) - 0.5) * sp;          // metres from the window axis
	float ax = abs(dx);
	vec2 unit = vec2(floor(u / sp), s * 77.0);
	vec3 base = mix(col, col * 0.82, step(h, 0.45));   // the plinth
	// The ground floor: a portal (door in a stone surround) or a shop window in a frame.
	float portal = step(hash12(unit + 3.7), 0.28);
	float spring = min(2.3, g - 1.1);
	float edge = mix(ax, length(vec2(dx, h - spring)), step(spring, h));
	float shop = (1.0 - portal) * step(ax, 0.36 * sp) * step(0.55, h) * step(h, g - 0.75);
	float shop_frame = (1.0 - portal) * step(ax, 0.36 * sp + 0.14) * step(0.41, h) * step(h, g - 0.61);
	float lit = float(night) * shop * step(hash12(unit), 0.72 * HOUR_SHARE.z * lights_on);
	vec3 window_col = mix(col * 0.45, srgb_to_linear(vec3(0.2, 0.24, 0.28)), 0.75);
	vec3 ground = mix(base, frame * 0.9, shop_frame);
	ground = mix(ground, window_col * mix(1.0, 0.6, lit), shop);
	ground = mix(ground, srgb_to_linear(vec3(0.83, 0.8, 0.74)), portal * step(edge, 1.0));
	ground = mix(ground, srgb_to_linear(vec3(0.24, 0.17, 0.12)), portal * step(edge, 0.72));
	vec3 shop_glow = mix(vec3(0.9, 0.92, 1.0), WARM_PALE, step(hash12(unit + 5.1), 0.65)) * 1.35;
	// The upper floors: casements with bars, surround, head, sill, and the square's band.
	float y = h - g;
	float wy = fract(y / fh) * fh;                  // metres over this floor's line
	vec2 cell = vec2(floor(u / sp), floor(y / fh));
	float hw = 0.42 + 0.08 * fract(s * 9.1);        // a casement's half width
	float wb = 0.8;                                 // its foot over the floor line
	float wt = wb + 1.45 + 0.2 * fract(s * 4.3);    // its head
	float pane = step(ax, hw) * step(wb, wy) * step(wy, wt);
	float bar = pane * max(step(ax, 0.035), step(abs(wy - (wb + (wt - wb) * 0.64)), 0.035));
	// typed_pane()'s rules written flat (no call, no branch): a pane by day, a lit room at night.
	float pane_pick = hash12(cell + s * 31.0);
	vec3 glass_col = mix(srgb_to_linear(vec3(0.22, 0.27, 0.34)), srgb_to_linear(vec3(0.55, 0.66, 0.77)), pane_pick * pane_pick);
	float room_on = step(hash12(cell * 1.37 + s * 59.0 + 7.7), HOUSE_N[T_OLDTOWN].y * night_share.x * mix(1.0, 0.35 + 1.3 * fract(s * 17.31), smoothstep(0.1, 0.4, night_share.x)) * lights_on) * step(0.001, lights_on);
	glass_col *= mix(1.0, mix(0.45, 1.0, daylight), step(0.001, lights_on));
	vec3 glass = mix(mix(col * 0.45, glass_col, 0.7), mix(col * 0.5, glass_col, 0.66) * 0.35, room_on);
	float room_pick = hash12(cell + s * 13.0);
	vec3 room_col = mix(mix(WARM, WARM_PALE, step(0.62, room_pick)), COOL, step(0.76, room_pick));
	vec3 pane_glow = room_col * (1.05 + 0.5 * hash12(cell + 2.2)) * room_on;
	float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
	vec3 band = col * mix(1.25, 0.8, step(0.3, lum));
	float diamond = step(abs(fract(u / 0.9) - 0.5) + abs(wy / 0.34 - 0.5), 0.28);
	vec3 upper = mix(col, mix(band, mix(band, frame, 0.7), diamond), sq * step(wy, 0.34));
	float sill_x = step(ax, hw + 0.2);
	upper = mix(upper, col * 0.74, sill_x * step(wb - 0.36, wy) * step(wy, wb - 0.25));
	upper = mix(upper, frame * 0.86, sill_x * step(wb - 0.25, wy) * step(wy, wb - 0.13));
	upper = mix(upper, frame, step(ax, hw + 0.13) * step(wb - 0.13, wy) * step(wy, wt));
	upper = mix(upper, frame * 1.02, step(ax, hw + mix(0.18, 0.26, sq)) * step(wt, wy) * step(wy, wt + 0.24));
	upper = mix(upper, glass, pane);
	upper = mix(upper, frame, bar);
	// Stack them: ground floor, string course, upper floors, the cornice and its shadow.
	float is_ground = step(h, g);
	float is_upper = step(g + 0.24, h);
	vec3 c = mix(mix(col * 1.12, upper, is_upper), ground, is_ground);
	float tall = step(6.0, top);
	c = mix(c, col * 0.66, tall * step(top - 0.95, h));
	c = mix(c, col * 1.15, tall * step(top - 0.75, h));
	float under = 1.0 - tall * step(top - 0.95, h);
	glow = (shop_glow * lit * is_ground + pane_glow * pane * (1.0 - bar) * is_upper) * under;
	return c;
}

// An ordinary house of type `t` (a HOUSE_* row): a plinth, a ground floor of shop windows or
// plain axes (rusticated on the pre-war types), a string course, upper floors of punched windows
// or one ribbon of glass, surrounds and sills, panel joints, stacks of loggias, a cornice with its
// shadow or a flat attic band. Written as masks with one return like old_town_facade (every if,
// && and ternary counts against the Adreno budget). Far away, where a window is a pixel or two
// wide, the pattern fades to its average colour (fwidth) so it does not shimmer.
// `slant`: metres the sight line moves along the wall (x) and up it (y) for each metre it goes in. An opening
// is drawn as a real hole of depth `deep`: the pane stands back by slant * deep, and what the eye meets
// before it is the jamb, the soffit or the sill. Masks only, no branches (the Adreno budget).
// Metres of wall per pixel where the near form of a window (hole, casement, clutter) turns into the plain pane.
const vec2 NEAR_PX = vec2(0.13, 0.2);
// Metres between two shop kinds in house_facade's `top_kind`: more than any ordinary wall is high.
const float TOP_STEP = 512.0;

// 0..1 for a door's or a shop's axis, from small numbers only: house_entrances.gd works out the same one, and hash12's
// last bits differ between a phone and the bake by up to 0.01, which put a canopy one axis beside its door.
float axis_pick(float axis, float k) {
	float x = fract(axis * 0.7548777 + k);
	return fract(x * (x + 3.0) * 5.0);
}

// The ground floor's own material: two fifths of it go into the wall's colour, and the whole storey is darker than the
// floors over it, its base darker still (`weight`). By era: warm stone on a tenement, granite or sandstone on the later
// pre-war and MDM houses, concrete on a block, graphite on an office. One colour from pavement to roof read as plastic
// from behind the car (2026-12-31, docs/design/street-rounds.md).
vec3 ground_stone(vec4 pa, vec4 pd, float office, float s, out vec2 weight) {
	float old = step(0.05, pa.w) * (1.0 - step(0.5, pd.w));
	float block = step(0.5, pd.w) * (1.0 - office);
	weight = mix(mix(vec2(0.80, 0.52), vec2(0.76, 0.46), old), vec2(0.80, 0.50), block);
	weight = mix(weight, vec2(0.70, 0.44), office);
	vec3 stone = mix(vec3(0.30, 0.28, 0.25), mix(vec3(0.319, 0.262, 0.191), vec3(0.462, 0.356, 0.231), pd.x * step(1.2, pa.w)), old);
	stone = mix(stone, vec3(0.262, 0.254, 0.231), block);
	return mix(stone, vec3(0.084, 0.102, 0.109), office) * (0.8 + 0.4 * fract(s * 11.7));
}

// Pair repeats the same back wall, display and hours on both panes of a shop. On a street
// where two fitted fronts meet, the wall mesh can carry a different look in its colour alpha.
void ordinary_shop(vec2 m, float g, float sp, float px, float bay, float seed, float shop_kind,
		float sf, float on, vec3 paint, out vec3 pane, out vec3 light) {
#ifdef NO_ROOMS
	pane = paint * 0.4;
	light = vec3(0.5 * on);
#else
	float pair = floor(bay * 0.5);
	float look = mix(mod(pair + floor(seed * 29.0), 7.0), mod(max(shop_kind, 0.0), 7.0), step(0.0, shop_kind));
	float dye = fract(pair * 0.618034 + seed * 19.17);
	float x = clamp(m.x / (0.84 * sp) + 0.5, 0.0, 1.0);
	float y = clamp((m.y - 0.45) / max(g - 1.17, 0.1), 0.0, 1.0);
	float curtain = float(look == 1.0);
	float posters = float(look == 2.0);
	float plants = float(look == 3.0) * (1.0 - mod(bay, 2.0));
	float cafe = float(look == 4.0);
	float frosted = float(look == 5.0);
	float hours = clamp(HOUR_SHARE.z, 0.0, 1.0);
	float closed = step(14.0, shop_kind);
	float shutter = closed;
	float depth = smoothstep(0.04, 0.72, y);
	float shade = mix(0.72, 1.0, depth) * mix(0.78, 1.0, smoothstep(0.02, 0.23, x));
	vec3 cream = vec3(0.61, 0.48, 0.32) * shade;
	float shelf = step(y, 0.23) * step(0.18, fract(x * 3.0)) * step(fract(x * 3.0), 0.86);
	pane = mix(cream, vec3(0.31, 0.15, 0.07), 0.67 * shelf);
	float cloth = curtain * step(x, 0.54 + 0.16 * depth);
	pane = mix(pane, vec3(0.68, 0.61, 0.51) * (0.82 + 0.18 * step(0.25, fract(x * 5.3))), cloth);
	float poster = posters * max(step(y, 0.37), step(abs(x - 0.67), 0.16) * step(y, 0.84));
	pane = mix(pane, mix(vec3(0.11, 0.32, 0.32), vec3(0.62, 0.23, 0.12), step(0.45, x)), poster);
	float leaf = step(abs(x - 0.40) * 1.65 + abs(y - 0.41), 0.36);
	float leaf_tip = step(abs(x - 0.65) * 1.65 + abs(y - 0.49), 0.27);
	float pot = step(abs(x - 0.48), mix(0.16, 0.24, depth)) * step(y, 0.21);
	float foliage = plants * max(leaf, leaf_tip);
	pane = mix(pane, vec3(0.10, 0.28, 0.13), foliage);
	pane = mix(pane, vec3(0.49, 0.18, 0.08), plants * pot);
	// The counter and furniture are silhouettes in front of a darker back wall.
	float counter = step(y, 0.32) * step(0.41, x);
	float counter_top = step(abs(y - 0.32), 0.024) * step(0.41, x);
	float table = step(abs(x - 0.25), 0.15) * step(abs(y - 0.23), 0.021);
	table = max(table, step(abs(x - 0.25), 0.027) * step(y, 0.23));
	vec2 lamp_at = vec2((fract(x * 3.0) - 0.5) * 0.72, y - 0.72);
	float pendants = 1.0 - smoothstep(0.035, 0.058, length(lamp_at));
	float wire = step(abs(lamp_at.x), 0.012) * step(0.72, y);
	vec3 back = mix(vec3(0.10, 0.069, 0.052), vec3(0.24, 0.16, 0.105), depth);
	back = mix(back, vec3(0.20, 0.105, 0.053), counter);
	back = mix(back, vec3(0.46, 0.27, 0.13), counter_top);
	back = mix(back, vec3(0.066, 0.045, 0.034), max(table, wire));
	back = mix(back, vec3(0.78, 0.47, 0.17), pendants);
	pane = mix(pane, back, cafe);
	float frosting = frosted * step(y, 0.55);
	float stripe = max(step(abs(y - 0.524), 0.009), step(abs(y - 0.484), 0.012));
	pane = mix(pane, mix(vec3(0.31, 0.35, 0.35) * shade, vec3(0.46, 0.50, 0.49), stripe), frosting);
	float lap = step(fract(m.y / 0.20), 0.24) * (1.0 - smoothstep(0.08, 0.18, px));
	vec3 steel = mix(vec3(0.19, 0.23, 0.25), paint * 0.84, 0.45);
	// Closed shops keep the same painted shutter through the day and night.
	steel = mix(steel, mix(vec3(0.13, 0.31, 0.32), vec3(0.48, 0.21, 0.12), step(0.45, x)),
			closed * posters * step(y, 0.47)) * (1.0 - 0.35 * lap);
	float timber = cafe * max(step(min(x, 1.0 - x), 0.09), step(abs(y - 0.77), 0.035));
	pane = mix(pane, vec3(0.24, 0.087, 0.028), timber);
	pane = mix(pane, steel, shutter) * mix(1.0, 0.18, lights_on);
	// The build assigns the same shop schedule to all its panes.
	float lit = 1.0 - step(7.0, shop_kind);
	float hue = fract(dye * 7.13);
	float mixed_lamps = 1.0 - max(cafe, max(float(look == 3.0), frosted));
	vec3 tint = mix(vec3(1.0, 0.69, 0.38), vec3(0.90, 0.89, 0.78), mixed_lamps * step(0.63, hue));
	tint = mix(tint, vec3(0.57, 0.78, 0.79), mixed_lamps * step(0.93, hue));
	float silhouettes = max(max(foliage, plants * pot), max(poster * 0.55, cafe * max(table, counter * 0.65)));
	float details = max(silhouettes, max(0.42 * cloth, 0.46 * shelf));
	float ceiling = smoothstep(0.13, 0.92, y);
	float power = mix(0.49, 0.84, ceiling) * (0.94 + 0.03 * sf + 0.03 * hours);
	power *= 1.0 - 0.52 * details - frosting * mix(0.19, 0.04, stripe);
	power = min(0.88, power + cafe * (0.08 * (1.0 - details) + pendants * 0.22));
	light = tint * (on * lit * power);
#endif
}

vec3 house_facade(int t, vec3 col, float u, float h, float seed, float top_kind, float px, float sf, vec2 slant, out vec3 glow) {
	vec4 pa = HOUSE_A[t];
	vec4 pb = HOUSE_B[t];
	vec4 pc = HOUSE_C[t];
	vec4 pd = HOUSE_D[t];
	vec4 pn = HOUSE_N[t];
	float white = pn.z;                            // white window frames
	float s = clamp(seed / 0.96, 0.0, 0.999);
	col = mix(col, srgb_to_linear(vec3(0.82, 0.81, 0.77)), pd.y);
	float g = pa.x + 0.4 * (fract(s * 7.13) - 0.5);        // the ground floor
	float fh = pa.y * (1.0 + 0.08 * (fract(s * 3.31) - 0.5)); // upper floors
	float sp = pa.z * (1.0 + 0.16 * (fract(s * 5.71) - 0.5)); // window axes
	float hw = mix(min(pb.x, sp * 0.45), sp * 0.5, pc.y);  // a window's half width (a ribbon: the bay)
	float wb = pb.z;
	float wt = wb + pb.y;
	float dx = (fract(u / sp) - 0.5) * sp;
	float ax = abs(dx);
	float bay = floor(u / sp);
	float y = h - g;
	float wy = fract(y / fh) * fh;                          // metres over this floor's line
	// A room is one bay, or three on a ribbon office (one office's desks); the ground floor's
	// windows count as the floor under the first (one cell, no seam where a floor line would be).
	float room_x = floor(u / (sp * mix(1.0, 3.0, pc.y)));
	vec2 cell = vec2(room_x, max(floor(y / fh), -1.0));
	// A pane: by day the sky in it, at night a lit room (typed_pane's rules, written flat).
	vec3 glass_dark = srgb_to_linear(vec3(0.22, 0.27, 0.34));
	vec3 glass_light = srgb_to_linear(vec3(0.55, 0.66, 0.77));
	float pane_pick = hash12(cell + s * 31.0);
	vec3 glass_col = mix(glass_dark, glass_light, pane_pick * pane_pick);
	float on = step(0.001, lights_on);
	float room_on = on * step(hash12(cell * 1.37 + s * 59.0 + 7.7), pn.y * mix(night_share.x, night_share.y, pn.x) * mix(1.0, 0.35 + 1.3 * fract(s * 17.31), smoothstep(0.1, 0.4, night_share.x)) * lights_on);
	float dim = mix(1.0, mix(0.45, 1.0, daylight), on);
	glass_col *= dim;
	float office = step(1.5, pd.w);
	vec3 room_col = vec3(0.0);
	vec3 pane_glow = vec3(0.0);
	if (lights_on > 0.001) {
	float room_pick = hash12(cell + s * 13.0);
	room_col = mix(mix(WARM, WARM_PALE, step(0.62, room_pick)), COOL, step(0.76, room_pick));
	room_col = mix(room_col, mix(COOL, WARM_PALE, step(0.7, room_pick)), office);
	// A television in one home room of ten: blue, flickering.
	float tv = (1.0 - office) * step(0.9, room_pick);
	room_col = mix(room_col, TV * (0.65 + 0.35 * value_noise(vec2(TIME * 3.1 + cell.x * 7.0, cell.y * 3.0))), tv);
	pane_glow = room_col * (1.05 + 0.5 * hash12(cell + 2.2)) * room_on;
	if (office > 0.0) {
		vec2 grid = vec2(u / sp, cell.y);
		vec3 occupied = occupied_room(grid, s, night_share.y * lights_on, 1.0, 0.0);
		room_on = occupied.x;
		room_col = occupied_colour(occupied.y, occupied.z, 1.0, 1.0, 0.0);
		pane_glow = room_col * room_on * mix(0.6, 1.0, smoothstep(wb, wt, wy));
	}
	}
	vec3 glass = mix(mix(col * 0.45, glass_col, 0.7), mix(col * 0.5, glass_col, 0.66) * 0.35, room_on);
	// The stairwells: one door in four axes on an old street (measured on Nowy Świat: one in about 10 m), one
	// in six on a post-war block, where the stair's own windows stand over it.
	float postwar = step(0.5, pd.w) * (1.0 - office);
	float home = step(pc.y, 0.5) * step(0.001, pc.x + white + postwar);
	float run_n = mix(4.0, 6.0, postwar);
	float run_i = floor(bay / run_n);
	// Doors and shops are picked with a rounded seed: house_entrances.gd puts their steps and awnings on the same axes.
	float axis_s = (floor(s * 512.0) + 0.5) / 512.0;
	float door_axis = step(abs(bay - run_i * run_n - floor(axis_pick(run_i, axis_s * 53.0) * run_n)), 0.5);
	// The hole: a deep one in a brick tenement, a shallow one in a panel or an office wall.
	float deep = mix(mix(0.26, 0.14, step(0.5, pd.w)), 0.08, max(office, pc.y));
	// Farther off, where a jamb is under a pixel wide, a window is its plain pane: the hole closes and the bars go.
	float near = 1.0 - smoothstep(NEAR_PX.x, NEAR_PX.y, px);
#ifndef NO_DEPTH
	deep *= near;
#else
	deep = 0.0;
#endif
	float bar_w = 0.045;
	vec3 bar_col = mix(mix(WHITE_FRAME, srgb_to_linear(vec3(0.36, 0.25, 0.18)), step(0.72, fract(s * 9.7)) * step(0.5, pa.w)), srgb_to_linear(vec3(0.2, 0.23, 0.26)), office);
	float shop_kind = floor((top_kind + 100.0) / TOP_STEP) - 1.0;
	float top = top_kind - TOP_STEP * (shop_kind + 1.0);
	float tall = step(6.0, top);
	float has_cornice = step(0.01, pa.w);
	vec3 c;
	// A wall works out only the half this pixel is in: the ground floor or the floors over it. Together, for every
	// pixel, they cost the A56 0.4 ms a frame (2026-12-31).
	if (h > g) {
	float window_height = pb.y;
	float surround = pb.w;
#ifdef HOUSE_WINDOW_PREVIEW
	float triple;
	float pair_field;
	float trim;
	float sill_course;
	bool preview = pn.w > 0.0;  // the house types with a window profile of their own
#ifndef NO_DEPTH
	float preview_depth = pn.w * near;
#else
	float preview_depth = 0.0;
#endif
	house_window_profile(preview, cell.y, fh, top - g - max(0.5, pa.w + 0.3), wb, pd.z,
			bay, run_i * run_n, sp, dx, wy, preview_depth, s,
			hw, window_height, surround, deep, triple, pair_field, trim, sill_course);
	wt = wb + window_height;
#endif
	float loggia = step(hash12(vec2(bay, s * 19.0)), pc.w) * (1.0 - postwar * door_axis);
	// A post-war block's stairwell: small panes half a floor up, lit most nights.
	float stair = postwar * door_axis;
	float stair_win = stair * step(ax, 0.32) * step(abs(wy - fh * 0.5), 0.5);
	float stair_lit = on * stair_win * step(hash12(vec2(bay, s * 5.0 + 1.3)), 0.85 * lights_on);
	float win = step(ax, hw) * step(wb, wy) * step(wy, wt) * (1.0 - loggia * step(wy, 0.95)) * (1.0 - stair);
	float mullion = win * pc.y * step(sp * 0.5 - 0.06, ax);
	float reveal = 0.0;
	float bars = 0.0;
	vec3 reveal_col = col;
	if (near * win > 0.0) {
		vec2 in_wall = vec2(dx, wy) - clamp(slant * deep, -0.7 * vec2(hw, 0.5 * window_height), 0.7 * vec2(hw, 0.5 * window_height));
		float opening = win;
		win *= step(abs(in_wall.x), hw) * step(wb, in_wall.y) * step(in_wall.y, wt);
		reveal = opening - win;
		reveal_col = col * mix(mix(0.55, 0.33, step(wt, in_wall.y)), 1.04, step(in_wall.y, wb));
#ifndef NO_FRAMES
		// The casement: a frame round the pane, a bar down the middle, a transom in the tall old ones.
		float edge = min(hw - abs(in_wall.x), min(in_wall.y - wb, wt - in_wall.y));
		float vertical_bar = abs(in_wall.x);
#ifdef HOUSE_WINDOW_PREVIEW
		vertical_bar = mix(vertical_bar, abs(vertical_bar - hw / 3.0), triple);
#endif
		float cross_at = min(vertical_bar, mix(9.0, abs(in_wall.y - mix(wb, wt, 0.68)), step(1.55, window_height)));
		bars = win * near * (1.0 - pc.y) * clamp((bar_w - min(edge - 0.02, cross_at)) / max(px, 0.004) + 0.5, 0.0, 1.0)
				* clamp(1.6 * bar_w / max(px, 0.004), 0.0, 1.0);
#endif
	}
	vec3 upper = col * (1.0 - 0.45 * float(t == T_MODERN_OFFICE));                             // dark office spandrels
	float joint = max(step(wy, 0.05), step(sp * 0.5 - 0.04, ax));
	float panel_joint = joint * pc.z;
#ifdef HOUSE_WINDOW_PREVIEW
	float course = float(preview) * float(t == 5) * step(0.14, wy) * step(wy, 0.34);
	panel_joint = max(panel_joint, course);
#endif
	upper = mix(upper, col * 0.72, panel_joint);                                               // panel joints
	float frame = step(0.01, surround) * step(ax, hw + surround) * step(wb - surround, wy) * step(wy, wt + surround);
	upper = mix(upper, mix(col * 1.07, WHITE_FRAME, white), frame);                                                     // the surround
#ifdef HOUSE_WINDOW_PREVIEW
	// Cream trim on a coloured wall, stone trim on a pale one: each has to read against its own plaster.
	vec3 trim_col = mix(vec3(0.66, 0.61, 0.50), col * 0.64, smoothstep(0.36, 0.44, dot(col, vec3(0.3, 0.6, 0.1))));
	upper = mix(upper, mix(col * 1.07, trim_col, max(0.68 * trim, 0.5 * sill_course)), max(frame, sill_course) * float(preview));
#endif
	// The sill's shadow, and under one window in three the streak that rain leaves below it.
	float below = wb - 0.03 - wy;
	upper = mix(upper, col * 0.62, step(ax, hw + 0.15) * step(0.0, below) * step(below, 0.15));
	float tell = hash12(cell + 9.1);
	float streak = step(tell, 0.34 * (1.0 - office)) * step(0.15, below) * step(abs(ax - hw * 0.86), 0.09);
	upper *= 1.0 - 0.13 * streak * (1.0 - smoothstep(0.2, 0.75, below));
	// Old plaster: darker in the damp of the first floor's foot and under the eaves, a paler patch here and there.
	float old_wall = step(0.05, pa.w) + 0.5 * postwar;
	upper *= 1.0 + old_wall * (0.13 * sin(u * 0.37 + 2.2 * sin(y * 0.23 + s * 40.0)) + 0.04 * sin(u * 1.9 + 3.0 * sin(y * 0.9 + s * 17.0)) - 0.05 + 0.10 * step(hash12(floor(vec2(u / (sp * 2.0) + 0.5, y / fh)) + s * 91.0), 0.16)
			- 0.10 * (1.0 - smoothstep(0.0, 2.2, y)) - 0.20 * smoothstep(top - 2.8, top - pa.w, h) * tall);
	float recess = loggia * step(ax, sp * 0.47) * step(0.95, wy);                              // a loggia over its parapet
	upper = mix(upper, col * 0.5, recess);
#ifdef HOUSE_WINDOW_PREVIEW
	float field_pick = fract(s * 33.1);
	vec3 field_col = mix(vec3(0.80, 0.65, 0.57), mix(vec3(0.62, 0.72, 0.82), vec3(0.66), step(0.7, field_pick)), step(0.4, field_pick));
	field_col = mix(field_col, vec3(0.72), float(t == 3));  // plain grey plaster on an interwar house
	upper *= mix(vec3(1.0), field_col, pair_field * (1.0 - stair) * (1.0 - loggia));
#endif
	upper = mix(upper, reveal_col, reveal);
	// The lintel and one jamb shade the pane.
	float shade = mix(0.38, 1.0, smoothstep(0.02, 0.42, wt - wy)) * mix(0.72, 1.0, smoothstep(0.02, 0.16, hw - ax));
	// Somebody lives there: net curtains at the sides, or a blind part of the way down, each house its own mix.
	float cloth_on = max(step(fract(tell * 7.1), 0.30) * step(hw * (0.35 + 0.3 * tell), ax), step(0.74, fract(tell * 7.1)) * step(wt - wy, window_height * (0.25 + 0.5 * tell))) * (1.0 - office);
	vec3 pane_col = mix(glass, mix(vec3(0.46, 0.43, 0.37), vec3(0.30, 0.29, 0.27), step(0.5, fract(tell * 31.0))) * dim, 0.75 * cloth_on * (1.0 - room_on));
	pane_glow *= mix(0.62, 1.12, clamp((wy - wb) / max(window_height, 0.1), 0.0, 1.0)) * (1.0 - 0.35 * cloth_on);
	upper = mix(upper, pane_col * mix(1.0, 0.8, loggia) * mix(shade, 1.0, room_on), win);
	upper = mix(upper, bar_col * mix(1.0, 0.7, room_on), bars);
	upper = mix(upper, col * 0.6, mullion);
	upper = mix(upper, mix(glass, WARM_PALE * 0.9, step(0.5, stair_lit)), stair_win);
	// Clutter (2b): an air conditioner beside a window, flower boxes on the pre-war sills,
	// laundry and a dish on a loggia.
#ifdef HOUSE_WINDOW_PREVIEW
	if (all(bvec2(!preview, clutter * step(px, 0.3) > 0.0))) {
#else
	if (clutter * step(px, 0.3) > 0.0) {
#endif
	float ac = clutter * step(hash12(cell + 4.4), 0.07) * step(hw + 0.12, dx) * step(dx, hw + 0.72) * step(abs(wy - wb - 0.3), 0.24);
	upper = mix(upper, srgb_to_linear(vec3(0.8, 0.8, 0.78)) * mix(1.0, 0.68, step(length(vec2(dx - hw - 0.36, wy - wb - 0.3)), 0.17)), ac);
	float flowers = clutter * step(0.5, pa.w) * step(hash12(cell + 8.8), 0.18) * win * step(wy, wb + 0.26);
	vec3 bloom = mix(srgb_to_linear(vec3(0.25, 0.42, 0.18)), srgb_to_linear(vec3(0.78, 0.16, 0.14)), step(0.55, fract(dx * 3.1)));
	upper = mix(upper, mix(srgb_to_linear(vec3(0.35, 0.22, 0.15)), bloom, step(wb + 0.11, wy)), flowers);
	// Washing on a line: pieces of their own length, in washed-out colours, each pinned to the cord over it.
	float piece = floor(dx * 2.6);
	float bit = fract(piece * 0.37 + s * 7.0 + cell.y * 0.23);
	float hung = clutter * recess * step(hash12(cell + 6.6), 0.2);
	float wash = hung * step(1.62 - 0.2 - 0.45 * bit, wy) * step(wy, 1.62) * step(0.12, fract(dx * 2.6)) * step(0.25, fract(bit * 5.3));
	vec3 cloth = mix(mix(vec3(0.56, 0.54, 0.48), vec3(0.16, 0.21, 0.30), step(0.5, bit)), vec3(0.34, 0.17, 0.13), step(0.82, bit));
	upper = mix(upper, mix(vec3(0.10), cloth, wash) * dim, max(wash, hung * step(abs(wy - 1.63), 0.014)));
	float dish = clutter * postwar * recess * step(hash12(cell + 2.9), 0.1) * step(length(vec2(dx - sp * 0.25, wy - 1.7)), 0.3);
	upper = mix(upper, srgb_to_linear(vec3(0.85, 0.85, 0.83)), dish);
	}
	// Far away a window is a pixel or two: fade the pattern (and its lit rooms) to their average.
	float detail = 1.0 - smoothstep(1.0 * hw, 3.0 * hw, px);
	float cover = clamp(2.0 * hw * window_height / (sp * fh), 0.0, 0.9);
	vec3 far_glass = mix(col * 0.45, mix(glass_dark, glass_light, 0.33) * dim, 0.7);
	upper = mix(mix(col, far_glass, cover * 0.8), upper, detail);
	c = mix(col * 1.12, upper, step(g + 0.3 * pd.x, h));  // the string course under the upper floors
	vec3 up_glow = mix(room_col * room_on * cover, pane_glow * win * (1.0 - mullion) + WARM_PALE * 0.8 * stair_lit, detail);
	up_glow += room_col * room_on * (0.14 * reveal - 0.85 * bars * pane_glow / max(room_col * 1.3, vec3(0.01))) * detail;
	glow = max(up_glow, vec3(0.0)) * step(g + 0.3 * pd.x, h);
	} else {
	// The ground floor: shop windows under a fascia on some axes, a stairwell's door or a window on the rest.
	// No carriage gates here: the shader can't tell where a wall ends, and half an arch at a corner shows.
	vec2 weight;
	vec3 stone = ground_stone(pa, pd, office, s, weight);
	vec3 wall = col;
	weight = mix(vec2(1.0, 0.8), weight, step(0.5, float(t)));                                // a low house keeps its one wall
	col = mix(col, stone, 0.4 * step(0.5, float(t))) * weight.x;
	// Houses with shops carry one band for the names over the whole front.
	float trade = step(0.3, pc.x);
	vec3 band_col = mix(stone * 0.72, col * 0.82, step(0.6, fract(s * 23.3)));
	vec3 window_col = mix(col * 0.45, srgb_to_linear(vec3(0.2, 0.24, 0.28)), 0.75);
	vec3 ground = mix(col, col * 0.84, pd.x * step(fract(h / 0.42), 0.12));                    // rustication
	ground = mix(ground, col * weight.y / weight.x, step(h, 0.45));                           // the plinth
	ground = mix(ground, band_col, trade * step(g - 0.65, h) * step(h, g - 0.18));            // the band for the names
	ground *= mix(0.62, 1.0, smoothstep(0.0, 0.3, g - h));                                    // the string course's shadow
	float close_pane = mix(0.65, 1.0, smoothstep(0.03, 0.2, px));
	float door_bay = home * door_axis;
	if (door_bay > 0.5) {
#ifndef NO_DOORS
		// The stairwell door: a pale surround, a leaf set well back, a light over it.
		float door_w = mix(0.62, 0.75, step(0.5, pa.w));
		float door_t = mix(2.35, 2.75, step(0.5, pa.w));
		float portal = step(ax, door_w + 0.24) * step(h, door_t + 0.26);
		float door = step(ax, door_w) * step(h, door_t);
		vec2 in_door = vec2(dx, h) - clamp(slant * (0.4 * near), vec2(-0.55), vec2(0.55));
		float door_leaf = door * step(abs(in_door.x), door_w) * step(in_door.y, door_t);
		float fanlight = door_leaf * step(2.08, in_door.y);
		float door_glass = door_leaf * step(abs(abs(in_door.x) - door_w * 0.5), door_w * 0.24) * step(0.95, in_door.y) * step(in_door.y, 1.85);
		vec3 door_col = mix(mix(srgb_to_linear(vec3(0.3, 0.18, 0.12)), srgb_to_linear(vec3(0.14, 0.27, 0.22)), step(0.4, fract(s * 6.3))),
				srgb_to_linear(vec3(0.24, 0.27, 0.3)), step(0.5, pd.w));
		door_col *= 1.0 - 0.45 * step(abs(in_door.x), 0.025);
		ground = mix(ground, mix(col * 1.16, WHITE_FRAME, white), portal);
		ground = mix(ground, col * mix(0.62, 0.36, step(door_t, in_door.y)), door);
		ground = mix(ground, door_col * mix(0.5, 1.0, max(daylight, 0.3)), door_leaf);
		ground = mix(ground, window_col, max(fanlight, door_glass));
		glow = WARM_PALE * on * (0.95 * max(fanlight, door_glass) + 0.16 * (door - door_leaf) + 0.1 * portal * (1.0 - door));
#else
		ground = mix(ground, col * 0.42, step(ax, 0.45) * step(h, 2.2));
#endif
	} else if (axis_pick(bay, axis_s * 77.0) <= pc.x) {
		close_pane = 1.0; // Shops already cap their lights and use the common distance fade below.
#ifndef NO_SHOPS
		// A shop's own door fills one side of every other bay, down to the pavement.
		float leaf_side = step(1.0, mod(bay, 2.0));
		float leaf = leaf_side * step(-0.42 * sp, dx) * step(dx, -0.42 * sp + 0.95) * step(-0.6, h) * step(h, g - 0.72);
		float shop_open = max(step(ax, 0.42 * sp) * step(0.45, h) * step(h, g - 0.72), leaf);
		float dye = hash12(vec2(floor(bay * 0.5), s * 77.0) + 11.3);  // two bays are one shop
		vec3 paint = mix(mix(srgb_to_linear(vec3(0.17, 0.27, 0.25)), srgb_to_linear(vec3(0.52, 0.20, 0.17)), step(0.36, dye)),
				mix(srgb_to_linear(vec3(0.44, 0.32, 0.21)), srgb_to_linear(vec3(0.22, 0.28, 0.37)), step(0.66, dye)), step(0.5, dye));
		paint = mix(paint, srgb_to_linear(vec3(0.84, 0.80, 0.71)), step(0.8, dye));
		paint = mix(paint, vec3(dot(paint, vec3(0.3, 0.6, 0.1))), 0.08);
		float front = step(ax, 0.46 * sp);
		ground = mix(ground, paint, front * step(0.45, h) * step(h, g - 0.65));
		if (shop_open > 0.5) {
			vec2 in_shop = vec2(dx, h) - clamp(slant * (mix(0.22, 0.5, leaf) * near), vec2(-0.6), vec2(0.6));
			float shop_l = mix(-0.42 * sp + 0.95 * leaf_side, -0.42 * sp, leaf);
			float shop_r = mix(0.42 * sp, -0.42 * sp + 0.95, leaf);
			float shop_b = mix(0.45, -0.6, leaf);
			float shop_pane = step(shop_l, in_shop.x) * step(in_shop.x, shop_r) * step(shop_b, in_shop.y) * step(in_shop.y, g - 0.72);
			float shop_edge = min(min(in_shop.x - shop_l, shop_r - in_shop.x), min(in_shop.y - shop_b, g - 0.72 - in_shop.y));
			shop_edge = min(shop_edge, mix(abs(in_shop.y - (g - 1.3)), abs(in_shop.y - 2.15), leaf));
			float shop_bars = shop_pane * clamp((0.05 - shop_edge) / max(px, 0.004) + 0.5, 0.0, 1.0) * clamp(0.1 / max(px, 0.004), 0.0, 1.0);
			vec3 shop_day;
			vec3 shop_light;
			ordinary_shop(in_shop, g, sp, px, bay, axis_s, shop_kind, sf, on, paint, shop_day, shop_light);
			ground = mix(paint * 0.4, shop_day, shop_pane);
			vec3 timber = mix(paint * 1.6, WHITE_FRAME * 0.8, 0.3);
			ground = mix(ground, timber, shop_bars);
			glow = shop_light * shop_pane * (1.0 - 0.8 * shop_bars);
		}
#else
		float shop_win = step(ax, 0.38 * sp) * step(0.4, h) * step(h, g - 0.7);
		vec3 shop_day;
		vec3 shop_light;
		ordinary_shop(vec2(dx, h), g, sp, px, bay, axis_s, shop_kind, sf, on, band_col, shop_day, shop_light);
		ground = mix(ground, shop_day, shop_win);
		glow = shop_light * shop_win;
#endif
	} else {
		float gb = max(wb, 0.9);
		float gt = min(wt, g - 0.4);
		float gopen = step(ax, hw) * step(gb, h) * step(h, gt);
		vec2 in_g = vec2(dx, h) - clamp(slant * deep, vec2(-0.7 * hw), vec2(0.7 * hw));
		float gwin = gopen * step(abs(in_g.x), hw) * step(gb, in_g.y) * step(in_g.y, gt);
		float gbar = 0.0;
#ifndef NO_FRAMES
		float gedge = min(min(hw - abs(in_g.x), min(in_g.y - gb, gt - in_g.y)) - 0.02, abs(in_g.x));
		gbar = gwin * clamp((bar_w - gedge) / max(px, 0.004) + 0.5, 0.0, 1.0) * clamp(1.6 * bar_w / max(px, 0.004), 0.0, 1.0);
#endif
		float gframe = step(0.01, pb.w + white) * step(ax, hw + 0.12) * step(gb - 0.12, h) * step(h, gt + 0.12);
		ground = mix(ground, mix(col * 1.07, WHITE_FRAME, white), gframe);
		ground = mix(ground, col * mix(mix(0.55, 0.33, step(gt, in_g.y)), 1.04, step(in_g.y, gb)), gopen);
		ground = mix(ground, glass * mix(mix(0.5, 1.0, smoothstep(0.02, 0.3, gt - h)), 1.0, room_on), gwin);
		ground = mix(ground, bar_col, gbar);
		glow = pane_glow * (gwin * (1.0 - gbar));
	}
	c = ground;
	col = wall;
	glow *= close_pane;
	}
	// The cornice and its shadow, or a flat attic band; nothing glows under them.
	c = mix(c, col * 0.52, tall * has_cornice * step(top - pa.w - 0.3, h));
	c = mix(c, col * 1.08, tall * has_cornice * step(top - pa.w, h));
	c = mix(c, col * 0.93, tall * (1.0 - has_cornice) * step(top - 0.5, h));
	glow *= (1.0 - tall * step(top - mix(0.5, pa.w + 0.3, has_cornice), h)) * mix(0.6, 1.0, smoothstep(0.03, 0.12, px));
	return c;
}

// Landmark materials (landmarks.gd). Codes match landmarks.gd's M_* constants.
const int M_MONUMENT = 2;
const int M_STONE = 3;
const int M_GOLD = 4;
const int M_DIAL = 5;
const int M_WEAVE = 6;
const int M_GLASS_ROOF = 7;
const int M_PAVILION = 8;
const int M_ATTIC = 9;
const int M_LAMP = 10;
const int M_MEMBRANE = 11;
const int M_GLASS = 12;
const int M_SKIN = 13;
const int M_GOTHIC = 14;
const int M_PANE = 15;
const int M_ICE = 16;
// One number of a row by compares: reading a vector at an index worked out per pixel (SPIR-V's
// OpVectorExtractDynamic) is what some phone drivers don't link.
#define PICK4(row, at) ((row).x * int((at) == 0) + (row).y * int((at) == 1) + (row).z * int((at) == 2) + (row).w * int((at) == 3))
const int M_SHOP_SIGN = 17;

// Reserved bridge profiles. check_deck_surface syncs them with landmarks/river.gd.
const float SWIETO_PYLON_PARAM = 0.375;
const float SWIETO_STAY_PARAM = 0.75;

// The towers' own skins (landmarks.gd TOWERS, the landmarks loop): M_SKIN's fraction picks the
// pattern (style / 16), the vertex colour is the glass. Each reads as its tower from the
// street and the air: Złota 44's white banded cladding, Warsaw Spire's diamonds, Q22's silver
// floor bands, Rondo 1's fins, the hotel's white grid, Cosmopolitan's balcony slabs, dark
// glass, gold glass, and an open frame (Rondo 1's crown: the panes are cut away).
const int S_SAIL = 0;
// 1 was the diamond grid (removed 2026-11-13); Warsaw UNIT's Dragon Skin took it (2026-11-19).
const int S_SCALES = 1;
const int S_BANDS = 2;
const int S_FINS = 3;
const int S_GRID = 4;
const int S_RIBBON = 5;
const int S_DARK = 6;
const int S_GOLD = 7;
const int S_FRAME = 8;
const int S_TILE = 9;
const int S_EASTWALL = 10;
const int S_PUNCHED = 11;
const int S_SLAB = 12;
const int S_ESTATE = 14;
const int S_MIRROR = 13;
const int S_KEYS = 15;

// GLASS_PROFILES_BEGIN (generated by tools/glass_profiles.py)
const int GLASS_PROFILE_COUNT = 64;
const int GLASS_FAMILY_NAVY = 1;
const int GLASS_USE_FLAT = 1;
const int GLASS_USE_OFFICE = 2;
const int GLASS_USE_RETAIL = 3;
const int GLASS_USE_SERVICE = 4;
const int GLASS_USE_HOTEL = 5;
const int GLASS_USE_LOBBY = 6;
const int GLASS_USE_MIXED = 7;
const int GLASS_LIM_OFFICES = 36;
const int GLASS_LIM_HOTEL = 37;
#ifndef NO_GLASS_TABLES
const vec4 GLASS_MODULE[64] = vec4[64](
	vec4(1.0, 1.0, 0.0, 0.0), // 0 LEGACY
	vec4(1.6, 3.3, 10.0, 0.16), // 1 HILTON
	vec4(3.0, 3.5, 5.0, 0.16), // 2 PLATINUM_A_RECESS
	vec4(3.0, 3.5, 5.0, 0.16), // 3 PLATINUM_B_RECESS
	vec4(1.5, 3.3, 7.0, 0.0), // 4 JM_OFFICES
	vec4(1.5, 3.3, 7.0, 0.0), // 5 JM_HOTEL
	vec4(1.5, 4.0, 0.0, 0.18), // 6 HUB_B
	vec4(1.5, 4.0, 0.0, 0.18), // 7 HUB_C
	vec4(1.5, 4.0, 0.0, 0.18), // 8 SKYLINER
	vec4(1.5, 4.05, 27.0, 0.18), // 9 UNIT
	vec4(3.0, 3.9, 0.0, 0.18), // 10 GPY
	vec4(1.5, 4.2, 0.0, 0.18), // 11 MENNICA
	vec4(1.5, 3.9, 0.0, 0.18), // 12 STUDIO_A
	vec4(1.5, 3.9, 0.0, 0.18), // 13 STUDIO_B
	vec4(1.5, 4.0, 0.0, 0.18), // 14 BRIDGE
	vec4(1.5, 3.85, 0.0, 0.18), // 15 V_TOWER_SHAFT
	vec4(1.6, 3.8, 0.0, 0.16), // 16 PRIME_UPPER_SHAFT
	vec4(1.6, 4.0, 0.0, 0.16), // 17 T22_AFI
	vec4(1.6, 4.0, 0.0, 0.16), // 18 T22_PODIUM
	vec4(3.0, 3.2, 0.0, 0.18), // 19 WTT_DRUM
	vec4(1.5, 3.9, 10.0, 0.18), // 20 SPIRE_SHAFT
	vec4(1.5, 3.9, 0.0, 0.18), // 21 SPIRE_WING_B
	vec4(1.5, 3.9, 0.0, 0.18), // 22 SPIRE_WING_C
	vec4(1.6, 3.8, 0.0, 0.16), // 23 ATLAS
	vec4(1.5, 4.0, 0.0, 0.18), // 24 CENTRAL_TOWER
	vec4(1.5, 3.2, 0.0, 0.16), // 25 OXFORD
	vec4(1.5, 4.15, 0.0, 0.18), // 26 SKYSAWA
	vec4(3.0, 3.55, 0.0, 0.18), // 27 PZU
	vec4(3.0, 3.2, 17.5, 0.3), // 28 COSMOPOLITAN_SHAFT
	vec4(2.5, 4.4, 0.0, 0.18), // 29 COSMOPOLITAN_SHOPS
	vec4(1.5, 3.9, 0.0, 0.16), // 30 RONDO_1
	vec4(1.6, 3.8, 16.5, 0.16), // 31 PLATER49
	vec4(1.6, 3.45, 0.0, 0.16), // 32 WIDOK
	vec4(1.5, 3.7, 0.4, 0.18), // 33 Q22
	vec4(3.0, 3.6, 0.0, 0.18), // 34 WCF_TEAL_SLAB
	vec4(1.6, 3.35, 0.0, 0.18), // 35 WCF_PODIUM
	vec4(1.35, 3.25, 21.25, 0.18), // 36 LIM_OFFICES
	vec4(1.35, 3.25, 21.25, 0.18), // 37 LIM_HOTEL
	vec4(1.5333333333333332, 4.15, 12.0, 0.0), // 38 VARSO_SHAFT
	vec4(3.3, 3.9, 0.0, 0.16), // 39 VARSO_I_WING
	vec4(3.3, 3.9, 0.0, 0.16), // 40 VARSO_II_WING
	vec4(1.5, 4.0, 0.0, 0.18), // 41 VARSO_I_OFFICES
	vec4(1.5, 4.0, 0.0, 0.18), // 42 VARSO_I_HOTEL
	vec4(1.5, 4.0, 0.0, 0.18), // 43 VARSO_II_OFFICES
	vec4(3.0, 3.9, 0.0, 0.16), // 44 SPEKTRUM_DRUM
	vec4(1.6, 3.9, 0.0, 0.18), // 45 SPEKTRUM_SLABS
	vec4(1.6, 3.9, 0.0, 0.0), // 46 SPEKTRUM_FIN
	vec4(1.5, 3.25, 0.0, 0.16), // 47 SKYLIGHT_BELT
	vec4(1.6, 3.8, 0.0, 0.08), // 48 BLEKITNY_SHAFT
	vec4(1.6, 3.3, 0.0, 0.08), // 49 BLEKITNY_WINGS
	vec4(1.45, 2.79, 0.0, 0.18), // 50 INTRACO
	vec4(1.5, 3.49, 0.0, 0.16), // 51 NORTH_GATE_SHAFT
	vec4(1.5, 3.63, 0.0, 0.16), // 52 NORTH_GATE_WING
	vec4(1.25, 3.91, 0.0, 0.18), // 53 FOREST_SHAFT
	vec4(1.5, 3.83, 4.0, 0.18), // 54 FOREST_WINGS
	vec4(1.5, 3.7, 0.0, 0.18), // 55 CENTRAL_POINT
	vec4(1.5, 3.8, 0.0, 0.18), // 56 GBC_TOWER
	vec4(1.8, 3.7, 6.7, 0.16), // 57 CEDET_UPPER
	vec4(1.2, 3.6, 0.0, 0.18), // 58 NORBLIN_PLATER
	vec4(1.2, 3.6, 0.0, 0.18), // 59 NORBLIN_GALWAN
	vec4(1.35, 3.7, 0.0, 0.16), // 60 CENTRUM_MARSZALKOWSKA
	vec4(1.5, 3.26, 0.0, 0.18), // 61 HORTUS_OFFICES
	vec4(1.6, 3.8, 0.0, 0.16), // 62 POWSTANCOW_BLUE
	vec4(1.4, 3.575, 0.0, 0.18) // 63 ELEKTROWNIA_OFFICES
);
const vec2 GLASS_FRAME[64] = vec2[64](
	vec2(0.0, 0.0), // 0 LEGACY
	vec2(0.16, 0.0), // 1 HILTON
	vec2(0.16, 0.0), // 2 PLATINUM_A_RECESS
	vec2(0.16, 0.0), // 3 PLATINUM_B_RECESS
	vec2(0.075, 0.0), // 4 JM_OFFICES
	vec2(0.075, 0.0), // 5 JM_HOTEL
	vec2(0.075, 0.1), // 6 HUB_B
	vec2(0.075, 0.1), // 7 HUB_C
	vec2(0.075, 0.1), // 8 SKYLINER
	vec2(0.075, 0.1), // 9 UNIT
	vec2(0.075, 0.1), // 10 GPY
	vec2(0.075, 0.1), // 11 MENNICA
	vec2(0.1, 0.1), // 12 STUDIO_A
	vec2(0.1, 0.1), // 13 STUDIO_B
	vec2(0.075, 0.1), // 14 BRIDGE
	vec2(0.075, 0.1), // 15 V_TOWER_SHAFT
	vec2(0.16, 0.1), // 16 PRIME_UPPER_SHAFT
	vec2(0.16, 0.1), // 17 T22_AFI
	vec2(0.16, 0.1), // 18 T22_PODIUM
	vec2(0.1, 0.1), // 19 WTT_DRUM
	vec2(0.075, 0.1), // 20 SPIRE_SHAFT
	vec2(0.075, 0.1), // 21 SPIRE_WING_B
	vec2(0.075, 0.1), // 22 SPIRE_WING_C
	vec2(0.16, 0.1), // 23 ATLAS
	vec2(0.075, 0.1), // 24 CENTRAL_TOWER
	vec2(0.16, 0.1), // 25 OXFORD
	vec2(0.1, 0.1), // 26 SKYSAWA
	vec2(0.1, 0.1), // 27 PZU
	vec2(0.0, 0.1), // 28 COSMOPOLITAN_SHAFT
	vec2(0.1, 0.1), // 29 COSMOPOLITAN_SHOPS
	vec2(0.16, 0.1), // 30 RONDO_1
	vec2(0.16, 0.1), // 31 PLATER49
	vec2(0.16, 0.1), // 32 WIDOK
	vec2(0.1, 0.1), // 33 Q22
	vec2(0.1, 0.1), // 34 WCF_TEAL_SLAB
	vec2(0.1, 0.1), // 35 WCF_PODIUM
	vec2(0.1, 0.1), // 36 LIM_OFFICES
	vec2(0.1, 0.1), // 37 LIM_HOTEL
	vec2(0.0, 0.0), // 38 VARSO_SHAFT
	vec2(0.16, 0.1), // 39 VARSO_I_WING
	vec2(0.16, 0.1), // 40 VARSO_II_WING
	vec2(0.075, 0.1), // 41 VARSO_I_OFFICES
	vec2(0.075, 0.1), // 42 VARSO_I_HOTEL
	vec2(0.075, 0.1), // 43 VARSO_II_OFFICES
	vec2(0.16, 0.1), // 44 SPEKTRUM_DRUM
	vec2(0.075, 0.1), // 45 SPEKTRUM_SLABS
	vec2(0.0, 0.0), // 46 SPEKTRUM_FIN
	vec2(0.16, 0.1), // 47 SKYLIGHT_BELT
	vec2(0.08, 0.08), // 48 BLEKITNY_SHAFT
	vec2(0.08, 0.08), // 49 BLEKITNY_WINGS
	vec2(0.1, 0.1), // 50 INTRACO
	vec2(0.16, 0.1), // 51 NORTH_GATE_SHAFT
	vec2(0.16, 0.1), // 52 NORTH_GATE_WING
	vec2(0.1, 0.1), // 53 FOREST_SHAFT
	vec2(0.0, 0.1), // 54 FOREST_WINGS
	vec2(0.1, 0.1), // 55 CENTRAL_POINT
	vec2(0.1, 0.1), // 56 GBC_TOWER
	vec2(0.16, 0.0), // 57 CEDET_UPPER
	vec2(0.1, 0.1), // 58 NORBLIN_PLATER
	vec2(0.1, 0.1), // 59 NORBLIN_GALWAN
	vec2(0.16, 0.1), // 60 CENTRUM_MARSZALKOWSKA
	vec2(0.1, 0.1), // 61 HORTUS_OFFICES
	vec2(0.16, 0.1), // 62 POWSTANCOW_BLUE
	vec2(0.1, 0.1) // 63 ELEKTROWNIA_OFFICES
);
const int GLASS_USE[64] = int[64](
	0, // 0 LEGACY
	5, // 1 HILTON
	1, // 2 PLATINUM_A_RECESS
	1, // 3 PLATINUM_B_RECESS
	2, // 4 JM_OFFICES
	5, // 5 JM_HOTEL
	2, // 6 HUB_B
	2, // 7 HUB_C
	2, // 8 SKYLINER
	2, // 9 UNIT
	2, // 10 GPY
	2, // 11 MENNICA
	2, // 12 STUDIO_A
	2, // 13 STUDIO_B
	2, // 14 BRIDGE
	2, // 15 V_TOWER_SHAFT
	2, // 16 PRIME_UPPER_SHAFT
	2, // 17 T22_AFI
	2, // 18 T22_PODIUM
	2, // 19 WTT_DRUM
	2, // 20 SPIRE_SHAFT
	2, // 21 SPIRE_WING_B
	2, // 22 SPIRE_WING_C
	2, // 23 ATLAS
	2, // 24 CENTRAL_TOWER
	2, // 25 OXFORD
	2, // 26 SKYSAWA
	2, // 27 PZU
	1, // 28 COSMOPOLITAN_SHAFT
	3, // 29 COSMOPOLITAN_SHOPS
	2, // 30 RONDO_1
	5, // 31 PLATER49
	2, // 32 WIDOK
	2, // 33 Q22
	2, // 34 WCF_TEAL_SLAB
	2, // 35 WCF_PODIUM
	2, // 36 LIM_OFFICES
	5, // 37 LIM_HOTEL
	2, // 38 VARSO_SHAFT
	2, // 39 VARSO_I_WING
	2, // 40 VARSO_II_WING
	2, // 41 VARSO_I_OFFICES
	5, // 42 VARSO_I_HOTEL
	2, // 43 VARSO_II_OFFICES
	2, // 44 SPEKTRUM_DRUM
	2, // 45 SPEKTRUM_SLABS
	4, // 46 SPEKTRUM_FIN
	2, // 47 SKYLIGHT_BELT
	2, // 48 BLEKITNY_SHAFT
	2, // 49 BLEKITNY_WINGS
	2, // 50 INTRACO
	2, // 51 NORTH_GATE_SHAFT
	2, // 52 NORTH_GATE_WING
	2, // 53 FOREST_SHAFT
	2, // 54 FOREST_WINGS
	2, // 55 CENTRAL_POINT
	2, // 56 GBC_TOWER
	2, // 57 CEDET_UPPER
	2, // 58 NORBLIN_PLATER
	2, // 59 NORBLIN_GALWAN
	2, // 60 CENTRUM_MARSZALKOWSKA
	2, // 61 HORTUS_OFFICES
	2, // 62 POWSTANCOW_BLUE
	2 // 63 ELEKTROWNIA_OFFICES
);
const int GLASS_FAMILY[64] = int[64](
	0, // 0 LEGACY
	3, // 1 HILTON
	3, // 2 PLATINUM_A_RECESS
	3, // 3 PLATINUM_B_RECESS
	1, // 4 JM_OFFICES
	1, // 5 JM_HOTEL
	1, // 6 HUB_B
	1, // 7 HUB_C
	1, // 8 SKYLINER
	1, // 9 UNIT
	1, // 10 GPY
	1, // 11 MENNICA
	2, // 12 STUDIO_A
	2, // 13 STUDIO_B
	1, // 14 BRIDGE
	1, // 15 V_TOWER_SHAFT
	3, // 16 PRIME_UPPER_SHAFT
	3, // 17 T22_AFI
	3, // 18 T22_PODIUM
	2, // 19 WTT_DRUM
	1, // 20 SPIRE_SHAFT
	1, // 21 SPIRE_WING_B
	1, // 22 SPIRE_WING_C
	3, // 23 ATLAS
	1, // 24 CENTRAL_TOWER
	3, // 25 OXFORD
	2, // 26 SKYSAWA
	2, // 27 PZU
	1, // 28 COSMOPOLITAN_SHAFT
	2, // 29 COSMOPOLITAN_SHOPS
	3, // 30 RONDO_1
	3, // 31 PLATER49
	3, // 32 WIDOK
	2, // 33 Q22
	2, // 34 WCF_TEAL_SLAB
	2, // 35 WCF_PODIUM
	2, // 36 LIM_OFFICES
	2, // 37 LIM_HOTEL
	1, // 38 VARSO_SHAFT
	3, // 39 VARSO_I_WING
	3, // 40 VARSO_II_WING
	1, // 41 VARSO_I_OFFICES
	1, // 42 VARSO_I_HOTEL
	1, // 43 VARSO_II_OFFICES
	3, // 44 SPEKTRUM_DRUM
	1, // 45 SPEKTRUM_SLABS
	2, // 46 SPEKTRUM_FIN
	3, // 47 SKYLIGHT_BELT
	4, // 48 BLEKITNY_SHAFT
	4, // 49 BLEKITNY_WINGS
	2, // 50 INTRACO
	3, // 51 NORTH_GATE_SHAFT
	3, // 52 NORTH_GATE_WING
	2, // 53 FOREST_SHAFT
	2, // 54 FOREST_WINGS
	2, // 55 CENTRAL_POINT
	2, // 56 GBC_TOWER
	3, // 57 CEDET_UPPER
	2, // 58 NORBLIN_PLATER
	2, // 59 NORBLIN_GALWAN
	3, // 60 CENTRUM_MARSZALKOWSKA
	2, // 61 HORTUS_OFFICES
	3, // 62 POWSTANCOW_BLUE
	2 // 63 ELEKTROWNIA_OFFICES
);
const vec4 GLASS_SITE[64] = vec4[64](
	vec4(0.0, 0.0, 65.0, 0.0), // 0 LEGACY
	vec4(-2570.0, 73.0, 65.0, 1001.0), // 1 HILTON
	vec4(-2516.0, 80.0, 65.0, 1002.0), // 2 PLATINUM_A_RECESS
	vec4(-2465.0, 68.0, 65.0, 1003.0), // 3 PLATINUM_B_RECESS
	vec4(-2298.0, -23.0, 65.0, 1004.0), // 4 JM_OFFICES
	vec4(-2298.0, -23.0, 65.0, 1005.0), // 5 JM_HOTEL
	vec4(-2677.0, 576.0, 65.0, 1006.0), // 6 HUB_B
	vec4(-2677.0, 633.0, 65.0, 1007.0), // 7 HUB_C
	vec4(-2756.0, 511.0, 65.0, 1008.0), // 8 SKYLINER
	vec4(-2592.0, 419.0, 65.0, 1009.0), // 9 UNIT
	vec4(-2642.0, 322.0, 65.0, 1010.0), // 10 GPY
	vec4(-2112.0, 126.0, 65.0, 1011.0), // 11 MENNICA
	vec4(-2371.0, 238.0, 65.0, 1012.0), // 12 STUDIO_A
	vec4(-2378.0, 182.0, 65.0, 1013.0), // 13 STUDIO_B
	vec4(-2761.0, 91.0, 65.0, 1014.0), // 14 BRIDGE
	vec4(-2107.0, 764.0, 65.0, 1015.0), // 15 V_TOWER_SHAFT
	vec4(-2725.0, 5.0, 65.0, 1016.0), // 16 PRIME_UPPER_SHAFT
	vec4(-2589.0, 487.0, 65.0, 1017.0), // 17 T22_AFI
	vec4(-2553.0, 471.0, 65.0, 1018.0), // 18 T22_PODIUM
	vec4(-2831.0, -155.0, 65.0, 1019.0), // 19 WTT_DRUM
	vec4(-2721.0, 202.0, 65.0, 1020.0), // 20 SPIRE_SHAFT
	vec4(-2672.0, 195.0, 65.0, 1021.0), // 21 SPIRE_WING_B
	vec4(-2740.0, 153.0, 65.0, 1022.0), // 22 SPIRE_WING_C
	vec4(-2224.0, 1017.0, 65.0, 1023.0), // 23 ATLAS
	vec4(-1525.0, 771.0, 65.0, 1024.0), // 24 CENTRAL_TOWER
	vec4(-1358.0, 857.0, 65.0, 1025.0), // 25 OXFORD
	vec4(-1615.0, -2.0, 65.0, 1026.0), // 26 SKYSAWA
	vec4(-1792.0, -289.0, 65.0, 1027.0), // 27 PZU
	vec4(-1525.0, -164.0, 65.0, 1028.0), // 28 COSMOPOLITAN_SHAFT
	vec4(-1524.4, -161.0, 65.0, 1029.0), // 29 COSMOPOLITAN_SHOPS
	vec4(-1657.0, 115.0, 65.0, 1030.0), // 30 RONDO_1
	vec4(-1460.0, 186.0, 65.0, 1031.0), // 31 PLATER49
	vec4(-753.0, 369.0, 65.0, 1032.0), // 32 WIDOK
	vec4(-1769.0, -167.0, 65.0, 1033.0), // 33 Q22
	vec4(-1532.0, 58.0, 65.0, 1034.0), // 34 WCF_TEAL_SLAB
	vec4(-1532.0, 66.0, 65.0, 1035.0), // 35 WCF_PODIUM
	vec4(-1308.0, 697.0, 65.0, 1036.0), // 36 LIM_OFFICES
	vec4(-1308.0, 697.0, 65.0, 1037.0), // 37 LIM_HOTEL
	vec4(-1628.0, 569.0, 65.0, 1038.0), // 38 VARSO_SHAFT
	vec4(-1715.8, 620.4, 65.0, 1039.0), // 39 VARSO_I_WING
	vec4(-1744.8, 658.9, 65.0, 1040.0), // 40 VARSO_II_WING
	vec4(-1714.4, 625.9, 65.0, 1041.0), // 41 VARSO_I_OFFICES
	vec4(-1714.4, 625.9, 65.0, 1042.0), // 42 VARSO_I_HOTEL
	vec4(-1741.6, 643.3, 65.0, 1043.0), // 43 VARSO_II_OFFICES
	vec4(-1677.1, -85.8, 65.0, 1044.0), // 44 SPEKTRUM_DRUM
	vec4(-1677.0, -87.0, 65.0, 1045.0), // 45 SPEKTRUM_SLABS
	vec4(-1672.9, -55.5, 65.0, 1046.0), // 46 SPEKTRUM_FIN
	vec4(-1385.0, 430.0, 65.0, 1047.0), // 47 SKYLIGHT_BELT
	vec4(-1472.0, -1114.0, 65.0, 1048.0), // 48 BLEKITNY_SHAFT
	vec4(-1473.0, -1098.0, 65.0, 1049.0), // 49 BLEKITNY_WINGS
	vec4(-1863.0, -2279.0, 65.0, 1050.0), // 50 INTRACO
	vec4(-1757.7, -2314.7, 65.0, 1051.0), // 51 NORTH_GATE_SHAFT
	vec4(-1751.8, -2314.8, 65.0, 1052.0), // 52 NORTH_GATE_WING
	vec4(-2959.0, -2366.0, 65.0, 1053.0), // 53 FOREST_SHAFT
	vec4(-2977.0, -2407.0, 65.0, 1054.0), // 54 FOREST_WINGS
	vec4(-1124.0, -158.0, 65.0, 1055.0), // 55 CENTRAL_POINT
	vec4(-2019.0, -2487.0, 65.0, 1056.0), // 56 GBC_TOWER
	vec4(-487.0, 289.0, 65.0, 1057.0), // 57 CEDET_UPPER
	vec4(-2228.0, 165.0, 65.0, 1058.0), // 58 NORBLIN_PLATER
	vec4(-2305.0, 190.0, 65.0, 1059.0), // 59 NORBLIN_GALWAN
	vec4(-992.0, -86.0, 65.0, 1060.0), // 60 CENTRUM_MARSZALKOWSKA
	vec4(97.1, -533.0, 65.0, 1061.0), // 61 HORTUS_OFFICES
	vec4(-792.0, -97.0, 65.0, 1062.0), // 62 POWSTANCOW_BLUE
	vec4(234.8, -644.8, 65.0, 1063.0) // 63 ELEKTROWNIA_OFFICES
);
const float GLASS_AZIMUTH_OFFSET[64] = float[64](
	0.0, // 0 LEGACY
	0.652022739, // 1 HILTON
	0.270056727, // 2 PLATINUM_A_RECESS
	0.888090716, // 3 PLATINUM_B_RECESS
	0.506124705, // 4 JM_OFFICES
	0.124158694, // 5 JM_HOTEL
	0.742192682, // 6 HUB_B
	0.360226671, // 7 HUB_C
	0.97826066, // 8 SKYLINER
	0.596294649, // 9 UNIT
	0.214328637, // 10 GPY
	0.832362626, // 11 MENNICA
	0.450396615, // 12 STUDIO_A
	0.068430604, // 13 STUDIO_B
	0.686464592, // 14 BRIDGE
	0.304498581, // 15 V_TOWER_SHAFT
	0.92253257, // 16 PRIME_UPPER_SHAFT
	0.540566559, // 17 T22_AFI
	0.158600547, // 18 T22_PODIUM
	0.776634536, // 19 WTT_DRUM
	0.394668525, // 20 SPIRE_SHAFT
	0.012702514, // 21 SPIRE_WING_B
	0.630736502, // 22 SPIRE_WING_C
	0.248770491, // 23 ATLAS
	0.86680448, // 24 CENTRAL_TOWER
	0.484838469, // 25 OXFORD
	0.102872458, // 26 SKYSAWA
	0.720906446, // 27 PZU
	0.338940435, // 28 COSMOPOLITAN_SHAFT
	0.956974424, // 29 COSMOPOLITAN_SHOPS
	0.575008413, // 30 RONDO_1
	0.193042401, // 31 PLATER49
	0.81107639, // 32 WIDOK
	0.429110379, // 33 Q22
	0.047144368, // 34 WCF_TEAL_SLAB
	0.665178356, // 35 WCF_PODIUM
	0.283212345, // 36 LIM_OFFICES
	0.901246334, // 37 LIM_HOTEL
	0.519280323, // 38 VARSO_SHAFT
	0.137314311, // 39 VARSO_I_WING
	0.7553483, // 40 VARSO_II_WING
	0.373382289, // 41 VARSO_I_OFFICES
	0.991416278, // 42 VARSO_I_HOTEL
	0.609450266, // 43 VARSO_II_OFFICES
	0.227484255, // 44 SPEKTRUM_DRUM
	0.845518244, // 45 SPEKTRUM_SLABS
	0.463552233, // 46 SPEKTRUM_FIN
	0.081586221, // 47 SKYLIGHT_BELT
	0.69962021, // 48 BLEKITNY_SHAFT
	0.317654199, // 49 BLEKITNY_WINGS
	0.935688188, // 50 INTRACO
	0.553722176, // 51 NORTH_GATE_SHAFT
	0.171756165, // 52 NORTH_GATE_WING
	0.789790154, // 53 FOREST_SHAFT
	0.407824143, // 54 FOREST_WINGS
	0.025858131, // 55 CENTRAL_POINT
	0.64389212, // 56 GBC_TOWER
	0.261926109, // 57 CEDET_UPPER
	0.879960098, // 58 NORBLIN_PLATER
	0.497994086, // 59 NORBLIN_GALWAN
	0.116028075, // 60 CENTRUM_MARSZALKOWSKA
	0.734062064, // 61 HORTUS_OFFICES
	0.352096053, // 62 POWSTANCOW_BLUE
	0.970130041 // 63 ELEKTROWNIA_OFFICES
);
const int GLASS_PILOT_SKIN[64] = int[64](
	-1, // 0 LEGACY
	-2, // 1 HILTON
	-2, // 2 PLATINUM_A_RECESS
	-2, // 3 PLATINUM_B_RECESS
	-2, // 4 JM_OFFICES
	-2, // 5 JM_HOTEL
	-1, // 6 HUB_B
	-1, // 7 HUB_C
	S_MIRROR, // 8 SKYLINER
	S_MIRROR, // 9 UNIT
	-1, // 10 GPY
	-1, // 11 MENNICA
	-1, // 12 STUDIO_A
	-1, // 13 STUDIO_B
	-1, // 14 BRIDGE
	-1, // 15 V_TOWER_SHAFT
	-1, // 16 PRIME_UPPER_SHAFT
	-1, // 17 T22_AFI
	-1, // 18 T22_PODIUM
	-1, // 19 WTT_DRUM
	S_MIRROR, // 20 SPIRE_SHAFT
	-1, // 21 SPIRE_WING_B
	-1, // 22 SPIRE_WING_C
	-1, // 23 ATLAS
	-1, // 24 CENTRAL_TOWER
	-1, // 25 OXFORD
	-1, // 26 SKYSAWA
	-1, // 27 PZU
	S_RIBBON, // 28 COSMOPOLITAN_SHAFT
	-1, // 29 COSMOPOLITAN_SHOPS
	-1, // 30 RONDO_1
	S_GRID, // 31 PLATER49
	-1, // 32 WIDOK
	S_BANDS, // 33 Q22
	-1, // 34 WCF_TEAL_SLAB
	-1, // 35 WCF_PODIUM
	-2, // 36 LIM_OFFICES
	-2, // 37 LIM_HOTEL
	-2, // 38 VARSO_SHAFT
	-1, // 39 VARSO_I_WING
	-1, // 40 VARSO_II_WING
	-1, // 41 VARSO_I_OFFICES
	-1, // 42 VARSO_I_HOTEL
	-1, // 43 VARSO_II_OFFICES
	-1, // 44 SPEKTRUM_DRUM
	-1, // 45 SPEKTRUM_SLABS
	-2, // 46 SPEKTRUM_FIN
	-1, // 47 SKYLIGHT_BELT
	-1, // 48 BLEKITNY_SHAFT
	-1, // 49 BLEKITNY_WINGS
	-1, // 50 INTRACO
	-1, // 51 NORTH_GATE_SHAFT
	-1, // 52 NORTH_GATE_WING
	-1, // 53 FOREST_SHAFT
	-2, // 54 FOREST_WINGS
	-1, // 55 CENTRAL_POINT
	-1, // 56 GBC_TOWER
	-2, // 57 CEDET_UPPER
	-1, // 58 NORBLIN_PLATER
	-1, // 59 NORBLIN_GALWAN
	-1, // 60 CENTRUM_MARSZALKOWSKA
	-1, // 61 HORTUS_OFFICES
	-1, // 62 POWSTANCOW_BLUE
	-1 // 63 ELEKTROWNIA_OFFICES
);
#endif
#ifdef NO_GLASS_TABLES
int glass_lite_skin(int id) {
	return (id == 28 ? S_RIBBON : (any(bvec3(id == 8, id == 9, id == 20)) ? S_MIRROR : (id == 31 ? S_GRID : (id == 33 ? S_BANDS : (any(bvec2(any(bvec2(any(bvec4(id == 1, id == 2, id == 3, id == 4)), any(bvec4(id == 5, id == 36, id == 37, id == 38)))), any(bvec3(id == 46, id == 54, id == 57)))) ? -2 : -1)))));
}
#endif
// GLASS_PROFILES_END

#ifndef NO_GLASS_TABLES
// Facing weight, grazing weight, skyline darkening, and the emission share (linear).
const vec4 GLASS_OPTICS[4] = vec4[4](
	vec4(0.055, 0.20, 0.45, 0.25), // navy
	vec4(0.070, 0.24, 0.40, 0.25), // green / charcoal
	vec4(0.120, 0.34, 0.35, 0.35), // silver-blue
	vec4(0.150, 0.39, 0.30, 0.35) // Błękitny mirror
);
const vec3 GLASS_TINT[4] = vec3[4](
	vec3(0.40, 0.53, 0.71),
	vec3(0.54, 0.56, 0.70), // Q22's added sky keeps its blue-grey read
	vec3(0.80, 0.88, 0.96),
	vec3(0.77, 0.88, 1.00)
);
const float GLASS_NAVY_BASE_Y = 0.105;
const float GLASS_NAVY_REFLECTION_Y = 0.035;
const float GLASS_PANE_LIFT = 0.15;

vec3 glass_reflection(int profile, vec3 wn, vec3 eye, float h, float detail) {
	vec3 v = normalize(eye);
	vec3 n = normalize(wn);
	float mu = clamp(dot(n, v), 0.0, 1.0);
	vec3 ray = reflect(-v, n);
	float q = length(ray.xz);
	vec2 r = ray.xz / max(q, 0.001);
	vec2 tangent = vec2(-r.y, r.x);
	vec4 site = GLASS_SITE[profile];
	float distance_m = max(site.z, 1.0);
	float steep = 1.0 - smoothstep(0.8660, 0.9848, abs(v.y));
	vec2 az_dir = mix(r, vec2(1.0, 0.0), float(q < 0.001));
	float az = atan(az_dir.y, az_dir.x + 0.000001 * float(az_dir.x == 0.0));
	float shift = clamp(dot(world_pos.xz - site.xy, tangent) / distance_m, -0.70, 0.70);
	// The pilots share one Warsaw skyline. The stable site seed shifts it by at most 3.6°.
	float seed = (GLASS_AZIMUTH_OFFSET[profile] - 0.5) * 0.02;
	float cells = mix(12.0, 20.0, detail);
	float cell_pos = fract((az + shift * steep) / TAU + seed) * cells;
	float cell = mod(floor(cell_pos), cells);
	float z = h + distance_m * clamp(ray.y / max(q, 0.5), -1.732, 1.732);
	const float district_seed = 17.0;
	float roof = 20.0 + 135.0 * hash12(vec2(cell, district_seed));
	float half_width = 0.5 * mix(0.55, 0.90, hash12(vec2(cell, district_seed + 1.0)));
	// Keep a gap even at maximum blur so adjacent cells meet at zero, including at north.
	float edge = mix(0.025, 0.05, rain);
	float blur = 0.5 * (mix(3.0, 5.0, detail) + 2.0 * rain);
	float skyline = (1.0 - smoothstep(half_width - edge, half_width + edge, abs(fract(cell_pos) - 0.5)))
			* (1.0 - smoothstep(roof - blur, roof + blur, z));
	// Expected coverage for a uniformly distributed width and roof height at this z.
	float mean = 0.725 * clamp((155.0 - z) / 135.0, 0.0, 1.0);
	skyline = mix(mean, skyline, steep * smoothstep(0.001, 0.04, q));

	float x = 1.0 - mu;
	float fresnel = 0.04 + 0.96 * x*x*x*x*x;
	float angle = clamp(0.65 * x + 0.35 * (fresnel - 0.04) / 0.96, 0.0, 1.0);
	int family = GLASS_FAMILY[profile] - GLASS_FAMILY_NAVY;
	vec4 optics = GLASS_OPTICS[family];
	float elevation = 0.5 + 0.5 * ray.y;
	vec3 mean_sky = (glass_sky_bottom + glass_sky_top) * 0.5;
	vec3 sky = mix(mix(glass_sky_bottom, glass_sky_top, elevation), mean_sky, 0.55 * rain);
	sky = mix(sky, vec3(dot(sky, LUMA)), 0.18 * rain);
	sky *= (1.0 - skyline * optics.z * (1.0 - 0.45 * rain)) * GLASS_TINT[family];
	// Upper panes see more open sky. The silhouette takes light out of this lift
	// alone, so the lower skyline never darkens the underlying glass. Use height above
	// grade so the lift stays continuous where a shaft is split into different parts.
	vec3 added = sky * mix(optics.x, optics.y, angle) * mix(0.35, 1.0, smoothstep(0.0, 180.0, h));
	float limit = mix(GLASS_NAVY_REFLECTION_Y, 0.10, float(family != 0));
	float relative_y = dot(added, LUMA) / limit;
	return added * inversesqrt(1.0 + relative_y * relative_y);
}

// Average each periodic strip over the pixel footprint, including where it crosses a seam.
// At distance give the main lines a near-pixel footprint while their spacing can still
// resolve. Keep the original colour contrast. Zero-width bars stay absent at physical fins.
vec3 glass_lines(vec3 at, vec3 period, vec3 width, vec3 pixel) {
	vec3 aa = max(pixel, vec3(0.001));
	vec3 visible_width = max(width, min(aa * vec3(1.0, 1.45, 1.0), period * 0.45));
	visible_width *= step(vec3(0.001), width);
	vec3 centre_shift = 0.5 * (visible_width - width);
	vec3 start = (at + centre_shift - 0.5 * aa) / period;
	vec3 end = (at + centre_shift + 0.5 * aa) / period;
	vec3 covered = (floor(end) - floor(start)) * visible_width
			+ min(fract(end) * period, visible_width) - min(fract(start) * period, visible_width);
	vec3 subpixel = 1.0 - smoothstep(vec3(0.75), vec3(1.0), width / aa);
	vec3 resolved = 1.0 - subpixel * (1.0 - smoothstep(vec3(1.0), vec3(1.6), period / aa));
	return mix(width / period, clamp(covered / aa, vec3(0.0), vec3(1.0)),
			resolved);
}
#endif

vec3 skin(int s, int use, int profile, vec3 col, float u, float h, float top,
		vec2 pixel, vec3 wn, vec3 eye, vec2 face_key, inout vec3 reflection_emission, out vec3 glow, out bool cut) {
	glow = vec3(0.0);
	cut = false;
	vec3 sky = srgb_to_linear(sky_colour);
	vec3 white = srgb_to_linear(vec3(0.93, 0.94, 0.95)) * mix(0.3, 1.0, daylight);
	vec3 silver = srgb_to_linear(vec3(0.74, 0.77, 0.8)) * mix(0.3, 1.0, daylight);
	float fh = mix(mix(3.8, 3.2, float(s == S_RIBBON)), 2.7, float(s == S_EASTWALL));
	float refl_height = clamp(h / max(top, 1.0), 0.0, 1.0);
	float refl_noise = value_noise(vec2(u * 0.05, h * 0.03));
	float refl = refl_height * 0.18 + 0.12 * refl_noise;
	vec3 c = mix(col * mix(0.35, 1.0, daylight), sky * mix(0.4, 1.0, daylight), refl);
	bool frame = false;
	vec3 frame_col = silver;
	float lit = 0.3;
	float home_hours = mix(HOUR_SHARE.x, HOUR_SHARE.y, float(use == GLASS_USE_OFFICE));
	home_hours = mix(home_hours, HOUR_SHARE.z, float(use == GLASS_USE_RETAIL));
	home_hours *= float(use != GLASS_USE_SERVICE);
	float pane_x = u / 3.0;
	float floor_y = h / fh;
	float seed = 0.0;
	float phase = top;
	float pane_visibility = 1.0;
	float pane_detail = 1.0;
	float ceiling_depth = 0.0;
	float frame_spill = 0.0;
	vec3 frame_layer = vec3(0.0);
	if (s == S_SAIL) {
		// Złota 44 (3D Tiles rebuild 2026-11-28): two skins in one code, picked by the wall colour
		// (like S_TILE): blue - red > 0.10 = the straight back block (mid sky-reflecting blue-grey
		// glass with irregular vertical white aluminium strips 2-8 floors tall covering ~45 % on a
		// 1.5 m module); neutral pale silver = the curved sail (crisp continuous horizontal white
		// bands ~52 % of every 3.55 m floor over mid grey-blue sky-reflecting glass). At night the
		// sail's bands glow densely along u measured from the SE tip edge: pale pink-white (0-8 %),
		// blue (15-35 %), violet (~45 %), pink-red to strong red at the north/back end (60-100 %);
		// the back block stays dark with scattered warm windows. Straight-line maths only.
		fh = 3.55;
		float level = floor(h / fh);
		float fy = fract(h / fh);
		float vert = step(0.10, col.b - col.r);
		vec3 sail_white = srgb_to_linear(vec3(0.97, 0.98, 0.99)) * mix(0.3, 1.0, daylight);
		// Sail: crisp continuous horizontal white bands (~52 % of floor) over mid grey-blue glass.
		float band = step(fy, 0.52);
		float mull = step(fract(u / 1.5), 0.055);
		float bridge = step(0.92, hash12(vec2(floor(u / 4.5) + 11.0, level)));
		float h_white = max(band, max(mull, bridge));
		vec3 sail_base_glass = srgb_to_linear(vec3(0.30, 0.37, 0.44)) * mix(0.32, 1.0, daylight);
		vec3 glass_sail = mix(sail_base_glass, sky * mix(0.4, 1.0, daylight), 0.22 + refl * 0.65);
		vec3 cass_h = sail_white * (0.95 + 0.06 * hash12(vec2(floor(u / 3.0), level)));
		vec3 albedo_sail = mix(glass_sail, cass_h, h_white);
		// Back block: irregular vertical white strips (~45 % white, 2-8 floors) on mid blue-grey glass.
		float col_i = floor(u / 1.5);
		float fx = fract(u / 1.5);
		float len_f = floor(5.0 + 7.0 * hash12(vec2(col_i, 1.7)));
		float ph = floor(hash12(vec2(col_i, 5.3)) * 11.0);
		float v_idx = level + ph;
		float seg = floor(v_idx / len_f);
		float seg_pos = mod(v_idx, len_f) / len_f;
		float strip_on = step(seg_pos, 0.34 + 0.34 * hash12(vec2(col_i, seg + 3.1))) * step(hash12(vec2(col_i, seg + 9.7)), 0.90);
		float in_strip = strip_on * step(0.06, fx) * step(fx, 0.94);
		float glass_grid = max(step(fx, 0.07), step(fy, 0.08));
		vec3 glass_back = mix(mix(c, sky * mix(0.45, 1.0, daylight), 0.28), silver * 0.92, glass_grid * 0.35);
		vec3 cass_v = sail_white * (0.92 + 0.08 * hash12(vec2(col_i, seg)));
		vec3 albedo_back = mix(glass_back, cass_v, in_strip);
		// Night (crop_from_palace.jpg): u is distance from the SE tip edge (0 at tip -> 34+ at far
		// end): pale pink-white (0-8 %) -> blue (15-35 %) -> violet (~45 %) -> pink-red -> strong
		// red (60-100 %), covering the sail bands densely (~60 % of floor height).
		float n_on = step(0.001, lights_on) * (1.0 - daylight);
		float d = clamp(u / 34.0, 0.0, 1.0);
		vec3 led_col = mix(vec3(1.0, 0.72, 0.82), vec3(0.08, 0.44, 1.0), smoothstep(0.04, 0.18, d));
		led_col = mix(led_col, vec3(0.58, 0.14, 0.90), smoothstep(0.32, 0.48, d));
		led_col = mix(led_col, vec3(1.0, 0.12, 0.34), smoothstep(0.46, 0.65, d));
		led_col = mix(led_col, vec3(0.95, 0.05, 0.14), smoothstep(0.75, 0.96, d));
		float led_band = step(fy, 0.60) * (0.72 + 0.48 * step(0.08, fy) * step(fy, 0.50)) * step(50.0, top);
		float sail_win = (1.0 - step(fy, 0.60)) * step(hash12(vec2(floor(u / 3.0), level) + 7.1), 0.10 * HOUR_SHARE.x * lights_on);
		vec3 sail_glow = led_col * led_band * 1.25 + WARM_PALE * 0.8 * sail_win;
		float back_win = (1.0 - in_strip) * (1.0 - glass_grid) * step(hash12(vec2(floor(u / 3.0), level) + 13.7), 0.15 * HOUR_SHARE.x * lights_on);
		vec3 back_glow = mix(WARM, WARM_PALE, hash12(vec2(col_i, level))) * 0.88 * back_win;
		glow = mix(sail_glow, back_glow, vert) * n_on;
		float any_win = mix(sail_win, back_win, vert) * n_on;
		return mix(albedo_sail, albedo_back, vert) * mix(1.0, 0.4, any_win);
	} else if (s == S_BANDS) {
		pane_x = u / 1.5;
		frame = any(bvec2(fract(h / fh) < 0.3, fract(pane_x) < 0.1));
		frame_col = silver;
	} else if (s == S_FINS) {
		pane_x = u / 2.4;
		frame = any(bvec2(fract(u / 2.4) < 0.22, fract(h / fh) < 0.06));
		frame_col = mix(silver, white, 0.4);
	} else if (s == S_GRID) {
		pane_x = u / 1.6;
		frame = any(bvec2(fract(u / 1.6) < 0.16, fract(h / fh) < 0.16));
		frame_col = white;
	} else if (s == S_RIBBON) {
		frame = any(bvec2(fract(h / fh) < 0.3, fract(u / 3.0) < 0.05));
		frame_col = white;
		lit = 0.45;
	} else if (s == S_DARK) {
		pane_x = u / 1.5;
		frame = any(bvec2(fract(u / 1.5) < 0.08, fract(h / fh) < 0.05));
		c *= 0.7;
		frame_col = c * 1.6;
	} else if (s == S_GOLD) {
		pane_x = u / 1.5;
		frame = any(bvec2(fract(u / 1.5) < 0.1, fract(h / fh) < 0.08));
		frame_col = srgb_to_linear(vec3(0.42, 0.33, 0.2)) * mix(0.3, 1.0, daylight);
		c = mix(c, col * mix(0.35, 1.0, daylight) * 1.15, 0.6);
	} else if (s == S_MIRROR) {
		pane_x = u / 2.4;
		// The Blue Skyscraper's reflective float glass (1991): plain blue mirror panes, the sky
		// shining in them in slow streaks, a fine pale-silver spandrel at every floor and a
		// hairline mullion every 2.4 m (not the gold of its first, copper-tinted cladding).
		// Dark tinted panes (the Rondo Daszyńskiego towers' navy glass, F's photos 2026-11-17)
		// reflect a dimmer sky and carry dark mullions, so they read navy from the air, not
		// sky blue; pale or bright blue glass (luminance over ~0.14) keeps the plain mirror.
		float tint = smoothstep(0.03, 0.14, dot(col, vec3(0.2126, 0.7152, 0.0722)));
		vec3 mirror_sky = sky * mix(0.4, 1.0, daylight) * mix(0.45, 1.0, tint);
		float mirror_refl = refl_height * 0.11 + 0.05 * refl_noise;
		c = mix(col * mix(0.35, 1.0, daylight), mirror_sky, mirror_refl);
		frame = any(bvec2(fract(h / fh) < 0.07, fract(u / 2.4) < 0.04));
		// The slab edges of dark glass are pale metal too, half drowned in the glass: at 1.5 times the
		// pane alone a 150 m wall read as one flat sheet from the air (Rondo Daszyńskiego, 2026-12-24).
		frame_col = mix(mix(c * 1.5, silver * 0.62, 0.45), mix(silver, white, 0.3) * 0.92, tint);
		c = mix(c, mirror_sky, 0.16 * mix(0.5, 1.0, tint));
		c *= 0.82 + 0.36 * value_noise(vec2(u * 0.11, h * 0.025));
	} else if (s == S_TILE) {
		// White tiled panels, floodlit at night. The wall colour picks the face:
		// warm (red over blue: the HUB's hotel, the Rondo photos' first Novotel, 2026-10-31): a
		// hairline grid every 3.4 m by one floor, a window slit lit now and then;
		// cool or neutral: the Novotel from F's five photos (2026-11-07), seams every 1.55 m and at
		// every floor (2.95 m), the faces cooler white under the floodlights; a cool one (blue over
		// red: the long faces) adds the punched windows, small dark squares 1.25 x 1.1 m in pairs
		// in every 6.2 m bay, a share of them warm at night; a neutral one (the blank narrow ends
		// and the lift core's strip) stays plain.
		float flood = mix(0.3, 1.0, daylight);
		if (col.r > col.b + 0.004) {
			float gx = fract(u / 3.4);
			float gy = fract(h / fh);
			float seam = float(any(bvec2(gx < 0.035, gy < 0.03)));
			vec3 tile = white * mix(1.0, 0.72, seam) * flood;
			if (lights_on > 0.001) {
				vec3 wash = srgb_to_linear(vec3(0.62, 0.66, 0.74)) * mix(0.62, 0.3, seam) * lights_on;
				float slit = float(all(bvec4(gx > 0.3, gx < 0.62, gy > 0.35, gy < 0.62)));
				float on = float(hash12(vec2(floor(u / 3.4), floor(h / fh)) + 7.7) < 0.12 * home_hours * lights_on);
				glow = mix(wash, WARM_PALE * 0.9, slit * on);
			}
			return tile;
		}
		float pf = 2.95;
		float lvl = floor(h / pf);
		float gx = fract(u / 1.55);
		float gy = fract(h / pf);
		float seam = float(any(bvec2(gx < 0.02, gy < 0.025)));
		vec3 tile = white * mix(1.0, 0.8, seam) * flood;
		float cool = float(col.b > col.r + 0.004);
		float bay = fract(u / 6.2) * 6.2;
		float fy = gy * pf;
		float x = bay - mix(1.9, 4.3, step(3.1, bay));
		float window = cool * float(all(bvec3(abs(x) < 0.625, fy > 0.95, fy < 2.05)));
		float reveal = cool * float(all(bvec3(abs(x) < 0.7, fy > 0.88, fy < 2.12)));
		vec3 glass = mix(srgb_to_linear(vec3(0.13, 0.15, 0.18)), sky * 0.45, refl) * mix(0.35, 1.0, daylight);
		if (lights_on > 0.001) {
			glow = srgb_to_linear(vec3(0.6, 0.68, 0.82)) * mix(0.6, 0.3, seam) * lights_on * (1.0 - reveal);
			if (window > 0.0) {
				vec2 cell = vec2(floor(u / 3.1), lvl);
				float on = float(hash12(cell + 5.3) < 0.3 * home_hours * lights_on);
				glow = WARM_PALE * (0.8 + 0.3 * hash12(cell + 1.1)) * on;
				glass = mix(glass, c * 0.3, on);
			}
		}
		return mix(mix(tile, tile * 0.86, reveal), glass, window);
	} else if (s == S_EASTWALL) {
		// The Eastern Wall's stores (F's photos and Mapillary 2024-26, 2026-11-08): pale blue-grey
		// glass in big panes, a light silver grid, mullions every 3 m and four rows of 2.7 m.
		frame = any(bvec2(fract(u / 3.0) < 0.035, fract(h / fh) < 0.045));
		frame_col = srgb_to_linear(vec3(0.80, 0.82, 0.84)) * mix(0.3, 1.0, daylight);
		// At night the stores' upper floors read lit, not dark (F, 2026-11-19, the Wars face in the
		// "Warsaw 3 a.m." teaser): most floors glow, with gaps, in the generic tail below.
		lit = 0.85;
	} else if (s == S_PUNCHED) {
		// A re-clad 1970s point block (the start area's 75 m tower, 2026-11-01): light horizontal
		// metal cladding, punched windows in bands (2 x 1.4 m every 3.2 m, white frames, dark
		// glass), warm at night.
		float pf = 2.95;
		float wx = fract(u / 3.2);
		float wy = fract(h / pf);
		float lvl = floor(h / pf);
		vec3 clad = col * mix(0.3, 1.0, daylight) * mix(1.0, 0.9, float(fract(h / 0.74) < 0.06));
		float win = float(all(bvec3(abs(wx - 0.5) < 0.3125, wy > 0.3, wy < 0.775)));
		float rim = float(all(bvec3(abs(wx - 0.5) < 0.345, wy > 0.27, wy < 0.805)));
		vec3 glass = mix(srgb_to_linear(vec3(0.16, 0.19, 0.23)), sky * 0.5, refl) * mix(0.35, 1.0, daylight);
		if (all(bvec2(lights_on > 0.001, win > 0.0))) {
			float on = float(hash12(vec2(floor(u / 3.2), lvl) + 2.9) < 0.42 * home_hours * lights_on);
			glow = WARM_PALE * 0.95 * on;
			if (use != 0) {
				float office = float(use == GLASS_USE_OFFICE);
				float hotel = float(use == GLASS_USE_HOTEL);
				float home = float(use == GLASS_USE_FLAT) + hotel;
				float share = dot(night_share.xyz, vec3(home, office, float(use == GLASS_USE_RETAIL)));
				vec3 room = occupied_room(vec2(u / 3.2, h / pf), hash12(face_key), share * lights_on, office, hotel);
				on = room.x;
				glow = occupied_colour(room.y, room.z, wy, office, hotel) * on;
			}
			glass = mix(glass, c * 0.3, on);
		}
		return mix(mix(clad, white, rim), glass, win);
	} else if (s == S_SLAB) {
		// A 1960s residential slab's long face (2026-11-01): pale plaster, a continuous loggia
		// band on every floor (a light balustrade, a dark recess with windows between thin
		// piers); warm windows and some lit balconies at night.
		float pf = 2.85;
		float wy = fract(h / pf);
		float lvl = floor(h / pf);
		float bay = floor(u / 3.6);
		float wx = fract(u / 3.6);
		vec3 plaster = col * mix(0.3, 1.0, daylight);
		float win = float(all(bvec3(abs(wx - 0.55) < 0.18, wy > 0.45, wy < 0.84)));
		float pier = float(any(bvec2(wy > 0.9, wx < 0.07)));
		float rail = float(wy < 0.33);
		float base = float(h < pf);
		float cap = max(base, float(h > top - 0.6));
		vec3 recess = col * 0.55 * mix(0.35, 1.0, daylight);
		vec3 glass = mix(srgb_to_linear(vec3(0.17, 0.19, 0.22)), sky * 0.4, 0.3) * mix(0.35, 1.0, daylight);
		if (all(bvec2(lights_on > 0.001, max(pier, max(rail, cap)) == 0.0))) {
			float rank = hash12(vec2(bay, lvl) + mix(8.3, 4.1, win));
			float on = float(rank < mix(0.1, 0.45, win) * home_hours * lights_on);
			glow = mix(WARM * 0.5, WARM_PALE * 0.9, win) * on;
			glass = mix(glass, glass * 0.3, on);
		}
		vec3 face = mix(recess, glass, win);
		face = mix(face, plaster * 0.92, pier);
		face = mix(face, srgb_to_linear(vec3(0.9, 0.88, 0.83)) * mix(0.3, 1.0, daylight), rail);
		return mix(face, plaster * mix(1.06, 0.86, base), cap);
	} else if (s == S_ESTATE) {
		// Osiedle Za Żelazną Bramą (2026-12-14 photo rebuild, spec zelazna.md): 15-storey
		// large-panel slabs along ul. Prosta and ul. Żelazna. Straight-line branchless maths
		// (Adreno 6xx budget): weathered prefab concrete panels with joints, alternating wide
		// 3-pane white-framed horizontal windows (with dark reveal lip and pale sill) and deep
		// recessed portfenetr French-balcony bays with ribbed half-width parapet boxes; dark
		// ground base, attic coping groove, and panel_estate flat-grouped warm night lights.
		float pf = 2.85;
		float bw = 3.2;
		float wy = fract(h / pf);
		float lvl = floor(h / pf);
		float bay = floor(u / bw);
		float wx = fract(u / bw);
		float dl = mix(0.3, 1.0, daylight);
		float pvar = 0.96 + 0.08 * hash12(vec2(bay, lvl));
		vec3 panel = col * dl * pvar;
		float joint = max(step(wy, 0.032), step(wx, 0.022));
		vec3 wall_c = mix(panel, panel * 0.78, joint);
		// Alternating bays: even = wide 3-pane horizontal window, odd = recessed portfenetr.
		float is_port = step(0.5, mod(bay, 2.0));
		float w_open = (1.0 - is_port) * step(0.07, wx) * step(wx, 0.93) * step(0.30, wy) * step(wy, 0.82);
		float w_sill = (1.0 - is_port) * step(0.05, wx) * step(wx, 0.95) * step(0.25, wy) * step(wy, 0.30);
		float w_sill_sh = (1.0 - is_port) * step(0.05, wx) * step(wx, 0.95) * step(0.20, wy) * step(wy, 0.25);
		float w_glass_box = (1.0 - is_port) * step(0.11, wx) * step(wx, 0.89) * step(0.34, wy) * step(wy, 0.78);
		float w_lip = w_glass_box * max(step(0.72, wy), step(wx, 0.16));
		float w_mull = w_glass_box * max(step(abs(wx - 0.37), 0.024), step(abs(wx - 0.64), 0.024));
		float w_glass = w_glass_box * (1.0 - w_lip) * (1.0 - w_mull);
		// Portfenetr bay: deep shadow recess, recessed white-framed door/window, half-width ribbed box.
		float p_rec = is_port * step(0.12, wx) * step(wx, 0.88) * step(0.08, wy) * step(wy, 0.82);
		float p_win_fr = is_port * step(0.18, wx) * step(wx, 0.82) * step(0.40, wy) * step(wy, 0.78);
		float p_glass_box = is_port * step(0.22, wx) * step(wx, 0.78) * step(0.44, wy) * step(wy, 0.74);
		float p_mull = p_glass_box * step(abs(wx - 0.50), 0.025);
		float p_glass = p_glass_box * (1.0 - p_mull);
		float p_box = is_port * step(0.12, wx) * step(wx, 0.54) * step(0.08, wy) * step(wy, 0.45);
		float p_rib = 0.88 + 0.16 * step(0.5, fract(wx * 22.0));
		float p_cap = p_box * step(0.41, wy);
		vec3 box_col = mix(panel * 0.92 * p_rib, white * 0.88, p_cap);
		// Glass base with subtle per-room variation and sky reflection.
		float flat_id = floor(bay * 0.5);
		float rm_var = hash12(vec2(flat_id, lvl) + 1.9);
		vec3 dark_pane = mix(srgb_to_linear(vec3(0.14, 0.17, 0.21)), sky * 0.42, 0.28 + 0.14 * rm_var) * mix(0.35, 1.0, daylight);
		// Compose facade layers cleanly without branches.
		vec3 fc = wall_c;
		fc = mix(fc, panel * 0.72, w_sill_sh);
		fc = mix(fc, white * 0.88, w_sill);
		fc = mix(fc, white * 0.95, w_open);
		fc = mix(fc, panel * 0.24, w_lip);
		fc = mix(fc, dark_pane, w_glass);
		fc = mix(fc, white * 0.93, w_mull);
		fc = mix(fc, panel * 0.26, p_rec);
		fc = mix(fc, white * 0.90, p_win_fr);
		fc = mix(fc, dark_pane * 0.85, p_glass);
		fc = mix(fc, white * 0.88, p_mull);
		fc = mix(fc, box_col, p_box);
		// Ground floor dark shadow band and top attic parapet coping.
		float is_grd = step(h, 3.6);
		float is_att_sh = step(top - 0.68, h) * step(h, top - 0.48);
		float is_att_top = step(top - 0.48, h);
		fc = mix(fc, panel * 0.58, is_grd);
		fc = mix(fc, panel * 0.74, is_att_sh);
		fc = mix(fc, panel * 1.08, is_att_top);
		// Night: panel_estate profile (2-bay flats share a light, top two floors stay up later).
		float top_late = step(top - 6.0, h) * 0.12;
		float fl_h = hash12(vec2(flat_id, lvl) + 3.7);
		float any_glass = clamp(w_glass + p_glass, 0.0, 1.0) * (1.0 - is_grd) * (1.0 - is_att_sh) * (1.0 - is_att_top);
		float n_lit = any_glass * step(0.001, lights_on) * step(fl_h, (0.36 + top_late) * home_hours * lights_on);
		vec3 rm_col = mix(WARM, WARM_PALE, hash12(vec2(flat_id, lvl) + 9.1));
		glow = rm_col * 0.88 * n_lit;
		return mix(fc, fc * 0.35, n_lit);
	} else if (s == S_KEYS) {
		// Piano House on Zajęcza (2026-11-02, spec piano_house.md): white plaster with full-height
		// dark window strips in a keyboard's rhythm, white keys 1.25 m wide and a black one over
		// the joints after the 1st, 2nd, 4th, 5th and 6th of every seven (2 and 3, like an
		// octave). A glazed ground floor, a plain band under the top; warm strips at night.
		float kw = 1.25;
		float x = mod(u, kw * 7.0) / kw;
		float n = floor(x + 0.5);
		float lvl = floor(h / 3.1);
		vec3 plaster = col * mix(0.3, 1.0, daylight);
		float seam = float(any(bvec2(fract(x) < 0.025, fract(x) > 0.975)));
		bool black_note = any(bvec2(any(bvec4(n == 1.0, n == 2.0, n == 4.0, n == 5.0)), n == 6.0));
		float black = float(all(bvec2(abs(x - n) < 0.3, black_note)));
		float joint = float(fract(h / 3.1) < 0.06);
		float cap = float(h > top - 0.7);
		float lobby = float(h < 3.6);
		float night = float(lights_on > 0.001);
		vec3 key = mix(srgb_to_linear(vec3(0.07, 0.075, 0.085)), sky * 0.3, refl) * mix(0.35, 1.0, daylight);
		float on = 0.0;
		if (all(bvec3(night > 0.0, black > 0.0, max(joint, max(cap, lobby)) == 0.0))) {
			on = float(hash12(vec2(floor(u / kw), lvl) + 6.7) < 0.4 * home_hours * lights_on);
		}
		glow = WARM_PALE * mix(0.9 * on, 0.8 * night, lobby);
		vec3 face = mix(plaster, plaster * 0.86, seam);
		face = mix(face, key * mix(mix(1.0, 0.4, on), 0.6, joint), black);
		face = mix(face, plaster * 1.04, cap);
		vec3 lobby_glass = mix(srgb_to_linear(vec3(0.18, 0.2, 0.23)), sky * 0.4, 0.25) * mix(0.35, 1.0, daylight);
		return mix(face, mix(lobby_glass, c * 0.4, night), lobby);
	} else if (s == S_SCALES) {
		// Warsaw UNIT's Dragon Skin (F's photos and Mapillary 2020-26, 2026-11-19): small aluminium
		// plates hung loose on a mesh over the podium, each turned a little by the wind, so the
		// face is a fine grid of dark-silver plates catching the sky one by one in slow ripples,
		// crossed by staggered white light slits. At night the skin is floodlit salmon pink and the
		// slits glow white. No windows. Straight-line maths only (the Adreno budget).
		vec2 g = vec2(u, h) / 0.9;
		vec2 f = fract(g);
		float tilt = fract(sin(dot(floor(g), vec2(12.9898, 78.233))) * 43758.5453);
		float wave = 0.5 + 0.5 * sin(u * 0.21 + h * 0.13) * sin(h * 0.37 - u * 0.05);
		float shine = clamp(tilt * 0.35 + wave * 0.8 - 0.3, 0.0, 1.0);
		float gap = step(0.88, max(f.x, f.y));
		vec3 plate = mix(col * mix(0.35, 1.0, daylight), sky * mix(0.4, 1.0, daylight), shine * 0.5);
		// the slits: a row every 2.9 m, cut in 12 m runs that slide along row by row, each run
		// lit over a part of its length or dark
		float row = floor(h / 2.9);
		float x = fract(u / 12.0 + row * 0.37);
		float r = fract(sin(dot(vec2(floor(u / 12.0 + row * 0.37), row), vec2(41.3, 17.9))) * 24634.63);
		float slit = step(fract(h / 2.9), 0.09) * step(r, 0.4) * step(abs(x - 0.5), 0.1 + 0.6 * r);
		vec3 pink = vec3(0.9, 0.56, 0.58);
		glow = mix(pink * (0.85 + 0.3 * shine) * (1.0 - 0.5 * gap), vec3(1.1, 1.0, 0.95), slit) * lights_on;
		return mix(mix(plate, plate * 0.62, gap), white * 1.05, slit);
	} else if (s == S_FRAME) {
		frame = any(bvec3(fract(u / 3.2) < 0.14, fract(h / 4.4) < 0.1, h > top - 0.9));
		frame_col = mix(silver, white, 0.5);
		cut = !frame;
		return frame_col;
	}
	// Untagged architectural glass retains its existing schedule and ground floor treatment.
	float hours = mix(mix(HOUR_SHARE.y, HOUR_SHARE.x, float(s == S_GRID)), HOUR_SHARE.z, float(s == S_EASTWALL));
	bool lobby = use == GLASS_USE_LOBBY;
	bool legacy = use == 0;
	// Asbud's dark shaft selects the flat schedule and retains its existing glazing finish.
	bool legacy_finish = any(bvec2(legacy, all(bvec2(s == S_DARK, use == GLASS_USE_FLAT))));
	float jm_floor = floor((h - 7.0) / 3.3) + 2.0;
	float jm_hotel = step(18.0, jm_floor) * (1.0 - step(28.0, jm_floor));
	bool profiled = false;
#ifndef NO_GLASS_TABLES
	// Keep the A1a pane and frame colours, using the profile's measured spacing and datum.
	if (all(bvec2(profile > 0, glass_mode > 0))) {
		profiled = true;
		vec4 module = GLASS_MODULE[profile];
		vec2 bars = GLASS_FRAME[profile];
		float y = h - module.z;
		floor_y = y / module.y;
		pane_x = u / module.x;
		seed = GLASS_SITE[profile].w;
		phase = seed;
		frame = false;
		float detail = float(glass_mode >= 2);
		float pane_px = (module.x - bars.x) / max(pixel.x, 0.001);
		pane_detail = smoothstep(2.0, 4.0, pane_px);
		float variation = hash12(floor(vec2(pane_x, floor_y)) + seed) * 2.0 - 1.0;
		ceiling_depth = detail * pane_detail;
		vec3 strips = glass_lines(vec3(u, y, y), module.xyy,
				vec3(bars.x, module.w * module.y, bars.y), pixel.xyy);
		float floor_coverage = max(strips.y, strips.z);
		float spandrel = floor_coverage - strips.z;
		frame_spill = (1.0 - floor_coverage) * strips.x;
		float trim = strips.z + frame_spill;
		pane_visibility = (1.0 - floor_coverage) * (1.0 - strips.x);

		int family = GLASS_FAMILY[profile] - GLASS_FAMILY_NAVY;
		float navy = float(family == 0);
		float charcoal_bands = float(all(bvec2(family == 1, s == S_BANDS)));
		float base_pane_y = dot(c, LUMA);
		// Q22's legacy tint can lean green between reflections. Move a little green to
		// blue at the same luminance so even the unreflected pane reads blue-grey.
		float blue_shift = charcoal_bands * max(1.03 * c.g - c.b, 0.0) / (LUMA.g + 1.03 * LUMA.b);
		c += blue_shift * vec3(0.0, -LUMA.b, LUMA.g);
		// Leave headroom for the added reflection while keeping navy panes in their value band.
		c *= mix(1.0, min(1.0, GLASS_NAVY_BASE_Y / max(dot(c, LUMA), 0.001)), navy);
		// Panes differ a little, and here and there a pair on one floor has its blinds down (paler and
		// greyer) or stands open and dark. After the navy cap, which would flatten them again.
		c *= 1.0 + mix(0.03, 0.07, detail) * pane_detail * variation;
		float blinds = hash12(floor(vec2(pane_x * 0.5, floor_y)) + seed * 1.7);
		float pair_seen = detail * smoothstep(1.5, 3.0, 2.0 * module.x / max(pixel.x, 0.001));
		c = mix(c, vec3(dot(c, LUMA)) * 1.35, 0.7 * pair_seen * step(0.86, blinds));
		c *= 1.0 - 0.16 * pair_seen * step(blinds, 0.16);
		vec3 reflection = glass_reflection(profile, wn, eye, h, detail);
		// A smooth shoulder caps both the reflection and the finished pane against pre-A2
		// luminance. Keep the sky and silhouette changes visible as they approach the cap.
		float max_pane_lift = base_pane_y * GLASS_PANE_LIFT;
		float lift_limit = clamp(base_pane_y + max_pane_lift - dot(c, LUMA), 0.0, max_pane_lift);
		float reflection_y = dot(reflection, LUMA);
		reflection *= lift_limit * inversesqrt(max(lift_limit * lift_limit + reflection_y * reflection_y, 0.00000001));
		float share = GLASS_OPTICS[family].w * mix(0.35, 1.0, daylight) * (1.0 - 0.6 * rain);
		// At turntable distance the lift stays in ordinary lighting, including shadow.
		share *= 1.0 - smoothstep(0.30, 0.55, max(pixel.x, pixel.y));
		vec3 reflected_albedo = reflection * (1.0 - share);
		// Q22 keeps the continuous grid with muted blue-grey metal and dark spandrels.
		// The other bright trims share the pane's lift to retain their contrast.
		float dark_spandrel = max(navy, charcoal_bands);
		frame_col = mix(frame_col, c * 1.40, charcoal_bands);
		float trim_lift = (1.0 - charcoal_bands) * trim + (1.0 - dark_spandrel) * spandrel;
		frame_layer = frame_col * trim + mix(frame_col, c * 0.65, dark_spandrel) * spandrel
				+ reflected_albedo * trim_lift;
		reflection_emission = reflection * share * (pane_visibility + trim_lift);
		c += reflected_albedo;
	}
#endif
#ifndef NO_GLASS_TABLES
	if (all(bvec3(profile > 0, !profiled, lights_on > 0.001))) {
		vec4 module = GLASS_MODULE[profile];
		vec2 bars = GLASS_FRAME[profile];
		floor_y = (h - module.z) / module.y;
		pane_x = u / module.x;
		frame = any(bvec2(fract(floor_y) < max(module.w, bars.y / module.y), fract(pane_x) < bars.x / module.x));
	}
#endif
	float level = floor(floor_y);
	float nlit = 0.0;
	vec3 ncol = vec3(0.0);
	if (lights_on > 0.001) {
		if (legacy_finish) {
			float hk = hours * lit * lights_on;
			float whole = hash12(vec2(level, float(s) * 9.1 + phase));
			float rw = 7.2 + 9.6 * hash12(vec2(level, phase * 0.37 + 2.0));
			float ri = floor(u / rw + hash12(vec2(level, 5.1)));
			float run = hash12(vec2(ri, level) + float(s) * 5.3 + seed);
			nlit = float(any(bvec2(whole < 0.6 * hk, run < 0.4 * hk)));
			float tone = hash12(vec2(ri, level) + 3.3);
			ncol = mix(TOWER_COOL, WARM_PALE, step(0.8, hash12(vec2(level, 3.3)))) * (0.78 + 0.34 * tone);
		}
		if (all(bvec3(!legacy, !lobby, use != GLASS_USE_SERVICE))) {
			float mixed = float(use == GLASS_USE_MIXED);
			float office = float(use == GLASS_USE_OFFICE) + mixed * (1.0 - jm_hotel);
			float hotel = float(use == GLASS_USE_HOTEL) + mixed * jm_hotel;
			float retail = float(use == GLASS_USE_RETAIL);
			float home = float(use == GLASS_USE_FLAT) + hotel;
			float p = dot(night_share.xyz, vec3(home, office, retail)) * lights_on;
			float seed_from_wall = mix(hash12(face_key), hash12(vec2(top, dot(col, LUMA) * 53.0)), office);
			float room_seed = seed_from_wall;
#ifndef NO_GLASS_TABLES
			room_seed = mix(seed_from_wall, fract(GLASS_SITE[profile].w * 0.618034), float(profile > 0));
#endif
			vec2 grid = vec2(pane_x, mix(floor_y, (h - 7.0) / 3.3, mixed));
			// Explicit retail curtains roll by shop bay, separate from offices and legacy shopfront panes.
			vec3 room = occupied_room(grid, room_seed, p, office, hotel);
			float shop = float(hash12(floor(grid) + room_seed * 53.0) < p);
			nlit = mix(room.x, shop, retail);
			ncol = mix(occupied_colour(room.y, room.z, fract(grid.y), office, hotel), ncol, float(legacy_finish));
		}
	}
	if (frame) {
		// Only vertical mullions catch room spill. Opaque floor strips stay dark.
		float above_strip = float(fract(floor_y) >= 0.3);
		glow = ncol * nlit * mix(0.10 * above_strip, 0.12, float(legacy_finish));
		return frame_col;
	}
	bool entrance = any(bvec2(lobby, all(bvec2(h < 4.5, legacy))));
	if (all(bvec2(lights_on > 0.001, entrance))) {
		glow = WARM_PALE * 0.9 * pane_visibility;
		return c * 0.5 * pane_visibility + frame_layer;
	}
	if (all(bvec2(h < 4.5, any(bvec2(lights_on <= 0.001, use == GLASS_USE_SERVICE))))) {
		return mix(c, srgb_to_linear(vec3(0.2, 0.24, 0.28)), 0.5) * pane_visibility + frame_layer;
	}
	if (nlit > 0.5) {
		float fy = fract(floor_y);
		float pane_grid = mix(pane_x, u / 3.0, float(legacy_finish));
		float pane = mix(0.89, 0.78 + 0.22 * hash12(vec2(floor(pane_grid), level)), pane_detail);
		pane *= mix(mix(0.5, 1.0, step(0.07, fract(pane_grid))), pane_visibility, float(profiled));
		float ceiling = mix(0.6, 1.0, smoothstep(0.15, 0.95, fy));
		ceiling *= mix(1.0, mix(0.85, 1.0, smoothstep(0.55, 0.95, fy)), ceiling_depth);
		glow = ncol * (mix(1.0, ceiling, float(legacy_finish)) * pane + 0.10 * frame_spill);
		return c * 0.45 * pane_visibility + frame_layer;
	}
	glow = TOWER_DARK_GLOW * lights_on * pane_visibility * float(lights_on > 0.001);
	return c * pane_visibility + frame_layer;
}

// The Palace of Culture's walls: tall windows between stone piers, a pilaster every
// fourth bay, a plinth and a cornice; a few rooms lit at night.
vec3 monument(vec3 col, float u, float h, float top, out vec3 glow) {
	glow = vec3(0.0);
	float fh = 3.6;
	float sp = 2.3;
	float bay = floor(u / sp);
	float fx = fract(u / sp);
	float fy = fract(h / fh);
	if (h < 1.1) {
		return col * 0.78; // plinth
	}
	if (all(bvec2(top > 3.0, h > top - 1.1))) {
		return col * (h > top - 0.45 ? 1.16 : 0.9); // cornice and its shadow line
	}
	if (mod(bay, 4.0) < 1.0) {
		return col * 1.07; // pilaster
	}
	if (all(bvec3(abs(fx - 0.5) < 0.19, fy > 0.22, fy < 0.86))) {
		vec2 cell = vec2(bay, floor(h / fh));
		float pane = hash12(cell * 1.7 + 3.1);
		vec3 dark = mix(srgb_to_linear(vec3(0.2, 0.22, 0.27)), srgb_to_linear(vec3(0.42, 0.47, 0.55)), pane * pane);
		if (all(bvec2(lights_on > 0.001, hash12(cell * 0.73 + 11.3) < 0.2 * HOUR_SHARE.y * lights_on))) {
			glow = (pane < 0.7 ? WARM_PALE : WARM) * 0.9;
			return dark * 0.4;
		}
		return mix(dark, dark * mix(0.5, 1.0, daylight), 1.0 - daylight);
	}
	if (fy < 0.06) {
		return col * 0.92; // floor band
	}
	return col;
}

// A plaster wall with a regular 3.2 m window grid (M_STONE fraction 0.125; MDM's courtyard walls
// first, any site may select it): its UV origin is the wall's own, on the existing stone mesh.
vec3 court_grid(vec3 plaster, vec2 uv, float top, out vec3 glow) {
	const float bay = 3.2;
	const float storey = 3.2;
	vec2 cell = floor(uv / vec2(bay, storey));
	float x = (fract(uv.x / bay) - 0.5) * bay;
	float y = uv.y - cell.y * storey;
	float full_floor = step(0.0, cell.y) * step(cell.y * storey + 2.64, top);
	float opening = full_floor * step(abs(x), 0.71) * step(0.70, y) * step(y, 2.60);
	float sill = full_floor * step(abs(x), 0.77) * step(0.62, y) * step(y, 0.71);
	float glass = opening * step(abs(x + 0.025), 0.56) * step(0.82, y) * step(y, 2.46);
	float bars = max(step(abs(x), 0.045), step(abs(y - 1.97), 0.037));
	// The flats_warm profile uses the residential night share and typed room colours.
	// Adjacent bays share the flat's rank and tone, like kit_flat on the street casements.
	vec2 apartment = vec2(floor(cell.x * 0.5), cell.y);
	float rank = floor(hash12(apartment + 7.7) * 32.0);
	float pick = floor(hash12(apartment + 19.3) * 64.0);
	float pane_state = (rank * 64.0 + pick + 0.5) / 4096.0;
	vec3 room_glow;
	vec3 pane = typed_pane(srgb_to_linear(vec3(0.50, 0.56, 0.63)), pane_state, 1.0, room_glow);
	float aperture = glass * (1.0 - bars);
	glow = room_glow * aperture;
	vec3 wall = mix(plaster, plaster * 0.81, sill);
	wall = mix(wall, plaster * 0.48, opening);
	wall = mix(wall, plaster * 0.77, glass * bars);
	return mix(wall, pane, aperture);
}

// Glass with mullions every `sp` metres and a transom band every `fh`; `lit` is the
// share of the bays glowing at night, and `sky_mix` the strength of the sky reflection.
vec3 glass_wall(vec3 col, float u, float h, float top, vec4 module, vec2 bars,
		float lit, float sky_mix, int profile, float occupied_mask, out vec3 glow) {
	glow = vec3(0.0);
	vec3 sky = srgb_to_linear(sky_colour);
	vec3 deep = srgb_to_linear(vec3(0.16, 0.24, 0.33)) * mix(0.35, 1.0, daylight);
	float refl = clamp(h / max(top, 1.0), 0.0, 1.0) * 0.5 + 0.25 * value_noise(vec2(u * 0.05, h * 0.03));
	vec3 c = mix(col * mix(0.35, 0.75, daylight), mix(deep, sky, refl), sky_mix);
	float sp = module.x;
	float floor_y = (h - module.z) / module.y;
	float mullion = abs(fract(u / sp) - 0.5) * sp;
	float fy = fract(floor_y);
	bool transom = fy * module.y < bars.y;
	bool frame = any(bvec2(mullion > sp * 0.5 - bars.x, transom));
	if (all(bvec2(lights_on > 0.001, h > 0.6))) {
		bool plain = !frame;
#ifndef NO_GLASS_TABLES
		plain = all(bvec2(plain, profile <= 0));
		if (profile > 0) {
			int use = GLASS_USE[profile];
			float office = float(use == GLASS_USE_OFFICE);
			float hotel = float(use == GLASS_USE_HOTEL);
			float retail = float(use == GLASS_USE_RETAIL);
			float home = hotel + float(use == GLASS_USE_FLAT);
			float p = dot(night_share.xyz, vec3(home, office, retail)) * lights_on * occupied_mask;
			float seed = fract(GLASS_SITE[profile].w * 0.618034);
			vec2 grid = vec2(u / sp, floor_y);
			vec3 room = occupied_room(grid, seed, p, office, hotel);
			room.x = mix(room.x, float(hash12(floor(grid) + seed * 53.0) < p), retail);
			bool opaque = any(bvec2(transom, fy < module.w));
			float glass = float(!frame) * float(!opaque);
			float spill = 0.10 * float(all(bvec2(frame, !opaque)));
			glow = TOWER_DARK_GLOW * lights_on * glass
					+ occupied_colour(room.y, room.z, fy, office, hotel) * room.x * (glass + spill);
			c *= mix(1.0, 0.45, room.x * glass);
		}
#endif
		if (plain) {
			float level = floor(floor_y);
			float b = hash12(vec2(floor(u / (sp * 3.0)), level) + 41.0);
			float on = float(b < lit * lights_on);
			glow = mix(COOL, WARM_PALE, step(0.6, hash12(vec2(level, 7.0)))) * 1.05 * on;
			c *= mix(1.0, 0.45, on);
		}
	}
	return mix(c, c * 0.6 + srgb_to_linear(vec3(0.75, 0.77, 0.8)) * 0.25 * daylight, float(frame));
}

// Stadion Narodowy. Work in panels, stagger alternate courses and wrap at 72 bays.
// Count a silver panel each time the accumulator wraps. On courses 4–8 the
// stride is 51–95 of 144, so every three panels contain both colours, even
// across the last mast. The outer rows have a much stronger colour bias.
vec3 weave(vec2 encoded, out vec3 glow) {
	vec2 uv = encoded * vec2(0.3125, 0.625);
	float row = min(floor(uv.y), 9.0);
	float x = uv.x + fract(row * 0.5);
	float panel = mod(floor(x), 144.0);
	float stride = 11.0 * row + 18.0 - 15.0 * step(row, 2.0) + 22.0 * step(8.0, row);
	float silver = step(144.0 - stride, mod(panel * stride + row * 37.0, 144.0));
	float joint = mix(0.84, 1.0, step(0.023, fract(x)) * step(0.045, fract(uv.y)));
	// Four levels of transmitted light, independent of the colour sequence.
	float seed = panel + row * 17.0;
	float level = floor(4.0 * fract(seed * seed * 0.01373));
	glow = mix(vec3(0.58, 0.040, 0.034), vec3(0.64, 0.70, 0.74), silver) * ((0.55 + 0.15 * level) * joint);
	return mix(vec3(0.52, 0.015, 0.024), vec3(0.65, 0.63, 0.57), silver) * joint;
}

// Glass roofs: param 0, a lattice of diamonds in plan over the glass, the sky in it by day, the
// rooms glowing through it at night. Param 0.5, Złote Tarasy's wave (F, 2026-11-11): every
// triangle is one real pane and carries its corners' barycentric coordinates as UV (-2 - b,
// so the tops stay "not a wall"), the steel frame drawn along its edges; blue glass with more
// sky in it by day, at night gold: the frame bright, the panes amber over the mall's warm light. Straight-line maths
// only (no branch: the Adreno budget, check_shader_budget.gd).
vec3 glass_roof(vec3 col, vec2 xz, vec2 uv, float param, out vec3 glow) {
	vec2 d = vec2(xz.x + xz.y, xz.x - xz.y) / 3.4;
	vec2 f = abs(fract(d) - 0.5);
	vec2 b = -2.0 - uv;
	float edge = min(min(b.x, b.y), 1.0 - b.x - b.y);
	// Param 0.75: an unlit gallery roof (Muzeum Sztuki Nowoczesnej, F's night photos 2026-11-26):
	// the grid of the plain roof, but dark at night but for a few faintly lit cool panels.
	float unlit = step(0.7, param);
	float panes = step(0.25, param) * (1.0 - unlit);
	float bar_pane = 1.0 - smoothstep(0.012, 0.038, edge);
	float bar = mix(step(0.43, max(f.x, f.y)), bar_pane, panes);
	vec3 sky = srgb_to_linear(sky_colour);
	float n = value_noise(xz * 0.035);
	vec3 c = mix(col * mix(0.4, 0.95, daylight), sky, mix(0.12 + 0.2 * n, 0.16 + 0.26 * n, panes));
	// The bar colour and lift change only in pane mode (Tarasy's wave, 2026-11-28): plain and unlit
	// roofs (param 0 / 0.75) keep the old white bars exactly.
	vec3 bar_c = mix(vec3(0.93, 0.93, 0.9), vec3(0.84, 0.88, 0.92), panes);
	c = mix(c, mix(c, srgb_to_linear(bar_c), mix(0.7, 0.38, panes) * daylight + mix(0.1, 0.05, panes)), bar);
	float lit = step(0.001, lights_on);
	if (unlit > 0.5) {
		glow = lit * step(0.92, hash12(floor(d))) * (1.0 - bar) * vec3(0.5, 0.56, 0.62) * 0.3;
		return c * mix(1.0, 0.5, lights_on);
	}
	vec3 warm = mix(WARM_PALE, vec3(1.0, 0.85, 0.55), n) * (0.55 + 0.35 * hash12(floor(d)));
	// Param 0.5 at night (F, 2026-11-13, his Varso photo): the whole wave glows warm gold from the
	// mall under it. The steel frame is the brightest (the lattice reads as gold lines), each
	// pane an amber fill that varies in soft patches (n) and per pane (hash12), never blue.
	vec3 gold = vec3(1.0, 0.74, 0.36);
	vec3 pane_glow = gold * (0.2 + 0.5 * n);
	vec3 wave_glow = mix(pane_glow, vec3(1.0, 0.84, 0.52) * 1.9, bar);
	glow = lit * mix(warm * (1.0 - bar), wave_glow, panes);
	return c * mix(1.0, mix(0.5, 0.45, panes), lights_on * (1.0 - bar));
}

// A clock hand at angle `a` (clockwise from twelve), `len` long and `w` wide (dial radii),
// with a short tail: 1 on it, 0 off.
float clock_hand(vec2 q, float a, float len, float w) {
	vec2 d = vec2(sin(a), cos(a));
	float t = clamp(dot(q, d), -0.12, len);
	return step(length(q - d * t), w);
}

// Brick Gothic (the Cathedral, the Barbican): buttress faces every 6.5 m and a pointed lancet in
// each bay. The lancet (F, 2026-11-26: "strange windows", the panes were drawn in horizontal
// stripes of dark and blue, at night alternating amber and purple) is now as the photos show it:
// a white plaster splay round dark leaded glass (diamond quarries, a mullion in the middle), lit
// at night as one even, soft blue-grey pane (the photos' windows by night), never in stripes.
// `lit` (the mode's fraction, M_GOTHIC_LIT): floodlit from the ground at night like the
// Cathedral (its night photo: the brick washed in warm orange, brightest low down).
vec3 gothic(vec3 col, float u, float h, float top, vec3 wp, float lit, out vec3 glow) {
	glow = vec3(0.0);
	vec3 c = col * (0.9 + 0.16 * value_noise(vec2(u * 0.7, h * 1.6) + wp.xz * 0.05));
	vec3 flood = vec3(0.4, 0.27, 0.17) * lit * (0.45 + 0.55 * (1.0 - smoothstep(0.0, max(top, 4.0), h)));
	if (h < 1.0) {
		vec3 plinth = srgb_to_linear(vec3(0.62, 0.6, 0.56)) * mix(0.35, 1.0, daylight);
		glow = plinth * flood;
		return plinth;
	}
	float bay = 6.5;
	float fx = fract(u / bay);
	if (fx < 0.14) {
		vec3 b = c * (h > top - 0.6 ? 1.0 : 0.84); // the buttress's shadowed face
		glow = b * flood;
		return b;
	}
	if (top > 9.0) {
		float hw = 0.75;
		float top_w = top - 2.8;
		float sx = (fx - 0.57) * bay;
		float dx = abs(sx);
		float y = h - (top_w - hw * 1.6);
		// A lancet: straight sides, then two arcs meeting in a point.
		float yr = y / (hw * 1.6);
		bool in_arch = any(bvec2(y < 0.0, dx < hw * (1.0 - yr * yr)));
		if (all(bvec4(h > 2.6, h < top_w, dx < hw, in_arch))) {
			// The splay: a pale band 0.22 m wide round the glass.
			float g = hw - 0.22;
			float yg = (y + 0.1) / (g * 1.6);
			bool glass = all(bvec4(h > 2.85, h < top_w - 0.2, dx < g, any(bvec2(y + 0.1 < 0.0, dx < g * (1.0 - yg * yg)))));
			float gl = float(glass);
			vec3 splay = srgb_to_linear(vec3(0.84, 0.82, 0.78));
			// Leaded quarries: two diagonal lead lines and the mullion.
			float d1 = fract((sx + h) * 1.4);
			float d2 = fract((sx - h) * 1.4);
			float lead = max(max(step(0.88, d1), step(0.88, d2)), step(dx, 0.045));
			float shade = 0.88 + 0.22 * hash12(vec2(floor((sx + h) * 1.4), floor((sx - h) * 1.4)));
			vec3 pane = srgb_to_linear(vec3(0.17, 0.2, 0.25)) * shade;
			pane = mix(mix(pane, srgb_to_linear(vec3(0.08, 0.08, 0.09)), lead * 0.85), splay, 1.0 - gl);
			float wnd = hash12(vec2(floor(u / bay), floor(wp.x * 0.01 + wp.z * 0.013)));
			vec3 inner = vec3(0.42, 0.48, 0.58) * (0.12 + 0.06 * wnd) * (1.0 - lead * 0.8) * lights_on;
			glow = mix(splay * flood * 1.2, inner, gl);
			return pane * mix(0.4, 1.0, daylight);
		}
	}
	glow = c * flood;
	return c;
}

// Krakowskie Przedmieście's floodlit palaces (F's night photos, 2026-11-26): a warm cream-white
// wash from lamps on the pavement, brightest on the ground floor, fading up the walls, the
// cornice caught again at the top. A factor on the lit surface's own colour (`h` metres up the
// wall, `top` its top).
vec3 palace_flood(float h, float top) {
	vec3 warm = vec3(1.0, 0.84, 0.62);
	float low = 0.36 + 0.4 * exp(-max(h, 0.0) / 6.0);
	float edge = smoothstep(top - 2.5, top - 0.3, h) * 0.18;
	return warm * (low + edge);
}

vec3 landmark(int mode, float param, int profile, vec3 col, vec2 uv, float top, bool wall, vec3 wp,
		vec2 pixel, vec3 wn, vec3 eye, inout vec3 reflection_emission, out vec3 glow, out bool cut) {
	glow = vec3(0.0);
	cut = false;
	if (mode == M_MONUMENT) {
		if (!wall) {
			return col * (0.94 + 0.08 * value_noise(wp.xz * 1.7));
		}
		vec3 m = monument(col, uv.x, uv.y, top, glow);
		// M_MONUMENT_FLOOD (fraction 0.5): a floodlit palace (facade_kit.gd FLOODLIT_SITES).
		glow += m * palace_flood(uv.y, top) * step(0.25, param);
		return m;
	} else if (mode == M_STONE) {
		float grain = 0.95 + 0.07 * value_noise(wp.xz * 2.1 + wp.y * 1.3);
		// Fraction 0.125: court_grid, a plaster wall with a full window grid (MDM's courtyards).
		if (all(bvec3(wall, param > 0.10, param < 0.15))) {
			return court_grid(col * grain, uv, top, glow);
		}
		// M_STONE_LIT (fraction 0.5): stone washed by floodlights at night (the Cathedral's gable panels).
		// M_STONE_FLOOD (fraction 0.75): a floodlit palace's stone, walls only, brightest low;
		// facade_kit.gd kit_flood's other presets: 0.85 a warmer amber wash, 0.95 cool LED white.
		if (all(bvec2(param > 0.61, param < 0.64))) {
			// Low red uplights on a nightclub's street facade, strongest below the windows.
			float falloff = 0.40 + 0.62 * exp(-max(uv.y, 0.0) / 7.5);
			glow = max(col, vec3(0.045)) * vec3(1.72, 0.009, 0.008) * falloff * float(wall);
			col *= mix(vec3(1.0), vec3(0.81, 0.30, 0.30), lights_on);
		} else if (param > 0.6) {
			vec3 tint = mix(vec3(1.0), mix(vec3(1.08, 0.95, 0.8), vec3(0.82, 1.07, 1.55), step(0.9, param)), step(0.8, param));
			// A low wash for the rotunda's drum and small outdoor monuments (fraction 0.65).
			float strength = mix(0.43, 1.0, step(0.70, param));
			glow = wall ? col * palace_flood(uv.y, top) * tint * strength : vec3(0.0);
		} else if (abs(param - SWIETO_PYLON_PARAM) < 0.01) {
			// Świętokrzyski: _frustum writes metres above the deck and across each face.
			// The narrow faces point along SWIETO_WEST; the footing has top == 0.
			float t = clamp(uv.y / max(top, 0.001), 0.0, 1.0);
			float narrow = step(0.5, abs(dot(world_n.xz, vec2(-0.8142, 0.5806))));
			float width = mix(7.2, 2.3, narrow);
			float centre = 1.0 - abs(2.0 * uv.x / width - 1.0);
			float spread = mix(0.78, 1.0, smoothstep(0.0, 0.85, centre));
			spread = mix(spread, 1.0, 0.60 * t);
			float vertical = 0.23 + 0.35 * exp(-2.8 * t);
			glow = col * vec3(0.90, 1.00, 1.09) * vertical * spread * mix(1.0, 0.64, narrow) * step(0.001, top);
		} else if (param > 0.2 && param < 0.3) {
			// M_STATUE_LIT (fraction 0.25): a statue in a white floodlight, its facets still told apart.
			// The floods stand on the square and the bridge side; from the river she is nearly a silhouette.
			float facing = 0.3 + 0.85 * max(dot(wn, vec3(-0.9, 0.35, -0.28)), 0.0);
			glow = mix(col, vec3(dot(col, LUMA)) * vec3(1.0, 0.93, 0.78), 0.55) * facing * 2.0;
		} else {
			glow = col * vec3(1.0, 0.8, 0.56) * step(0.25, param) * 0.55;
		}
		if (all(bvec3(wall, top > 2.0, uv.y > top - 0.5))) {
			return col * 1.12;
		}
		// A plastered wall is never one clean colour: broad stains, and a darker foot where the street splashes it.
		float stain = 0.5 + 0.5 * sin(uv.x * 0.37 + 2.2 * sin(uv.y * 0.23 + uv.x * 0.11));
		float worn = mix(0.90, 1.03, stain) * mix(0.80, 1.0, smoothstep(0.1, 1.7, uv.y));
		return col * grain * mix(1.0, worn, float(wall) * step(4.0, top));
	} else if (mode == M_ATTIC) {
		// A parapet: the top part cut into merlons (param = its height / 10 m).
		float height = max(param * 10.0, 0.6);
		if (all(bvec3(wall, uv.y > top - height * 0.5, fract(uv.x / 1.5) > 0.56))) {
			cut = true;
		}
		return col * (all(bvec2(wall, uv.y > top - 0.2)) ? 1.12 : 1.0);
	} else if (mode == M_GOLD) {
		if (param > 0.25) {
			// Polished steel (M_GOLD + 0.5: the Warsaw Spire's columns and mirrored canopy): streaks
			// of sky and ground slide over it, no warm glow at night.
			float streak = value_noise(vec2(wp.y * 0.9 + (wp.x + wp.z) * 0.35, (wp.x - wp.z) * 0.15));
			vec3 mirror = mix(col, srgb_to_linear(sky_colour) * 1.15, 0.4 * smoothstep(0.3, 0.9, streak));
			return mirror * (0.8 + 0.45 * streak) * mix(0.35, 1.0, daylight);
		}
		float sheen = 0.75 + 0.5 * smoothstep(0.2, 1.0, value_noise(vec2(wp.y * 0.6, wp.x + wp.z)));
		if (lights_on > 0.001) {
			glow = col * vec3(1.0, 0.8, 0.45) * 1.25;
			// Only the Palace needle. Keep the clock rims and other gilt work bright.
			if (all(bvec4(flood_mode == 0, floodlit.z > 0.0, top >= 208.0, distance(wp.xz, floodlit.xy) < 4.0))) {
				float needle_h = mix(top, uv.y, step(0.0, uv.y));
				glow *= 1.12 - 1.04 * smoothstep(208.0, 234.0, needle_h);
			}
		}
		return col * sheen;
	} else if (mode == M_DIAL) {
		// The hands, from the point on the dial (landmarks.gd: x right, y up, in radii, -10).
		vec2 q = uv + 10.0;
		float ink = max(clock_hand(q, clock_hands.x, 0.55, 0.075), clock_hand(q, clock_hands.y, 0.84, 0.05));
		ink = max(ink, step(length(q), 0.09));
		col = mix(col, srgb_to_linear(vec3(0.15, 0.14, 0.16)), ink);
		if (lights_on > 0.001) {
			glow = col * vec3(1.0, 0.92, 0.75) * 1.4 * (1.0 - ink);
		}
		return col;
	} else if (mode == M_WEAVE) {
		return wall ? weave(uv, glow) : col;
	} else if (mode == M_GLASS_ROOF) {
		return glass_roof(col, wp.xz, uv, param, glow);
	} else if (any(bvec2(mode == M_GLASS, mode == M_PAVILION))) {
		if (!wall) {
			return col;
		}
		bool pavilion = mode == M_PAVILION;
		// Mirrored club panes (8.40625): the daylight finish of the closed glass below,
		// with a violet-magenta interior visible through the whole pane after dusk.
		if (all(bvec3(pavilion, param > 0.40, param < 0.42))) {
			float glass = mix(0.80, 1.0, clamp(uv.y / max(top, 1.0), 0.0, 1.0));
			float pool = 0.42 + 0.21 * value_noise(wp.xz * 0.44 + wp.y * vec2(0.21, 0.16));
			glow = vec3(0.60, 0.054, 0.58) * glass * pool;
			return mix(col, srgb_to_linear(sky_colour), 0.16) * mix(0.42, 1.0, glass);
		}
		if (all(bvec2(pavilion, param >= 0.875))) {
			// Shop glass: amber, warm white, cool white and closed, in order. The same
			// mullions and sky reflection are visible on all panes by day.
			float frame = step(0.045, abs(fract(uv.x / 2.0) - 0.5));
			float glass = frame * mix(0.80, 1.0, clamp(uv.y / max(top, 1.0), 0.0, 1.0));
			if (all(bvec2(lights_on > 0.001, param < 0.96))) {
				vec3 tone = param < 0.89 ? vec3(1.0, 0.50, 0.18)
					: (param < 0.92 ? vec3(1.0, 0.82, 0.62) : vec3(0.69, 0.88, 1.0));
				glow = tone * glass * 1.25;
			}
			vec3 g = mix(col, srgb_to_linear(sky_colour), 0.16) * mix(0.42, 1.0, glass);
			glow *= mix(1.0, 0.72, step(top, 7.0));
			shop_glass(g, glow, show_window(uv, top), 0.02, fwidth(uv.y), max(top, 7.0) * step(7.0, top));
			return g;
		}
		if (all(bvec2(pavilion, param > 0.6))) {
			// param 0.75: the Rotunda (the Mac photo check, 2026-11-01): green-grey panes floor
			// to eave (its silver mullions are geometry), one transom near the top, a little sky
			// in the glass; lit warm from inside at night, nearly every pane.
			float refl = clamp(uv.y / max(top, 1.0), 0.0, 1.0) * 0.22 + 0.14 * value_noise(vec2(uv.x * 0.06, uv.y * 0.05));
			vec3 g = mix(col * mix(0.4, 1.0, daylight), srgb_to_linear(sky_colour) * mix(0.4, 1.0, daylight), refl);
			if (all(bvec3(top > 3.0, uv.y > top - 1.55, uv.y < top - 1.3))) {
				return srgb_to_linear(vec3(0.76, 0.78, 0.8)) * mix(0.3, 1.0, daylight);
			}
			if (lights_on > 0.001) {
				// golden, as the dusk photos (F, 2026-11-11): the bank hall lit warm, nearly every pane
				glow = vec3(1.0, 0.76, 0.4) * (0.95 + 0.3 * hash12(vec2(floor(uv.x / 2.69), floor(uv.y / 3.5))));
				g *= 0.35;
			}
			glow *= mix(1.0, 0.72, step(top, 7.0));
			shop_glass(g, glow, show_window(uv, top), 0.02, fwidth(uv.y), max(top, 7.0) * step(7.0, top));
			return g;
		}
		float is_pavilion = float(pavilion);
		float spacing = mix(1.5, 1.6, is_pavilion);
		float storey = mix(4.0, 4.2, is_pavilion);
		vec4 module = vec4(spacing, storey, 0.0, 0.0);
		vec2 bars = vec2(0.12, storey * 0.05);
		int room_id = profile;
		float occupied_mask = 1.0;
#ifndef NO_GLASS_TABLES
		if (profile > 0) {
			// At LIM the owner's listed level +20 is about 70 m. Keep the grid in
			// phase across that floor, and darken the service belt at the top.
			float hotel_floor = GLASS_MODULE[GLASS_LIM_OFFICES].z + 15.0 * GLASS_MODULE[GLASS_LIM_OFFICES].y;
			bool lim = profile == GLASS_LIM_OFFICES;
			room_id = all(bvec2(lim, uv.y >= hotel_floor)) ? GLASS_LIM_HOTEL : profile;
			module = GLASS_MODULE[room_id];
			bars = GLASS_FRAME[room_id];
			occupied_mask = 1.0 - float(all(bvec2(lim, uv.y >= top - 7.0)));
		}
#endif
		float lit = 0.34 * (1.0 - is_pavilion) * HOUR_SHARE.y;
		float sky_mix = mix(0.34, 0.62, is_pavilion);
		vec3 c = glass_wall(col, uv.x, uv.y, top, module, bars, lit, sky_mix, room_id, occupied_mask, glow);
		if (all(bvec2(pavilion, all(bvec4(lights_on > 0.001, fract(uv.x / 1.6) > 0.1, fract(uv.x / 1.6) < 0.9, fract(uv.y / 4.2) > 0.06))))) {
			// param 0: warm (the Rotunda), 0.5: cool white (Varso's crown), 0.375: the neon club's
			// pink (SOWA CLUB's glass box, landmarks.gd SOWA_LIT).
			vec3 tone = all(bvec2(param > 0.3, param < 0.45)) ? vec3(1.0, 0.58, 0.86) : (param > 0.25 ? vec3(0.78, 0.88, 1.0) : vec3(1.0, 0.86, 0.62));
			glow = tone * (0.9 + 0.35 * hash12(vec2(floor(uv.x / 1.6), floor(uv.y / 4.2))));
			c *= 0.4;
		}
		shop_glass(c, glow, uv + vec2(0.0, 9.0 * (1.0 - is_pavilion)), hash12(vec2(floor(uv.x / 5.1), 5.3)), fwidth(uv.y), top);
		return c;
	} else if (mode == M_PANE) {
		// One pane of a modelled block: param packs its night (class, rank, colour), so it is lit whole.
		// A home's window says so with its height (below -99, deeper than any real pane). uv.x is the
		// place across the whole window; uv.y the sill's metres up, as every wall's, whose fraction
		// 0.25 to 0.75 is the place up the pane (facade_kit.gd kit_home_window).
		vec3 pane = typed_pane(col, param, 1.0 - clamp((top - uv.y) / 2.8, 0.0, 1.0), glow);
#ifndef BUILDING_LITE
		vec3 bare = glow;
		// (The branch is flat over a pane, so its pixels can compare neighbours here.)
		vec3 room = lived_in_room(pane, vec2(uv.x, fract(uv.y) * 2.0 - 0.5), top, 1.0 / max(fwidth(uv.x), 1e-4), glow);
		float home = step(top, -99.0);
		glow = mix(bare, glow, home);
		pane = mix(pane, room, home);
#endif
		// Over the shops: a blind part of the way down in two windows of five, and a lit room brighter under its ceiling.
		float tell = fract(param * 1873.3);
		float blind = step(tell, 0.4) * step(4.2, top) * step(top - uv.y, 0.25 + 2.6 * tell);
		pane = mix(pane, mix(vec3(0.42, 0.38, 0.31), vec3(0.24, 0.26, 0.27), step(0.5, fract(tell * 23.0))) * daylight, blind);
		glow *= mix(1.0, mix(0.5, 1.1, clamp(1.0 - (top - uv.y) / 1.8, 0.0, 1.0)) * (1.0 - 0.45 * blind), step(4.2, top));
		pane *= lintel_shade(top, uv.y);
		shop_glass(pane, glow, uv + vec2(0.0, 9.0 * step(top, -99.0)), hash12(vec2(floor(param * 4096.0), 5.3)), fwidth(uv.y), top);
		return pane;
	} else if (mode == M_ICE) {
		// A rink's ice (boar reel, F 12 Dec "the ice must shine where people skate"): the sky
		// mirrored in it, the skates' scratches as long pale streaks that wander round, a darker
		// wet sheen between (the promo snow skips it: a swept rink), coloured pools at night.
		if (wall) {
			return col;
		}
		float ang = value_noise(wp.xz * 0.08) * 6.2832;
		vec2 dir = vec2(cos(ang), sin(ang));
		vec2 q = vec2(dot(wp.xz, dir), dot(wp.xz, vec2(-dir.y, dir.x)));
		float scratch = smoothstep(0.62, 0.9, value_noise(vec2(q.x * 0.35, q.y * 9.0)));
		float wet = value_noise(wp.xz * 0.6 + 4.2);
		vec3 sky = srgb_to_linear(sky_colour);
		vec3 ice = mix(col * vec3(0.93, 0.97, 1.0), sky, 0.08 + 0.10 * wet) * 0.88;  // white under the skates' dust, not a pond (2026-12-23)
		ice = mix(ice, vec3(0.9, 0.94, 1.0), scratch * 0.5);
		// at night the rink's floodlights throw slow coloured pools on it (F 12 Dec photo:
		// violet, blue, green, pink)
		// round spots, one in about half of the 4.5 m cells, each its own colour, drifting slowly
		vec2 sp = wp.xz + vec2(TIME * 0.25, TIME * 0.1);
		vec2 cell = floor(sp / 4.5);
		float pick = hash12(cell + 11.3);
		vec2 centre = (cell + 0.25 + 0.5 * vec2(hash12(cell + 2.1), hash12(cell + 5.7))) * 4.5;
		float pool = step(0.5, pick) * (1.0 - smoothstep(0.9, 1.6, length(sp - centre)));
		vec3 tint = 0.5 + 0.5 * cos(6.2832 * (pick * 2.0 + vec3(0.0, 0.33, 0.67)));
		glow = ice * 0.18 * lights_on + tint * pool * 0.45 * lights_on * lights_on;
		return ice;
	} else if (mode == M_GOTHIC) {
		return wall ? gothic(col, uv.x, uv.y, top, wp, step(0.25, param), glow) : col * (0.92 + 0.1 * value_noise(wp.xz * 1.3));
	} else if (mode == M_SKIN) {
		if (!wall) {
			return col * (0.94 + 0.08 * value_noise(wp.xz * 1.7));
		}
		vec2 face_key = vec2(round(dot(wp.xz, wn.xz) * 0.25), top);
		return skin(int(param * 16.0), int(fract(param * 16.0) * 8.0), profile, col, uv.x, uv.y, top,
				pixel, wn, eye, face_key, reflection_emission, glow, cut);
	} else if (mode == M_LAMP) {
		// Night-only tubes/letters (0.125), projected lines (0.140625) and a soft pool (0.1875).
		if (all(bvec2(param > 0.10, param < 0.20))) {
			float spill = step(0.16, param);
			float pool = mix(1.0, sin(PI * clamp(uv.x, 0.0, 1.0)) * sin(PI * clamp(uv.y, 0.0, 1.0)), spill);
			cut = any(bvec2(lights_on < 0.001, pool < 0.032));
			glow = col * mix(2.4, pool * 0.34, spill);
			return col * mix(0.75, pool * 0.36, spill);
		}
		if (lights_on > 0.001) {
			// param 0: glows its own colour; 0.5: Cedet's blue neon tube (own colour by day, blue
			// at night); 0.75: red LED strip on metal trim (own colour by day, bright red at night:
			// Złota 44's sail edges and Varso Tower's vertical edge lines and spire lattice).
			vec3 lamp_col = mix(col, vec3(0.17, 0.34, 1.0), step(0.25, param));
			// 0.6: Cedet's loop, a deep saturated blue kept below white (F's night photos, 2026-12-21).
			lamp_col = mix(lamp_col, vec3(0.05, 0.10, 0.55), step(0.55, param) * (1.0 - step(0.65, param)));
			lamp_col = mix(lamp_col, vec3(1.0, 0.10, 0.22), step(0.65, param));
			glow = lamp_col * 2.4;
			// param 0.85: the Plac Zamkowy Christmas tree's lights (own colour), switched on by the
			// global `tree_light` (progress 0..1, the foot's height, the tree's height): seven bands
			// from the foot up, each bulb a moment apart within its band and flashing as it comes on,
			// the star (above 0.93 of the height) last (F 2026-12-05: "not all at once").
			if (param > 0.8) {
				float h = (wp.y - tree_light.y) / max(tree_light.z, 1.0);
				float jit = hash12(floor(wp.xz * 2.0) + vec2(floor(wp.y * 2.0)));
				float at = h > 0.93 ? 0.94 : floor(clamp(h, 0.0, 0.999) * 7.0) / 7.0 * 0.82 + jit * 0.09;
				// z < 1 (the default, or a global that was never set): no ramp running, all lit.
				float on = tree_light.z < 1.0 ? 1.0 : step(at, tree_light.x);
				float flash = on * (1.0 - smoothstep(0.0, 0.05, tree_light.x - at)) * step(1.0, tree_light.z);
				float lit = on * (1.0 + 1.5 * flash);
				glow = col * 2.6 * lit;
				// param 0.9: the foliage (F's drone photos 2026): only a faint green body glow, the spruce stays dark green;
				// small round bulbs, a 3D cell grid round the tree's own centre (old_town.gd ZAMKOWY_TREE,
				// check_plac_zamkowy guards the pair), about half lit: 75 % blue, 15 % white, 10 % ice.
				if (param > 0.88) {
					vec2 tc = wp.xz - vec2(-692.0, -1522.0);   // the tree's own centre (old_town.gd ZAMKOWY_TREE), not the world origin
					vec3 p3 = vec3(tc.x, wp.y, tc.y) * 2.2;   // 0.45 m cells; a bulb is a small sphere in each
					vec3 sc = floor(p3);
					float on_pt = step(0.42, hash12(sc.xz + sc.y * 17.31 + 11.3));
					float dotm = smoothstep(0.36, 0.2, length(fract(p3) - 0.5));
					float pick = hash12(sc.xz + sc.y * 7.7 + 4.7);
					vec3 pc = pick < 0.75 ? vec3(0.12, 0.36, 1.0) : (pick < 0.9 ? vec3(0.95, 0.96, 1.0) : vec3(0.5, 0.8, 1.0));
					glow = (col * 0.45 + pc * on_pt * dotm * 1.8) * lit;   // a faint green body: the bulbs light their own branches
				}
			}
		}
		return col;
	} else if (mode == M_MEMBRANE) {
		if (lights_on > 0.001) {
			// param 0.5: a floodlit painted wall (the Novotel car park's mural), lit well up the facade.
			glow = col * vec3(1.0, 0.95, 0.9) * mix(0.18, 0.7, float(param > 0.25));
			// Only the stadium textile (0.125) sees the dark blue sky in the
			// drone view. The normal membrane light made it the brightest thing in the frame.
			float canopy = 1.0 - step(0.01, abs(param - 0.125));
			// The floodlit bowl shines up through the cloth: warm by the opening, sky blue at the masts.
			float inner = exp(-max(distance(wp.xz, vec2(1482.0, -609.0)) - 55.0, 0.0) * 0.045);
			glow = mix(glow, col * (vec3(0.014, 0.024, 0.044) + vec3(0.50, 0.48, 0.41) * inner), canopy);
			col *= mix(vec3(1.0), vec3(0.11, 0.15, 0.24), canopy * lights_on);
			// Świętokrzyski stays, from the deck (UV.y = -1) to the shaft (-2).
			float t = clamp(-uv.y - 1.0, 0.0, 1.0);
			float gain = 0.105 + 0.105 * (1.0 - smoothstep(0.0, 0.95, t))
					+ 0.045 * (1.0 - smoothstep(0.0, 0.16, t));
			glow = mix(glow, col * vec3(0.92, 0.98, 1.04) * gain, float(abs(param - SWIETO_STAY_PARAM) < 0.01));
		}
		return col * (0.96 + 0.06 * value_noise(wp.xz * 0.5));
#ifndef NO_WORDS
	} else if (mode == M_SHOP_SIGN) {
		// Matches the trade order in ordinary_shop_dress.gd. Packed masks avoid indexed
		// const tables on the old Adrenos. UV2.y carries the trade and the width in metres / 16.
		int trade = clamp(int(floor(top)), 0, 127);
		float width = max(0.1, fract(top) * 16.0);
		vec2 p = vec2(uv.x, -uv.y - 1.0);
		float ink;
		if (param > 0.25) {
			// A blade's icon is a 7 by 7 mask split after the fourth row.
			ivec2 dot_at = ivec2(floor((p - vec2(0.15, 0.08)) * vec2(10.0, 8.333333)));
			int bit = clamp(dot_at.x, 0, 6) + 7 * clamp(dot_at.y, 0, 6);
			int icon = (trade & 15) - 4 * int(trade == 56); // HERBATY uses the cup
			ivec4 icon_lo_row = ivec4(183143936, 114073344, 25363968, 59607580) * int((icon >> 2) == 0) +
					ivec4(164593664, 251654528, 17109248, 59416320) * int((icon >> 2) == 1) +
					ivec4(266800640, 89104128, 236466224, 72327361) * int((icon >> 2) == 2) +
					ivec4(266017808, 266798088, 59744028, 196055576) * int((icon >> 2) == 3);
			int icon_lo = PICK4(icon_lo_row, icon & 3);
			ivec4 icon_hi_row = ivec4(8063, 7742, 7708, 132904) * int((icon >> 2) == 0) +
					ivec4(495166, 900087, 891668, 1044) * int((icon >> 2) == 1) +
					ivec4(3612, 42, 200505, 3626) * int((icon >> 2) == 2) +
					ivec4(16347, 132124, 132124, 4437) * int((icon >> 2) == 3);
			int icon_hi = PICK4(icon_hi_row, icon & 3);
			int mask = int(bit < 28) * icon_lo + int(bit >= 28) * icon_hi;
			float inside = float(all(bvec4(dot_at.x >= 0, dot_at.x < 7, dot_at.y >= 0, dot_at.y < 7)));
			ink = inside * float((mask >> (bit % 28)) & 1);
		} else {
			// Six 5-bit letters and a seventh if needed, with a 3 by 5 mask per glyph.
			int group = trade >> 2;
			int slot = trade & 3;
			ivec4 word_row = ivec4(2236579, 308577517, 538050, 550541799) * int(group == 0) +
					ivec4(48167, 1443178, 141002087, 1623242) * int(group == 1) +
					ivec4(41039169, 154714482, 17075945, 204524) * int(group == 2) +
					ivec4(535692, 24400406, 545512, 548552427) * int(group == 3) +
					ivec4(102602, 546347304, 549489751, 149227) * int(group == 4) +
					ivec4(1293351, 252746119, 199881, 729125066) * int(group == 5) +
					ivec4(203912, 10199084, 1347305, 417707523) * int(group == 6) +
					ivec4(269682729, 17502567, 785424533, 409447564) * int(group == 7) +
					ivec4(6529474, 1351823, 217204077, 1432850) * int(group == 8) +
					ivec4(149543, 47334453, 140624428, 21010519) * int(group == 9) +
					ivec4(217820817, 204520, 35572, 154904617) * int(group == 10) +
					ivec4(24350998, 438000993, 548548756, 24387075) * int(group == 11) +
					ivec4(440620066, 781638922, 3641900, 440606146) * int(group == 12) +
					ivec4(1150710, 373499946, 10203186, 210931143) * int(group == 13) +
					ivec4(437333125, 517490018, 41244712, 460675815) * int(group == 14) +
					ivec4(729122285, 17158602, 440479468, 545312906) * int(group == 15) +
					ivec4(209226794, 12001423, 140617767, 409958) * int(group == 16) +
					ivec4(4633640, 7756999, 140775841, 557881431) * int(group == 17) +
					ivec4(243750090, 1727842, 224431849, 41158707) * int(group == 18) +
					ivec4(46226, 209293591, 373497288, 762599) * int(group == 19) +
					ivec4(209770219, 449328162, 208995591, 140772897) * int(group == 20) +
					ivec4(24157223, 246559944, 4840807, 43473) * int(group == 21) +
					ivec4(383124746, 449555505, 8105681, 548122124) * int(group == 22) +
					ivec4(11749511, 326317800, 4474927, 546859) * int(group == 23) +
					ivec4(550669762, 43529260, 270148652, 154702194) * int(group == 24) +
					ivec4(241239393, 546520809, 243407526, 209074439) * int(group == 25) +
					ivec4(1334481, 278956, 709103337, 546512950) * int(group == 26) +
					ivec4(51691874, 4400879, 248906947, 245087796) * int(group == 27) +
					ivec4(591977844, 546352338, 236608675, 680672296) * int(group == 28) +
					ivec4(306545873, 211206691, 319336502, 143373035) * int(group == 29) +
					ivec4(289621046, 204519, 43031249, 53996) * int(group == 30) +
					ivec4(6532236, 272836647, 211333642, 209017578) * int(group == 31);
			int word = PICK4(word_row, slot);
			ivec4 last_group_row = ivec4(512, 3072, 352, 0) * int((group >> 2) == 0) +
					ivec4(0, 196800, 0, 0) * int((group >> 2) == 1) +
					ivec4(7168, 0, 4, 0) * int((group >> 2) == 2) +
					ivec4(1, 32768, 48, 0) * int((group >> 2) == 3) +
					ivec4(0, 11264, 6, 0) * int((group >> 2) == 4) +
					ivec4(7, 192, 16, 0) * int((group >> 2) == 5) +
					ivec4(16384, 1025, 0, 197632) * int((group >> 2) == 6) +
					ivec4(38916, 230624, 23, 4224) * int((group >> 2) == 7);
			int last_group = PICK4(last_group_row, group & 3);
			int last = (last_group >> (slot * 5)) & 31;
			float letters = 4.0 + float(word >= 1048576) + float(word >= 33554432) + float(last > 0);
			float cells = 4.0 * letters - 1.0;
			float pitch = min(0.112, width * 0.82 / cells);
			vec2 dot_at = vec2((p.x - 0.5) * width / pitch + cells * 0.5, (p.y - 0.17) / 0.132);
			ivec2 cell = ivec2(floor(dot_at));
			int place = clamp(cell.x / 4, 0, 6);
			int letter = (word >> (min(place, 5) * 5)) & 31;
			letter = int(place < 6) * letter + int(place == 6) * last;
			ivec4 glyph_row = ivec4(0, 23530, 15083, 25166) * int((letter >> 2) == 0) +
					ivec4(29391, 23533, 29847, 23277) * int((letter >> 2) == 1) +
					ivec4(29257, 24573, 4843, 23275) * int((letter >> 2) == 2) +
					ivec4(14478, 9367, 31597, 24557) * int((letter >> 2) == 3) +
					ivec4(9389, 29351, 4815, 11046) * int((letter >> 2) == 4) +
					ivec4(15211, 27470, 23549, 31599) * int((letter >> 2) == 5);
			int glyph = PICK4(glyph_row, letter & 3);
			int column = cell.x & 3;
			int shift = clamp(cell.y, 0, 4) * 3 + column;
			float inside = float(all(bvec4(cell.x >= 0, float(cell.x) < cells, column < 3, uint(cell.y) < 5u)));
			ink = inside * float((glyph >> shift) & 1);
		}
		float edge = min(min(p.x, 1.0 - p.x) * width, min(p.y, 1.0 - p.y) * 0.48);
		ink *= 1.0 - step(0.625, param); // the neon is the only lettering on a plain fascia
		col = mix(col * mix(0.58, 1.1, step(0.026, edge)), vec3(0.72, 0.58, 0.39), ink);
		glow = col * (0.23 + 0.08 * smoothstep(0.1, 0.9, p.y)) + vec3(0.15, 0.11, 0.06) * ink;
#endif
	}
	return col;
}

// One soft pool on the masonry. It spreads sideways as the light climbs.
float terrace_pool(float lateral, float rise, float reach) {
	vec2 offset = vec2(lateral / (4.0 + 0.20 * max(rise, 0.0)), rise / reach);
	return 1.0 / (1.0 + dot(offset, offset));
}

// PKiN, ordinary nights (Commons night_06, 14 and 28). Work in metres from
// the tower, independent of the camera and of the UV seams between stone panels.
vec3 palace_night(vec3 col, float h, float lamp) {
	vec2 d = world_pos.xz - floodlit.xy;
	vec2 n = world_n.xz;
	// Double-sided mesh: wall and rib normals can have opposite signs.
	float facing = abs(dot(d, n)) * inversesqrt(max(dot(d, d), 1.0));
	float relief = mix(0.24, 1.0, smoothstep(0.20, 0.95, facing));
	float across = abs(dot(d, vec2(-n.y, n.x)));
	if (lamp < 9.0) {
		// The low wings catch warm pools from the square. A brighter wash
		// sits behind the six columns of the main entrance on the east.
		vec2 local = vec2(dot(d, vec2(0.9403, -0.3404)), dot(d, vec2(0.3404, 0.9403)));
		float doors = (1.0 - smoothstep(11.0, 16.0, abs(local.y)))
				* (1.0 - smoothstep(2.0, 6.0, abs(local.x - 52.0)));
		float ground = terrace_pool(mod(across + 8.0, 16.0) - 8.0, h - 2.0, 10.0);
		float entry = doors * (0.25 + 0.42 * smoothstep(2.0, 12.0, h));
		return col * vec3(1.0, 0.76, 0.48) * (0.065 + relief * (0.32 * ground + entry));
	}

	// The whole shaft wall carries the 67 m lamp tag, but some of its ribs
	// carry 114 m. Share the light from both terraces at the same height.
	float lateral = mod(across + 7.5, 15.0) - 7.5;
	float low = terrace_pool(lateral, h - 25.0, 27.0);
	float shaft = terrace_pool(lateral, h - 74.0, 34.0);
	float gallery = terrace_pool(lateral, h - 120.0, 16.0);
	float wash = mix(low, shaft, smoothstep(58.0, 78.0, h));
	wash += 0.42 * gallery * smoothstep(112.0, 123.0, h);
	// The roofs screen their pinnacles from the lamps on the terraces below.
	float radius = length(d);
	wash *= 1.0 - 0.84 * smoothstep(32.0, 36.0, radius) * smoothstep(63.0, 71.0, h);
	wash *= 1.0 - 0.92 * smoothstep(134.0, 143.0, h);
	float inset = 1.0 - smoothstep(12.0, 17.0, radius);
	wash += inset * 0.48 * terrace_pool(across, h - 147.0, 12.0) * smoothstep(139.0, 147.0, h);
	// The whole Palace glows warm gold at night, tower included (F, 18 Dec: a cool
	// white tower read as a fault). check_palace_lights keeps every tint here warm.
	vec3 warm = col * vec3(1.0, 0.82, 0.56) * 1.12;
	vec3 stone = warm * (0.075 + 0.76 * wash * relief);
	// Ivory around the dials, a shadow under the cap, then the bronze foot
	// of the spire. The dials themselves still use M_DIAL and the clock hands.
	float clock = smoothstep(167.0, 173.0, h) * (1.0 - smoothstep(178.0, 185.0, h));
	stone += col * vec3(1.0, 0.93, 0.73) * (0.64 * clock * relief);
	stone += col * vec3(1.0, 0.75, 0.38) * (4.2 * smoothstep(195.0, 204.0, h));
	return stone;
}

// Blender's vertex alpha stores 0.75 + terrace metres / 1024 (pkin.py).
// Preserve the code model's fallback and the calendar's event colours.
vec3 floodlight(vec3 col, float h, float top, float lamp_a) {
	float lamp = (lamp_a - 0.75) * 1024.0;
	// The calendar's colour at this height: one gel, the two-colour split, or the drifting rainbow.
	vec3 tint = flood_a;
	if (flood_mode == 2) {
		tint = mix(flood_a, flood_b, smoothstep(40.0, 52.0, h));
	} else if (flood_mode == 3) {
		vec2 d = world_pos.xz - floodlit.xy;
		float across = dot(d, vec2(0.9403, -0.3404)) + dot(d, vec2(0.3404, 0.9403)) * 0.35;
		float hue = fract(across / 150.0 + 0.5 + TIME * flood_cycle / 60.0);
		tint = clamp(abs(fract(hue + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
		tint = mix(tint, vec3(1.0), 0.22);
	}
	// Allow for 8-bit vertex colour rounding at the ground and 188 m tags.
	if (all(bvec2(lamp_a > 0.74, lamp_a < 0.94))) {
		// An event night is the same lamps, pools and ribs through a coloured gel: the light's
		// strength is the gold night's, so the colour never fills its channel and the stone keeps
		// its shape (F, 2026-12-27: a flat green and red Palace). The gilt spire stays gold.
		// No branch of its own: this shader's control flow is at the old Adrenos' link limit.
		vec3 night = palace_night(col, h, lamp);
		float strength = dot(night, vec3(0.3, 0.59, 0.11));
		float keep_gold = max(step(float(flood_mode), 0.5), smoothstep(195.0, 204.0, h));
		return mix(tint * (EVENT_FLOOR + strength * EVENT_GAIN), night, keep_gold);
	}
	vec3 gold = vec3(1.0, 0.82, 0.56);
	float pool = smoothstep(0.0, 34.0, top - h);
	float tier = mix(0.45, 1.0, smoothstep(22.0, 70.0, top));
	float proj = (0.22 + 0.58 * exp(-max(h - lamp, 0.0) / 30.0)) * mix(0.55, 1.0, step(10.0, lamp));
	float shape = mix((0.30 + 0.45 * pool) * tier, proj, step(lamp_a, 0.995));
	float edge = smoothstep(top - 5.0, top - 0.5, h) * 0.12;
	if (flood_mode == 0) {
		return col * (gold * shape + vec3(1.0, 0.9, 0.7) * edge);
	}
	// Event colours (F's photos): LED washes read as the light's own colour on the pale stone,
	// so the sandstone's warmth is mostly taken out before tinting.
	float l = dot(col, vec3(0.3, 0.59, 0.11));
	vec3 stone = mix(col, vec3(l), 0.75);
	return stone * tint * (shape * 1.25 + edge);
}

// The roofs lane (docs/design/roofs.md, RF1): a thin line every `period` metres along x,
// `w` wide, as coverage 0..1. A line thinner than a pixel fades to its average share instead
// of shimmering (the phone's distance views).
float roof_lines(float x, float period, float w) {
	float aa = max(fwidth(x), 0.0001);
	float d = abs(fract(x / period + 0.5) - 0.5) * period;
	float ww = max(w, aa);
	return (1.0 - smoothstep(ww * 0.5, ww * 0.5 + aa, d)) * (w / ww);
}

// RF1: a roof plane's material from its slope (`n`, world), the building's R4 type and seed
// (style_x) and its aerial-photo colour (`srgb`, as the bake gave it): red or orange pitches
// are ceramic tile courses, other pitches sheet metal with standing seams down the slope,
// steep faces zinc; flat roofs are tar-paper strips on the slabs and dark roofs, a light
// membrane with welded seams and gravel on offices and pale roofs, sedum where the photo is
// green. Detail fades out where a pixel is wider than it (fwidth).
vec3 roof_surface(vec3 col, vec3 srgb, vec3 n, float sx) {
	vec2 xz = world_pos.xz;
	col *= 0.94 + 0.08 * value_noise(xz * 1.7) + 0.04 * hash12(floor(xz * 5.0));
	if (n.y < 0.3) {
		return col; // a plant box's side, a parapet, a dormer, a chimney
	}
	bool typed = all(bvec2(sx >= 1.0, sx < 2.0));
	float roof = typed ? HOUSE_D[clamp(int((sx - 1.0) * 16.0 + 0.004), 0, 15)].w : 0.0;   // 1 tar paper, 2 membrane
	float seed = typed ? max(fract((sx - 1.0) * 16.0 + 0.004) - 0.004, 0.0) : fract(sx);
	float red = srgb.r - max(srgb.g, srgb.b);
	float green = srgb.g - max(srgb.r, srgb.b);
	float lum = dot(srgb, vec3(0.3, 0.59, 0.11));
	if (n.y < 0.97) {
		vec2 fall = normalize(n.xz);
		float s = dot(xz, fall) / n.y;              // metres down the slope
		float a = dot(xz, vec2(-fall.y, fall.x));    // metres along the eaves
		float px = fwidth(s);
		if (all(bvec2(red > 0.05, n.y > 0.5))) {
			// Ceramic tiles: courses across the slope, each tile's foot casting a shadow on the
			// course below it, staggered joints, a little colour from tile to tile.
			float row = s / 0.36;
			float fr = fract(row);
			float off = mod(floor(row), 2.0) * 0.5;
			float tile = floor(a / 0.26 + off);
			float shade = mix(0.62, 1.04, smoothstep(0.0, 0.3, fr)) * (1.0 - 0.18 * roof_lines(a + off * 0.26, 0.26, 0.03));
			shade *= 0.94 + 0.12 * hash12(vec2(floor(row), tile));
			col *= mix(0.9, shade, 1.0 - smoothstep(0.1, 0.24, px));
		} else {
			// Sheet metal (blacha), or zinc on a steep mansard face: standing seams down the
			// slope, each sheet its own shade of paint or patina, rain streaks below the ridge.
			bool steep = n.y < 0.62;
			float sheet = steep ? 0.45 : 0.6;
			float seam = roof_lines(a, sheet, 0.05);
			float streak = value_noise(vec2(a * 2.3, s * 0.22) + seed * 17.0);
			float shade = (0.92 + 0.14 * hash12(vec2(floor(a / sheet), seed * 97.0))) * (0.93 + 0.1 * streak);
			shade += seam * 0.4 - roof_lines(a + 0.07, sheet, 0.06) * 0.25;
			col *= mix(1.0, shade, 1.0 - smoothstep(0.15, 0.35, px));
			if (all(bvec2(steep, red < 0.05))) {
				col = mix(col, srgb_to_linear(vec3(0.5, 0.52, 0.54)) * (0.9 + 0.1 * streak), 0.15);
			}
		}
		return col;
	}
	float px = fwidth(xz.x) + fwidth(xz.y);
	float detail = 1.0 - smoothstep(0.2, 0.45, px);
	// Flat roofs lie along one of the map's axes, picked by the building's seed.
	vec2 q = seed < 0.5 ? xz : xz.yx;
	if (green > 0.025) {
		// Sedum and grass: clumps of green with a few rust-red patches and bare gravel.
		float clump = value_noise(xz * 1.3 + seed * 11.0) * 0.6 + value_noise(xz * 4.1) * 0.4;
		vec3 leaf = mix(col * vec3(0.8, 1.05, 0.7), col * vec3(1.15, 1.2, 0.85), clump);
		leaf = mix(leaf, col * vec3(1.25, 0.75, 0.6), smoothstep(0.78, 0.9, value_noise(xz * 0.7 + 3.1)) * 0.6);
		return mix(col, leaf, 0.5 + 0.5 * detail);
	}
	if (any(bvec2(roof == 1.0, (all(bvec2(roof != 2.0, lum < 0.3)))))) {
		// Tar paper (papa): one-metre strips with a dark lapped edge, patched here and there,
		// darker where the water stands.
		float lap = roof_lines(q.x, 1.0, 0.08);
		float patch = step(0.86, hash12(vec2(floor(q.x), floor(q.y / 3.0)) + seed * 41.0));
		float shade = (1.0 - 0.3 * lap) * (1.0 - 0.12 * patch) * (1.0 - 0.1 * smoothstep(0.55, 0.8, value_noise(xz * 0.3)));
		return col * mix(0.95, shade, detail);
	}
	if (any(bvec2(roof == 2.0, lum > 0.42))) {
		// A membrane: two-metre sheets with welded seams, the odd pond stain, gravel ballast.
		float weld = roof_lines(q.x, 2.0, 0.06);
		float stain = smoothstep(0.6, 0.85, value_noise(xz * 0.22 + seed * 5.0));
		float stones = hash12(floor(xz * 9.0));
		float shade = (1.0 + 0.2 * weld) * (1.0 - 0.1 * stain) * (0.94 + 0.1 * stones);
		return col * mix(1.0, shade, detail);
	}
	// Gravel over concrete slabs: a grid of pavers, a fine speckle.
	float joints = max(roof_lines(q.x, 1.2, 0.04), roof_lines(q.y, 1.2, 0.04));
	return col * mix(0.97, (1.0 - 0.18 * joints) * (0.93 + 0.12 * hash12(floor(xz * 7.0))), detail);
}

void fragment() {
	vec3 col = srgb_to_linear(COLOR.rgb);
	vec3 glow = vec3(0.0);
	// Roofs and windowless solids carry UV (-1, -1). The look loop (2026-10-28): a LoD2 wall's
	// UV.x is its position along the wall's tangent in map metres (tools/bake_gugik.py), which
	// is negative for about half of them, so `UV.x >= 0` alone drew those walls as blank
	// roofs (no windows, no shop band, solid navy at night); their UV.y (metres up) never is.
	bool walls = any(bvec2(UV.x >= 0.0, UV.y > -0.5));
	// Metres per pixel along the wall, taken here in uniform control flow (house_facade's fade).
	vec2 pixel = vec2(fwidth(UV.x), fwidth(UV.y));
	float px = max(pixel.x, pixel.y);
	int mode = int(style_x) * int(style_x >= 2.0);
	// How far the sight line slides along the wall and up it for a metre into it (house_facade's holes).
	// UV.x runs either way along a wall, so its direction comes from the derivatives.
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 side_t = normalize(vec3(-wn.z, 0.0001, wn.x));
	vec3 to_eye = mix((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, INV_VIEW_MATRIX[2].xyz, step(0.5, abs(PROJECTION_MATRIX[3].w)));
	float along = dot(dFdx(world_pos), side_t) * dFdx(UV.x) + dot(dFdy(world_pos), side_t) * dFdy(UV.x);
	vec2 slant = clamp(vec2(dot(to_eye, side_t) * sign(along), to_eye.y) / max(dot(to_eye, wn), 0.12), vec2(-3.5), vec2(3.5));
	// The lamp-light map a step out from the wall, read once for the lamp wash below and the lit
	// shop fronts: tools/bake_lights.py SHOP_STREETS bakes the shop windows' spill on the high
	// streets' pavements, so a ground floor standing in it lights every shop window (night only).
	vec3 reflection_emission = vec3(0.0);
	vec3 eye = vec3(0.0);
#ifndef BUILDING_LITE
	// Parallel rays for the game camera, per-fragment rays for perspective tool cameras.
	eye = to_eye;
#endif
	vec2 out_dir = wn.xz / max(length(wn.xz), 0.001);
	vec2 lm = vec2(0.0);
	if (lights_on > 0.001) {
		lm = city_light_at(world_pos.xz + out_dir * 1.2) * (255.0 / 160.0);
	}
	float sf = smoothstep(SHOP_FRONT_ON.x, SHOP_FRONT_ON.y, lm.r);
	if (mode > 0) {
		float param = fract(style_x);
		int profile = 0;
		if (mode == M_GLASS) {
			// Only exact 1/128 tags in the ledger may address a row.
			float scaled = fract(style_x) * 128.0;
			int id = int(round(scaled));
			if (all(bvec3(id > 0, id < GLASS_PROFILE_COUNT, scaled == float(id)))) {
#ifndef NO_GLASS_TABLES
				int pilot_skin = GLASS_PILOT_SKIN[id];
				int use = GLASS_USE[id];
				int tag = id;
#endif
#ifdef NO_GLASS_TABLES
				// The old Adrenos draw build 21's towers: no ledger rows, the legacy schedule.
				int pilot_skin = glass_lite_skin(id);
				int use = 0;
				int tag = 0;
				param = pilot_skin == -2 ? 0.0 : param;
#endif
				if (pilot_skin >= 0) {
					mode = M_SKIN;
					param = float(pilot_skin * 8 + use) / 128.0;
					profile = tag;
				} else {
					profile = tag * int(pilot_skin == -2);
				}
			}
		}
		bool cut;
		col = landmark(mode, param, profile, col, UV, style.y, walls, world_pos,
				pixel, wn, eye, reflection_emission, glow, cut);
#ifndef STREET_LENS_SOLID
		if (cut) {
			discard;
		}
#endif
	} else if (!walls) {
		// Roofs: their material (RF1, docs/design/roofs.md).
		col = roof_surface(col, COLOR.rgb, normalize(world_n), style_x);
	} else if (all(bvec2(windows > 0.5, COLOR.a >= 0.75))) {
		// Nudged off the row boundary (a varying can land one ulp under it), then the seed back. A wall with
		// no type (a part of a house, a yard house) is drawn as a plain one (T 3), an office's part as T 12.
		float f = mix(T_UNTYPED + 9.0 * step(-1.0, style_x) * step(style_x, -0.0001) + fract(abs(style_x)) * 0.95, (style_x - 1.0) * 16.0, step(1.0, style_x)) + 0.004;
		int t = clamp(int(f), 0, 15);
		float sd = max(fract(f) - 0.004, 0.0);
		if (t == T_OLDTOWN) {
			col = old_town_facade(col, UV.x, UV.y, sd, style.y, glow);
		} else {
			float overlay = step(style.y, -5.0);
			float shop_schedule = step(style.y, -512.0);
			float shop_kind = round((1.0 - COLOR.a) * mix(64.0, 128.0, shop_schedule)) * overlay - 1.0;
			// One number for the wall's top and its shop's kind, taken apart only below the lit rooms: there every value of
			// this shader is in use at once, and one more made every wall on the phone slower (AMD's compiler, 80 to 96 registers).
			float top_kind = mix(style.y, -style.y - 512.0 * shop_schedule, overlay) + TOP_STEP * (shop_kind + 1.0);
			col = house_facade(t, col, UV.x, UV.y, sd, top_kind, px, sf, slant, glow);
		}
	} else if (windows > 0.5) {
		col = facade(col, UV.x, UV.y, style_x, style.y, glow);
	}
	// Winter: roofs, ledges, cornices and statue tops white in world patches; a pitched roof keeps
	// it (Old Town roofs are about 50 degrees), a wall never. Behind one branch on the global so
	// Lato pays nothing per fragment (audit 2026-12-14; ground and foliage do the same).
	if (snow_cover > 0.001) {
		float s_up = smoothstep(0.3, 0.55, normalize(world_n).y);
		float s_patch = value_noise(world_pos.xz * 0.22);
		if (simple_snow < 0.5) {
			s_patch = s_patch * 0.75 + value_noise(world_pos.xz * 0.9 + 5.1) * 0.25;
		}
		float s_on = s_up * smoothstep(1.0 - snow_cover * 1.3, 1.07 - snow_cover * 1.3, s_patch + 0.38);
		s_on *= 1.0 - float(mode == M_ICE);  // a rink's ice stays ice (the skaters keep it clear)
		// Winter look of what the snow does not cover (F 2026-12-17, castle shot: bright tile blotches
		// through the snow and summer-green hedges): a bare roof is wet, dull grey-brown tile, a hedge
		// or spruce a dark frosted green. The dulling comes with the first snow (not its amount), so a
		// thin cover never shows a summer colour. Teal copper roofs (blue near green) are not hedges.
		float s_green = step(col.r * 1.3 + 0.02, col.g) * step(col.b * 1.3, col.g);
		// The dressed city tree (M_LAMP "points", old_town.gd _zamkowy_choinka) keeps its spruce green under a
		// dusting: its steep tiers count as "up", and the hedge rule turned the whole tree grey.
		float s_tree = float(all(bvec2(mode == M_LAMP, abs(fract(style_x) - 0.9) < 0.03)));
		float s_cold = smoothstep(0.0, 0.3, snow_cover) * (1.0 - float(mode == M_ICE));
		float s_lum = dot(col, vec3(0.3, 0.59, 0.11));
		col = mix(col, vec3(s_lum) * vec3(1.0, 0.95, 0.9) * 0.85, s_up * s_cold * 0.65 * step(col.g * 1.12, col.r));  // tile red
		col = mix(col, vec3(s_lum) * vec3(0.86, 0.94, 0.84) * 0.72, s_green * s_cold * (0.8 - 0.7 * s_tree));
		s_on *= 1.0 - 0.45 * s_green;  // a dusting on a hedge's top, not a white wall
		s_on *= 1.0 - 0.75 * s_tree;
		col = mix(col, vec3(0.80, 0.84, 0.90) * mix(0.9, 1.0, s_patch), s_on);
	}
	ALBEDO = col * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	float is_ice = float(mode == M_ICE);
	ROUGHNESS = mix(0.95, 0.12, is_ice);
	SPECULAR = mix(0.1, 0.75, is_ice);
	if (mode == M_GOLD) {
		ROUGHNESS = 0.35;
		METALLIC = 0.55;
		SPECULAR = 0.6;
	}

	if (all(bvec2(lights_on > 0.001, (any(bvec2(walls, mode > 0)))))) {
		if (all(bvec2(walls, mode != M_SHOP_SIGN))) {
			// Street lamps light the lower floors facing them: sample the pools a step
			// out from the wall, so a wall only catches the lamps on its own side.
			// On a lit shop front (sf) the spill lights the ground floor, not the floors above it (a dim lamp's wash there).
			vec3 lamp = mix(lm.r, min(lm.r, 0.5), sf * smoothstep(3.5, 5.0, UV.y)) * STREET_WARM + lm.g * LED;
			// The Świętokrzyski profile already accounts for uplight at deck level.
			bool swieto_pylon = all(bvec2(mode == M_STONE, abs(fract(style_x) - SWIETO_PYLON_PARAM) < 0.01));
			glow += col * lamp * (1.0 - smoothstep(0.5, 12.0, UV.y)) * 1.6 * (1.0 - float(swieto_pylon));
			glow += col * night_sky * sky_lift * (1.0 - daylight) * smoothstep(8.0, 30.0, UV.y);
		}
		// The Palace of Culture, floodlit: its sandstone near its centre.
		vec3 c = COLOR.rgb / max(COLOR.r, 0.001);
		bool stone = any(bvec4(mode == M_MONUMENT, mode == M_STONE, mode == M_ATTIC, (all(bvec4(mode == 0, COLOR.r > 0.6, abs(c.g - 0.905) < 0.05, abs(c.b - 0.72) < 0.07)))));
		if (all(bvec4(floodlit.z > 0.0, stone, walls, distance(world_pos.xz, floodlit.xy) < floodlit.z))) {
			glow += floodlight(col, UV.y, style.y, COLOR.a);
		}
		EMISSION = glow * lights_on;
	} else if (all(bvec4(lights_on > 0.001, style_x == 0.5, style.y < -0.5, !walls))) {
		// A kerb-high platform, a low wall, a railing or a hedge (UV2 0.5, -1: the prop path) stands in the lamps' pools
		// like the pavement round it: without them a bus stop's slab was a dark blue strip on a warm street (2026-12-31).
		EMISSION = pool_glow(ALBEDO, pool_bands(lm, FRAGCOORD.xy, 1.0, 0.0), false) * lights_on;
	}
#ifndef BUILDING_LITE
	EMISSION += reflection_emission;
#endif

	if (!IN_SHADOW_PASS) {
#ifndef STREET_LENS
		if (ghost_debug == 1) {
			ALBEDO = vec3(0.0);
			EMISSION = vec3(0.0, 0.6, 0.0);
		}
		float d = length(VERTEX.xy - car_view.xy);
		ivec2 p = ivec2(FRAGCOORD.xy) % 4;
		float threshold = (BAYER[p.y * 4 + p.x] + 0.5) / 16.0;
		if (all(bvec2(VERTEX.z > car_view.z + 1.0, d < fade_radius))) {
			float fade = smoothstep(fade_radius, fade_radius * 0.5, d);
			if (all(bvec2(ghost_debug == 1, fade > 0.5))) {
				EMISSION = vec3(0.6, 0.0, 0.6);
			} else if (all(bvec2(ghost_debug != 1, threshold < fade * 0.92))) {
				discard;
			}
		}
		// Occlusion ghost (ghost.gdshaderinc): whatever stands on the camera's side of the
		// car and covers its surroundings on screen keeps none of its pixels
		// (ghost_keep) in the core and more towards a soft rim, so the street shows clean. Every fragment goes,
		// near walls, far walls and roofs alike; looking into a cut building, its inner
		// faces go too (a little past the car, where the building runs on beyond it).
		// The tunnel cutaway (tunnel_cut.gdshaderinc): whatever of a building stands in the
		// tunnel's corridor round the car goes, down to the floor (its walls reach into it).
		vec2 tunnel = tunnel_test(world_pos);
		if (all(bvec2(tunnel.x < 0.0, world_pos.y > tunnel_cut.w - 1.0))) {
			discard;
		}
		float fade = ghost_fade(VERTEX.xy, world_pos.xz - occluder.zw * (8.0 * float(!FRONT_FACING)));
		fade *= step(TUNNEL_WALL_BAND, tunnel.y);  // the tunnel's own walls stay whole
		if (ghost_debug == 1) {
			if (fade > 0.5) {
				ALBEDO = vec3(0.0);
				EMISSION = vec3(0.6, 0.0, 0.6);
			}
		} else if (ghost_debug == 2) {
			if (fade > 0.01) {
				discard;
			}
		} else if (threshold < fade * (1.0 - ghost_keep)) {
			discard;
		}
		// Nothing glows inside the ghost (the look loop; loop 1 kept 30 % of it): the lit
		// windows, shop fronts and neon tubes of the pixels it keeps sparkled round the car.
		EMISSION *= 1.0 - fade;
		if (all(bvec3(!FRONT_FACING, ghost_debug == 0, ghost_region(VERTEX.xy) > 0.01))) {
			// Looking into a cut building: its inner faces are unlit, flat, a step darker than
			// the street (they were lit with flipped normals, windows and floodlights: the
			// Palace's cut tower glowed gold inside at night).
			ALBEDO = vec3(0.0);
			SPECULAR = 0.0;
			EMISSION = srgb_to_linear(mix(INNER_NIGHT, INNER_DAY, daylight));
		}
#endif
	}
}

// The time of day, shared by the city shaders. time_of_day.gd alone sets these globals
// (project.godot [shader_globals]; docs/architecture/night.md). By day lights_on is 0
// and daylight is 1. The night's numbers
// behind them live in game/scripts/night_look.gd (NightLook): read a global, never copy a number.

// How far the city's lights are on: 0 day, ~0.8 dusk, 1 night.
global uniform float lights_on;
// 1 in daylight, about 0.5 at dusk, 0 at night: cloud shadows, sky reflections.
global uniform float daylight;
// The sky the glass reflects (sRGB): pale blue by day, pink at dusk, navy at night.
global uniform vec3 sky_colour;
// The graded sky gradient reflected by A2 glass (linear light, horizon to zenith).
global uniform vec3 glass_sky_top;
global uniform vec3 glass_sky_bottom;
// The night clock (time_of_day.gd night_share_at): the share of each class of window lit now,
// (homes, work, shops, spare), from NightLook.PHASES: highest in the Evening, a sleeping city's
// floor in the dead of night, the work column lower at the weekend.
// A window rolls its rank once and lights while rank < share: whole office floors empty out by
// the hour and at the weekend. `lights_on` still fades all of it in and out.
global uniform vec4 night_share;
// night_share over the Evening's, per class (NightLook.hours; spare 0): 1 in the Evening, so a
// window rule tuned on the Evening keeps its look then and thins out by the hour.
global uniform vec4 night_hours;
// This grade's Night sky (linear), at every hour: the walls' faint night-sky lift, which must not
// follow sky_colour (dusk's sky is about nine times brighter).
global uniform vec3 night_sky;

// Street-lamp pools baked by tools/bake_lights.py: red = the streets' warm-white LED lamps (night
// plan C2, 2026-11-29: Warsaw replaced its sodium lamps; was sodium orange), green = the neutral
// white LED of the parks, footpaths and Krakowskie Przedmieście,
// 160/255 = one lamp's full brightness. Loop 3d-2b: read per sector (city_maps.gdshaderinc).
#include "res://shaders/city_maps.gdshaderinc"

// Warm white LED (about 3000 K as it reads at night; linear): not sodium's orange. The lamp
// colours here are text copies of night_look.gd's table (NightLook STREET_WARM, LED,
// STREET_WARM_POOL): a shader cannot read GDScript; check_night_sync holds them equal.
const vec3 STREET_WARM = vec3(1.0, 0.7, 0.42);
const vec3 LED = vec3(0.62, 0.74, 1.0);

// Lamp light falling on a point of the map (linear colour, ~1 under a lamp).
vec3 lamp_light(vec2 xz) {
	vec2 lm = city_light_at(xz) * (255.0 / 160.0);
	return lm.r * STREET_WARM + lm.g * LED;
}

// Rec. 709 luma of a linear colour.
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);
// The look loop (2026-10-28): a lamp pool is pixel light, four hard bands with a one-pixel
// checker dither along each step, never a smooth radial gradient. The steps of the pool's
// strength (1 = one lamp's full brightness; a street pool reaches them about 12, 9, 6 and
// 3.5 m from the lamp) and the level each band shows (the outermost a faint skirt).
const vec4 POOL_STEPS = vec4(0.1, 0.3, 0.55, 0.8);
const vec4 POOL_LEVELS = vec4(0.07, 0.27, 0.52, 0.85);
// A street pool's colour on the ground: a little warmer than the lamp's own (dimmed under the
// cap, a pale colour washes out on pale paving).
const vec3 STREET_WARM_POOL = vec3(1.0, 0.72, 0.44);
// The most a pool may add to a surface (linear luma of the emission, at the top band): with
// the moonlit surface under it, about 80 % of a lit window's luma on screen, pale paving
// included (the art bible's value ladder: lamps > lit windows > lit ground > the car).
const float POOL_CAP = 0.3;

// The bands of a pool of light `lm` (warm, neutral; 1 = one lamp's full brightness): rgb = its
// colour (warm, neutral or a mix, at full strength), a = the band's level (0 outside the pools).
// `frag` is FRAGCOORD.xy. `soft` 0..1 (the road's wetness, F's night reel 2026-12-08: "the lamps
// light the road in circles, one after another"): on wet asphalt the bands blend into one smooth
// falloff that runs into the next lamp's, and the lamps' streaks (wet_streaks.gdshader,
// ADR-0036) lead; since F 2026-12-10 the ground passes 1 on every night (no bands). Also for a light that is not in the lamp-light
// map (the lamps under a viaduct, read from the surface map's G byte under a deck: ground.gdshader).
vec4 pool_bands(vec2 lm, vec2 frag, float soft, float wet) {
	float s = lm.r + lm.g;
	// How much s changes across one pixel: the width of the dithered seam.
	float e = fwidth(s);
	float checker = mod(floor(frag.x) + floor(frag.y), 2.0);
	vec4 above = step(POOL_STEPS, vec4(s)) + checker * step(POOL_STEPS - e, vec4(s)) * step(vec4(s), POOL_STEPS);
	float band = min(dot(above, vec4(1.0)), 4.0);
	float level = band < 0.5 ? 0.0 : (band < 1.5 ? POOL_LEVELS.x : (band < 2.5 ? POOL_LEVELS.y : (band < 3.5 ? POOL_LEVELS.z : POOL_LEVELS.w)));
	// Dry (wet 0) the smooth pool is fuller and brighter, as bright as the bands' middle, so a
	// dry street keeps its circles of light; wet (1) the centre stays restrained (the reel's look,
	// ADR-0029/0033) but the edge keeps half the dry curve's reach: a plain `fall` edge left the road
	// between two lamps near-black in rain (lighting review 2026-12-13: ~8% of the dry pool).
	float fall = smoothstep(0.03, 1.0, s);
	float smooth_level = POOL_LEVELS.w * mix(sqrt(fall), mix(fall, sqrt(fall), 0.5) * 0.85, wet);
	return vec4((lm.r * STREET_WARM_POOL + lm.g * LED) / max(s, 1e-4), mix(level, smooth_level, soft));
}

// pool_bands at `soft` 1 without the bands nobody sees then: the same light for the old Adreno's shaders
// (the pools cost the Nothing Phone 2 ms of each night frame, 1 January 2027).
vec4 pool_smooth(vec2 lm, float wet) {
	float s = lm.r + lm.g;
	float fall = smoothstep(0.03, 1.0, s);
	float edge = sqrt(fall);
	return vec4((lm.r * STREET_WARM_POOL + lm.g * LED) / max(s, 1e-4), POOL_LEVELS.w * mix(edge, (fall + edge) * 0.425, wet));
}

// The street lamps' light at a point in bands (pool_bands of the lamp-light map).
vec4 lamp_pool(vec2 xz, vec2 frag, float soft, float wet) {
	return pool_bands(city_light_at(xz) * (255.0 / 160.0), frag, soft, wet);
}

// What a lamp pool adds to a surface of colour `surf` (linear) at the pool's band:
// lit like before (the surface's colour times the lamp's, a little light even on dark
// asphalt), capped so its top band stays under POOL_CAP. `multiply` (grass, cycle lanes,
// flowerbeds): the lamp only tints the surface's own colour, half desaturated, so a warm lamp on
// grass reads warm olive rather than adding orange (it read chartreuse).
vec3 pool_glow(vec3 surf, vec4 pool, bool multiply) {
	if (pool.a <= 0.0) {
		return vec3(0.0);
	}
	vec3 lit = multiply ? surf * mix(vec3(dot(pool.rgb, LUMA)), pool.rgb, 0.45) * 2.4
			: (surf + 0.03) * pool.rgb * 2.2;
	float top = dot(lit, LUMA) * POOL_LEVELS.w;
	return lit * pool.a * min(1.0, POOL_CAP / max(top, 1e-4));
}

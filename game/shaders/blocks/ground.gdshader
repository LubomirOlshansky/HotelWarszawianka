shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The Blocks level's ground: every surface one tile pattern of half-metre texels, its light read
// once a texel. The layer ids are map_builder.gd's L_*, as in ground.gdshader.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"
#include "res://shaders/blocks/blocks.gdshaderinc"

uniform float ao_strength = 1.0;
uniform float ghost_car_y = -10000.0;
global uniform float wetness;
global uniform float snow_cover;
varying vec3 world_pos;
varying vec3 world_n;
varying float layer;
const float LOT_PAINT_BIAS = 0.46;
// ground.gdshader's: no layer lies higher than this under a street-level lens (m)
const float LENS_LIFT = 0.09;
// Road paint and rails on top of that: 8 mm over the asphalt was less than its long pieces sag, and zebras and rails
// broke up into crumbs from behind the car (2026-12-31).
const float PAINT_LIFT = 0.09;
// The bare ground under all that is drawn as if it lay this much lower (metres, depth alone): a street's asphalt spans up to
// 10 m in one piece, and where the ground bulges under it pale patches of pavement stood in the road (2026-12-31).
const float GROUND_SINK = 0.15;
// And then the whole ground lies lower again by what the road is lifted, so that the road is never drawn over what stands on
// it: the lifts alone covered the lowest 7 cm of every wheel, shoe and fence (2027-01-01). Not the kerb stones (map_builder.gd
// L_ISLAND): a stop's platform stands against them, and its dark side came through as a dashed line.
const float LENS_CLEAR = 0.09;
const float LENS_CLEAR_KERB = 14.0;
const float DECK_GHOST_OVER = 2.5;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	layer = UV.y;
	// ground.gdshader's lift of one layer over another
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float bias = max(UV.x, layer == 23.0 ? LOT_PAINT_BIAS : 0.0);
	float lens = 1.0 - PROJECTION_MATRIX[3].w;
	view.z += bias * (1.0 - lens);
	POSITION = PROJECTION_MATRIX * view;
	float above = max(CAMERA_POSITION_WORLD.y - world_pos.y, 0.5);
	POSITION.z *= 1.0 + (min(0.18 * bias * above, LENS_LIFT * (1.0 - exp(-5.0 * bias)) + PAINT_LIFT * smoothstep(0.3, 0.36, bias) - GROUND_SINK * float(UV.y < -0.5)) - LENS_CLEAR * float(layer != LENS_CLEAR_KERB)) / above * lens;
}

void fragment() {
	int id = int(round(layer));
	vec2 wp = world_pos.xz;
	if (world_pos.y > ghost_car_y + DECK_GHOST_OVER) {
		vec4 surf = city_surface_at(wp);
		if (surf.a > 0.0 && world_pos.y > surf.a * 255.0 / 4.0 - 33.5 && block_dither(FRAGCOORD.xy) < ghost_fade(VERTEX.xy, wp) * 0.81) {
			discard;
		}
	}
	if (tunnel_cut.z > 0.0 && tunnel_test(world_pos).x < 0.0 && world_pos.y > tunnel_cut.w + TUNNEL_CUT_OVER) {
		discard;
	}
	vec2 gp = to_grid(wp);
	vec2 cell = floor(gp / TEXEL);
	vec2 mid = from_grid((cell + 0.5) * TEXEL);
	vec2 slab = floor(gp / 2.0);
	vec2 pixel = fwidth(wp);
	float near = block_near(max(pixel.x, pixel.y));
	float tile = block_hash(vec3(slab, 5.0));
	vec3 base = srgb_to_linear(COLOR.rgb);
	float depth = BLOCK_LOOK(0.14, 0.10);
	float soft = 0.0;                     // how much of the snow it keeps
	if (id < 0 || id == 2 || id == 4) {
		// paving: stone slabs of 2 m, a seam on two sides
		if (id < 0) {
			base = srgb_to_linear(vec3(0.57, 0.59, 0.62));
		}
		vec2 in_slab = cell - slab * 4.0;
		base *= (0.95 + 0.1 * tile) * (min(in_slab.x, in_slab.y) < 0.5 ? mix(0.96, 0.86, near) : 1.0);
		depth = 0.09;
		soft = 1.15;
	} else if (id == 1 || id == 11) {
		base *= vec3(0.90, 0.95, 0.88) * (0.88 + 0.24 * tile);
		depth = BLOCK_LOOK(0.17, 0.12);
		soft = 1.4;
	} else if (id == 3) {
		// water: slow bands of blocks
		float wave = block_hash(vec3(floor(wp / vec2(3.0, 1.0)) + vec2(floor(TIME * 0.7), 0.0), 2.0));
		base = srgb_to_linear(vec3(0.27, 0.42, 0.52)) * (0.85 + 0.3 * step(0.62, wave)) * mix(vec3(0.3, 0.3, 0.45), vec3(1.0), daylight);
		depth = 0.05;
	} else if (id == 5) {
		base = srgb_to_linear(vec3(0.60, 0.31, 0.28));
		soft = 0.0;                       // a swept lane
	} else if (id == 7 || id == 23) {
		depth = 0.05;
		soft = 0.0;
		base = mix(base, base * BLOCK_LOOK(0.60, 0.75) + srgb_to_linear(vec3(0.27, 0.27, 0.29)) * BLOCK_LOOK(0.40, 0.25), 1.0 - near);
	} else if (id == 9 || id == 21) {
		base = mix(base, vec3(dot(base, vec3(0.33))), 0.45);
		depth = 0.12;
		soft = 1.25;
	} else if (id == 6 || id == 24 || id == 25 || id == 22) {
		base *= 0.94 + 0.12 * tile;
		depth = 0.12;
		soft = 0.0;
	} else {
		// ID 0 is ordinary ground. The other layers here keep their stronger grain.
		depth = mix(0.2, depth, (1.0 - step(0.5, float(id))) * (1.0 - PROJECTION_MATRIX[3].w));
		soft = 0.9;
	}
	base *= block_grain(vec3(cell, 1.0), depth * near);
	if (id != 3) {
		base *= 1.0 - 0.3 * wetness;
	}
	if (snow_cover > 0.001) {
		float on = step(block_hash(vec3(slab, 9.0)), snow_cover * soft);
		base = mix(base, SNOW * block_grain(vec3(cell, 4.0), 0.07 * near), on);
	}
	vec2 aom = city_ao_at(mid).rg;
	float ghost = ghost_fade(VERTEX.xy, wp);
	ghost = max(ghost, ghost_region(VERTEX.xy));   // the whole hole, or the baked shade ends in a line at the car
	float ao = mix(1.0, mix(aom.r, 1.0, ghost) * aom.g, ao_strength);
	// the contact shadow in four flat steps
	ao = floor(ao * 5.0 + 0.5) / 5.0;
	vec3 lit = base * block_light(normalize(world_n), BLOCK_LOOK(0.14, 0.20)) * ao;
	if (lights_on > 0.001) {
		vec2 lm = floor(city_light_at(mid) * 1.6 * 6.0 + 0.5) / 6.0;
		vec3 pool = lm.r * STREET_WARM_POOL + lm.g * LED;
		if (id == 1 || id == 11) {
			pool = mix(pool, vec3(dot(pool, vec3(0.3, 0.5, 0.2))), 0.6) * 0.6;   // lamplight on grass turns chartreuse
		}
		lit += (base + 0.02) * pool * 1.5 * mix(1.0, ao, 0.6) * lights_on;
	}
	ALBEDO = lit;
}

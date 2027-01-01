shader_type spatial;
#ifdef BLOCKS_FRONT
render_mode unshaded, shadows_disabled, fog_disabled;
#endif
// The chain stores' fronts (map_builder.gd _build_chain_fronts: one ChainFronts mesh per sector,
// both city paths, front_kit.gd add_chain_front). Boxes coloured like actor.gdshader's (UV.x says
// how): 1 = its own colour, 5 = a lit window (the glazing glows warm at night), 6 = a lit sign (the
// word and the mark glow in their own colour), 8 = a sign's face, badge or cube (lit just enough to
// keep its own colour: unlit, BIEDRONIX's yellow went mud brown at night; a full glow washes white).
// Under the street lamps (night.gdshaderinc) they catch
// the light at night.
//
// OP21-F1 (Opus review 2026-12-21): the fronts drew with actor.gdshader, which has no occlusion
// ghost, so when the car stood in front of a store with the store's building between it and the
// camera, the building thinned to its ghost and the front's back (sign box, glazing, door frames,
// up to 8 m on a podium store) stayed solid round the car. The ghost (ghost.gdshaderinc) cuts the
// front exactly as it cuts the wall it hangs on: main.gd _update_ghost sets the same values here as
// on the building, flat, post and neon materials (map_builder.gd chain_front_material).

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/ghost.gdshaderinc"
#ifdef BLOCKS_FRONT
#include "res://shaders/blocks/blocks.gdshaderinc"
varying vec3 world_normal;
#else
const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
#endif

global uniform float rain;
uniform float clouds = 0.18;
// The share of the ghost's pixels that stay in its core: building.gdshader's ghost_keep, so the
// front thins with its wall.
uniform float ghost_keep = 0.0;

const float SIGN_FACE_GLOW = 0.55;

varying vec3 world_pos;
varying vec3 tint;
varying vec3 glow;

void vertex() {
	vec3 c = srgb_to_linear(COLOR.rgb);
	int part = int(UV.x + 0.5);
	glow = vec3(0.0);
	if (part == 5) {
		glow = vec3(1.0, 0.82, 0.55) * 0.75;
	} else if (part == 6) {
		glow = c * 1.6;
	} else if (part == 8) {
		glow = c * SIGN_FACE_GLOW;
	}
	tint = c;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
#ifdef BLOCKS_FRONT
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
#endif
}

void fragment() {
	// The ghost: what of the front stands on the camera's side of the car thins as the wall does.
	float fade = ghost_fade(VERTEX.xy, world_pos.xz);
#ifdef BLOCKS_FRONT
	float dither = block_dither(FRAGCOORD.xy);
	if (dither < BLOCK_GHOST_THRESHOLD(fade, ghost_keep)) {
#else
	ivec2 p = ivec2(FRAGCOORD.xy) % 4;
	float dither = (BAYER[p.y * 4 + p.x] + 0.5) / 16.0;
	if (dither < fade * (1.0 - ghost_keep)) {
#endif
		discard;
	}
#ifdef BLOCKS_FRONT
	vec3 n = normalize(world_normal);
	if (block_wall_ghost(VERTEX.xy, world_pos.xz, n.y, false, dither)) {
		discard;
	}
#endif
	// Nothing glows inside the ghost (building.gdshader's rule): the pixels it keeps stay unlit.
	float lit = lights_on * (1.0 - step(0.01, fade));
#ifdef BLOCKS_FRONT
	ALBEDO = tint * block_light(n, BLOCK_LOOK(0.14, 0.20)) + glow * lit;
#else
	ALBEDO = tint * cloud_shade(world_pos.xz, TIME, clouds, daylight, rain);
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	EMISSION = (glow + tint * lamp_light(world_pos.xz) * 1.4) * lit;
#endif
}

shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The Blocks level's trees: map_builder.gd's crowns and trunks as stacks of cubes that face the
// grid whatever way the tree was turned. Colours and seasons are foliage.gdshader's.

#include "res://shaders/common.gdshaderinc"
#include "res://shaders/night.gdshaderinc"
#include "res://shaders/tunnel_cut.gdshaderinc"
#include "res://shaders/blocks/blocks.gdshaderinc"
#include "res://shaders/lens_clear.gdshaderinc"

uniform float sway = 1.0;           // 0 on the trunks
uniform vec3 tint = vec3(1.0);
global uniform vec4 tree_season;
uniform sampler2D tree_look : filter_nearest;
uniform vec3 car_view = vec3(0.0, 0.0, -100000.0);
uniform float fade_radius = 6.0;
uniform float lens_fade = 0.0;      // behind the car: a tree in its way fades whole, as in foliage.gdshader
varying float cleared;
const vec3 TWIG = vec3(0.47, 0.37, 0.30);
varying vec3 world_pos;
varying vec3 world_n;
varying vec3 paint;
varying flat float gone;            // how bare the crown is

void vertex() {
	paint = COLOR.rgb * tint;
	gone = 0.0;
	float s = length(MODEL_MATRIX[0].xyz);
	float up = length(MODEL_MATRIX[1].xyz);
	if (sway > 0.0) {
		int kind = clamp(int(INSTANCE_CUSTOM.r * 16.0 + 0.5), 0, 15);
		float seed = INSTANCE_CUSTOM.g;
		vec3 summer = texelFetch(tree_look, ivec2(kind, 0), 0).rgb;
		if (kind < 9) {
			vec4 f = texelFetch(tree_look, ivec2(kind, 2), 0);
			float fallen = clamp((tree_season.y + (seed - 0.5) * 0.2 - f.x) / max(f.y, 0.05), 0.0, 1.0);
			float leaves = 1.0 - fallen * (1.0 - f.z * (1.0 - step(0.001, tree_season.w)));
			gone = 1.0 - smoothstep(0.15, 0.5, leaves);
			vec3 autumn = texelFetch(tree_look, ivec2(kind, 1), 0).rgb;
			summer = mix(summer, autumn, clamp(tree_season.x + (seed - 0.5) * 0.3, 0.0, 1.0));
			paint = mix(COLOR.rgb * summer, TWIG * (0.9 + 0.2 * seed), gone * 0.8);
			s *= mix(1.0, 0.8, gone);
		} else {
			paint = COLOR.rgb * summer;
		}
	}
	vec3 at = MODEL_MATRIX[3].xyz;
	at.xz = from_grid(floor(to_grid(at.xz)) + 0.5);
	vec3 off = VERTEX * vec3(s, up, s);
	cleared = 0.0;
	if (lens_fade > 0.5 && PROJECTION_MATRIX[3][3] < 0.5) {
		cleared = 1.0 - lens_keep((VIEW_MATRIX * MODEL_MATRIX[3]).xyz, mat3(VIEW_MATRIX) * MODEL_MATRIX[1].xyz, car_view, mat3(VIEW_MATRIX) * vec3(0.0, 1.0, 0.0));
		off *= step(cleared, 0.999);
	}
	off.xz = from_grid(off.xz);
	world_pos = tunnel_hide(off, at) + at;
	world_n = NORMAL;
	world_n.xz = from_grid(NORMAL.xz);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(world_pos, 1.0));
	VERTEX = (VIEW_MATRIX * vec4(world_pos, 1.0)).xyz;
}

void fragment() {
	float d = length(VERTEX.xy - car_view.xy);
	// The view from above only: a lens in the car has no car before it, and the hole dotted the trunks ahead.
	bool hole = PROJECTION_MATRIX[3][3] > 0.5 && lens_fade < 0.5 && VERTEX.z > car_view.z + 0.5 && d < fade_radius;
	float fade = hole ? smoothstep(fade_radius, fade_radius * 0.5, d) * 0.92 : cleared;
	if (fade > 0.0 && block_dither(FRAGCOORD.xy) < fade) {
		discard;
	}
	vec3 inside = world_pos - world_n * 0.05;
	vec3 cell = floor(vec3(to_grid(inside.xz), inside.y).xzy / TEXEL);
	vec3 col = srgb_to_linear(paint) * block_grain(cell, sway > 0.0 ? BLOCK_LOOK(0.50, 0.28) : BLOCK_LOOK(0.25, 0.16));
	if (tree_season.w > 0.001 && world_n.y > 0.5) {
		col = mix(col, SNOW, step(block_hash(cell + 3.0), tree_season.w * 1.2));
	}
	vec3 lit = col * block_light(world_n, BLOCK_LOOK(0.14, 0.20));
	if (lights_on > 0.001) {
		lit += col * lamp_light(world_pos.xz) * lights_on;
	}
	ALBEDO = lit;
}
